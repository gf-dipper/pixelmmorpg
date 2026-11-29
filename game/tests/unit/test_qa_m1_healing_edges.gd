extends "res://tests/framework/test_case.gd"
## QA (TASK-M1-Q6): independent edge cases of the D-021 healing, on top of the Lead Programmer's
## test_healing_regen.gd / test_healing_shrine.gd. Real scenes (Player, Enemy, BossSporeMother, GameFlow)
## in the running physics loop, fixed 1/60 s ticks (sped up), data from player.json / creatures.json.
##  1. Regen after a REAL enemy (scene, physics) hit the player and then leashed; re-aggro stops it again;
##     regen after killing the enemy starts 6.5 s after the last attack.
##  2. Everflame from every side (8 compass directions at r - 1 px, every walkable ring cell) through
##     GameFlow's own tick; r + 1 px in 8 directions: no heal.
##  3. A dead player is never healed: neither by the Everflame (died on P, next to the shrine) nor by regen.
##  4. Healing never exceeds max_hp (regen from 99, shrine from 99, numeric shrine heal larger than the gap).
##  5. BAL-002 with regen: the passive survival vs. a sporeling is identical with and without regeneration
##     (the regen never fires during the measurement).
##  6. Boss fight (bot from the sanctum entrance, player wounded when the boss wakes): the regen timer is 0
##     on every tick while the boss is active and alive, and no "regen" heal happens in the fight.

const Bot := preload("res://tests/e2e/e2e_bot.gd")
const D := Direction4.Dir
const DT: float = 1.0 / 60.0
const SPEED: int = 32
const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const ENEMY_SCENE: String = "res://scenes/entities/enemy.tscn"
const ORIGIN: Vector2 = Vector2(400, 400)
## 6.0 s delay + 0.5 s for the first whole hp at 2 hp/s (ARCHITECTURE 9.5).
const FIRST_HP_TICKS: int = 390

var _nodes: Array[Node] = []
var _tick: int = 0


func before_each() -> void:
	_tick = 0


func after_each() -> void:
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _add(node: Node) -> void:
	(Engine.get_main_loop() as SceneTree).root.add_child(node)
	_nodes.append(node)


func _player(at: Vector2) -> Player:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	player.input_enabled = false
	player.position = at
	_add(player)
	return player


func _enemy(id: String, at: Vector2) -> Enemy:
	var enemy: Enemy = (load(ENEMY_SCENE) as PackedScene).instantiate() as Enemy
	enemy.position = at
	_add(enemy)
	enemy.configure(CreatureDb.find(id))
	return enemy


## Runs up to max_ticks physics ticks (sped up, 1/60 s each); `each` after every tick, stops when `done`.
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
		if done.is_valid() and done.call():
			ok = true
			break
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
	return ok


static func _never() -> bool:
	return false


# --- 1. regen vs. a real enemy -----------------------------------------------------------------

