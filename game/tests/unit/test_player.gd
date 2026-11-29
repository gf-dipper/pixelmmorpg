extends "res://tests/framework/test_case.gd"
## Player scene: loads, moves in the pressed direction after N physics ticks (real Input actions),
## no diagonals, facing kept, collision with world obstacles, whole-pixel visual and camera.
## Runs real physics frames (the runner awaits coroutine tests); Input.action_press works headless.

const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const ROOM_SCENE: String = "res://scenes/dev/movement_test.tscn"
const DT: float = 1.0 / 60.0
const D := Direction4.Dir
const MOVE_ACTIONS: Array[StringName] = [&"move_up", &"move_down", &"move_left", &"move_right"]

var _nodes: Array[Node] = []


func after_each() -> void:
	for action: StringName in MOVE_ACTIONS:
		Input.action_release(action)
	for node: Node in _nodes:
		if is_instance_valid(node):
			node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func test_player_scene_loads_with_expected_nodes() -> void:
	var player: Player = _spawn_player()
	assert_not_null(player, "player instantiates")
	if player == null:
		return
	assert_not_null(player.get_node_or_null("FeetCollision"), "feet collision")
	assert_not_null(player.get_node_or_null("Visual/AnimatedSprite2D"), "animated sprite")
	assert_not_null(player.get_camera(), "camera")
	var shape: RectangleShape2D = (player.get_node("FeetCollision") as CollisionShape2D).shape as RectangleShape2D
	assert_eq(shape.size, Vector2(14, 8), "feet collider 14x8")
	assert_eq((player.get_node("FeetCollision") as Node2D).position, Vector2(0, -4), "collider bottom at feet")
	assert_eq(player.collision_layer, PhysicsLayers.bit(PhysicsLayers.PLAYER), "player layer")
	assert_true(player.collision_mask & PhysicsLayers.bit(PhysicsLayers.WORLD) != 0, "collides with world")
	assert_eq(player.motion_mode, CharacterBody2D.MOTION_MODE_FLOATING, "top-down motion mode")
	assert_false(player.get_camera().position_smoothing_enabled, "no sub-pixel smoothing")


func test_moves_right_while_action_held() -> void:
	var player: Player = _spawn_player()
	var start: Vector2 = player.global_position
	var start_tick: int = player.simulation_tick
	Input.action_press(&"move_right")
	await _ticks(30)
	var moved: Vector2 = player.global_position - start
	var ticks: int = player.simulation_tick - start_tick
	assert_true(ticks >= 30, "at least 30 ticks simulated, got %d" % ticks)
	var expected: float = player.model.move_speed * DT * float(ticks)
	assert_true(absf(moved.x - expected) < 0.01, "moved %s px right, expected %s" % [moved.x, expected])
	assert_eq(moved.y, 0.0, "no vertical drift")
	assert_eq(player.get_facing(), D.RIGHT, "facing right")
	assert_true(player.is_moving(), "moving")
	assert_eq(player.get_animation_name(), "walk_right", "walk animation in facing direction")


func test_each_direction_moves_correctly() -> void:
	var player: Player = _spawn_player()
	var expected: Dictionary = {&"move_up": Vector2(0, -1), &"move_down": Vector2(0, 1),
		&"move_left": Vector2(-1, 0), &"move_right": Vector2(1, 0)}
	for action: StringName in MOVE_ACTIONS:
		var start: Vector2 = player.global_position
		Input.action_press(action)
		await _ticks(10)
		Input.action_release(action)
		var dir: Vector2 = (player.global_position - start).normalized()
		assert_true(dir.is_equal_approx(expected[action]), "%s moves %s, got %s" % [action, expected[action], dir])


func test_two_keys_last_pressed_wins_no_diagonal() -> void:
	var player: Player = _spawn_player()
	Input.action_press(&"move_right")
	await _ticks(5)
	Input.action_press(&"move_up")
	var start: Vector2 = player.global_position
	await _ticks(10)
	var moved: Vector2 = player.global_position - start
	assert_eq(moved.x, 0.0, "no horizontal component while up is newest")
	assert_true(moved.y < 0.0, "moves up")
	assert_eq(player.get_facing(), D.UP, "facing up")
	Input.action_release(&"move_up")
	start = player.global_position
	await _ticks(10)
	moved = player.global_position - start
	assert_true(moved.x > 0.0 and moved.y == 0.0, "falls back to right: %s" % moved)
	assert_eq(player.get_facing(), D.RIGHT, "facing right again")


