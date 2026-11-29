extends Node2D
## Charge telegraph of the crypt sporeling (creatures.json: "a faint dust line marks the charge
## direction"): a dashed 2 px line of the charge length on the ground, drawn in code.

const DASH: int = 6
const GAP: int = 4
const COLOR_LINE: Color = Color(0.651, 0.478, 0.333, 1.0) # palette a07a55 (earth)

var _shown: bool = false
var _dir: Direction4.Dir = Direction4.Dir.DOWN
var _length: float = 0.0


func show_charge(shown: bool, dir: Direction4.Dir, length: float, _origin: Vector2) -> void:
	if shown == _shown and dir == _dir and is_equal_approx(length, _length):
		return
	_shown = shown
	_dir = dir
	_length = length
	queue_redraw()


func is_shown() -> bool:
	return _shown


func _draw() -> void:
	if not _shown or _length <= 0.0:
		return
	var forward: Vector2i = Direction4.to_vector(_dir)
	var side: Vector2i = Vector2i(absi(forward.y), absi(forward.x))
	var distance: int = 8
	while distance < int(_length):
		var dash_len: int = mini(DASH, int(_length) - distance)
		var start: Vector2i = forward * distance - side
		var size: Vector2i = forward.abs() * dash_len + side * 2
		var rect: Rect2i = Rect2i(start, size).abs()
		draw_rect(Rect2(rect), COLOR_LINE, true)
		distance += DASH + GAP
