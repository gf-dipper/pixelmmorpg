extends RefCounted
## M1 end-to-end playthrough bot (TASK-M1-Q3: E2E-001 automated, BOS-003, DTH-001).
##
## Drives the REAL GameFlow exclusively through the player's input API
## (input_enabled = false + external_intent / external_attack / external_dodge, ARCHITECTURE 9.5):
## no teleport, no direct damage, no state writes. It only *reads* the game state (positions, AI
## states, timers) the way a player reads animations and telegraphs.
##
## Per physics tick (call step() at the start of the tick, i.e. right after `physics_frame`):
##   1. dead -> wait (GameFlow respawns in the town after 1.5 s, D-014; the bot restarts the route)
##   2. danger (enemy/boss telegraph or live hitbox overlapping the player) -> walk out, or dodge
##   3. fight the nearest hunting creature (face it, attack when it is inside the attack hitbox)
##   4. otherwise travel: BFS over MapData walkable cells to the goal (">" exit, then the "W" portal)
##   5. projectile check on the chosen intent (boss spore volley): side-step or dodge if it would hit
## The physics delta must be 1/60 s (the driver may speed time up with time_scale + ticks/s, keeping
## the per-tick delta fixed, see run_ticks()).

const D := Direction4.Dir
const DIRS: Array[int] = [0, 1, 2, 3]
const TICK: float = 1.0 / 60.0
const HUNTING_STATES: PackedStringArray = ["chase", "windup", "attack", "recovery", "stunned"]
## A hunting creature closer than this is engaged.
const HUNT_RANGE: float = 200.0
## Any living creature closer than this is engaged (even if it is idle/patrolling).
const NEAR_RANGE: float = 56.0
## Extra px around danger shapes (telegraphed hitboxes).
const DANGER_MARGIN: float = 4.0
## Ticks the player stays attack-locked after starting an attack (windup + active + recovery).
const ATTACK_LOCK_TICKS: int = 18
const PROJECTILE_HORIZON: int = 54
const ENGAGE_TIMEOUT_TICKS: int = 900
const BLACKLIST_TICKS: int = 900
const STUCK_TICKS: int = 20
## Feet collider of the player (player.tscn: 14x8 rect, bottom edge on the feet).
const BODY_HALF_W: float = 7.0
const BODY_H: float = 8.0

var flow: GameFlow = null
var player: Player = null
var tick_count: int = 0
var events: PackedStringArray = PackedStringArray()
## One entry per location visit: {id, start, end, damage, kills, deaths}.
var segments: Array[Dictionary] = []
var total_damage: int = 0
var total_deaths: int = 0
var total_kills: int = 0
var hits_taken: int = 0
var dodges: int = 0
var attacks: int = 0
var boss_patterns_seen: Dictionary = {}
var boss_fight_ticks: int = 0
var boss_damage_taken: int = 0
var boss_hits_by_source: Dictionary = {}
var respawn_ticks: Array[int] = []
var victory: bool = false
var mode: String = "init"
## Optional limits (per-location tests): stop when this location is reached.
var stop_at_location: String = ""
var failure: String = ""
## Debug: print the bot state for the first N ticks (0 = off).
var trace_ticks: int = 0
## Intentional death: in this location the bot walks into the creature's attacks (no evasion, no
## attack) until it dies once, then plays normally (E2E-001 requires >= 1 death and respawn).
var die_in_location: String = ""
## Per creature instance: {id, location, hits, first_hit, last_hit, died} (ticks). TTK in real play.
var engagements: Dictionary = {}

var _died_on_purpose: bool = false

var _seg: Dictionary = {}
var _map: MapData = null
var _loc: Location = null
var _path: Array[Vector2i] = []
var _path_index: int = 0
var _path_goal: String = ""
var _target: Node2D = null
var _target_since: int = 0
var _target_hp: int = 0
var _blacklist: Dictionary = {}
var _last_feet: Vector2 = Vector2.ZERO
var _stuck: int = 0
var _stuck_rounds: int = 0
var _nudge_left: int = 0
var _nudge_dir: int = D.NONE
var _death_tick: int = -1
var _boss_start_tick: int = -1
## Last seen boss AI state (edge detection for boss_patterns_seen); -1 = no boss tracked yet.
var _boss_prev_state: int = -1
var _speed: float = 120.0
var _hurt_size: Vector2 = Vector2(12, 20)


func _init(game_flow: GameFlow) -> void:
	flow = game_flow
	player = flow.player
	_speed = player.model.move_speed
	_hurt_size = player.combat.hurtbox_size
	player.damaged.connect(_on_damaged)
	player.hurtbox.hit_received.connect(_on_hit_received)
	player.died.connect(_on_died)
	player.respawned.connect(_on_respawned)
	flow.location_changed.connect(_on_location_changed)
	flow.boss_defeated.connect(_on_boss_defeated)
	flow.victory.connect(_on_victory)
	_on_location_changed(flow.current_location_id)


# --- driver ---------------------------------------------------------------------

