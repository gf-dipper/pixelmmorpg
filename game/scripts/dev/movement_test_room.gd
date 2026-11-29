extends Node2D
## Developer test room for movement (TASK-M1-P1). Not game content: real maps come from
## game/data/world/ via the level loader (later). Builds border walls and a few obstacles
## as StaticBody2D on the "world" physics layer, sizes in 32 px tiles.

const TILE: int = 32
const WALL_COLOR: Color = Color(0.45, 0.36, 0.3)
const WALL_EDGE_COLOR: Color = Color(0.22, 0.17, 0.14)
## Obstacles in tile coordinates (x, y, w, h).
const OBSTACLES: Array[Rect2i] = [
	Rect2i(6, 4, 2, 2),
	Rect2i(12, 9, 4, 1),
	Rect2i(20, 5, 1, 6),
	Rect2i(8, 13, 1, 1),
	Rect2i(23, 14, 3, 2),
]

@onready var floor_node: Node2D = $Floor
@onready var obstacles_root: Node2D = $Obstacles
@onready var player: Player = $Entities/Player


func _ready() -> void:
	var size: Vector2i = floor_node.get("size_in_tiles")
	for rect: Rect2i in _border_walls(size):
		_add_obstacle(rect)
	for rect: Rect2i in OBSTACLES:
		_add_obstacle(rect)
	player.set_camera_limits(Rect2i(Vector2i.ZERO, size * TILE))


func _border_walls(size: Vector2i) -> Array[Rect2i]:
	return [
		Rect2i(0, 0, size.x, 1),
		Rect2i(0, size.y - 1, size.x, 1),
		Rect2i(0, 1, 1, size.y - 2),
		Rect2i(size.x - 1, 1, 1, size.y - 2),
	]


func _add_obstacle(tiles: Rect2i) -> StaticBody2D:
	var pixels: Rect2i = Rect2i(tiles.position * TILE, tiles.size * TILE)
	var body: StaticBody2D = StaticBody2D.new()
	body.name = "Obstacle_%d_%d" % [tiles.position.x, tiles.position.y]
	body.collision_layer = PhysicsLayers.bit(PhysicsLayers.WORLD)
	body.collision_mask = 0
	body.position = Vector2(pixels.position)
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(pixels.size)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(pixels.size) / 2.0
	body.add_child(collision)
	var edge: ColorRect = ColorRect.new()
	edge.size = Vector2(pixels.size)
	edge.color = WALL_EDGE_COLOR
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(edge)
	var fill: ColorRect = ColorRect.new()
	fill.position = Vector2(1, 1)
	fill.size = Vector2(pixels.size - Vector2i(2, 2))
	fill.color = WALL_COLOR
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(fill)
	obstacles_root.add_child(body)
	return body