func test_regen_after_a_real_sporeling_hit_and_leash() -> void:
	var player: Player = _player(ORIGIN)
	var enemy: Enemy = _enemy("sporeling", ORIGIN + Vector2(28, 0))
	var heals: Array[String] = []
	var max_seen: Array[int] = [0]
	# The signal fires inside the physics tick, before _run() counts it: that tick is _tick + 1.
	player.healed.connect(func(amount: int, source: String) -> void: heals.append("%d:%s:%d" % [_tick + 1, source, amount]))
	player.health_changed.connect(func(current: int, _maximum: int) -> void: max_seen[0] = maxi(max_seen[0], current))
	# Stand still until the sporeling lands one headbutt (12 dmg, D-022).
	var hit: bool = await _run(60 * 10, func() -> bool: return player.get_health() < player.get_max_health())
	assert_true(hit, "the sporeling hit the passive player")
	var damage: int = int(CreatureDb.find("sporeling")["damage"])
	assert_eq(player.get_health(), 100 - damage, "one headbutt = %d hp (creatures.json)" % damage)
	# Run beyond the leash range of the spawn (teleport: the player's own position, no input needed).
	var spawn: Vector2 = enemy.brain.spawn_position
	player.global_position = spawn + Vector2(enemy.brain.leash_range + 120.0, 0)
	var last_engaged: Array[int] = [-1]
	var first_regen: Array[int] = [-1]
	var states: Dictionary = {}
	var hp_at_full: Array[int] = [-1]
	await _run(60 * 20, Callable(), func() -> void:
		states[enemy.get_state_name()] = true
		if player.combat.engaged:
			last_engaged[0] = _tick
		if first_regen[0] < 0 and not heals.is_empty():
			first_regen[0] = int(heals[0].get_slice(":", 0))
		if hp_at_full[0] < 0 and player.get_health() == player.get_max_health():
			hp_at_full[0] = _tick)
	print("  QA regen_after_leash last_engaged=%d first_regen=%d full=%d states=%s heals=%d" % [
		last_engaged[0], first_regen[0], hp_at_full[0], states.keys(), heals.size()])
	assert_true(states.has("return"), "the sporeling leashed (return): %s" % [states.keys()])
	assert_true(last_engaged[0] > 0, "the player counted as engaged while the sporeling chased")
	assert_eq(first_regen[0] - last_engaged[0], FIRST_HP_TICKS, "first regen hp 6.5 s after the last engaged tick")
	assert_eq(player.get_health(), 100, "regenerated to full in 20 s")
	assert_eq(max_seen[0], 100, "never above max_hp")
	for h: String in heals:
		assert_eq(h.get_slice(":", 1), "regen", "regen source only (%s)" % h)
		assert_eq(h.get_slice(":", 2), "1", "1 hp per regen tick at 2 hp/s (%s)" % h)
	assert_eq(heals.size(), damage, "exactly %d regen heals (the damage taken)" % damage)
	# 12 hp at 2 hp/s: the 1st hp at +390 ticks, then one every 30 ticks.
	assert_eq(hp_at_full[0] - first_regen[0], (damage - 1) * 30, "2 hp/s up to full")


func test_reaggro_stops_running_regen() -> void:
	var player: Player = _player(ORIGIN)
	var enemy: Enemy = _enemy("sporeling", ORIGIN + Vector2(600, 0))
	enemy.ai_enabled = true
	player.combat.receive_hit(DamageInfo.create(40))
	# Out of aggro range: regen starts after 6.5 s.
	await _run(FIRST_HP_TICKS + 60, Callable())
	assert_eq(player.get_health(), 63, "60 -> 63 after 7.5 s of calm (1st hp at 6.5 s, then 2 hp/s)")
	# Walk into the sporeling's aggro range: it chases -> in combat -> regen stops.
	var spawn: Vector2 = enemy.brain.spawn_position
	player.global_position = spawn + Vector2(-enemy.brain.aggro_range + 40.0, 0)
	var hp_when_chased: Array[int] = [-1]
	var regen_while_engaged: Array[int] = [0]
	var hp_prev: Array[int] = [player.get_health()]
	await _run(60 * 2, func() -> bool: return player.get_health() < hp_prev[0] - 1, func() -> void:
		if player.combat.engaged and hp_when_chased[0] < 0:
			hp_when_chased[0] = player.get_health()
		if player.combat.engaged and player.get_health() > hp_prev[0]:
			regen_while_engaged[0] += 1
		hp_prev[0] = player.get_health())
	assert_true(hp_when_chased[0] > 0, "the sporeling engaged the player (state %s)" % enemy.get_state_name())
	assert_eq(regen_while_engaged[0], 0, "no regen hp on any engaged tick")
	assert_eq(player.combat.regen.calm_time, 0.0, "timer reset by the chasing creature")


