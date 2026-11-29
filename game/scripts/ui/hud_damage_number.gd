extends Node2D
## Floating damage / heal number (GDD 5.1, D-021: heal = green with a "+" prefix): rises, blinks out, frees itself. Screen space (HUD layer),
## drawn with the HUD pixel font at an integer scale, always on whole pixels.

const LIFETIME: float = 0.7
const RISE_PX: float = 14.0
const BLINK_TIME: float = 0.15
const SCALE: int = 2

var amount: int = 0
var color: Color = CombatFx.COLOR_WHITE
var start_position: Vector2 = Vector2.ZERO
var age: float = 0.0
## Drawn before the amount ("+" for heals).
var prefix: String = ""


func setup(screen_position: Vector2, value: int, text_color: Color, text_prefix: String = "") -> void:
	amount = value
	prefix = text_prefix
	color = text_color
	start_position = screen_position
	position = screen_position.round()


func _process(delta: float) -> void:
	step(delta)


## Advances the animation; frees the node at the end of its lifetime. Public for tests.
func step(delta: float) -> void:
	age += delta
	if age >= LIFETIME:
		queue_free()
		return
	var t: float = age / LIFETIME
	# Ease-out rise, snapped to whole pixels.
	position = (start_position + Vector2(0.0, -RISE_PX * (1.0 - (1.0 - t) * (1.0 - t)))).round()
	visible = age < LIFETIME - BLINK_TIME or int(age * 30.0) % 2 == 0
	queue_redraw()


func get_text() -> String:
	return prefix + str(amount)


func _draw() -> void:
	var text: String = get_text()
	var w: int = HudPixelFont.text_width(text, SCALE)
	HudPixelFont.draw_text(self, Vector2(-roundi(w / 2.0), -HudPixelFont.text_height(SCALE)), text, color, SCALE, true)
