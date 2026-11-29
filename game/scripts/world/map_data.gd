class_name MapData
extends RefCounted
## One location map: the ASCII grid (game/data/world/maps/<id>.txt) plus the shared legend
## (game/data/world/legend.json). Pure data, no Node: loading, size validation, glyph queries,
## walkability, zones (4-connected groups of the same glyph), BFS reachability and arrival points.
##
## Coordinates: cell (x, y) = column, row, 0-based (legend.json "coordinate_system"). 1 tile = 32 px.

const TILE_SIZE: int = 32
const NO_CELL: Vector2i = Vector2i(-1, -1)
const PATH_GLYPH: String = "="
const GROUND_GLYPH: String = "."
const PLAYER_SPAWN_GLYPH: String = "P"
## Glyphs drawn on the terrain underneath them (legend.json "markers" + the shrine "S").
## Rule = the reference tools/art/build_environment_review.py resolve_underlying (ART_BIBLE 7.1), see
## terrain_glyph_at.
const TERRAIN_MARKERS: String = "PELBN<>WS"
const SHRINE_GLYPH: String = "S"
## Raw glyphs that count as path for the marker rule (path, player start, bridge).
const PATH_LIKE_GLYPHS: String = "=Pb"
## Glyphs that are transition / event zones (a player must not be placed on them on arrival).
const TRIGGER_GLYPHS: String = "<>W"
const NEIGHBOURS: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]

var location_id: String = ""
var width: int = 0
var height: int = 0
var rows: PackedStringArray = PackedStringArray()
## glyph -> semantic name (legend "tiles").
var semantics: Dictionary = {}
## glyph -> true for walkable glyphs (legend "walkable").
var walkable_glyphs: Dictionary = {}
var errors: PackedStringArray = PackedStringArray()


## Parses a map text. `expected_size` (tiles) is validated when non-zero (locations.json size_tiles).
static func from_text(text: String, legend: Dictionary, expected_size: Vector2i = Vector2i.ZERO,
		id: String = "") -> MapData:
	var map: MapData = MapData.new()
	map.location_id = id
	map._read_legend(legend)
	var lines: PackedStringArray = text.replace("\r", "").split("\n")
	while not lines.is_empty() and lines[lines.size() - 1].strip_edges().is_empty():
		lines.remove_at(lines.size() - 1)
	map.rows = lines
	map.height = lines.size()
	map.width = lines[0].length() if map.height > 0 else 0
	if map.height == 0:
		map.errors.append("map is empty")
	for y: int in map.height:
		var row: String = lines[y]
		if row.length() != map.width:
			map.errors.append("row %d has %d columns, expected %d" % [y, row.length(), map.width])
		for x: int in row.length():
			var glyph: String = row[x]
			if not map.semantics.has(glyph):
				map.errors.append("unknown glyph '%s' at (%d, %d)" % [glyph, x, y])
	if expected_size != Vector2i.ZERO and map.size() != expected_size:
		map.errors.append("map size %s does not match size_tiles %s" % [map.size(), expected_size])
	return map


static func load_file(path: String, legend: Dictionary, expected_size: Vector2i = Vector2i.ZERO,
		id: String = "") -> MapData:
	if not FileAccess.file_exists(path):
		var missing: MapData = MapData.new()
		missing.location_id = id
		missing._read_legend(legend)
		missing.errors.append("map file not found: %s" % path)
		return missing
	return from_text(FileAccess.get_file_as_string(path), legend, expected_size, id)


## Loads the map of a locations.json entry (map_file + size_tiles validation).
static func for_location(location: Dictionary, legend: Dictionary) -> MapData:
	var size_raw: Variant = location.get("size_tiles", [])
	var expected: Vector2i = Vector2i.ZERO
	if typeof(size_raw) == TYPE_ARRAY and (size_raw as Array).size() == 2:
		expected = Vector2i(int(size_raw[0]), int(size_raw[1]))
	return load_file(str(location.get("map_file", "")), legend, expected, str(location.get("id", "")))


func is_valid() -> bool:
	return errors.is_empty()


func size() -> Vector2i:
	return Vector2i(width, height)


func pixel_size() -> Vector2i:
	return size() * TILE_SIZE


func in_bounds(cell: Vector2i) -> bool:
	return cell.x >= 0 and cell.y >= 0 and cell.x < width and cell.y < height \
		and cell.x < rows[cell.y].length()


## The raw glyph, "" outside the map.
func glyph_at(cell: Vector2i) -> String:
	if not in_bounds(cell):
		return ""
	return rows[cell.y][cell.x]


func semantic_at(cell: Vector2i) -> String:
	return str(semantics.get(glyph_at(cell), ""))


func is_walkable(cell: Vector2i) -> bool:
	return walkable_glyphs.has(glyph_at(cell))


