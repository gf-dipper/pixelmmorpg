class_name SlamTelegraph
extends Node2D
## Ground ring of an AoE slam (WORLD.md 4.3): the outline is EXACTLY the hitbox radius, the disc fills
## from the centre outwards over the windup; a bright flash while the hitbox is live.
## Engine-drawn (no asset), no antialiasing, placed at the hitbox centre on the ground.

## Must equal the slam hitbox radius (set by the boss from the same data field).
var radius: float = 64.0:
	set(value):
		radius = maxf(value, 1.0)
		queue_redraw()
## 0..1 windup progress: radius of the filled disc = radius * progress.
var progress: float = 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()
## While true the whole ring flashes (hitbox live).
var impact: bool = false:
	set(value):
		impact = value
		queue_redraw()

var outline_color: Color = Color(CombatFx.COLOR_RED_LIGHT, 1.0)
var fill_color: Color = Color(CombatFx.COLOR_RED, 0.35)
var impact_color: Color = Color(CombatFx.COLOR_GOLD_LIGHT, 0.6)


func show_windup(ring_radius: float) -> void:
	radius = ring_radius
	progress = 0.0
	impact = false
	visible = true


func hide_ring() -> void:
	visible = false
	impact = false
	progress = 0.0


## Radius of the drawn filled disc for the current progress.
func fill_radius() -> float:
	return radius * progress


func _draw() -> void:
	if impact:
		draw_circle(Vector2.ZERO, radius, impact_color, true, -1.0, false)
	elif progress > 0.0:
		draw_circle(Vector2.ZERO, fill_radius(), fill_color, true, -1.0, false)
	draw_arc(Vector2.ZERO, radius - 0.5, 0.0, TAU, 64, outline_color, 1.0, false)
