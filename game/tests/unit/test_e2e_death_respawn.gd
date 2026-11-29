extends "res://tests/framework/test_case.gd"
## Death -> town respawn through the real GameFlow (TASK-M1-Q3; DTH-001, DTH-002/003 for M1, DTH-004,
## DTH-005, DTH-006, BOS-006, D-014). The killing blow comes from a real creature attack; the only test
## setup is lowering the player's HP with a scripted hit (marked "qa_setup") so the test stays short.
## M1 has no inventory and no XP: "no loss" = the player state (HP, max HP, position) is restored and
## nothing else in the run changes (defeated bosses, victory flag, config values, the Player instance).

const D := Direction4.Dir
const TOWN: String = "lantern_hollow"
const P_CELL: Vector2i = Vector2i(19, 15)

var _nodes: Array[Node] = []
var _tick: int = 0
var _died_ticks: Array[int] = []
var _respawn_ticks: Array[int] = []
var _killer: String = ""
var _attack_events: int = 0
var _dodge_events: int = 0


func before_each() -> void:
	_tick = 0
	_died_ticks.clear()
	_respawn_ticks.clear()
	_killer = ""
	_attack_events = 0
	_dodge_events = 0


func after_each() -> void:
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _flow(args: PackedStringArray = PackedStringArray()) -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	flow.configure(DevArgs.parse(args))
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(flow)
	_nodes.append(flow)
	flow.player.input_enabled = false
	flow.player.died.connect(func() -> void: _died_ticks.append(_tick))
	flow.player.respawned.connect(func() -> void: _respawn_ticks.append(_tick))
	flow.player.attack_started.connect(func(_dir: int) -> void: _attack_events += 1)
	flow.player.dodge_started.connect(func(_dir: int) -> void: _dodge_events += 1)
	flow.player.hurtbox.hit_received.connect(func(info: DamageInfo) -> void:
		if flow.player.is_dead():
			_killer = info.source_id)
	return flow


## Steps physics ticks (time sped up by `speed`, still 1/60 s per tick) until `done` or `max_ticks`.
func _run(max_ticks: int, done: Callable, speed: int = 1, each: Callable = Callable()) -> bool:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	Engine.physics_ticks_per_second = 60 * speed
	Engine.time_scale = float(speed)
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
	await tree.process_frame
	return ok


func _setup_hit(flow: GameFlow, amount: int) -> void:
	flow.player.apply_damage(DamageInfo.create(amount, null, "qa_setup", Vector2.ZERO, 0.0))


func test_creature_kills_player_respawn_in_town_restores_state() -> void:
	var flow: GameFlow = _flow(PackedStringArray(["--start-location=spore_crypt"]))
	var player: Player = flow.player
	var before: Dictionary = {
		"max_hp": player.get_max_health(),
		"bosses": flow.defeated_bosses.duplicate(),
		"victory": flow.victory_reached,
		"speed": player.model.move_speed,
		"damage": player.combat.attack_damage,
		"id": player.get_instance_id(),
	}
	_setup_hit(flow, player.get_health() - 8)
	assert_eq(player.get_health(), 8, "setup: 8 hp left (one sporeling headbutt)")
	# The crypt's entrance sporeling (E at 22,25) aggroes and attacks the idle player.
	var ok: bool = await _run(60 * 20, func() -> bool: return not _respawn_ticks.is_empty())
	assert_true(ok, "died and respawned within 20 s")
	if not ok:
		return
	assert_eq(_died_ticks.size(), 1, "died exactly once")
	assert_eq(_killer, "sporeling_headbutt", "killed by the creature's attack")
	var delay: int = _respawn_ticks[0] - _died_ticks[0]
	print("  DTH-001: death -> respawn = %d ticks (%.3f s)" % [delay, float(delay) / 60.0])
	# Tick-based since BUG-0005: exactly 1.5 s = 90 physics ticks (no frame-pacing tolerance).
	assert_eq(delay, 90, "respawn after exactly 1.5 s (90 ticks)")
	assert_eq(flow.current_location_id, TOWN, "respawned in the town")
	assert_eq(MapData.pixel_to_cell(player.global_position), P_CELL, "on P")
	assert_eq(player.global_position, MapData.cell_feet(P_CELL), "exactly on P's feet point")
	assert_eq(player.get_health(), player.get_max_health(), "full hp")
	assert_eq(player.get_max_health(), before["max_hp"], "max hp unchanged (no penalty)")
	assert_eq(player.get_state_name(), "normal", "alive, normal state (DTH-006)")
	assert_false(player.is_invulnerable(), "no leftover i-frames (DTH-006)")
	assert_true(player.combat.attack.can_start(), "attack ready (DTH-006)")
	assert_true(player.combat.dodge.can_start(), "dodge ready (DTH-006)")
	assert_eq(player.model.move_speed, before["speed"], "move speed unchanged")
	assert_eq(player.combat.attack_damage, before["damage"], "attack damage unchanged")
	assert_eq(player.get_instance_id(), before["id"], "the same persistent Player")
	assert_eq(player.get_parent(), flow.current_location.entities, "in the town's entity layer")
	assert_eq(flow.defeated_bosses, before["bosses"], "run state unchanged")
	assert_eq(flow.victory_reached, before["victory"], "victory flag unchanged")
	assert_false(flow.is_respawn_pending(), "nothing pending")
	assert_eq(flow.current_location.creatures.size(), 0, "no creatures camping the respawn point (safe town)")
	# Still alive and controllable a second later.
	ok = await _run(60, func() -> bool: return false)
	assert_false(player.is_dead(), "alive 1 s after the respawn")