func test_stops_and_keeps_facing_on_release() -> void:
	var player: Player = _spawn_player()
	Input.action_press(&"move_left")
	await _ticks(5)
	Input.action_release(&"move_left")
	await _ticks(1)
	var pos: Vector2 = player.global_position
	await _ticks(5)
	assert_eq(player.global_position, pos, "stands still")
	assert_eq(player.get_facing(), D.LEFT, "facing kept")
	assert_false(player.is_moving(), "not moving")
	assert_eq(player.get_animation_name(), "idle_left", "idle in last facing")


func test_input_disabled_ignores_keys() -> void:
	var player: Player = _spawn_player()
	player.input_enabled = false
	var start: Vector2 = player.global_position
	Input.action_press(&"move_down")
	await _ticks(10)
	assert_eq(player.global_position, start, "no movement with input disabled")


func test_external_intent_drives_movement_without_input() -> void:
	var player: Player = _spawn_player()
	player.input_enabled = false
	player.external_intent = D.DOWN
	var start: Vector2 = player.global_position
	Input.action_press(&"move_up") # must be ignored
	await _ticks(10)
	var moved: Vector2 = player.global_position - start
	assert_true(moved.y > 0.0 and moved.x == 0.0, "remote/AI intent moves the body down: %s" % moved)
	assert_eq(player.get_facing(), D.DOWN, "facing follows external intent")


func test_visual_and_camera_on_whole_pixels() -> void:
	var player: Player = _spawn_player()
	player.global_position = Vector2(100.4, 50.6)
	player.model.move_speed = 37.0 # deliberately non-integer px per tick
	Input.action_press(&"move_right")
	for i: int in 7:
		await _ticks(1)
		var visual: Node2D = player.get_node("Visual") as Node2D
		assert_eq(visual.global_position, visual.global_position.round(), "visual on whole pixel")
		assert_eq(player.get_camera().global_position, player.global_position.round(), "camera on whole pixel")


func test_collides_with_room_obstacle() -> void:
	var packed: PackedScene = load(ROOM_SCENE) as PackedScene
	assert_not_null(packed, "room loads")
	if packed == null:
		return
	var room: Node = packed.instantiate()
	_add(room)
	var player: Player = room.get_node("Entities/Player") as Player
	assert_not_null(room.get_node_or_null("Obstacles/Obstacle_6_4"), "obstacle built")
	# Obstacle_6_4 spans x 192..256, y 128..192. Stand left of it, feet at y=160, walk right.
	player.global_position = Vector2(150, 160)
	Input.action_press(&"move_right")
	await _ticks(60)
	assert_true(player.global_position.x <= 192.0 - 7.0 + 0.5,
		"stopped by obstacle, x=%s" % player.global_position.x)
	assert_true(player.global_position.x > 170.0, "walked up to the obstacle, x=%s" % player.global_position.x)


func test_main_boots_into_movement_room() -> void:
	var packed: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene
	var main: Node = packed.instantiate()
	_add(main)
	assert_not_null(main.get_node_or_null("MovementTest/Entities/Player"), "main loads the test room with a player")


# --- helpers ---------------------------------------------------------------

func _spawn_player() -> Player:
	var packed: PackedScene = load(PLAYER_SCENE) as PackedScene
	if packed == null:
		return null
	var player: Player = packed.instantiate() as Player
	player.position = Vector2(320, 320)
	_add(player)
	return player


func _add(node: Node) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(node)
	_nodes.append(node)


## Lets `ticks` real physics frames run (the player's _physics_process reads the Input actions).
func _ticks(ticks: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in ticks:
		await tree.physics_frame
	# physics_frame is emitted before the nodes' _physics_process of that tick: wait one more
	# process frame so the last tick is fully applied.
	await tree.process_frame