func test_regen_after_killing_the_enemy_starts_from_the_last_attack() -> void:
	var player: Player = _player(ORIGIN)
	var enemy: Enemy = _enemy("sporeling", ORIGIN + Vector2(24, 0))
	enemy.ai_enabled = false
	player.combat.receive_hit(DamageInfo.create(30))
	var last_attack: Array[int] = [-1]
	player.attack_started.connect(func(_dir: int) -> void: last_attack[0] = _tick + 1)
	var first_regen: Array[int] = [-1]
	player.healed.connect(func(_amount: int, source: String) -> void:
		if source == "regen" and first_regen[0] < 0:
			first_regen[0] = _tick + 1)
	# Attack to the right until the sporeling is dead, then idle.
	var enemy_ref: WeakRef = weakref(enemy) # freed after its death animation: no direct capture
	enemy = null
	await _run(60 * 12, func() -> bool: return first_regen[0] > 0, func() -> void:
		var e: Enemy = enemy_ref.get_ref() as Enemy
		var alive: bool = e != null and not e.is_dead()
		player.external_intent = D.RIGHT if alive else D.NONE
		player.external_attack = alive)
	print("  QA regen_after_kill last_attack=%d first_regen=%d" % [last_attack[0], first_regen[0]])
	assert_true(last_attack[0] > 0, "the player attacked")
	assert_true(first_regen[0] > 0, "regen started after the kill")
	assert_eq(first_regen[0] - last_attack[0], FIRST_HP_TICKS, "first regen hp 6.5 s after the last attack start")


# --- 2. Everflame from every side (GameFlow tick) ------------------------------------------------

func _town() -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	_add(flow)
	assert_eq(flow.current_location_id, "lantern_hollow", "in the town")
	flow.player.input_enabled = false
	return flow


## Puts the wounded player's feet at `feet` and lets GameFlow tick twice. Returns the hp afterwards.
func _shrine_case(flow: GameFlow, feet: Vector2) -> int:
	var player: Player = flow.player
	player.combat.health.hp = 55 # harness: wounded without i-frames / hurt state
	player.combat.regen.notify_combat()
	player.global_position = feet
	await _run(2, Callable())
	return player.get_health()


func test_everflame_heals_from_every_side() -> void:
	var flow: GameFlow = _town()
	var pivot: Vector2 = flow.current_location.shrine_positions()[0]
	var r: float = flow.player.combat.regen.shrine_radius
	var shrine_heals: Array[int] = [0]
	flow.player.healed.connect(func(_amount: int, source: String) -> void:
		if source == "shrine":
			shrine_heals[0] += 1)
	var inside_ok: int = 0
	for i: int in 8:
		var dir: Vector2 = Vector2.from_angle(TAU * float(i) / 8.0)
		var hp_in: int = await _shrine_case(flow, pivot + dir * (r - 1.0))
		assert_eq(hp_in, 100, "inside (r - 1 px) at %d deg: full heal" % (i * 45))
		inside_ok += 1 if hp_in == 100 else 0
		var hp_out: int = await _shrine_case(flow, pivot + dir * (r + 1.0))
		assert_eq(hp_out, 55, "outside (r + 1 px) at %d deg: no heal" % (i * 45))
	# Every walkable cell of the 2-cell ring around the S block, on its feet point (MapData.cell_feet).
	var world: WorldData = WorldData.load_from()
	var map: MapData = world.map_for(world.respawn_location_id())
	var block: Array[Vector2i] = map.find_glyph("S")
	var cells_in: int = 0
	var cells_out: int = 0
	for y: int in range(-4, 6):
		for x: int in range(-4, 6):
			var cell: Vector2i = block[0] + Vector2i(x, y)
			if block.has(cell) or not map.is_walkable(cell):
				continue
			var feet: Vector2 = MapData.cell_feet(cell)
			var inside: bool = feet.distance_to(pivot) <= r
			var hp: int = await _shrine_case(flow, feet)
			assert_eq(hp, 100 if inside else 55, "cell %s at %.1f px" % [cell, feet.distance_to(pivot)])
			if inside:
				cells_in += 1
			else:
				cells_out += 1
	print("  QA everflame sides: 8/8 directions inside, cells inside=%d outside=%d, shrine heals=%d" % [
		cells_in, cells_out, shrine_heals[0]])
	assert_eq(inside_ok, 8, "all 8 directions healed")
	assert_true(cells_in >= 10, "at least the 1-cell ring is inside (%d)" % cells_in)
	assert_eq(shrine_heals[0], 8 + cells_in, "one shrine heal signal per inside case")