func test_hp_and_state_persist_through_a_walked_location_change() -> void:
	var flow: GameFlow = _flow()
	var player: Player = flow.player
	_setup_hit(flow, 30)
	var id: int = player.get_instance_id()
	player.global_position = MapData.cell_feet(Vector2i(37, 15))
	var walk: Callable = func() -> void:
		player.input_enabled = false
		player.external_intent = D.RIGHT
	var ok: bool = await _run(120, func() -> bool: return flow.current_location_id != TOWN, 1, walk)
	player.external_intent = D.NONE
	assert_true(ok, "walked through the east exit")
	assert_eq(flow.current_location_id, "whispering_wilds", "in the forest")
	assert_eq(player.get_health(), 70, "hp kept across the location change (LOC-004)")
	assert_eq(player.get_max_health(), 100, "max hp kept")
	assert_eq(player.get_instance_id(), id, "same Player instance")


func test_input_during_death_is_ignored() -> void:
	var flow: GameFlow = _flow(PackedStringArray(["--start-location=whispering_wilds"]))
	var player: Player = flow.player
	_setup_hit(flow, 1000)
	assert_true(player.is_dead(), "dead")
	var at: Vector2 = player.global_position
	var spam: Callable = func() -> void:
		player.input_enabled = false
		player.external_intent = D.RIGHT
		player.external_attack = true
		player.external_dodge = true
	await _run(60, func() -> bool: return false, 1, spam)
	assert_eq(player.global_position, at, "no movement while dead (DTH-004)")
	assert_eq(_attack_events, 0, "no attack while dead")
	assert_eq(_dodge_events, 0, "no dodge while dead")
	assert_eq(_died_ticks.size(), 1, "died signal once")
	assert_eq(player.get_state_name(), "dead", "dead state")
	assert_eq(flow.current_location_id, "whispering_wilds", "still in place before the 1.5 s delay")


func test_ten_deaths_respawn_every_time_without_leaks() -> void:
	var flow: GameFlow = _flow()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var counts: Array[int] = []
	for i: int in 10:
		flow.change_location("spore_crypt" if i % 2 == 0 else "whispering_wilds", "<")
		await tree.process_frame
		_setup_hit(flow, 1000)
		var expected: int = i + 1
		var ok: bool = await _run(60 * 5, func() -> bool: return _respawn_ticks.size() >= expected, 8)
		assert_true(ok, "respawn #%d" % expected)
		await tree.process_frame
		await tree.process_frame
		assert_eq(flow.current_location_id, TOWN, "respawn #%d in the town" % expected)
		assert_eq(flow.player.get_health(), flow.player.get_max_health(), "respawn #%d full hp" % expected)
		counts.append(tree.get_node_count())
	print("  DTH-005: node count after each respawn: %s" % [counts])
	assert_eq(_died_ticks.size(), 10, "10 deaths")
	assert_eq(counts.min(), counts.max(), "node count constant over 10 deaths (no leak)")


func test_defeated_boss_and_portal_survive_death() -> void:
	var flow: GameFlow = _flow(PackedStringArray(["--start-location=mycelium_sanctum", "--boss-defeated"]))
	assert_true(flow.current_location.is_portal_active(), "portal active with the boss defeated")
	_setup_hit(flow, 1000)
	var ok: bool = await _run(60 * 5, func() -> bool: return not _respawn_ticks.is_empty(), 8)
	assert_true(ok, "respawned")
	assert_true(flow.defeated_bosses.has("spore_mother"), "boss stays defeated after a death (D-014)")
	flow.change_location("mycelium_sanctum", "<")
	assert_eq(flow.current_location.boss, null, "no boss after the death")
	assert_true(flow.current_location.is_portal_active(), "portal still active")


func test_boss_resets_after_the_player_dies() -> void:
	var flow: GameFlow = _flow(PackedStringArray(["--start-location=mycelium_sanctum"]))
	var boss: Node = flow.current_location.boss
	boss.call("apply_damage", DamageInfo.create(100, null, "qa_setup", Vector2.ZERO, 0.0))
	assert_eq(int(boss.call("get_health")), int(boss.call("get_max_health")) - 100, "boss damaged")
	_setup_hit(flow, 1000)
	var ok: bool = await _run(60 * 5, func() -> bool: return not _respawn_ticks.is_empty(), 8)
	assert_true(ok, "respawned")
	flow.change_location("mycelium_sanctum", "<")
	var fresh: Node = flow.current_location.boss
	assert_not_null(fresh, "boss present again")
	assert_eq(int(fresh.call("get_health")), int(fresh.call("get_max_health")), "boss back at full hp (BOS-006)")
	assert_false(bool(fresh.call("is_active")), "boss dormant until the arena is entered again")
	assert_false(flow.defeated_bosses.has("spore_mother"), "not marked defeated")
