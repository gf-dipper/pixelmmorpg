extends Node2D
## Developer-only floor: a flat color with 32x32 grid lines, drawn in code (no PNG asset).

@export var size_in_tiles: Vector2i = Vector2i(30, 20)
@export var tile_size: int = 32
@export var floor_color: Color = Color(0.16, 0.2, 0.18)
@export var line_color: Color = Color(0.26, 0.32, 0.28)
@export var major_line_color: Color = Color(0.36, 0.44, 0.38)
## Every Nth line is drawn with major_line_color.
@export var major_every: int = 5


func get_pixel_rect() -> Rect2i:
	return Rect2i(Vector2i.ZERO, size_in_tiles * tile_size)


func _draw() -> void:
	var area: Rect2i = get_pixel_rect()
	draw_rect(Rect2(area), floor_color, true)
	# 1 px lines as filled rects: crisp at any integer scale, no antialiasing.
	for x: int in range(0, size_in_tiles.x + 1):
		var color: Color = major_line_color if x % major_every == 0 else line_color
		draw_rect(Rect2(x * tile_size, 0, 1, area.size.y), color, true)
	for y: int in range(0, size_in_tiles.y + 1):
		var color: Color = major_line_color if y % major_every == 0 else line_color
		draw_rect(Rect2(0, y * tile_size, area.size.x, 1), color, true)