# --- 3. the dead are not healed ------------------------------------------------------------------

func test_dead_player_on_p_is_not_healed_by_the_everflame() -> void:
	var flow: GameFlow = _town()
	var player: Player = flow.player
	var pivot: Vector2 = flow.current_location.shrine_positions()[0]
	assert_true(player.global_position.distance_to(pivot) <= player.combat.regen.shrine_radius, "P is inside the radius")
	var heals: Array[String] = []
	player.healed.connect(func(amount: int, source: String) -> void: heals.append("%s:%d" % [source, amount]))
	# The lethal hit lands inside a physics tick (code after `await physics_frame`), like in the game.
	# Measured like test_bugfix_0005_respawn_ticks.gd: tick counter at the died / respawned signals.
	var death_tick: Array[int] = [-1]
	var respawn_tick: Array[int] = [-1]
	var hp_while_dead: Array[int] = [0]
	player.died.connect(func() -> void: death_tick[0] = _tick)
	player.respawned.connect(func() -> void: respawn_tick[0] = _tick)
	var hit_done: Array[bool] = [false]
	await _run(60 * 3, func() -> bool: return respawn_tick[0] >= 0, func() -> void:
		if not hit_done[0]:
			hit_done[0] = true
			player.apply_damage(DamageInfo.create(1000))
			assert_true(player.is_dead(), "dead next to the Everflame")
		elif player.is_dead():
			hp_while_dead[0] = maxi(hp_while_dead[0], player.get_health()))
	assert_eq(hp_while_dead[0], 0, "hp stayed 0 while dead (inside the shrine radius)")
	assert_eq(heals, [] as Array[String], "no heal signal while dead (respawn is not a heal)")
	assert_eq(respawn_tick[0] - death_tick[0], 90, "respawn exactly 90 ticks after the death (BUG-0005)")
	assert_eq(player.get_health(), 100, "respawn gives full hp")


func test_dead_player_does_not_regenerate_in_the_scene() -> void:
	var player: Player = _player(ORIGIN)
	player.apply_damage(DamageInfo.create(1000))
	assert_true(player.is_dead(), "dead")
	var heals: Array[int] = [0]
	player.healed.connect(func(_amount: int, _source: String) -> void: heals[0] += 1)
	await _run(60 * 15, Callable())
	assert_eq(player.get_health(), 0, "still 0 hp after 15 s")
	assert_true(player.is_dead(), "still dead")
	assert_eq(heals[0], 0, "no regen signal")


# --- 4. never above max ---------------------------------------------------------------------------

func test_regen_from_99_stops_at_max() -> void:
	var m: PlayerCombatModel = PlayerCombatModel.from_config(JsonData.load_dict("res://data/player.json"))
	m.receive_hit(DamageInfo.create(1))
	var healed_total: Array[int] = [0]
	var max_seen: Array[int] = [0]
	m.healed.connect(func(amount: int, _source: String) -> void: healed_total[0] += amount)
	m.health_changed.connect(func(current: int, _maximum: int) -> void: max_seen[0] = maxi(max_seen[0], current))
	for i: int in 60 * 30:
		m.step(CombatIntent.create(), DT)
	assert_eq(m.health.hp, 100, "full")
	assert_eq(healed_total[0], 1, "exactly 1 hp regenerated")
	assert_eq(max_seen[0], 100, "never reported above 100")
	assert_eq(m.regen.accumulator, 0.0, "no banked hp at max")
	# A hit after 30 s at full hp: the regen does not pay out banked hp.
	m.receive_hit(DamageInfo.create(10))
	for i: int in FIRST_HP_TICKS - 1:
		m.step(CombatIntent.create(), DT)
	assert_eq(m.health.hp, 90, "no hp before 6.5 s even after a long time at full hp")
	m.step(CombatIntent.create(), DT)
	assert_eq(m.health.hp, 91, "first hp exactly at 6.5 s")


