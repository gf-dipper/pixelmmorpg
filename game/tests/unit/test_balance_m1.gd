extends "res://tests/framework/test_case.gd"
## Balance measurements with the REAL simulation (TASK-M1-Q3; BAL-001 - BAL-005, BOS-002, BOS-003, ENM-005).
## A wall-less arena with the real Player / Enemy / BossSporeMother scenes and data, fixed 1/60 s ticks
## (sped up). The tests assert only rule invariants (hit counts follow the data, the slam can be walked
## out of, the volley has a gap); the target ranges of docs/qa/M1_TEST_PLAN.md 5. are compared in the
## QA report and by tools/qa/balance_sim.py - a balance deviation is a tuning finding, not a CI failure.
## Every measured number is printed as "BALANCE <name> <json>" for the report.

const D := Direction4.Dir
const SPEED: int = 32
const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const ENEMY_SCENE: String = "res://scenes/entities/enemy.tscn"
const BOSS_SCENE: String = "res://scenes/entities/boss_spore_mother.tscn"
const ORIGIN: Vector2 = Vector2(400, 400)

var _arena: Node2D = null
var _tick: int = 0
var _hits: Array[int] = []
var _damage: int = 0


func before_each() -> void:
	_tick = 0
	_hits.clear()
	_damage = 0


func after_each() -> void:
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
	if _arena != null and is_instance_valid(_arena):
		_arena.get_parent().remove_child(_arena)
		_arena.free()
	_arena = null


func _make_arena() -> void:
	_arena = Node2D.new()
	_arena.name = "BalanceArena"
	(Engine.get_main_loop() as SceneTree).root.add_child(_arena)


func _player(at: Vector2) -> Player:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	player.input_enabled = false
	player.position = at
	_arena.add_child(player)
	player.damaged.connect(func(amount: int) -> void:
		_hits.append(_tick)
		_damage += amount)
	return player


func _enemy(id: String, at: Vector2) -> Enemy:
	var enemy: Enemy = (load(ENEMY_SCENE) as PackedScene).instantiate() as Enemy
	enemy.position = at
	_arena.add_child(enemy)
	enemy.configure(CreatureDb.find(id))
	return enemy


func _boss(at: Vector2) -> BossSporeMother:
	var boss: BossSporeMother = (load(BOSS_SCENE) as PackedScene).instantiate() as BossSporeMother
	boss.position = at
	_arena.add_child(boss)
	return boss


func _run(max_ticks: int, done: Callable, each: Callable = Callable()) -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	Engine.physics_ticks_per_second = 60 * SPEED
	Engine.time_scale = float(SPEED)
	var ok: bool = false
	for i: int in max_ticks:
		await tree.physics_frame
		_tick += 1
		if each.is_valid():
			each.call()
		if done.call():
			ok = true
			break
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
	return ok


func _report(name: String, data: Dictionary) -> void:
	print("  BALANCE %s %s" % [name, JSON.stringify(data)])


static func _circle_rect(c: Vector2, r: float, rect: Rect2) -> bool:
	var nearest: Vector2 = Vector2(clampf(c.x, rect.position.x, rect.end.x), clampf(c.y, rect.position.y, rect.end.y))
	return nearest.distance_squared_to(c) < r * r


## Player intent that attacks the target circle when the attack hitbox reaches it, else walks closer.
func _attack_or_approach(player: Player, target: Node2D, radius: float) -> void:
	var c: Vector2 = target.global_position + Vector2(0, -radius)
	var feet: Vector2 = player.global_position
	player.external_attack = false
	player.external_intent = D.NONE
	for dir: int in [D.RIGHT, D.LEFT, D.DOWN, D.UP]:
		var size: Vector2 = player.combat.attack_hitbox_rect_size(dir)
		var center: Vector2 = feet + player.combat.attack_hitbox_center(dir)
		if _circle_rect(c, radius - 1.0, Rect2(center - size * 0.5, size)):
			player.external_intent = dir
			player.external_attack = true
			return
	var d: Vector2 = Vector2(c.x - (radius + 14.0), c.y + 10.0) - feet
	if absf(d.x) > 1.0:
		player.external_intent = D.RIGHT if d.x > 0.0 else D.LEFT
	elif absf(d.y) > 1.0:
		player.external_intent = D.DOWN if d.y > 0.0 else D.UP


