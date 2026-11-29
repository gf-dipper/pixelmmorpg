extends Node2D
## Spore volley telegraph (creatures.json: "three spore orbs form on the cap rim for the windup"):
## three growing orbs above the boss, drawn in code with whole-pixel circles.

## Local positions of the three orbs (relative to this node, set by the boss).
var orb_offsets: Array[Vector2] = [Vector2(-22, 0), Vector2(0, -6), Vector2(22, 0)]
var progress: float = 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()


func _draw() -> void:
	if progress <= 0.0:
		return
	var r: float = round(1.0 + 4.0 * progress)
	for offset: Vector2 in orb_offsets:
		draw_circle(offset, r + 1.0, CombatFx.COLOR_DARK, true, -1.0, false)
		draw_circle(offset, r, CombatFx.COLOR_GREEN_LIGHT, true, -1.0, false)
		if r >= 3.0:
			draw_circle(offset, r - 2.0, CombatFx.COLOR_GOLD_LIGHT, true, -1.0, false)
