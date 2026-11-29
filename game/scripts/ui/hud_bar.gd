extends Control
## HP bar drawn in code: optional label, a framed bar and "current/maximum" in the HUD pixel font.
## Whole-pixel geometry only (pixel-perfect at 640x360).

@export var label: String = "HP"
@export var bar_size: Vector2i = Vector2i(80, 6)
@export var show_numbers: bool = true
## Label above the bar (boss name) instead of left of it.
@export var label_above: bool = false
@export var fill_color: Color = CombatFx.COLOR_RED_LIGHT
@export var fill_shade_color: Color = CombatFx.COLOR_RED
@export var back_color: Color = CombatFx.COLOR_DARK
@export var frame_color: Color = CombatFx.COLOR_OUTLINE
@export var text_color: Color = CombatFx.COLOR_WHITE

var current: int = 0
var maximum: int = 1


func set_values(current_value: int, maximum_value: int) -> void:
	current = maxi(current_value, 0)
	maximum = maxi(maximum_value, 1)
	queue_redraw()


func set_label(text: String) -> void:
	label = text
	queue_redraw()


## Width of the filled part in px (inside the frame).
func fill_width() -> int:
	var inner: int = bar_size.x - 2
	return clampi(int(floor(float(inner) * float(current) / float(maximum))), 0, inner)


func total_size() -> Vector2i:
	var label_w: int = HudPixelFont.text_width(label) + 3 if not label.is_empty() and not label_above else 0
	var numbers_w: int = HudPixelFont.text_width("%d/%d" % [maximum, maximum]) + 3 if show_numbers else 0
	var top: int = HudPixelFont.text_height() + 2 if label_above and not label.is_empty() else 0
	return Vector2i(label_w + bar_size.x + numbers_w, top + maxi(bar_size.y, HudPixelFont.text_height()))


func _draw() -> void:
	var x: int = 0
	var y: int = 0
	if not label.is_empty():
		if label_above:
			HudPixelFont.draw_text(self, Vector2((bar_size.x - HudPixelFont.text_width(label)) / 2.0, 0), label, text_color, 1, true)
			y = HudPixelFont.text_height() + 3
		else:
			HudPixelFont.draw_text(self, Vector2(0, (bar_size.y - HudPixelFont.text_height()) / 2.0), label, text_color, 1, true)
			x = HudPixelFont.text_width(label) + 3
	var frame: Rect2 = Rect2(x, y, bar_size.x, bar_size.y)
	draw_rect(frame, frame_color, true)
	draw_rect(frame.grow(-1), back_color, true)
	var w: int = fill_width()
	if w > 0:
		draw_rect(Rect2(x + 1, y + 1, w, bar_size.y - 2), fill_color, true)
		draw_rect(Rect2(x + 1, y + bar_size.y - 2, w, 1), fill_shade_color, true)
	if show_numbers:
		var text: String = "%d/%d" % [current, maximum]
		HudPixelFont.draw_text(self, Vector2(x + bar_size.x + 3, y + (bar_size.y - HudPixelFont.text_height()) / 2.0),
			text, text_color, 1, true)