## Runs the bot for at most `max_ticks` physics ticks (game time = ticks / 60 s) at `speed` x real
## time (fixed 1/60 s per tick). `done` is called after every tick; returns true when it returned true.
func run_ticks(max_ticks: int, done: Callable, speed: int = 1) -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var old_tps: int = Engine.physics_ticks_per_second
	var old_scale: float = Engine.time_scale
	var old_steps: int = Engine.max_physics_steps_per_frame
	Engine.physics_ticks_per_second = 60 * speed
	Engine.time_scale = float(speed)
	Engine.max_physics_steps_per_frame = maxi(8, speed * 2)
	var ok: bool = false
	var start: int = tick_count
	while tick_count - start < max_ticks:
		await tree.physics_frame
		step()
		if failure != "":
			break
		if done.call():
			ok = true
			break
	Engine.physics_ticks_per_second = old_tps
	Engine.time_scale = old_scale
	Engine.max_physics_steps_per_frame = old_steps
	_close_segment()
	if not ok and failure == "":
		failure = "timeout after %d ticks (%.1f s game time) in %s: %s" % [
			tick_count - start, float(tick_count - start) / 60.0, flow.current_location_id, describe()]
	return ok


## One-line state dump for failure messages.
func describe() -> String:
	var feet: Vector2 = player.global_position
	var target_desc: String = "-"
	if _target != null and is_instance_valid(_target):
		target_desc = "%s hp=%s state=%s at %s" % [_target.name, _target.call("get_health"), _target.call("get_state_name"), MapData.pixel_to_cell(_target.global_position)]
	return "mode=%s cell=%s feet=(%.1f,%.1f) hp=%d/%d state=%s target=%s path=%d/%d goal=%s" % [
		mode, MapData.pixel_to_cell(feet), feet.x, feet.y, player.get_health(), player.get_max_health(),
		player.get_state_name(), target_desc, _path_index, _path.size(), _path_goal]


func summary_lines() -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	out.append("location             visit  time_s  damage  kills  deaths")
	var i: int = 0
	for seg: Dictionary in segments:
		i += 1
		out.append("%-20s %5d  %6.2f  %6d  %5d  %6d" % [seg["id"], i, float(int(seg["end"]) - int(seg["start"])) / 60.0,
			seg["damage"], seg["kills"], seg["deaths"]])
	out.append("TOTAL time=%.2f s ticks=%d damage=%d hits=%d kills=%d deaths=%d attacks=%d dodges=%d victory=%s" % [
		float(tick_count) / 60.0, tick_count, total_damage, hits_taken, total_kills, total_deaths, attacks, dodges, victory])
	if boss_fight_ticks > 0:
		out.append("BOSS fight=%.2f s damage_taken=%d patterns=%s hits_by_source=%s" % [
			float(boss_fight_ticks) / 60.0, boss_damage_taken, boss_patterns_seen, boss_hits_by_source])
	out.append("HITS by source: %s" % [hits_by_source])
	out.append("TTK (real play, first hit -> death): %s" % [ttk_table()])
	if not respawn_ticks.is_empty():
		out.append("RESPAWN delays (ticks): %s" % [respawn_ticks])
	return out


# --- per tick -------------------------------------------------------------------

func step() -> void:
	tick_count += 1
	# GameFlow.respawn_in_town() / dialogue end switch local input back on: keep control (BUG-0003).
	player.input_enabled = false
	player.external_attack = false
	player.external_dodge = false
	player.external_intent = D.NONE
	if flow.current_location != _loc:
		_on_location_changed(flow.current_location_id)
	if _loc == null or _map == null:
		return
	_track_boss()
	if player.is_dead() or flow.is_respawn_pending():
		mode = "dead"
		return
	if victory and flow.current_location_id == flow.world.respawn_location_id():
		mode = "done"
		return
	var feet: Vector2 = player.global_position
	var intent: int = D.NONE
	var attack: bool = false
	var dodge: bool = false

	var target: Node2D = _choose_target(feet)
	var dangers: Array[Dictionary] = _dangers()
	var handled: bool = false
	var inside: Dictionary = _worst_danger(dangers, feet, DANGER_MARGIN)
	if die_in_location != "" and not _died_on_purpose and flow.current_location_id == die_in_location:
		# Intentional death (E2E-001: >= 1 death + respawn): walk up to the target and take the hits.
		mode = "suicide"
		if target != null:
			var r: float = _target_radius(target)
			var goal: Vector2 = _engage_point(feet, target.global_position + Vector2(0.0, -r), r)
			if goal != Vector2.INF:
				player.external_intent = _step_towards(feet, goal, [] as Array[Dictionary])
		else:
			player.external_intent = _travel(feet)
		return
	if not inside.is_empty():
		var plan: Dictionary = _escape(dangers, inside, feet, target)
		intent = plan["intent"]
		attack = plan["attack"]
		dodge = plan["dodge"]
		mode = "evade"
		handled = true
	elif target != null:
		var plan2: Dictionary = _fight(target, feet, dangers)
		intent = plan2["intent"]
		attack = plan2["attack"]
		mode = "fight"
		handled = true
	if not handled:
		intent = _travel(feet)
		mode = "travel:" + _path_goal

	# Projectiles (boss volley) override everything else.
	var orbs: Array[Dictionary] = _projectiles()
	if not orbs.is_empty():
		var safe: Dictionary = _projectile_plan(orbs, feet, intent, attack)
		if not safe.is_empty():
			intent = safe["intent"]
			attack = safe["attack"]
			dodge = dodge or safe["dodge"]
			if safe["changed"]:
				mode = "dodge_volley"

	if _nudge_left > 0 and not attack and not dodge and mode.begins_with("travel"):
		_nudge_left -= 1
		intent = _nudge_dir
	_update_stuck(feet, intent, attack or dodge)
	if dodge and player.combat.dodge.can_start():
		dodges += 1
	if attack and player.combat.attack.can_start() and player.get_state_name() == "normal":
		attacks += 1
	player.external_intent = intent
	player.external_attack = attack
	player.external_dodge = dodge
	if tick_count <= trace_ticks:
		print("TRACE %d intent=%s atk=%s dodge=%s %s" % [tick_count, Direction4.to_name(intent), attack, dodge, describe()])


