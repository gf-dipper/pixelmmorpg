extends Node2D
## Victory portal ("W" zone, the sanctum's lantern altar). Inactive until the boss dies
## (GameFlow calls set_active). One 32x32 frame per W cell: frame 0 = inactive, frame 1 = active.
## The trigger Area2D is created by the Location; GameFlow ignores it while inactive.

signal activated()

var active: bool = false
var cells: Array[Vector2i] = []

var _sprites: Array[Sprite2D] = []


func setup(zone_cells: Array, texture: Texture2D) -> void:
	for cell: Vector2i in zone_cells:
		cells.append(cell)
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = texture
		sprite.centered = false
		sprite.hframes = 2
		sprite.position = MapData.cell_to_pixel(cell)
		add_child(sprite)
		_sprites.append(sprite)
	_refresh()


func set_active(value: bool) -> void:
	if value == active:
		return
	active = value
	_refresh()
	if active:
		activated.emit()


func is_active() -> bool:
	return active


func _refresh() -> void:
	for sprite: Sprite2D in _sprites:
		sprite.frame = 1 if active else 0
