extends "res://tests/framework/test_case.gd"
## Regression tests for BUG-0003: GameFlow must not switch an externally driven player
## (input_enabled = false) back to local input after a respawn or a dialogue.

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
	flow.respawn_delay = 0.1
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(flow)
	_nodes.append(flow)
	return flow


func _ticks(count: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in count:
		await tree.physics_frame
	await tree.process_frame


func _kill(flow: GameFlow) -> void:
	flow.player.apply_damage(DamageInfo.create(100000, null, "test", Vector2.ZERO, 0.0))


func test_respawn_keeps_external_control() -> void:
	var flow: GameFlow = _flow()
	flow.player.input_enabled = false
	_kill(flow)
	await _ticks(10)
	assert_false(flow.is_respawn_pending(), "respawned")
	assert_false(flow.player.is_dead(), "alive")
	assert_false(flow.player.input_enabled, "still externally driven after the respawn")


func test_respawn_keeps_local_control() -> void:
	var flow: GameFlow = _flow()
	_kill(flow)
	await _ticks(10)
	assert_false(flow.player.is_dead(), "alive")
	assert_true(flow.player.input_enabled, "local input stays on")


func test_dialogue_restores_the_previous_mode() -> void:
	var flow: GameFlow = _flow()
	var edra: Node2D = flow.current_location.get_npc("keeper_edra")
	flow.player.input_enabled = false
	flow.open_dialogue_with(edra)
	assert_false(flow.player.input_enabled, "frozen while talking")
	flow.dialogue.close()
	assert_false(flow.player.input_enabled, "external control kept after the dialogue")
	flow.player.input_enabled = true
	flow.open_dialogue_with(edra)
	assert_false(flow.player.input_enabled, "frozen while talking")
	flow.dialogue.close()
	assert_true(flow.player.input_enabled, "local control back after the dialogue")


func test_death_during_dialogue_restores_control_after_respawn() -> void:
	var flow: GameFlow = _flow()
	flow.open_dialogue_with(flow.current_location.get_npc("keeper_edra"))
	_kill(flow)
	assert_false(flow.dialogue.is_open(), "death closes the dialogue")
	await _ticks(10)
	assert_false(flow.player.is_dead(), "respawned")
	assert_true(flow.player.input_enabled, "local control back (not stuck frozen)")