# --- target selection and fighting ----------------------------------------------

func _choose_target(feet: Vector2) -> Node2D:
	if _target != null and (not is_instance_valid(_target) or bool(_target.call("is_dead"))):
		_target = null
	var boss: Node2D = _loc.boss as Node2D if _loc.boss != null and is_instance_valid(_loc.boss) else null
	if boss != null and not bool(boss.call("is_dead")):
		_set_target(boss)
		return boss
	var best: Node2D = null
	var best_d: float = INF
	for node: Node in _loc.creatures:
		if not is_instance_valid(node) or not (node is Enemy):
			continue
		var enemy: Enemy = node as Enemy
		if enemy.is_dead():
			continue
		var id: int = enemy.get_instance_id()
		if _blacklist.has(id) and int(_blacklist[id]) > tick_count:
			continue
		var d: float = feet.distance_to(enemy.global_position)
		var hunting: bool = HUNTING_STATES.has(enemy.get_state_name())
		if (hunting and d <= HUNT_RANGE) or d <= NEAR_RANGE:
			# Prefer the current target, then the closest.
			var score: float = d - (1000.0 if enemy == _target else 0.0)
			if score < best_d:
				best_d = score
				best = enemy
	if best != null:
		_set_target(best)
		var hp: int = int(best.call("get_health"))
		if hp < _target_hp:
			_target_hp = hp
			_target_since = tick_count
		elif tick_count - _target_since > ENGAGE_TIMEOUT_TICKS:
			_blacklist[best.get_instance_id()] = tick_count + BLACKLIST_TICKS
			_log("gave up on %s (no damage for %d ticks)" % [best.name, ENGAGE_TIMEOUT_TICKS])
			_target = null
			return null
	else:
		if _target != null:
			_path.clear() # resume travel from wherever the fight ended
		_target = null
	return best


func _set_target(node: Node2D) -> void:
	if node != _target:
		_target = node
		_target_since = tick_count
		_target_hp = int(node.call("get_health"))
		_path.clear()


func _target_radius(target: Node2D) -> float:
	return float(target.get("hurtbox_radius"))


func _fight(target: Node2D, feet: Vector2, dangers: Array[Dictionary]) -> Dictionary:
	var r: float = _target_radius(target)
	var c: Vector2 = target.global_position + Vector2(0.0, -r)
	var can_attack: bool = player.get_state_name() == "normal" and player.combat.attack.can_start()
	var hit_dir: int = _hit_direction(feet, c, r - 1.0)
	if hit_dir != D.NONE:
		if can_attack:
			return {"intent": hit_dir, "attack": true}
		return {"intent": D.NONE, "attack": false}
	var goal: Vector2 = _engage_point(feet, c, r)
	if goal == Vector2.INF:
		return {"intent": _step_towards(feet, target.global_position, dangers), "attack": false}
	return {"intent": _step_towards(feet, goal, dangers), "attack": false}


## A direction whose attack hitbox overlaps the circle (c, r) from `feet`, or NONE.
func _hit_direction(feet: Vector2, c: Vector2, r: float) -> int:
	var order: Array[int] = []
	var to: Vector2 = c - feet
	order.append(CombatGeometry.direction_towards(feet, c))
	for dir: int in DIRS:
		if not order.has(dir):
			order.append(dir)
	for dir: int in order:
		if dir == D.NONE:
			continue
		var rect: Rect2 = _attack_rect(feet, dir)
		if _circle_rect(c, r, rect):
			return dir
	return D.NONE


func _attack_rect(feet: Vector2, dir: int) -> Rect2:
	var size: Vector2 = player.combat.attack_hitbox_rect_size(dir)
	var center: Vector2 = feet + player.combat.attack_hitbox_center(dir)
	return Rect2(center - size * 0.5, size)