# --- BAL-001 / BAL-003 (pure DPS): time-to-kill with continuous attacks ---------------------

func _measure_ttk(id: String) -> Dictionary:
	_make_arena()
	var player: Player = _player(ORIGIN)
	player.combat.health.invulnerable = true # measurement harness: only the player's DPS counts
	var target: Node2D
	var radius: float
	var hp: int
	if id == "spore_mother":
		var boss: BossSporeMother = _boss(ORIGIN + Vector2(44, 18))
		target = boss
		radius = boss.hurtbox_radius
		hp = boss.get_max_health()
	else:
		var enemy: Enemy = _enemy(id, ORIGIN + Vector2(24, 0))
		enemy.ai_enabled = false
		target = enemy
		radius = enemy.hurtbox_radius
		hp = enemy.get_max_health()
	var landed: Array[int] = []
	target.connect("damaged", func(_amount: int) -> void: landed.append(_tick))
	var first_input: Array[int] = [-1]
	var ok: bool = await _run(60 * 60, func() -> bool: return bool(target.call("is_dead")),
		func() -> void:
			_attack_or_approach(player, target, radius)
			if first_input[0] < 0 and player.external_attack:
				first_input[0] = _tick)
	var result: Dictionary = {"id": id, "hp": hp, "killed": ok, "hits": landed.size(),
		"expected_hits": ceili(float(hp) / float(player.combat.attack_damage)),
		"ttk_s": snappedf(float(landed.back() - first_input[0] + 1) / 60.0, 0.01) if not landed.is_empty() else -1.0,
		"ideal_ttk_s": snappedf(player.combat.attack.windup + float(ceili(float(hp) / float(player.combat.attack_damage)) - 1) * player.combat.attack.cooldown, 0.01)}
	after_each()
	return result


func test_time_to_kill_follows_the_data() -> void:
	for id: String in ["sporeling", "crypt_sporeling", "spore_mother"]:
		before_each()
		var r: Dictionary = await _measure_ttk(id)
		_report("ttk", r)
		assert_true(bool(r["killed"]), "%s killed" % id)
		assert_eq(int(r["hits"]), int(r["expected_hits"]), "%s: hits to kill = ceil(hp / damage)" % id)


# --- BAL-002: passive player survival ---------------------------------------------------------

func _measure_passive(id: String) -> Dictionary:
	_make_arena()
	var player: Player = _player(ORIGIN)
	var attacker: Node2D
	if id == "spore_mother":
		var boss: BossSporeMother = _boss(ORIGIN + Vector2(0, -40))
		boss.activate()
		attacker = boss
	else:
		attacker = _enemy(id, ORIGIN + Vector2(28, 0))
	var ok: bool = await _run(60 * 120, func() -> bool: return player.is_dead())
	var intervals: Array[float] = []
	for i: int in range(1, _hits.size()):
		intervals.append(snappedf(float(_hits[i] - _hits[i - 1]) / 60.0, 0.01))
	var result: Dictionary = {"id": id, "died": ok, "hits_to_die": _hits.size(),
		"first_hit_s": snappedf(float(_hits[0]) / 60.0, 0.01) if not _hits.is_empty() else -1.0,
		"survival_s": snappedf(float(_tick) / 60.0, 0.01), "intervals_s": intervals}
	after_each()
	return result


## Damage of the attack the creature uses on a passive player standing in melee reach (by attack id).
func _attack_damage(creature_id: String, attack_id: String) -> int:
	for attack: Dictionary in CreatureDb.find(creature_id)["attacks"]:
		if str(attack["id"]) == attack_id:
			return int(attack["damage"])
	return -1


