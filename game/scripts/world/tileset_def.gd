class_name TilesetDef
extends RefCounted
## A biome tileset descriptor (docs/specs/M1_INTERFACES.md 3.):
##   game/assets/tiles/<biome>/<biome>_tiles.json + <biome>_tiles.png (32x32 grid).
## "tiles": semantic -> list of [x, y] (equal variants, picked by a deterministic cell hash)
##          or 9-slice object {tl,t,tr,l,c,r,bl,b,br} (picked by the four side neighbours).
## Also builds the code-generated palette placeholder tileset used when the PNG/JSON is missing.
## Pure logic: atlas_for(map, x, y) -> atlas coordinate, no Node needed.

const PlaceholderTilePainter := preload("res://scripts/world/placeholder_tile_painter.gd")
const TILES_ROOT: String = "res://assets/tiles"
const TILE_SIZE: int = 32
const NONE: Vector2i = Vector2i(-1, -1)
const GROUND: String = "ground"
const SLICE_KEYS: PackedStringArray = ["tl", "t", "tr", "l", "c", "r", "bl", "b", "br"]
## Semantics that count as "the same" for the 9-slice neighbour rule
## (the door is part of the house wall, a bridge does not cut the water body).
const CONNECT_GROUPS: Dictionary = {
	"house": ["house", "house_door"],
	"water": ["water", "bridge"],
}

## Placeholder atlas layout (source generated in code, see create_placeholder()).
const PLACEHOLDER_LISTS: Dictionary = {
	"ground": [Vector2i(0, 0), Vector2i(1, 0), Vector2i(2, 0)],
	"ground_decor": [Vector2i(3, 0), Vector2i(4, 0)],
	"tree": [Vector2i(5, 0), Vector2i(6, 0)],
	"prop_obstacle": [Vector2i(7, 0), Vector2i(8, 0)],
	"house_door": [Vector2i(9, 0)],
	"bridge": [Vector2i(10, 0)],
}
## Column of the top-left piece of each 9-slice block (rows 1-3).
const PLACEHOLDER_SLICES: Dictionary = {"path": 0, "wall": 3, "water": 6, "house": 9}
## Fully transparent tile, used to put collision on blocking cells that have no tile (shrine).
const PLACEHOLDER_BLANK: Vector2i = Vector2i(11, 0)
const PLACEHOLDER_ATLAS_SIZE: Vector2i = Vector2i(12, 4)

var biome: String = ""
var tile_size: int = TILE_SIZE
## Absolute path of the atlas image (real tilesets).
var image_path: String = ""
## Generated atlas image (placeholder tilesets).
var image: Image = null
var is_placeholder: bool = false
## semantic -> Array[Vector2i] (variants) or Dictionary (slice key -> Vector2i).
var tiles: Dictionary = {}
var errors: PackedStringArray = PackedStringArray()


static func descriptor_path(biome_name: String, root: String = TILES_ROOT) -> String:
	return root.path_join(biome_name).path_join("%s_tiles.json" % biome_name)


## Loads the biome tileset, or returns null when the descriptor does not exist.
static func load_biome(biome_name: String, root: String = TILES_ROOT) -> TilesetDef:
	var path: String = descriptor_path(biome_name, root)
	if not FileAccess.file_exists(path):
		return null
	var def: TilesetDef = from_dict(JsonData.load_dict(path), path.get_base_dir(), biome_name)
	if not def.errors.is_empty():
		push_warning("TilesetDef: '%s': %s" % [biome_name, "; ".join(def.errors)])
	return def


