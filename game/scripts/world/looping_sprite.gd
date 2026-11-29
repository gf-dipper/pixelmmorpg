extends Sprite2D
## A Sprite2D that loops its hframes at a fixed rate (prop animations, e.g. the Everflame's flame).
## Purely visual: the frame is derived from the accumulated time, nothing in the simulation reads it.

var fps: float = 6.0

var _time: float = 0.0


func _process(delta: float) -> void:
	if hframes <= 1 or fps <= 0.0:
		return
	_time += delta
	frame = frame_at(_time, fps, hframes)


## Frame index for `time` seconds at `rate` fps over `count` frames (looping).
static func frame_at(time: float, rate: float, count: int) -> int:
	if count <= 1 or rate <= 0.0:
		return 0
	return posmod(floori(time * rate), count)