func test_passive_player_survival() -> void:
	# Expected hits are derived from the data (ceil(player max_hp / attack damage)), not pinned, so a tuning
	# change in creatures.json / player.json (e.g. BAL-002: sporeling damage, D-020: boss) does not break CI.
	# The measured numbers are compared with the target ranges in the QA report and by tools/qa/balance_sim.py.
	var max_hp: int = int(JsonData.load_dict("res://data/player.json")["max_hp"])
	var melee_attack: Dictionary = {"sporeling": "sporeling_headbutt", "crypt_sporeling": "crypt_sporeling_headbutt",
		"spore_mother": "spore_mother_cap_slam"}
	var expected: Dictionary = {}
	for id: String in melee_attack.keys():
		var damage: int = _attack_damage(id, str(melee_attack[id]))
		assert_true(damage > 0, "%s: melee attack %s found in creatures.json" % [id, melee_attack[id]])
		expected[id] = ceili(float(max_hp) / float(maxi(damage, 1)))
	for id: String in expected.keys():
		before_each()
		var r: Dictionary = await _measure_passive(id)
		_report("passive_survival", r)
		assert_true(bool(r["died"]), "%s kills a passive player" % id)
		assert_eq(int(r["hits_to_die"]), int(expected[id]), "%s: hits to kill the 100 hp player" % id)


# --- BOS-003 / BAL: the slam can be walked out of ------------------------------------------

## The player stands at `offset` from the boss feet; when the slam windup starts it walks `escape`
## (NONE = stays). `attack_first`: it is mid-attack (locked) when the windup starts.
func _slam_case(offset: Vector2, escape: int, attack_first: bool) -> Dictionary:
	_make_arena()
	var boss: BossSporeMother = _boss(ORIGIN)
	var player: Player = _player(ORIGIN + offset)
	boss.activate()
	var phase: Array[String] = ["wait"]
	var windup_tick: Array[int] = [-1]
	var each: Callable = func() -> void:
		player.external_attack = false
		if phase[0] == "wait" and boss.get_state_name() == "windup":
			phase[0] = "escape"
			windup_tick[0] = _tick
			if attack_first:
				player.external_attack = true
		if phase[0] == "escape" and not player.external_attack:
			player.external_intent = escape
		if phase[0] == "escape" and boss.get_state_name() == "idle":
			phase[0] = "done"
			player.external_intent = D.NONE
	var ok: bool = await _run(60 * 8, func() -> bool: return phase[0] == "done", each)
	var pattern: String = "slam" # distance <= 96 at the choice -> slam
	var result: Dictionary = {"offset": [offset.x, offset.y], "escape": Direction4.to_name(escape) if escape != D.NONE else "stay",
		"attack_first": attack_first, "pattern": pattern, "finished": ok, "damage": _damage,
		"distance_after": snappedf(player.global_position.distance_to(boss.global_position), 0.1)}
	after_each()
	return result


func test_slam_can_be_walked_out_of_in_every_direction() -> void:
	# Closest standing points around the boss body (feet collider r16 + player 14x8 collider).
	var cases: Array[Array] = [
		[Vector2(0, 30), D.DOWN, false], [Vector2(0, -38), D.UP, false],
		[Vector2(-26, 0), D.LEFT, false], [Vector2(26, 0), D.RIGHT, false],
		[Vector2(0, 30), D.DOWN, true], [Vector2(26, 0), D.RIGHT, true],
	]
	for c: Array in cases:
		before_each()
		var r: Dictionary = await _slam_case(c[0], c[1], c[2])
		_report("slam_escape", r)
		assert_true(bool(r["finished"]), "slam happened (%s)" % [c])
		assert_eq(int(r["damage"]), 0, "walked out of the slam: %s" % [r])
	before_each()
	var stay: Dictionary = await _slam_case(Vector2(26, 0), D.NONE, false)
	_report("slam_escape", stay)
	assert_eq(int(stay["damage"]), 25, "standing still inside the ring takes the slam (sanity)")