## Parses a descriptor dictionary. Invalid entries are skipped and listed in `errors`.
static func from_dict(definition: Dictionary, base_dir: String, biome_name: String = "") -> TilesetDef:
	var def: TilesetDef = TilesetDef.new()
	def.biome = biome_name
	def.tile_size = int(definition.get("tile_size", TILE_SIZE))
	if def.tile_size != TILE_SIZE:
		def.errors.append("tile_size %d != %d" % [def.tile_size, TILE_SIZE])
	var image_name: String = str(definition.get("image", "%s_tiles.png" % biome_name))
	def.image_path = image_name if image_name.begins_with("res://") else base_dir.path_join(image_name)
	var raw_tiles: Variant = definition.get("tiles", {})
	if typeof(raw_tiles) != TYPE_DICTIONARY:
		def.errors.append("'tiles' must be an object")
		return def
	for key: Variant in (raw_tiles as Dictionary).keys():
		var semantic: String = str(key)
		var entry: Variant = raw_tiles[key]
		if typeof(entry) == TYPE_ARRAY:
			var variants: Array[Vector2i] = []
			for item: Variant in entry:
				var coords: Vector2i = _parse_coords(item)
				if coords == NONE:
					def.errors.append("'%s': invalid coordinate %s" % [semantic, str(item)])
				else:
					variants.append(coords)
			if not variants.is_empty():
				def.tiles[semantic] = variants
		elif typeof(entry) == TYPE_DICTIONARY:
			var slices: Dictionary = {}
			for slice_key: Variant in (entry as Dictionary).keys():
				var coords: Vector2i = _parse_coords(entry[slice_key])
				if SLICE_KEYS.has(str(slice_key)) and coords != NONE:
					slices[str(slice_key)] = coords
				else:
					def.errors.append("'%s': invalid 9-slice entry '%s'" % [semantic, str(slice_key)])
			if not slices.is_empty():
				def.tiles[semantic] = slices
		else:
			def.errors.append("'%s': must be a list or a 9-slice object" % semantic)
	return def


## Code-generated placeholder (no PNG): one flat palette colour family per semantic, biome-tinted
## ground, 9-slice pieces with a darker border on the open sides.
static func create_placeholder(biome_name: String) -> TilesetDef:
	var def: TilesetDef = TilesetDef.new()
	def.biome = biome_name
	def.is_placeholder = true
	for semantic: String in PLACEHOLDER_LISTS.keys():
		var variants: Array[Vector2i] = []
		for coords: Vector2i in PLACEHOLDER_LISTS[semantic]:
			variants.append(coords)
		def.tiles[semantic] = variants
	for semantic: String in PLACEHOLDER_SLICES.keys():
		var column: int = PLACEHOLDER_SLICES[semantic]
		var slices: Dictionary = {}
		for i: int in SLICE_KEYS.size():
			slices[SLICE_KEYS[i]] = Vector2i(column + i % 3, 1 + floori(i / 3.0))
		def.tiles[semantic] = slices
	def.image = PlaceholderTilePainter.paint(biome_name, PLACEHOLDER_LISTS, PLACEHOLDER_SLICES, PLACEHOLDER_ATLAS_SIZE)
	return def


func has_semantic(semantic: String) -> bool:
	return tiles.has(semantic)


func is_nine_slice(semantic: String) -> bool:
	return typeof(tiles.get(semantic)) == TYPE_DICTIONARY


## Every atlas coordinate referenced by the descriptor (unique).
func all_atlas_coords() -> Array[Vector2i]:
	var seen: Dictionary = {}
	var result: Array[Vector2i] = []
	for semantic: String in tiles.keys():
		var entry: Variant = tiles[semantic]
		var values: Array = entry if typeof(entry) == TYPE_ARRAY else (entry as Dictionary).values()
		for coords: Vector2i in values:
			if not seen.has(coords):
				seen[coords] = true
				result.append(coords)
	return result


## Removes coordinates outside an atlas of `grid` cells (e.g. the PNG is smaller than the JSON says).
func clamp_to_grid(grid: Vector2i) -> void:
	for semantic: String in tiles.keys():
		var entry: Variant = tiles[semantic]
		if typeof(entry) == TYPE_ARRAY:
			var kept: Array[Vector2i] = []
			for coords: Vector2i in entry:
				if _in_grid(coords, grid):
					kept.append(coords)
				else:
					errors.append("'%s': %s outside the %s atlas" % [semantic, coords, grid])
			if kept.is_empty():
				tiles.erase(semantic)
			else:
				tiles[semantic] = kept
		else:
			var slices: Dictionary = entry
			for key: String in slices.keys():
				if not _in_grid(slices[key], grid):
					errors.append("'%s.%s': %s outside the %s atlas" % [semantic, key, slices[key], grid])
					slices.erase(key)
			if slices.is_empty():
				tiles.erase(semantic)