## Best standing point to hit a creature with hurtbox circle (c, r): left/right/above/below.
func _engage_point(feet: Vector2, c: Vector2, r: float) -> Vector2:
	var candidates: Array[Vector2] = [
		Vector2(c.x - (r + 14.0), c.y + 10.0),
		Vector2(c.x + (r + 14.0), c.y + 10.0),
		Vector2(c.x, c.y - 10.0 - (r - 4.0)),
		Vector2(c.x, c.y + r + 14.0),
	]
	var best: Vector2 = Vector2.INF
	var best_d: float = INF
	for p: Vector2 in candidates:
		if not _pos_ok(p):
			continue
		var d: float = absf(p.x - feet.x) + absf(p.y - feet.y)
		if d < best_d:
			best_d = d
			best = p
	return best


## One 4-dir step towards `goal`: greedy when close and unobstructed, BFS otherwise.
func _step_towards(feet: Vector2, goal: Vector2, dangers: Array[Dictionary]) -> int:
	var d: Vector2 = goal - feet
	if absf(d.x) <= 1.0 and absf(d.y) <= 1.0:
		return D.NONE
	var greedy: int = D.NONE
	if absf(d.x) + absf(d.y) <= 72.0 and _stuck < STUCK_TICKS / 2:
		var axes: Array[int] = []
		var hx: int = D.RIGHT if d.x > 0.0 else D.LEFT
		var vy: int = D.DOWN if d.y > 0.0 else D.UP
		if absf(d.x) >= absf(d.y):
			axes.append(hx)
			axes.append(vy)
		else:
			axes.append(vy)
			axes.append(hx)
		if absf(d.x) <= 1.0:
			axes.erase(hx)
		if absf(d.y) <= 1.0:
			axes.erase(vy)
		for dir: int in axes:
			var next: Vector2 = feet + Vector2(Direction4.to_vector(dir)) * 4.0
			if _pos_ok(next) and _worst_danger(dangers, next, DANGER_MARGIN).is_empty():
				greedy = dir
				break
		if greedy != D.NONE:
			return greedy
		if not dangers.is_empty():
			return D.NONE # wait outside the telegraph
	# Path to the goal cell.
	var goal_cell: Vector2i = MapData.pixel_to_cell(goal)
	var key: String = "cell:%s" % goal_cell
	if _path_goal != key or _path.is_empty() or tick_count % 30 == 0:
		_plan_path({goal_cell: true}, key)
	var dir2: int = _follow_path(feet)
	if dir2 != D.NONE:
		var next2: Vector2 = feet + Vector2(Direction4.to_vector(dir2)) * 4.0
		if not _worst_danger(dangers, next2, DANGER_MARGIN).is_empty():
			return D.NONE
	return dir2


# --- dangers ----------------------------------------------------------------------

## Active or telegraphed hitboxes: {"kind", "rect" | "c"+"r", "ticks" (until live / until over), "live"}.
func _dangers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for node: Node in _loc.creatures:
		if not is_instance_valid(node) or bool(node.call("is_dead")):
			continue
		if node is Enemy:
			var enemy: Enemy = node as Enemy
			var brain: EnemyBrain = enemy.brain
			if brain.state != EnemyBrain.State.WINDUP and brain.state != EnemyBrain.State.ATTACK:
				continue
			var live: bool = brain.state == EnemyBrain.State.ATTACK
			var ticks: int = _ticks_of(brain.timeline.phase_remaining)
			var attack: Dictionary = brain.current_attack
			var hb: Dictionary = attack.get("hitbox", {}) if typeof(attack.get("hitbox", {})) == TYPE_DICTIONARY else {}
			var size: Vector2 = CombatGeometry.read_size(hb.get("size", null), Vector2(24, 24))
			var dir: int = brain.facing
			var body: Vector2 = enemy.global_position + enemy.body_center()
			var rect: Rect2
			if brain.current_pattern() == EnemyBrain.PATTERN_CHARGE:
				var rs: Vector2 = CombatGeometry.rotated_size(size, dir)
				var start_rect: Rect2 = Rect2(body - rs * 0.5, rs)
				var left: float = float(attack.get("charge_distance", 128.0)) - (brain.charge_travelled if live else 0.0)
				var end_rect: Rect2 = Rect2(start_rect.position + Vector2(Direction4.to_vector(dir)) * left, rs)
				rect = start_rect.merge(end_rect)
			else:
				var rs2: Vector2 = CombatGeometry.rotated_size(size, dir)
				var center: Vector2 = CombatGeometry.front_rect_center(body, dir, enemy.hurtbox_radius, size)
				rect = Rect2(center - rs2 * 0.5, rs2)
			out.append({"kind": "enemy:" + brain.current_pattern(), "rect": rect, "ticks": ticks, "live": live})
		elif node is BossSporeMother:
			var boss: BossSporeMother = node as BossSporeMother
			var bb: BossBrain = boss.brain
			if bb.current_pattern() != BossBrain.PATTERN_SLAM:
				continue
			if bb.state != BossBrain.State.WINDUP and bb.state != BossBrain.State.ATTACK:
				continue
			out.append({"kind": "slam", "c": boss.global_position, "r": boss.slam_radius(),
				"ticks": _ticks_of(bb.timeline.phase_remaining), "live": bb.state == BossBrain.State.ATTACK})
	return out


