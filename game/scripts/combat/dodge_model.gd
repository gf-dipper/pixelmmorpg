class_name DodgeModel
extends RefCounted
## Dodge roll: a short, fast dash in a fixed direction with its own cooldown (GDD 5.1).
## Pure logic; the owner grants the i-frames (Health.grant_invulnerability) when start() succeeds.
## `cooldown` is measured start-to-start, like AttackTimeline.

signal started(direction: Direction4.Dir)
signal ended()

var duration: float = 0.25
var speed: float = 160.0
var cooldown: float = 0.8

var direction: Direction4.Dir = Direction4.Dir.DOWN
var time_left: float = 0.0
var cooldown_left: float = 0.0


static func from_config(config: Dictionary) -> DodgeModel:
	var model: DodgeModel = DodgeModel.new()
	model.duration = maxf(float(config.get("duration", model.duration)), 0.0)
	model.speed = maxf(float(config.get("speed", model.speed)), 0.0)
	model.cooldown = maxf(float(config.get("cooldown", model.cooldown)), 0.0)
	return model


func can_start() -> bool:
	return time_left <= 0.0 and cooldown_left <= 0.0


func start(dir: int) -> bool:
	if not can_start() or not Direction4.is_valid(dir):
		return false
	direction = dir as Direction4.Dir
	time_left = duration
	cooldown_left = maxf(cooldown, duration)
	started.emit(direction)
	return true


## Advances the timers. Returns the dash velocity for this tick (ZERO when not dodging).
func step(delta: float) -> Vector2:
	if cooldown_left > 0.0:
		cooldown_left -= delta
		if cooldown_left <= AttackTimeline.EPSILON:
			cooldown_left = 0.0
	if time_left <= 0.0:
		return Vector2.ZERO
	# The tick that started inside the dodge still moves for its full length (distance = speed * duration).
	var velocity: Vector2 = Vector2(Direction4.to_vector(direction)) * speed
	time_left -= delta
	if time_left <= AttackTimeline.EPSILON:
		time_left = 0.0
		ended.emit()
	return velocity


func is_dodging() -> bool:
	return time_left > 0.0


func cancel() -> void:
	if time_left > 0.0:
		time_left = 0.0
		ended.emit()


func cooldown_remaining() -> float:
	return cooldown_left
