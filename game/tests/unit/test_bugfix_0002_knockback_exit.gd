extends "res://tests/framework/test_case.gd"
## Regression tests for BUG-0002: knockback must not carry the player through an exit zone; the
## location changes only on deliberate movement (walking with an intent, or dodging).

const D := Direction4.Dir

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _flow() -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(flow)
	_nodes.append(flow)
	flow.player.input_enabled = false
	flow.player.external_intent = D.NONE
	return flow


func _ticks(count: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in count:
		await tree.physics_frame
	await tree.process_frame


func _crypt_exit(flow: GameFlow) -> Dictionary:
	for raw: Dictionary in flow.current_location.data["connections"]:
		if raw["to"] == "whispering_wilds":
			return raw
	return {}


func test_player_intent_query() -> void:
	var flow: GameFlow = _flow()
	var player: Player = flow.player
	await _ticks(2)
	assert_false(player.is_moving_by_intent(), "standing still")
	player.external_intent = D.LEFT
	await _ticks(2)
	assert_true(player.is_moving_by_intent(), "walking")
	player.external_intent = D.NONE
	player.apply_damage(DamageInfo.create(1, null, "test", Vector2.RIGHT, 4.0))
	await _ticks(1)
	assert_eq(player.get_state_name(), "hurt", "knocked back")
	assert_false(player.is_moving_by_intent(), "knockback is not deliberate movement")


func test_knockback_into_the_exit_zone_does_not_change_location() -> void:
	var flow: GameFlow = _flow()
	flow.change_location("spore_crypt", "<")
	for creature: Node in flow.current_location.creatures:
		creature.set("ai_enabled", false)
	var player: Player = flow.player
	# Arrival feet y=920, the "<" zone starts at y=928: 4 px pushes downwards reach it.
	for i: int in 4:
		player.apply_damage(DamageInfo.create(1, null, "test", Vector2.DOWN, 4.0))
		await _ticks(40)
	assert_false(flow.current_location.exit_connection_under(player).is_empty(), "pushed into the exit zone")
	assert_eq(flow.current_location_id, "spore_crypt", "still in the crypt after the knockback")
	await _ticks(30)
	assert_eq(flow.current_location_id, "spore_crypt", "standing in the zone without input changes nothing")
	# A deliberate step while inside the zone leaves (body_entered does not fire again: polled).
	player.external_intent = D.DOWN
	await _ticks(5)
	player.external_intent = D.NONE
	assert_eq(flow.current_location_id, "whispering_wilds", "walking inside the zone takes the exit")


func test_signal_path_ignores_non_deliberate_entry() -> void:
	var flow: GameFlow = _flow()
	flow.change_location("spore_crypt", "<")
	var connection: Dictionary = _crypt_exit(flow)
	assert_false(connection.is_empty(), "crypt has an exit to the forest")
	flow._on_exit_zone_entered(connection)
	await _ticks(2)
	assert_eq(flow.current_location_id, "spore_crypt", "zone touched without intent: ignored")