func _ticks_of(seconds: float) -> int:
	return maxi(int(ceil(seconds / TICK - 0.001)), 0)


func _hurt_rect(feet: Vector2) -> Rect2:
	return Rect2(feet.x - _hurt_size.x * 0.5, feet.y - _hurt_size.y, _hurt_size.x, _hurt_size.y)


func _in_danger(danger: Dictionary, feet: Vector2, margin: float) -> bool:
	var hurt: Rect2 = _hurt_rect(feet).grow(margin)
	if danger.has("rect"):
		return (danger["rect"] as Rect2).intersects(hurt)
	return _circle_rect(danger["c"], float(danger["r"]), hurt)


## The most urgent danger that covers `feet` (with margin), or {}.
func _worst_danger(dangers: Array[Dictionary], feet: Vector2, margin: float) -> Dictionary:
	var worst: Dictionary = {}
	for danger: Dictionary in dangers:
		if _in_danger(danger, feet, margin):
			if worst.is_empty() or (bool(danger["live"]) and not bool(worst["live"])) or int(danger["ticks"]) < int(worst["ticks"]):
				worst = danger
	return worst


## Remaining ticks the player cannot move (own attack / hurt stagger).
func _lock_ticks() -> int:
	var timeline: AttackTimeline = player.combat.attack
	var t: float = 0.0
	match timeline.phase:
		AttackTimeline.Phase.WINDUP:
			t = timeline.phase_remaining + timeline.active_time + timeline.recovery
		AttackTimeline.Phase.ACTIVE:
			t = timeline.phase_remaining + timeline.recovery
		AttackTimeline.Phase.RECOVERY:
			t = timeline.phase_remaining
	t = maxf(t, player.combat.hurt_time_left)
	return _ticks_of(t)


## Fewest ticks of walking in one direction that leave every danger (or -1), per direction.
func _escape_ticks(dangers: Array[Dictionary], feet: Vector2, dir: int, limit: int) -> int:
	var v: Vector2 = Vector2(Direction4.to_vector(dir)) * _speed * TICK
	var pos: Vector2 = feet
	for k: int in range(1, limit + 1):
		var next: Vector2 = pos + v
		if not _pos_ok(next):
			return -1
		pos = next
		if _worst_danger(dangers, pos, DANGER_MARGIN).is_empty():
			return k
	return -1


func _escape(dangers: Array[Dictionary], inside: Dictionary, feet: Vector2, target: Node2D) -> Dictionary:
	var remaining: int = int(inside["ticks"])
	var live: bool = inside["live"]
	var lock: int = _lock_ticks()
	var best_dir: int = D.NONE
	var best_t: int = 1 << 20
	for dir: int in DIRS:
		var t: int = _escape_ticks(dangers, feet, dir, 90)
		if t >= 0 and t < best_t:
			best_t = t
			best_dir = dir
	var result: Dictionary = {"intent": best_dir, "attack": false, "dodge": false}
	if not live:
		# Free hit while the telegraph still leaves time to walk out afterwards.
		if target != null and best_dir != D.NONE and remaining - best_t - ATTACK_LOCK_TICKS > 4 and lock == 0:
			var r: float = _target_radius(target)
			var hit_dir: int = _hit_direction(feet, target.global_position + Vector2(0.0, -r), r - 1.0)
			if hit_dir != D.NONE and player.combat.attack.can_start() and player.get_state_name() == "normal":
				return {"intent": hit_dir, "attack": true, "dodge": false}
		if best_dir != D.NONE and lock + best_t + 1 <= remaining:
			return result
	# Cannot walk out in time (or already live): dodge at the last moment (i-frames cover the hit).
	var dodge_ready: bool = player.combat.dodge.can_start() and lock == 0
	if dodge_ready and (live or remaining <= 3):
		var dodge_dir: int = best_dir if best_dir != D.NONE else _any_free_dir(feet)
		result["intent"] = dodge_dir
		result["dodge"] = true
		return result
	return result


func _any_free_dir(feet: Vector2) -> int:
	for dir: int in DIRS:
		if _pos_ok(feet + Vector2(Direction4.to_vector(dir)) * 8.0):
			return dir
	return D.DOWN


# --- projectiles ------------------------------------------------------------------

func _projectiles() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for node: Node in _loc.entities.get_children():
		if node is Projectile:
			var p: Projectile = node as Projectile
			if p.is_finished:
				continue
			out.append({"pos": p.global_position, "vel": p.direction * p.speed, "r": p.radius,
				"left": maxf(p.max_range - p.travelled, 0.0)})
	return out