func test_shrine_never_overheals() -> void:
	var config: Dictionary = JsonData.load_dict("res://data/player.json")
	var m: PlayerCombatModel = PlayerCombatModel.from_config(config)
	var pivots: Array[Vector2] = [Vector2.ZERO]
	var amounts: Array[int] = []
	m.healed.connect(func(amount: int, _source: String) -> void: amounts.append(amount))
	m.receive_hit(DamageInfo.create(1))
	assert_eq(m.try_shrine_heal(Vector2(0, 10), pivots), 1, "99 -> 100: +1")
	assert_eq(m.health.hp, 100, "full")
	assert_eq(m.try_shrine_heal(Vector2(0, 10), pivots), 0, "full: nothing")
	# Numeric shrine heal larger than the missing hp: clamped, the signal reports the real amount.
	var heal: Dictionary = (config["heal"] as Dictionary).duplicate()
	heal["shrine_heal"] = 50
	config["heal"] = heal
	var n: PlayerCombatModel = PlayerCombatModel.from_config(config)
	n.healed.connect(func(amount: int, _source: String) -> void: amounts.append(amount))
	n.receive_hit(DamageInfo.create(20))
	assert_eq(n.try_shrine_heal(Vector2.ZERO, pivots), 20, "+50 heal at 80/100 -> returns 20")
	assert_eq(n.health.hp, 100, "clamped to 100")
	assert_eq(amounts, [1, 20] as Array[int], "heal signals carry the applied amount")
	var h: Health = Health.new(100)
	h.apply_damage(DamageInfo.create(5))
	h.heal(1000000)
	assert_eq(h.hp, 100, "Health.heal clamps to max_hp")


# --- 5. BAL-002 with regeneration ----------------------------------------------------------------

func _passive_vs_sporeling(regen_on: bool) -> Dictionary:
	var player: Player = _player(ORIGIN)
	if not regen_on:
		player.combat.regen.regen_per_second = 0.0
	_enemy("sporeling", ORIGIN + Vector2(28, 0))
	var hits: Array[int] = []
	var regen_hp: Array[int] = [0]
	var max_calm: Array[float] = [0.0]
	player.damaged.connect(func(_amount: int) -> void: hits.append(_tick + 1))
	player.healed.connect(func(amount: int, _source: String) -> void: regen_hp[0] += amount)
	var died: bool = await _run(60 * 120, func() -> bool: return player.is_dead(), func() -> void:
		max_calm[0] = maxf(max_calm[0], player.combat.regen.calm_time))
	var result: Dictionary = {"regen_on": regen_on, "died": died, "hits_to_die": hits.size(),
		"survival_ticks": _tick, "regen_hp": regen_hp[0], "max_calm_s": snappedf(max_calm[0], 0.001)}
	after_each()
	before_each()
	return result