# --- BOS-003 / BAL: the spore volley has a gap ---------------------------------------------

## Player `distance` px below the boss; at the volley release it side-steps `lateral` px, then stands.
func _volley_case(distance: float, lateral: float) -> Dictionary:
	_make_arena()
	var boss: BossSporeMother = _boss(ORIGIN)
	var player: Player = _player(ORIGIN + Vector2(0, distance))
	boss.brain.arena_radius = 0.0 # harness: no drift, so the distance at the release is exact
	boss.activate()
	var released: Array[int] = [-1]
	var start_x: float = player.global_position.x
	var each: Callable = func() -> void:
		player.external_intent = D.NONE
		if released[0] < 0 and boss.projectiles_fired > 0:
			released[0] = _tick
		if released[0] >= 0 and player.global_position.x - start_x < lateral - 1.0:
			player.external_intent = D.RIGHT
	var ok: bool = await _run(60 * 8, func() -> bool:
		return released[0] >= 0 and _tick - released[0] > 150, each)
	var result: Dictionary = {"distance": distance, "lateral": lateral, "fired": boss.projectiles_fired,
		"finished": ok, "damage": _damage}
	after_each()
	return result


func test_volley_can_be_side_stepped() -> void:
	var rows: Array[Dictionary] = []
	for distance: float in [110.0, 150.0, 200.0]:
		for lateral: float in [0.0, 14.0, 20.0, 28.0, 60.0]:
			before_each()
			var r: Dictionary = await _volley_case(distance, lateral)
			_report("volley", r)
			rows.append(r)
			assert_eq(int(r["fired"]), 3, "volley of 3 at %s px" % distance)
	var hit_standing: bool = int(rows[0]["damage"]) > 0 and int(rows[5]["damage"]) > 0 and int(rows[10]["damage"]) > 0
	assert_true(hit_standing, "standing still on the aim line is hit (sanity)")
	# Every tested distance has a side-step of <= 60 px (0.5 s of walking) that takes no damage.
	for distance: float in [110.0, 150.0, 200.0]:
		var safe: Array[float] = []
		for r: Dictionary in rows:
			if float(r["distance"]) == distance and float(r["lateral"]) > 0.0 and int(r["damage"]) == 0:
				safe.append(float(r["lateral"]))
		_report("volley_safe_sidesteps", {"distance": distance, "safe_lateral_px": safe})
		assert_false(safe.is_empty(), "the volley can be side-stepped at %s px" % distance)
	# Between-orb gap (side-step 14-28 px) exists from 150 px on, not at 110 px (see the QA report).
	var gap_150: bool = false
	for r: Dictionary in rows:
		if float(r["distance"]) == 150.0 and float(r["lateral"]) > 0.0 and float(r["lateral"]) < 30.0 and int(r["damage"]) == 0:
			gap_150 = true
	assert_true(gap_150, "at 150 px a short side-step between the orbs avoids the volley")


# --- BAL-005: dodge i-frames vs the longest active hitboxes ----------------------------------

func test_dodge_iframes_cover_the_boss_slam() -> void:
	var config: Dictionary = JsonData.load_dict("res://data/player.json")
	var iframe: float = float((config["dodge"] as Dictionary)["duration"])
	var actives: Dictionary = {}
	for id: String in ["sporeling", "crypt_sporeling", "spore_mother"]:
		for attack: Dictionary in CreatureDb.find(id)["attacks"]:
			if str(attack["pattern"]) != "projectile":
				actives[str(attack["id"])] = float(attack["active_time"])
	_report("iframe", {"dodge_iframe_s": iframe, "active_s": actives})
	assert_true(iframe >= float(actives["spore_mother_cap_slam"]), "dodge i-frames >= slam active time (BAL-005)")