## First tick (1..horizon) at which an orb would hit the player doing `dir` for `move_ticks` ticks
## then standing (after `lock` ticks frozen), or -1.
func _orb_hit_tick(orbs: Array[Dictionary], feet: Vector2, dir: int, move_ticks: int, lock: int) -> int:
	var v: Vector2 = Vector2(Direction4.to_vector(dir)) * _speed * TICK
	var pos: Vector2 = feet
	var alive: Array[bool] = []
	for o: Dictionary in orbs:
		alive.append(true)
	for k: int in range(1, PROJECTILE_HORIZON + 1):
		if k > lock and k - lock <= move_ticks and dir != D.NONE:
			var next: Vector2 = pos + v
			if _pos_ok(next):
				pos = next
		var hurt: Rect2 = _hurt_rect(pos).grow(2.0)
		for i: int in orbs.size():
			if not alive[i]:
				continue
			var o: Dictionary = orbs[i]
			var travelled: float = (o["vel"] as Vector2).length() * TICK * float(k - 1)
			if travelled > float(o["left"]):
				alive[i] = false
				continue
			var op: Vector2 = (o["pos"] as Vector2) + (o["vel"] as Vector2) * TICK * float(k - 1)
			if not _map.is_walkable(MapData.pixel_to_cell(op)):
				alive[i] = false
				continue
			if _circle_rect(op, float(o["r"]), hurt):
				return k
	return -1


## {} if the planned intent is safe, else a safer {intent, attack, dodge, changed}.
func _projectile_plan(orbs: Array[Dictionary], feet: Vector2, intent: int, attack: bool) -> Dictionary:
	var lock: int = _lock_ticks()
	var planned_lock: int = lock + (ATTACK_LOCK_TICKS if attack else 0)
	var planned: int = _orb_hit_tick(orbs, feet, D.NONE if attack else intent, PROJECTILE_HORIZON, planned_lock)
	if planned < 0:
		return {}
	var best_intent: int = D.NONE
	var best_score: float = -INF
	var found: bool = false
	var latest_hit: int = -1
	var latest_dir: int = D.NONE
	for dir: int in [D.NONE, D.LEFT, D.RIGHT, D.UP, D.DOWN]:
		for move: int in [3, 6, 10, 14, 20, 28, 40, PROJECTILE_HORIZON]:
			if dir == D.NONE and move != 3:
				continue
			var hit: int = _orb_hit_tick(orbs, feet, dir, move, lock)
			if hit < 0:
				var score: float = -float(move) - (0.0 if dir == intent else 5.0)
				if score > best_score:
					best_score = score
					best_intent = dir
					found = true
				break
			if hit > latest_hit:
				latest_hit = hit
				latest_dir = dir
	if found:
		return {"intent": best_intent, "attack": false, "dodge": false, "changed": best_intent != intent or attack}
	var dodge: bool = player.combat.dodge.can_start() and lock == 0 and planned <= 4
	var dodge_dir: int = latest_dir if latest_dir != D.NONE else _any_free_dir(feet)
	return {"intent": dodge_dir, "attack": false, "dodge": dodge, "changed": true}


# --- travel -----------------------------------------------------------------------

func _goal_glyph() -> String:
	if _loc.portal != null and _loc.is_portal_active():
		return "W"
	return ">"


func _travel(feet: Vector2) -> int:
	if victory and flow.current_location_id == flow.world.respawn_location_id():
		return D.NONE
	var glyph: String = _goal_glyph()
	var key: String = "glyph:" + glyph
	if _path_goal != key or _path.is_empty():
		var goals: Dictionary = {}
		for cell: Vector2i in _map.find_glyph(glyph):
			goals[cell] = true
		_plan_path(goals, key)
		if _path.is_empty():
			failure = "no path to '%s' in %s from %s" % [glyph, flow.current_location_id, MapData.pixel_to_cell(feet)]
			return D.NONE
	return _follow_path(feet)


func _passable(cell: Vector2i, goals: Dictionary) -> bool:
	if not _map.is_walkable(cell):
		return false
	if goals.has(cell):
		return true
	var glyph: String = _map.glyph_at(cell)
	if glyph == "N":
		return false # NPC body
	if _map.is_trigger(cell):
		return false # never walk through another exit (it would change the location)
	return true


func _plan_path(goals: Dictionary, key: String) -> void:
	_path_goal = key
	_path.clear()
	_path_index = 0
	var start: Vector2i = MapData.pixel_to_cell(player.global_position)
	var came: Dictionary = {start: start}
	var queue: Array[Vector2i] = [start]
	var head: int = 0
	var found: Vector2i = MapData.NO_CELL
	while head < queue.size():
		var cell: Vector2i = queue[head]
		head += 1
		if goals.has(cell):
			found = cell
			break
		for n: Vector2i in MapData.NEIGHBOURS:
			var next: Vector2i = cell + n
			if came.has(next) or not _passable(next, goals):
				continue
			came[next] = cell
			queue.append(next)
	if found == MapData.NO_CELL:
		return
	var cell2: Vector2i = found
	while cell2 != start:
		_path.push_front(cell2)
		cell2 = came[cell2]
	_path.push_front(start)


