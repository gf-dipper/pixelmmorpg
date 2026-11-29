extends Node2D
## Victory portal ("W" zone, the sanctum's lantern altar). Inactive until the boss dies
## (GameFlow calls set_active). Frame 0 = inactive, frame 1 = active.
## New format (game/assets/props/victory_portal/victory_portal.json, frames: 2): one sprite for the whole W block,
## the Node origin is the block's pivot (bottom edge, middle) and it y-sorts with the characters.
## Legacy fallback (the 64x32 victory_portal.png): one 32x32 sprite per W cell.
## The trigger Area2D is created by the Location; GameFlow ignores it while inactive. No collision (walkable).

signal activated()

var active: bool = false
var cells: Array[Vector2i] = []

var _sprites: Array[Sprite2D] = []


## Builds from a PropPlacer "portal" placement.
func setup_placement(placement: Dictionary) -> void:
	var def: PropDef = placement["def"]
	position = placement["pivot_px"]
	if bool(placement.get("placeholder", false)):
		set_meta("placeholder", true)
	var zone: Array = placement.get("cells", [])
	if def.is_legacy:
		var texture: Texture2D = def.texture(0)
		for cell: Vector2i in zone:
			var sprite: Sprite2D = _add_sprite(texture, def.frames)
			sprite.position = MapData.cell_to_pixel(cell) - position
			cells.append(cell)
		_refresh()
		return
	for cell: Vector2i in zone:
		cells.append(cell)
	var sprite: Sprite2D = WorldProps.make_sprite(def, int(placement.get("variant", 0)), placement)
	add_child(sprite)
	_sprites.append(sprite)
	_refresh()


## Legacy API: one `texture` (2 frames side by side) sprite per cell, positioned at the cell's top-left.
func setup(zone_cells: Array, texture: Texture2D) -> void:
	for cell: Vector2i in zone_cells:
		cells.append(cell)
		var sprite: Sprite2D = _add_sprite(texture, 2)
		sprite.position = MapData.cell_to_pixel(cell) - position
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


func sprites() -> Array[Sprite2D]:
	return _sprites


func _add_sprite(texture: Texture2D, frame_count: int) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = texture
	sprite.centered = false
	sprite.hframes = maxi(1, frame_count)
	add_child(sprite)
	_sprites.append(sprite)
	return sprite


func _refresh() -> void:
	for sprite: Sprite2D in _sprites:
		sprite.frame = mini(1 if active else 0, sprite.hframes - 1)