## The object/world-layer tile at (x, y) of `map` (terrain under markers, ground excluded:
## the ground layer draws it). NONE when nothing is drawn or the semantic has no tile here.
func atlas_for(map: MapData, x: int, y: int) -> Vector2i:
	var cell: Vector2i = Vector2i(x, y)
	var semantic: String = map.terrain_semantic_at(cell)
	if semantic.is_empty() or semantic == GROUND:
		return NONE
	return atlas_for_semantic(map, cell, semantic)


## The ground-layer tile at (x, y): always the biome ground (variant by hash).
func ground_atlas_for(x: int, y: int) -> Vector2i:
	return variant_for(GROUND, x, y)


func atlas_for_semantic(map: MapData, cell: Vector2i, semantic: String) -> Vector2i:
	if not tiles.has(semantic):
		return NONE
	var entry: Variant = tiles[semantic]
	if typeof(entry) == TYPE_ARRAY:
		return variant_for(semantic, cell.x, cell.y)
	var slices: Dictionary = entry
	var key: String = slice_key(
		_connects(map, cell + Vector2i(0, -1), semantic),
		_connects(map, cell + Vector2i(0, 1), semantic),
		_connects(map, cell + Vector2i(-1, 0), semantic),
		_connects(map, cell + Vector2i(1, 0), semantic))
	if slices.has(key):
		return slices[key]
	if slices.has("c"):
		return slices["c"]
	return slices.values()[0]


## Deterministic variant of a list semantic for a cell (same map -> same picture every run).
func variant_for(semantic: String, x: int, y: int) -> Vector2i:
	var entry: Variant = tiles.get(semantic)
	if typeof(entry) != TYPE_ARRAY or (entry as Array).is_empty():
		return NONE
	var variants: Array = entry
	return variants[variant_hash(x, y, string_seed(semantic)) % variants.size()]


## 9-slice piece for the four side neighbours (true = same semantic group continues there).
static func slice_key(up: bool, down: bool, left: bool, right: bool) -> String:
	var vertical: String = "t" if not up else ("b" if not down else "")
	var horizontal: String = "l" if not left else ("r" if not right else "")
	if vertical.is_empty() and horizontal.is_empty():
		return "c"
	return vertical + horizontal


## Integer hash of a cell (non-negative, 32-bit), stable across runs and platforms.
static func variant_hash(x: int, y: int, salt: int = 0) -> int:
	var h: int = (x * 374761393 + y * 668265263 + salt * 2246822519) & 0xFFFFFFFF
	h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
	return (h ^ (h >> 16)) & 0x7FFFFFFF


static func string_seed(text: String) -> int:
	var h: int = 7
	for i: int in text.length():
		h = (h * 31 + text.unicode_at(i)) & 0xFFFFFFFF
	return h


func _connects(map: MapData, cell: Vector2i, semantic: String) -> bool:
	# The map border counts as "same", so no edge is drawn against the map boundary.
	if not map.in_bounds(cell):
		return true
	var other: String = map.terrain_semantic_at(cell)
	var group: Array = CONNECT_GROUPS.get(semantic, [semantic])
	return group.has(other)


static func _parse_coords(value: Variant) -> Vector2i:
	if typeof(value) == TYPE_ARRAY and (value as Array).size() == 2:
		var a: Array = value
		if (typeof(a[0]) == TYPE_FLOAT or typeof(a[0]) == TYPE_INT) \
				and (typeof(a[1]) == TYPE_FLOAT or typeof(a[1]) == TYPE_INT) and a[0] >= 0 and a[1] >= 0:
			return Vector2i(int(a[0]), int(a[1]))
	return NONE


static func _in_grid(coords: Vector2i, grid: Vector2i) -> bool:
	return coords.x >= 0 and coords.y >= 0 and coords.x < grid.x and coords.y < grid.y