func _follow_path(feet: Vector2) -> int:
	while _path_index < _path.size():
		var target: Vector2 = MapData.cell_feet(_path[_path_index])
		var d: Vector2 = target - feet
		if absf(d.x) <= 1.0 and absf(d.y) <= 1.0:
			_path_index += 1
			continue
		var step_dir: Vector2i = Vector2i.ZERO
		if _path_index > 0:
			step_dir = _path[_path_index] - _path[_path_index - 1]
		var horizontal: bool
		if step_dir.x != 0:
			horizontal = absf(d.y) <= 1.0
		elif step_dir.y != 0:
			horizontal = absf(d.x) > 1.0
		else:
			horizontal = absf(d.x) > absf(d.y)
		if horizontal:
			return D.RIGHT if d.x > 0.0 else D.LEFT
		return D.DOWN if d.y > 0.0 else D.UP
	# Path consumed: step onto the goal (exit trigger) if still here.
	_path.clear()
	return D.NONE


func _update_stuck(feet: Vector2, intent: int, acting: bool) -> void:
	var moved: float = feet.distance_to(_last_feet)
	_last_feet = feet
	if intent == D.NONE or acting or player.get_state_name() != "normal":
		_stuck = 0
		return
	if moved < 0.05:
		_stuck += 1
	else:
		_stuck = 0
		_stuck_rounds = 0
	if _stuck >= STUCK_TICKS:
		_stuck = 0
		_stuck_rounds += 1
		_path.clear()
		if _stuck_rounds >= 2:
			# Deterministic side-step around whatever blocks (another creature, a corner).
			_nudge_dir = [D.LEFT, D.UP, D.RIGHT, D.DOWN][_stuck_rounds % 4]
			_nudge_left = 12
			_log("stuck at %s, nudging %s" % [MapData.pixel_to_cell(feet), Direction4.to_name(_nudge_dir)])


# --- geometry ---------------------------------------------------------------------

## True when the player's feet collider at `feet` lies on walkable, non-NPC, non-foreign-trigger tiles.
func _pos_ok(feet: Vector2) -> bool:
	var goal: String = _goal_glyph()
	for corner: Vector2 in [Vector2(-BODY_HALF_W, -BODY_H), Vector2(BODY_HALF_W, -BODY_H),
			Vector2(-BODY_HALF_W, -0.5), Vector2(BODY_HALF_W, -0.5)]:
		var cell: Vector2i = MapData.pixel_to_cell(feet + corner)
		if not _map.is_walkable(cell):
			return false
		var glyph: String = _map.glyph_at(cell)
		if glyph == "N":
			return false
		if _map.is_trigger(cell) and glyph != goal:
			return false
	return true


static func _circle_rect(c: Vector2, r: float, rect: Rect2) -> bool:
	var nearest: Vector2 = Vector2(clampf(c.x, rect.position.x, rect.end.x), clampf(c.y, rect.position.y, rect.end.y))
	return nearest.distance_squared_to(c) < r * r


# --- bookkeeping ------------------------------------------------------------------

func _track_boss() -> void:
	var boss: BossSporeMother = _loc.boss as BossSporeMother if _loc.boss != null and is_instance_valid(_loc.boss) else null
	if boss == null or boss.is_dead():
		return
	if boss.is_active():
		if _boss_start_tick < 0:
			_boss_start_tick = tick_count
			_log("boss activated")
		boss_fight_ticks = tick_count - _boss_start_tick
		var pattern: String = boss.brain.current_pattern()
		# Count each windup once, on the IDLE -> WINDUP edge. The former `state_time <= TICK` check matched two
		# ticks per windup (state_time is 0 on the entry tick and TICK on the next one), so every pattern was
		# counted twice (QA, TASK-M1-Q5).
		var state: int = boss.brain.state
		if state == BossBrain.State.WINDUP and _boss_prev_state != BossBrain.State.WINDUP and pattern != "":
			boss_patterns_seen[pattern] = int(boss_patterns_seen.get(pattern, 0)) + 1
		_boss_prev_state = state


func _log(message: String) -> void:
	events.append("[%6d %7.2fs] %s: %s" % [tick_count, float(tick_count) / 60.0, flow.current_location_id, message])


func _on_location_changed(location_id: String) -> void:
	if flow.current_location == _loc:
		return
	_close_segment()
	_loc = flow.current_location
	_map = _loc.map if _loc != null else null
	_path.clear()
	_path_goal = ""
	_target = null
	_blacklist.clear()
	_stuck = 0
	_nudge_left = 0
	_boss_start_tick = -1 if (_loc == null or _loc.boss == null) else _boss_start_tick
	_boss_prev_state = -1
	_seg = {"id": location_id, "start": tick_count, "end": tick_count, "damage": 0, "kills": 0, "deaths": 0}
	if _loc != null:
		_loc.creature_died.connect(_on_creature_died)
		for node: Node in _loc.creatures:
			if is_instance_valid(node) and node.has_signal("damaged") and node.has_signal("died"):
				var key: int = node.get_instance_id()
				engagements[key] = {"id": str(node.get("creature_id")), "location": location_id,
					"hits": 0, "first_hit": -1, "last_hit": -1, "died": -1}
				node.connect("damaged", _on_creature_damaged.bind(key))
				node.connect("died", _on_creature_died_engagement.bind(key))
	_log("entered (cell %s, hp %d)" % [MapData.pixel_to_cell(player.global_position), player.get_health()])
	if stop_at_location != "" and location_id == stop_at_location:
		mode = "arrived"


