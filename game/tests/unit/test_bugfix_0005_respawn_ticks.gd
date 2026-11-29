extends "res://tests/framework/test_case.gd"
## Regression tests for BUG-0005 (respawn delay = exactly 90 physics ticks, also when the engine is
## sped up) and the victory banner placement (upper third of the 640x360 canvas, whole pixels).

var _nodes: Array[Node] = []
var _tick: int = 0
var _died_tick: int = -1
var _respawn_tick: int = -1


func after_each() -> void:
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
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
	return flow


func _on_died() -> void:
	_died_tick = _tick


func _on_respawned() -> void:
	_respawn_tick = _tick


## Same measurement as test_e2e_death_respawn.gd: speed-up = more ticks per second, 1/60 s each.
func _measure_respawn_delay(speed: int) -> int:
	var flow: GameFlow = _flow()
	_tick = 0
	_died_tick = -1
	_respawn_tick = -1
	flow.player.died.connect(_on_died)
	flow.player.respawned.connect(_on_respawned)
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	Engine.physics_ticks_per_second = 60 * speed
	Engine.time_scale = float(speed)
	await tree.physics_frame
	_tick += 1
	flow.player.apply_damage(DamageInfo.create(100000, null, "test", Vector2.ZERO, 0.0))
	for i: int in 300:
		await tree.physics_frame
		_tick += 1
		if _respawn_tick >= 0:
			break
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
	await tree.process_frame
	return _respawn_tick - _died_tick


func test_respawn_after_exactly_90_ticks() -> void:
	var delay: int = await _measure_respawn_delay(1)
	assert_eq(delay, 90, "1.5 s = 90 physics ticks at x1")


func test_respawn_tick_count_independent_of_speed() -> void:
	var delay: int = await _measure_respawn_delay(8)
	assert_eq(delay, 90, "90 physics ticks at x8 too")


func test_victory_banner_in_the_upper_third() -> void:
	var flow: GameFlow = _flow()
	flow.show_victory()
	var label: Label = flow.victory_label
	assert_true(label.visible, "banner shown")
	assert_true(label.get_parent() is CanvasLayer, "drawn on a screen-space layer")
	assert_eq(label.position, label.position.round(), "whole-pixel position")
	assert_eq(label.size, label.size.round(), "whole-pixel size")
	assert_true(label.position.y + label.size.y <= 120.0, "inside the upper third (y <= 120)")
	assert_eq(label.position.x + label.size.x / 2.0, 320.0, "horizontally centred")


func test_victory_banner_hides_after_six_seconds_of_ticks() -> void:
	var flow: GameFlow = _flow()
	flow.show_victory()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	Engine.physics_ticks_per_second = 60 * 8
	Engine.time_scale = 8.0
	for i: int in 355:
		await tree.physics_frame
	var shown_before: bool = flow.victory_label.visible
	for i: int in 10:
		await tree.physics_frame
	var shown_after: bool = flow.victory_label.visible
	Engine.physics_ticks_per_second = 60
	Engine.time_scale = 1.0
	assert_true(shown_before, "still shown before 360 ticks")
	assert_false(shown_after, "hidden after 360 ticks (6 s of simulation time)")
