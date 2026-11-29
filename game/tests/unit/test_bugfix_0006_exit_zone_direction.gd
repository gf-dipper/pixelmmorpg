extends "res://tests/framework/test_case.gd"
## Regression tests for BUG-0006: a player knocked into an exit zone leaves only when their deliberate
## movement (walk intent or dodge) points towards the exit (the map border the zone lies on).
## Cases taken from tests/repro/repro_bug_0006_knockback_exit_step_back.gd.

const D := Direction4.Dir

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _ticks(count: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in count:
		await tree.physics_frame
	await tree.process_frame


## Fresh flow in the crypt (arrival next to "<"), creatures frozen, pushed 4 x 4 px into the zone.
func _knocked_into_crypt_exit() -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(flow)
	_nodes.append(flow)
	flow.player.input_enabled = false
	flow.player.external_intent = D.NONE
	flow.change_location("spore_crypt", "<")
	for creature: Node in flow.current_location.creatures:
		creature.set("ai_enabled", false)
	for i: int in 4:
		flow.player.apply_damage(DamageInfo.create(1, null, "test", Vector2.DOWN, 4.0))
		await _ticks(40)
	return flow


## Drives the player for 12 ticks (dodge: one-shot) and returns every location change in that window
## (GameFlow.location_changed), not only the final location: with the pre-fix code a 12-tick walk UP goes
## crypt -> forest and then straight back into the forest's ">" (row 0, UP) -> crypt, so the final location
## alone looked correct (QA, TASK-M1-Q5 mutation check on 7096c1a~1).
func _step(flow: GameFlow, intent: int, dodge: bool) -> Array[String]:
	var player: Player = flow.player
	assert_false(flow.current_location.exit_connection_under(player).is_empty(), "pushed into the exit zone")
	assert_eq(flow.current_location_id, "spore_crypt", "knockback alone does not leave")
	var changes: Array[String] = []
	var on_change: Callable = func(location_id: String) -> void: changes.append(location_id)
	flow.location_changed.connect(on_change)
	player.external_intent = intent
	player.external_dodge = dodge
	await _ticks(12)
	player.external_intent = D.NONE
	await _ticks(2)
	flow.location_changed.disconnect(on_change)
	assert_eq(flow.current_location_id, changes.back() if not changes.is_empty() else "spore_crypt",
		"final location matches the last change")
	return changes


func test_exit_directions_from_map_border() -> void:
	var world: WorldData = WorldData.load_from()
	assert_eq(world.map_for("spore_crypt").exit_direction("<"), D.DOWN, "crypt '<' on the last row")
	assert_eq(world.map_for("spore_crypt").exit_direction(">"), D.UP, "crypt '>' on row 0")
	assert_eq(world.map_for("whispering_wilds").exit_direction("<"), D.LEFT, "forest '<' on column 0")
	assert_eq(world.map_for("whispering_wilds").exit_direction(">"), D.UP, "forest '>' on row 0")
	assert_eq(world.map_for("lantern_hollow").exit_direction(">"), D.RIGHT, "town '>' on the last column")
	assert_eq(world.map_for("mycelium_sanctum").exit_direction("<"), D.DOWN, "sanctum '<' on the last row")
	assert_eq(world.map_for("spore_crypt").exit_direction("?"), D.NONE, "unknown glyph")


func test_walk_towards_exit_leaves() -> void:
	var flow: GameFlow = await _knocked_into_crypt_exit()
	assert_eq(await _step(flow, D.DOWN, false), ["whispering_wilds"] as Array[String],
		"stepping down into the exit leaves (exactly one change)")


func test_walk_away_from_exit_stays() -> void:
	var flow: GameFlow = await _knocked_into_crypt_exit()
	assert_eq(await _step(flow, D.UP, false), [] as Array[String], "stepping back into the crypt: no location change")


func test_walk_sideways_stays() -> void:
	var flow: GameFlow = await _knocked_into_crypt_exit()
	assert_eq(await _step(flow, D.LEFT, false), [] as Array[String], "sideways step inside the zone: no location change")


func test_dodge_away_from_exit_stays() -> void:
	var flow: GameFlow = await _knocked_into_crypt_exit()
	assert_eq(await _step(flow, D.UP, true), [] as Array[String], "dodging away from the exit: no location change")


func test_deliberate_direction_query() -> void:
	var flow: GameFlow = GameFlow.new()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(flow)
	_nodes.append(flow)
	var player: Player = flow.player
	player.input_enabled = false
	player.external_intent = D.NONE
	await _ticks(2)
	assert_eq(player.deliberate_direction(), D.NONE, "standing still")
	player.external_intent = D.LEFT
	await _ticks(2)
	assert_eq(player.deliberate_direction(), D.LEFT, "walking left")
	player.external_intent = D.RIGHT
	player.external_dodge = true
	await _ticks(2)
	assert_eq(player.get_state_name(), "dodge", "dodging")
	assert_eq(player.deliberate_direction(), D.RIGHT, "dodge direction")
	player.external_intent = D.NONE