func test_bal_002_passive_survival_is_the_same_with_regen() -> void:
	var with_regen: Dictionary = await _passive_vs_sporeling(true)
	var without: Dictionary = await _passive_vs_sporeling(false)
	print("  QA BAL-002 with_regen=%s" % JSON.stringify(with_regen))
	print("  QA BAL-002 without_regen=%s" % JSON.stringify(without))
	var damage: int = int(CreatureDb.find("sporeling")["damage"])
	var expected: int = ceili(100.0 / float(damage))
	assert_true(bool(with_regen["died"]) and bool(without["died"]), "the sporeling kills a passive player")
	assert_eq(int(with_regen["hits_to_die"]), expected, "hits to die = ceil(100 / %d)" % damage)
	assert_eq(int(with_regen["hits_to_die"]), int(without["hits_to_die"]), "same hit count with and without regen")
	assert_eq(int(with_regen["survival_ticks"]), int(without["survival_ticks"]), "same survival time")
	assert_eq(int(with_regen["regen_hp"]), 0, "the regen never fired during the measurement")
	assert_true(float(with_regen["max_calm_s"]) < 0.1, "the engaged sporeling keeps the timer at ~0")


# --- 6. boss fight: no regen while the boss is active ---------------------------------------------

func test_no_regen_during_the_bot_boss_fight() -> void:
	var flow: GameFlow = GameFlow.new()
	flow.configure(DevArgs.parse(PackedStringArray(["--start-location=mycelium_sanctum"])))
	_add(flow)
	var bot: RefCounted = Bot.new(flow)
	var player: Player = flow.player
	var boss: Node = flow.current_location.boss
	assert_not_null(boss, "the Spore Mother is in the sanctum")
	# The boss node is freed after its death animation: never capture it directly in the lambdas.
	var boss_ref: WeakRef = weakref(boss)
	boss = null
	var is_fighting: Callable = func() -> bool:
		var b: Object = boss_ref.get_ref()
		return b != null and bool(b.call("is_active")) and not bool(b.call("is_dead"))
	var wounded: Array[bool] = [false]
	var active_ticks: Array[int] = [0]
	var calm_violations: Array[int] = [0]
	var regen_in_fight: Array[int] = [0]
	var regen_after: Array[int] = [0]
	var hp_rise_in_fight: Array[int] = [0]
	var hp_prev: Array[int] = [0]
	player.healed.connect(func(amount: int, source: String) -> void:
		if source != "regen":
			return
		if is_fighting.call():
			regen_in_fight[0] += amount
		else:
			regen_after[0] += amount)
	var ok: bool = await bot.call("run_ticks", 60 * 120, func() -> bool:
		if is_fighting.call():
			if not wounded[0]:
				wounded[0] = true
				player.combat.health.hp = 40 # harness: wounded when the boss wakes, no i-frames
				hp_prev[0] = 40
			active_ticks[0] += 1
			# The activation tick itself may lag by one tick (the Player gathered `engaged` before the boss
			# woke up in the same tick); from the next tick on the timer must be 0.
			if active_ticks[0] > 1 and player.combat.regen.calm_time > 0.0:
				calm_violations[0] += 1
				print("  QA boss calm>0 at active tick %d: calm=%.4f boss_state=%s" % [
					active_ticks[0], player.combat.regen.calm_time, boss_ref.get_ref().call("get_state_name")])
			if player.get_health() > hp_prev[0]:
				hp_rise_in_fight[0] += 1
			hp_prev[0] = player.get_health()
		return bool(bot.get("victory")), SPEED)
	print("  QA boss_no_regen active_ticks=%d calm_violations=%d regen_in_fight=%d hp_rises=%d hp_end_of_fight=%d boss_damage_taken=%d" % [
		active_ticks[0], calm_violations[0], regen_in_fight[0], hp_rise_in_fight[0], hp_prev[0], int(bot.get("boss_damage_taken"))])
	assert_true(ok, "boss fight won: %s" % bot.get("failure"))
	assert_true(wounded[0], "the boss woke up")
	assert_true(active_ticks[0] > 60 * 30, "the fight lasted > 30 s (%d ticks)" % active_ticks[0])
	assert_eq(calm_violations[0], 0, "the regen timer was 0 on every tick of the active boss")
	assert_eq(regen_in_fight[0], 0, "no regen hp during the boss fight")
	assert_eq(hp_rise_in_fight[0], 0, "the hp never rose during the boss fight")
