class_name MovementModel
extends RefCounted
## Pure movement simulation for a 4-directional character (no Node dependency).
## Input: a movement intent (Direction4.Dir or NONE). Output: velocity (px/s) and facing.
## The facing follows the movement direction and is kept while standing still.
## Combat (attack/dodge) can freeze movement with `locked` without losing the facing.

signal facing_changed(facing: Direction4.Dir)

const DEFAULT_MOVE_SPEED: float = 120.0

var move_speed: float = DEFAULT_MOVE_SPEED
## Multiplier for temporary effects (slow, haste). 1.0 = normal.
var speed_multiplier: float = 1.0
## While true, step() yields zero velocity and does not change facing (attack wind-up, hurt, etc.).
var locked: bool = false

var facing: Direction4.Dir = Direction4.Dir.DOWN
var velocity: Vector2 = Vector2.ZERO


## Builds a model from a config dictionary (see game/data/player.json).
static func from_config(config: Dictionary) -> MovementModel:
	var model: MovementModel = MovementModel.new()
	var speed: Variant = config.get("move_speed", DEFAULT_MOVE_SPEED)
	if (typeof(speed) == TYPE_FLOAT or typeof(speed) == TYPE_INT) and float(speed) >= 0.0:
		model.move_speed = float(speed)
	else:
		push_warning("MovementModel: invalid move_speed %s, using %s" % [str(speed), DEFAULT_MOVE_SPEED])
	return model


## Advances the model by one tick and returns the new velocity. Never diagonal.
func step(intent: int) -> Vector2:
	if locked or not Direction4.is_valid(intent):
		velocity = Vector2.ZERO
		return velocity
	set_facing(intent)
	velocity = Vector2(Direction4.to_vector(intent)) * move_speed * speed_multiplier
	return velocity


func set_facing(dir: int) -> void:
	if not Direction4.is_valid(dir) or dir == facing:
		return
	facing = dir as Direction4.Dir
	facing_changed.emit(facing)


func is_moving() -> bool:
	return velocity != Vector2.ZERO


## Unit vector of the facing, e.g. to place the attack hitbox in front of the character.
func facing_vector() -> Vector2i:
	return Direction4.to_vector(facing)