func is_trigger(cell: Vector2i) -> bool:
	var glyph: String = glyph_at(cell)
	return not glyph.is_empty() and TRIGGER_GLYPHS.contains(glyph)


## The terrain glyph drawn at `cell`: markers (and the shrine) are replaced by the tile underneath
## them, exactly as the reference review mock (ART_BIBLE 7.1), so the game matches the review sheet:
## - P -> path;
## - any other marker / S -> path when at least 2 side neighbours are path-like ("=", "P", "b"),
##   or it is on the map edge with at least 1 path-like neighbour, or it is S with 1 path-like neighbour;
## - otherwise ground.
## (legend.json says E/L/B stand on ground; on the M1 maps none of them has 2 path neighbours, and the
## reference rule is the one the art was reviewed with.)
func terrain_glyph_at(cell: Vector2i) -> String:
	var glyph: String = glyph_at(cell)
	if glyph.is_empty() or not TERRAIN_MARKERS.contains(glyph):
		return glyph
	if glyph == PLAYER_SPAWN_GLYPH:
		return PATH_GLYPH
	var path_neighbours: int = 0
	for offset: Vector2i in NEIGHBOURS:
		var other: String = glyph_at(cell + offset)
		if not other.is_empty() and PATH_LIKE_GLYPHS.contains(other):
			path_neighbours += 1
	var on_edge: bool = cell.x == 0 or cell.y == 0 or cell.x == width - 1 or cell.y == height - 1
	if path_neighbours >= 2 or (on_edge and path_neighbours >= 1) \
			or (glyph == SHRINE_GLYPH and path_neighbours >= 1):
		return PATH_GLYPH
	return GROUND_GLYPH


func terrain_semantic_at(cell: Vector2i) -> String:
	return str(semantics.get(terrain_glyph_at(cell), ""))


## Every cell with `glyph`, row-major.
func find_glyph(glyph: String) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y: int in height:
		var row: String = rows[y]
		var from: int = row.find(glyph)
		while from != -1:
			cells.append(Vector2i(from, y))
			from = row.find(glyph, from + 1)
	return cells


func first_glyph(glyph: String) -> Vector2i:
	var cells: Array[Vector2i] = find_glyph(glyph)
	return cells[0] if not cells.is_empty() else NO_CELL


## 4-connected groups of adjacent `glyph` cells. Each zone is an Array of Vector2i, row-major;
## zones are ordered by their first cell (row-major).
func zones(glyph: String) -> Array:
	var result: Array = []
	var seen: Dictionary = {}
	for start: Vector2i in find_glyph(glyph):
		if seen.has(start):
			continue
		var zone: Array[Vector2i] = []
		var queue: Array[Vector2i] = [start]
		seen[start] = true
		while not queue.is_empty():
			var cell: Vector2i = queue.pop_front()
			zone.append(cell)
			for offset: Vector2i in NEIGHBOURS:
				var next: Vector2i = cell + offset
				if not seen.has(next) and glyph_at(next) == glyph:
					seen[next] = true
					queue.append(next)
		zone.sort_custom(_row_major_less)
		result.append(zone)
	return result


## Breadth-first search over walkable cells. Returns cell -> distance (in steps).
func reachable_from(start: Vector2i) -> Dictionary:
	var dist: Dictionary = {}
	if not is_walkable(start):
		return dist
	dist[start] = 0
	var queue: Array[Vector2i] = [start]
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		for offset: Vector2i in NEIGHBOURS:
			var next: Vector2i = cell + offset
			if not dist.has(next) and is_walkable(next):
				dist[next] = int(dist[cell]) + 1
				queue.append(next)
	return dist


## Where a player arrives through the zone of `glyph` (locations.json "arrive_via"):
## "P" -> the P cell itself; otherwise the first walkable, non-trigger cell next to the zone
## (preferring the middle of the zone and the side facing the map centre).
## Returns {"cell": Vector2i, "facing": Vector2i} (facing = step from the zone into the map);
## cell = NO_CELL if the glyph does not exist.
func arrival(glyph: String) -> Dictionary:
	if glyph == PLAYER_SPAWN_GLYPH:
		return {"cell": first_glyph(glyph), "facing": Vector2i(0, 1)}
	var all_zones: Array = zones(glyph)
	if all_zones.is_empty():
		return {"cell": NO_CELL, "facing": Vector2i(0, 1)}
	var zone: Array = all_zones[0]
	# Middle tile first, then the others outwards from the middle.
	var order: Array[Vector2i] = []
	var mid: int = zone.size() >> 1
	order.append(zone[mid])
	for step: int in range(1, zone.size()):
		if mid + step < zone.size():
			order.append(zone[mid + step])
		if mid - step >= 0:
			order.append(zone[mid - step])
	var centre: Vector2 = Vector2(width, height) / 2.0
	for cell: Vector2i in order:
		var best: Vector2i = NO_CELL
		var best_dist: float = INF
		for offset: Vector2i in NEIGHBOURS:
			var next: Vector2i = cell + offset
			if not is_walkable(next) or is_trigger(next):
				continue
			var d: float = (Vector2(next) + Vector2(0.5, 0.5)).distance_to(centre)
			if d < best_dist:
				best_dist = d
				best = next
		if best != NO_CELL:
			return {"cell": best, "facing": best - cell}
	# Fallback: nearest walkable non-trigger cell by BFS from the zone.
	var dist: Dictionary = reachable_from(zone[0])
	var fallback: Vector2i = NO_CELL
	var fallback_dist: int = 1 << 30
	for cell: Vector2i in dist.keys():
		if not is_trigger(cell) and int(dist[cell]) < fallback_dist:
			fallback_dist = int(dist[cell])
			fallback = cell
	return {"cell": fallback, "facing": Vector2i(0, 1)}


