extends "res://tests/framework/test_case.gd"
## FourDirInput: press-order priority, release fallback, polling sync (CD: 4-dir, last pressed wins).

const D := Direction4.Dir

var input: FourDirInput


func before_each() -> void:
	input = FourDirInput.new()


func test_nothing_held_is_none() -> void:
	assert_eq(input.get_active(), D.NONE, "no key -> NONE")


func test_single_direction() -> void:
	input.press(D.LEFT)
	assert_eq(input.get_active(), D.LEFT, "left held")


func test_last_pressed_wins() -> void:
	input.press(D.UP)
	input.press(D.RIGHT)
	assert_eq(input.get_active(), D.RIGHT, "right pressed after up")
	input.press(D.DOWN)
	assert_eq(input.get_active(), D.DOWN, "down pressed last")


func test_opposite_directions_last_wins() -> void:
	input.press(D.LEFT)
	input.press(D.RIGHT)
	assert_eq(input.get_active(), D.RIGHT, "left+right -> latest")


func test_release_falls_back_to_still_held() -> void:
	input.press(D.UP)
	input.press(D.RIGHT)
	input.release(D.RIGHT)
	assert_eq(input.get_active(), D.UP, "back to up after releasing right")
	input.release(D.UP)
	assert_eq(input.get_active(), D.NONE, "all released")


func test_release_of_older_key_keeps_newest() -> void:
	input.press(D.UP)
	input.press(D.LEFT)
	input.release(D.UP)
	assert_eq(input.get_active(), D.LEFT, "releasing the older key does not change active")


func test_fallback_through_three_keys() -> void:
	input.press(D.DOWN)
	input.press(D.LEFT)
	input.press(D.UP)
	input.release(D.UP)
	assert_eq(input.get_active(), D.LEFT, "newest remaining")
	input.release(D.LEFT)
	assert_eq(input.get_active(), D.DOWN, "oldest remaining")


func test_repress_moves_to_top() -> void:
	input.press(D.UP)
	input.press(D.LEFT)
	input.press(D.UP)
	assert_eq(input.get_active(), D.UP, "re-pressed up is newest")
	input.release(D.UP)
	assert_eq(input.get_active(), D.LEFT, "left remains")


func test_invalid_direction_ignored() -> void:
	input.press(D.NONE)
	input.press(17)
	assert_eq(input.get_active(), D.NONE, "invalid presses ignored")


func test_sync_tracks_press_order_across_ticks() -> void:
	input.sync(false, false, false, true) # up
	assert_eq(input.get_active(), D.UP, "tick1 up")
	input.sync(false, true, false, true) # up + left (left new)
	assert_eq(input.get_active(), D.LEFT, "tick2 left newest")
	input.sync(false, true, false, true) # unchanged
	assert_eq(input.get_active(), D.LEFT, "tick3 unchanged")
	input.sync(false, false, false, true) # left released
	assert_eq(input.get_active(), D.UP, "tick4 back to up")
	input.sync(false, false, false, false)
	assert_eq(input.get_active(), D.NONE, "tick5 none")


func test_clear() -> void:
	input.press(D.UP)
	input.clear()
	assert_eq(input.get_active(), D.NONE, "cleared")


func test_direction4_helpers() -> void:
	assert_eq(Direction4.to_vector(D.UP), Vector2i(0, -1), "up vector")
	assert_eq(Direction4.to_vector(D.NONE), Vector2i.ZERO, "none vector")
	assert_eq(Direction4.from_name("Right"), D.RIGHT, "from_name case-insensitive")
	assert_eq(Direction4.from_name("north"), D.NONE, "unknown name")
	assert_eq(Direction4.from_vector(Vector2i(1, 1)), D.NONE, "diagonal is not a direction")
	assert_eq(Direction4.opposite(D.LEFT), D.RIGHT, "opposite")
	assert_eq(Direction4.animation_name("walk", D.DOWN), "walk_down", "animation name")
	# Row order of the sprite sheets (ART_BIBLE 6.)
	assert_eq(Array(Direction4.NAMES), ["down", "left", "right", "up"], "sheet row order")
