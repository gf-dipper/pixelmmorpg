extends "res://tests/framework/test_case.gd"
## MovementModel: speed, no diagonal velocity, facing follows movement and is kept when idle.

const D := Direction4.Dir

var model: MovementModel


func before_each() -> void:
	model = MovementModel.new()
	model.move_speed = 100.0


func test_default_facing_is_down_and_still() -> void:
	assert_eq(model.facing, D.DOWN, "default facing")
	assert_eq(model.step(D.NONE), Vector2.ZERO, "no intent -> no velocity")
	assert_false(model.is_moving(), "not moving")


func test_velocity_matches_speed_in_each_direction() -> void:
	var expected: Dictionary = {
		D.DOWN: Vector2(0, 100), D.LEFT: Vector2(-100, 0), D.RIGHT: Vector2(100, 0), D.UP: Vector2(0, -100)}
	for dir: int in Direction4.ALL:
		assert_eq(model.step(dir), expected[dir], "velocity %s" % Direction4.to_name(dir))
		assert_eq(model.facing, dir, "facing %s" % Direction4.to_name(dir))


func test_never_diagonal() -> void:
	for dir: int in Direction4.ALL:
		var v: Vector2 = model.step(dir)
		assert_true(v.x == 0.0 or v.y == 0.0, "velocity must be axis aligned: %s" % str(v))
		assert_eq(v.length(), 100.0, "speed magnitude")


func test_facing_kept_when_stopping() -> void:
	model.step(D.LEFT)
	model.step(D.NONE)
	assert_eq(model.facing, D.LEFT, "facing kept after stop")
	assert_eq(model.velocity, Vector2.ZERO, "stopped")


func test_facing_changed_signal_only_on_change() -> void:
	var seen: Array[int] = []
	model.facing_changed.connect(func(f: Direction4.Dir) -> void: seen.append(f))
	model.step(D.UP)
	model.step(D.UP)
	model.step(D.NONE)
	model.step(D.RIGHT)
	assert_eq(seen, [D.UP, D.RIGHT] as Array[int], "signal per change")


func test_locked_freezes_movement_and_facing() -> void:
	model.step(D.RIGHT)
	model.locked = true
	assert_eq(model.step(D.UP), Vector2.ZERO, "locked -> no velocity")
	assert_eq(model.facing, D.RIGHT, "locked -> facing unchanged")
	model.locked = false
	assert_eq(model.step(D.UP), Vector2(0, -100), "unlocked")


func test_speed_multiplier() -> void:
	model.speed_multiplier = 0.5
	assert_eq(model.step(D.RIGHT), Vector2(50, 0), "half speed")


func test_from_config() -> void:
	var m: MovementModel = MovementModel.from_config({"move_speed": 80})
	assert_eq(m.move_speed, 80.0, "speed from config")
	var fallback: MovementModel = MovementModel.from_config({})
	assert_eq(fallback.move_speed, MovementModel.DEFAULT_MOVE_SPEED, "default when missing")


func test_player_json_is_valid() -> void:
	var config: Dictionary = JsonData.load_dict("res://data/player.json")
	assert_true(config.has("move_speed"), "player.json has move_speed")
	var speed: float = float(config.get("move_speed", 0))
	assert_true(speed > 0.0, "move_speed positive")
