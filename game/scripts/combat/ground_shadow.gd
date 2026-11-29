class_name GroundShadow
extends Node2D
## Engine-drawn ground shadow (M1_INTERFACES 2.): a half-transparent pixel ellipse under the feet.
## Drawn row by row with whole-pixel rects, so it stays crisp; the sprite alpha stays binary.

@export var size: Vector2i = Vector2i(16, 6):
	set(value):
		size = Vector2i(maxi(value.x, 2), maxi(value.y, 2))
		queue_redraw()
@export var color: Color = Color(0.051, 0.043, 0.078, 0.35)


func _draw() -> void:
	var half_h: float = size.y * 0.5
	for row: int in size.y:
		# Row centre relative to the ellipse centre, then the half width of the ellipse at that height.
		var y: float = row + 0.5 - half_h
		var t: float = 1.0 - (y * y) / (half_h * half_h)
		var half_w: int = int(round(size.x * 0.5 * sqrt(maxf(t, 0.0))))
		if half_w <= 0:
			continue
		draw_rect(Rect2(-half_w, row - int(half_h), half_w * 2, 1), color, true)