func _close_segment() -> void:
	if _seg.is_empty():
		return
	_seg["end"] = tick_count
	segments.append(_seg)
	_seg = {}


func _on_damaged(amount: int) -> void:
	total_damage += amount
	hits_taken += 1
	if not _seg.is_empty():
		_seg["damage"] = int(_seg["damage"]) + amount
	if _loc != null and _loc.boss != null and is_instance_valid(_loc.boss):
		boss_damage_taken += amount
	_log("took %d damage (hp %d) mode=%s" % [amount, player.get_health(), mode])


## Damage per attack id (sporeling_headbutt, spore_mother_cap_slam, ...).
var hits_by_source: Dictionary = {}


func _on_hit_received(info: DamageInfo) -> void:
	var key: String = info.source_id
	hits_by_source[key] = int(hits_by_source.get(key, 0)) + 1
	if _loc != null and _loc.boss != null and is_instance_valid(_loc.boss):
		boss_hits_by_source[key] = int(boss_hits_by_source.get(key, 0)) + 1


func _on_creature_damaged(_amount: int, key: int) -> void:
	var e: Dictionary = engagements[key]
	e["hits"] = int(e["hits"]) + 1
	if int(e["first_hit"]) < 0:
		e["first_hit"] = tick_count
	e["last_hit"] = tick_count


func _on_creature_died_engagement(_creature_id: String, key: int) -> void:
	engagements[key]["died"] = tick_count


## Real-play time-to-kill per creature id: {id: {"kills", "hits_min", "hits_max", "ttk_s_min", "ttk_s_avg", "ttk_s_max"}}
## (first landed hit -> death, includes the bot's evasion pauses).
func ttk_table() -> Dictionary:
	var out: Dictionary = {}
	for key: int in engagements.keys():
		var e: Dictionary = engagements[key]
		if int(e["died"]) < 0:
			continue
		var id: String = e["id"]
		var t: float = float(int(e["died"]) - int(e["first_hit"])) / 60.0
		var row: Dictionary = out.get(id, {"kills": 0, "hits_min": 1 << 20, "hits_max": 0, "ttk_s_min": INF, "ttk_s_sum": 0.0, "ttk_s_max": 0.0})
		row["kills"] = int(row["kills"]) + 1
		row["hits_min"] = mini(int(row["hits_min"]), int(e["hits"]))
		row["hits_max"] = maxi(int(row["hits_max"]), int(e["hits"]))
		row["ttk_s_min"] = minf(float(row["ttk_s_min"]), t)
		row["ttk_s_max"] = maxf(float(row["ttk_s_max"]), t)
		row["ttk_s_sum"] = float(row["ttk_s_sum"]) + t
		out[id] = row
	for id: String in out.keys():
		var row2: Dictionary = out[id]
		row2["ttk_s_avg"] = snappedf(float(row2["ttk_s_sum"]) / float(row2["kills"]), 0.01)
		row2["ttk_s_min"] = snappedf(float(row2["ttk_s_min"]), 0.01)
		row2["ttk_s_max"] = snappedf(float(row2["ttk_s_max"]), 0.01)
		row2.erase("ttk_s_sum")
	return out


func _on_died() -> void:
	if die_in_location != "" and flow.current_location_id == die_in_location:
		_died_on_purpose = true
	total_deaths += 1
	_death_tick = tick_count
	if not _seg.is_empty():
		_seg["deaths"] = int(_seg["deaths"]) + 1
	_log("PLAYER DIED at %s" % MapData.pixel_to_cell(player.global_position))


func _on_respawned() -> void:
	if _death_tick >= 0:
		respawn_ticks.append(tick_count - _death_tick)
	_log("respawned at %s hp %d" % [MapData.pixel_to_cell(player.global_position), player.get_health()])


func _on_creature_died(creature_id: String) -> void:
	total_kills += 1
	if not _seg.is_empty():
		_seg["kills"] = int(_seg["kills"]) + 1
	_log("killed %s" % creature_id)


func _on_boss_defeated(creature_id: String) -> void:
	boss_fight_ticks = tick_count - _boss_start_tick if _boss_start_tick >= 0 else boss_fight_ticks
	_log("BOSS DEFEATED %s after %.2f s" % [creature_id, float(boss_fight_ticks) / 60.0])


func _on_victory() -> void:
	victory = true
	_log("VICTORY")
