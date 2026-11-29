extends Node2D
## Stand-in for a creature whose scene does not exist yet (enemy.tscn / boss_<id>.tscn, LP-C).
## Implements the creature contract surface (docs/specs/M1_INTERFACES.md 4.) without combat:
## configure(), activate(), signals died / health_changed. kill() lets tests and debug tools
## trigger the death flow. Drawn in code: a palette blob, larger for bosses.

signal died(creature_id: String)
signal health_changed(current: int, maximum: int)

var creature_id: String = ""
var role: String = "enemy"
var max_hp: int = 1
var hp: int = 1
var active: bool = false
var dead: bool = false


func configure(creature: Dictionary) -> void:
	creature_id = str(creature.get("id", ""))
	role = str(creature.get("role", "enemy"))
	max_hp = maxi(1, int(creature.get("hp", 1)))
	hp = max_hp
	name = "Placeholder_%s" % creature_id
	queue_redraw()


func activate() -> void:
	active = true
	queue_redraw()


func is_dead() -> bool:
	return dead


## Debug/test helper: dies immediately (emits died once, then frees itself).
func kill() -> void:
	if dead:
		return
	dead = true
	hp = 0
	health_changed.emit(hp, max_hp)
	died.emit(creature_id)
	queue_free()


func _draw() -> void:
	var radius: int = 8
	var body: Color = Color("e0513e")
	match role:
		"elite":
			radius = 12
			body = Color("53296e")
		"boss":
			radius = 28
			body = Color("8545a3") if active else Color("2d1640")
	draw_rect(Rect2(-radius, -radius / 2.0, radius * 2, radius), Color(0.05, 0.04, 0.08, 1.0))
	draw_rect(Rect2(-radius, -radius * 3, radius * 2, radius * 3), Color("1c1826"))
	draw_rect(Rect2(-radius + 1, -radius * 3 + 1, radius * 2 - 2, radius * 3 - 2), body)
	draw_rect(Rect2(-radius + 3, -radius * 3 + 3, 3, 3), Color("f4f1f8"))