## Outward direction of the exit zone(s) of `glyph` (BUG-0006): the map border its cells lie on
## (last row -> DOWN, row 0 -> UP, column 0 -> LEFT, last column -> RIGHT; the side with the most
## cells wins). Direction4.Dir.NONE if the glyph does not exist, is not on the border or the sides
## tie (callers then accept any deliberate movement, the pre-BUG-0006 behaviour).
func exit_direction(glyph: String) -> Direction4.Dir:
	var cells: Array[Vector2i] = find_glyph(glyph)
	if cells.is_empty():
		return Direction4.Dir.NONE
	var counts: Dictionary = {
		Direction4.Dir.DOWN: 0, Direction4.Dir.UP: 0, Direction4.Dir.LEFT: 0, Direction4.Dir.RIGHT: 0,
	}
	for cell: Vector2i in cells:
		if cell.y == height - 1:
			counts[Direction4.Dir.DOWN] += 1
		if cell.y == 0:
			counts[Direction4.Dir.UP] += 1
		if cell.x == 0:
			counts[Direction4.Dir.LEFT] += 1
		if cell.x == width - 1:
			counts[Direction4.Dir.RIGHT] += 1
	var best: Direction4.Dir = Direction4.Dir.NONE
	var best_count: int = 0
	var tie: bool = false
	for dir: Direction4.Dir in Direction4.ALL:
		var count: int = int(counts[dir])
		if count > best_count:
			best = dir
			best_count = count
			tie = false
		elif count == best_count and count > 0:
			tie = true
	return Direction4.Dir.NONE if tie else best


## Top-left pixel of a cell.
static func cell_to_pixel(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE_SIZE)


static func cell_center(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE_SIZE) + Vector2(TILE_SIZE, TILE_SIZE) / 2.0


## Feet position for a character standing on `cell` (Node origin = feet, ART_BIBLE 6.):
## horizontally centred, 8 px above the bottom edge so the 14x8 feet collider stays inside the tile.
static func cell_feet(cell: Vector2i) -> Vector2:
	return Vector2(cell * TILE_SIZE) + Vector2(TILE_SIZE >> 1, TILE_SIZE - 8)


static func pixel_to_cell(pixel: Vector2) -> Vector2i:
	return Vector2i(floori(pixel.x / TILE_SIZE), floori(pixel.y / TILE_SIZE))


## Merges cells into horizontal runs per row (tile-unit rectangles) for compact trigger shapes.
static func row_runs(cells: Array) -> Array[Rect2i]:
	var sorted: Array[Vector2i] = []
	for cell: Vector2i in cells:
		sorted.append(cell)
	sorted.sort_custom(_row_major_less)
	var runs: Array[Rect2i] = []
	for cell: Vector2i in sorted:
		if not runs.is_empty():
			var last: Rect2i = runs[runs.size() - 1]
			if last.position.y == cell.y and last.end.x == cell.x:
				last.size.x += 1
				runs[runs.size() - 1] = last
				continue
		runs.append(Rect2i(cell, Vector2i.ONE))
	return runs


static func _row_major_less(a: Vector2i, b: Vector2i) -> bool:
	return a.y < b.y or (a.y == b.y and a.x < b.x)


func _read_legend(legend: Dictionary) -> void:
	var tiles: Variant = legend.get("tiles", {})
	if typeof(tiles) == TYPE_DICTIONARY:
		for glyph: Variant in (tiles as Dictionary).keys():
			semantics[str(glyph)] = str(tiles[glyph])
	else:
		errors.append("legend has no 'tiles' object")
	var walkable: Variant = legend.get("walkable", [])
	if typeof(walkable) == TYPE_ARRAY:
		for glyph: Variant in walkable:
			walkable_glyphs[str(glyph)] = true
