class_name TilesetDef
extends RefCounted
## A biome tileset descriptor (docs/specs/M1_INTERFACES.md 3., docs/ART_BIBLE.md 7.1):
##   game/assets/tiles/<biome>/<biome>_tiles.json + <biome>_tiles.png (32x32 grid).
## "tiles": semantic -> list of [x, y] (equal variants, picked by a deterministic cell hash)
##          or 9-slice object {tl,t,tr,l,c,r,bl,b,br + optional extension keys} (picked by the neighbours).
## Optional: "connects_with" (semantic -> names that count as the same neighbour) and
##           "nine_slice_variants" (semantic -> key -> list of cells, hash-picked).
## The placement rule is identical to the reference implementation tools/art/envlib.py (nine_key) +
## tools/art/build_environment_review.py, which draws art/review/environment_review.png
## (verified cell by cell by test_tileset_reference.gd against fixtures generated from the reference).
## Also builds the code-generated palette placeholder tileset used when the PNG/JSON is missing.
## Pure logic: atlas_for(map, x, y) -> atlas coordinate, no Node needed.

const PlaceholderTilePainter := preload("res://scripts/world/placeholder_tile_painter.gd")
const TILES_ROOT: String = "res://assets/tiles"
const TILE_SIZE: int = 32
const NONE: Vector2i = Vector2i(-1, -1)
const GROUND: String = "ground"
## Semantics drawn by multi-tile props (PropPlacer, docs/specs/M1_SCALE_BPLUS.md 4.6): the tile layer shows the
## ground under them, atlas_for() returns NONE. Exception: a dense "tree" cell (forest wall, 2+ "T" side
## neighbours) keeps the dark 1-tile tree tile as its floor, so the wall reads closed between the tree props
## (Art Director, TASK-M1-A5); only the lone tree shows the ground.
const PROP_SEMANTICS: PackedStringArray = ["tree", "house", "house_door", "prop_obstacle"]
const TREE: String = "tree"
## The 9 contract keys (M1_INTERFACES 3.).
const SLICE_KEYS: PackedStringArray = ["tl", "t", "tr", "l", "c", "r", "bl", "b", "br"]
## Optional extension keys (ART_BIBLE 7.1): 1-wide strips, their ends, a lone tile, inner corners.
const EXTENSION_KEYS: PackedStringArray = ["v", "h", "v_t", "v_b", "h_l", "h_r", "single",
	"in_tl", "in_tr", "in_bl", "in_br"]
## Open sides (N=1, E=2, S=4, W=8; open = the neighbour is not the same family) -> key (envlib.KEY_OPEN).
const KEY_BY_OPEN_MASK: Dictionary = {
	0: "c", 1: "t", 4: "b", 8: "l", 2: "r",
	9: "tl", 3: "tr", 12: "bl", 6: "br",
	10: "v", 5: "h", 11: "v_t", 14: "v_b", 13: "h_l", 7: "h_r", 15: "single",
}
## Hash salts of the reference (build_environment_review.tile_hash): lists use 0, 9-slice variants 7.
const LIST_SALT: int = 0
const NINE_SLICE_VARIANT_SALT: int = 7
## Default "same neighbour" groups, used only when a descriptor has no "connects_with" (the placeholder
## and contract-only tilesets): the door is part of the house wall, a bridge does not cut the water body.
const DEFAULT_CONNECTS_WITH: Dictionary = {
	"house": ["house_door"],
	"house_door": ["house"],
	"water": ["bridge"],
	"path": ["bridge"],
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
## semantic -> Array[String]: other semantics that count as the same neighbour (the JSON "connects_with").
var connects_with: Dictionary = DEFAULT_CONNECTS_WITH.duplicate(true)
## semantic -> {slice key -> Array[Vector2i]} (the JSON "nine_slice_variants").
var nine_slice_variants: Dictionary = {}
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
				if is_slice_key(str(slice_key)) and coords != NONE:
					slices[str(slice_key)] = coords
				else:
					def.errors.append("'%s': invalid 9-slice entry '%s'" % [semantic, str(slice_key)])
			if not slices.is_empty():
				def.tiles[semantic] = slices
		else:
			def.errors.append("'%s': must be a list or a 9-slice object" % semantic)
	def._parse_connects_with(definition)
	def._parse_nine_slice_variants(definition)
	return def


## True for a contract or an extension 9-slice key.
static func is_slice_key(key: String) -> bool:
	return SLICE_KEYS.has(key) or EXTENSION_KEYS.has(key)


func _parse_connects_with(definition: Dictionary) -> void:
	if not definition.has("connects_with"):
		return  # contract-only descriptor: keep DEFAULT_CONNECTS_WITH
	connects_with = {}
	var raw: Variant = definition["connects_with"]
	if typeof(raw) != TYPE_DICTIONARY:
		errors.append("'connects_with' must be an object")
		return
	for key: Variant in (raw as Dictionary).keys():
		var names: Variant = raw[key]
		if typeof(names) != TYPE_ARRAY:
			errors.append("'connects_with.%s' must be a list" % str(key))
			continue
		var list: Array[String] = []
		for name: Variant in names:
			list.append(str(name))
		connects_with[str(key)] = list


func _parse_nine_slice_variants(definition: Dictionary) -> void:
	var raw: Variant = definition.get("nine_slice_variants", {})
	if typeof(raw) != TYPE_DICTIONARY:
		errors.append("'nine_slice_variants' must be an object")
		return
	for semantic_key: Variant in (raw as Dictionary).keys():
		var semantic: String = str(semantic_key)
		var per_key: Variant = raw[semantic_key]
		if typeof(per_key) != TYPE_DICTIONARY:
			errors.append("'nine_slice_variants.%s' must be an object" % semantic)
			continue
		var parsed: Dictionary = {}
		for slice_key: Variant in (per_key as Dictionary).keys():
			var cells: Array[Vector2i] = []
			var values: Variant = per_key[slice_key]
			if typeof(values) == TYPE_ARRAY:
				for item: Variant in values:
					var coords: Vector2i = _parse_coords(item)
					if coords != NONE:
						cells.append(coords)
			if is_slice_key(str(slice_key)) and not cells.is_empty() and cells.size() == (values as Array).size():
				parsed[str(slice_key)] = cells
			else:
				errors.append("'nine_slice_variants.%s.%s': invalid" % [semantic, str(slice_key)])
		if not parsed.is_empty():
			nine_slice_variants[semantic] = parsed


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
	for semantic: String in nine_slice_variants.keys():
		for cells: Array in (nine_slice_variants[semantic] as Dictionary).values():
			for coords: Vector2i in cells:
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
	for semantic: String in nine_slice_variants.keys():
		var per_key: Dictionary = nine_slice_variants[semantic]
		for key: String in per_key.keys():
			var kept_cells: Array[Vector2i] = []
			for coords: Vector2i in per_key[key]:
				if _in_grid(coords, grid):
					kept_cells.append(coords)
				else:
					errors.append("'%s' variant '%s': %s outside the %s atlas" % [semantic, key, coords, grid])
			if kept_cells.is_empty():
				per_key.erase(key)
			else:
				per_key[key] = kept_cells


## The object/world-layer tile at (x, y) of `map` (terrain under markers, ground excluded:
## the ground layer draws it). NONE when nothing is drawn or the semantic has no tile here.
## Prop cells (PROP_SEMANTICS: lone trees, houses, "o") are NONE too: the prop is a sprite, the ground shows
## below. Dense tree cells (forest wall) keep the tree tile as a dark floor.
func atlas_for(map: MapData, x: int, y: int) -> Vector2i:
	var cell: Vector2i = Vector2i(x, y)
	var semantic: String = map.terrain_semantic_at(cell)
	if semantic.is_empty() or semantic == GROUND:
		return NONE
	if PROP_SEMANTICS.has(semantic) and not (semantic == TREE and not PropPlacer.is_lone_tree(map, cell)):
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
	var key: String = neighbour_key(map, cell, semantic)
	return nine_slice_cell(semantic, key, cell.x, cell.y)


## The 9-slice key at `cell` from the 8 neighbours (envlib.nine_key). "Same" = same semantic or listed
## in connects_with[semantic]; a neighbour outside the map counts as same.
func neighbour_key(map: MapData, cell: Vector2i, semantic: String) -> String:
	return nine_key(
		_connects(map, cell + Vector2i(0, -1), semantic),
		_connects(map, cell + Vector2i(1, 0), semantic),
		_connects(map, cell + Vector2i(0, 1), semantic),
		_connects(map, cell + Vector2i(-1, 0), semantic),
		_connects(map, cell + Vector2i(-1, -1), semantic),
		_connects(map, cell + Vector2i(1, -1), semantic),
		_connects(map, cell + Vector2i(-1, 1), semantic),
		_connects(map, cell + Vector2i(1, 1), semantic))


## The atlas cell of a 9-slice semantic for `key`, with the fallbacks (resolved_slice_key) and the
## optional nine_slice_variants (hash-picked, salt NINE_SLICE_VARIANT_SALT, as the reference).
func nine_slice_cell(semantic: String, key: String, x: int, y: int) -> Vector2i:
	var slices: Dictionary = tiles.get(semantic, {})
	if slices.is_empty():
		return NONE
	var resolved: String = resolved_slice_key(slices, key)
	if resolved.is_empty():
		return slices.values()[0]
	var options: Array = (nine_slice_variants.get(semantic, {}) as Dictionary).get(resolved, [])
	if options.is_empty():
		return slices[resolved]
	return options[variant_hash(x, y, NINE_SLICE_VARIANT_SALT) % options.size()]


## Fallback chain for a missing key: extension key -> contract base key (base_slice_key) -> "c".
## Returns "" when even "c" is missing. Inner corners and "c" have the base key "c", so with the
## M1 sheets this is identical to the reference (resolve_key: missing -> "c").
static func resolved_slice_key(slices: Dictionary, key: String) -> String:
	if slices.has(key):
		return key
	if EXTENSION_KEYS.has(key):
		var base: String = base_slice_key(key)
		if slices.has(base):
			return base
	if slices.has("c"):
		return "c"
	return ""


## The contract key (9 keys) a contract-only engine would choose for the same open sides.
static func base_slice_key(key: String) -> String:
	if SLICE_KEYS.has(key):
		return key
	if key.begins_with("in_"):
		return "c"
	var mask: int = -1
	for open_mask: int in KEY_BY_OPEN_MASK.keys():
		if KEY_BY_OPEN_MASK[open_mask] == key:
			mask = open_mask
	if mask < 0:
		return "c"
	return slice_key((mask & 1) == 0, (mask & 4) == 0, (mask & 8) == 0, (mask & 2) == 0)


## Deterministic variant of a list semantic for a cell (same map -> same picture every run).
## Same hash as the reference (salt 0 for every list), so the game matches the review sheet.
func variant_for(semantic: String, x: int, y: int) -> Vector2i:
	var entry: Variant = tiles.get(semantic)
	if typeof(entry) != TYPE_ARRAY or (entry as Array).is_empty():
		return NONE
	var variants: Array = entry
	return variants[variant_hash(x, y, LIST_SALT) % variants.size()]


## envlib.nine_key: the key for the 8 neighbours (true = the same family continues there).
## Open sides -> KEY_BY_OPEN_MASK; with no open side and exactly one open diagonal -> inner corner.
static func nine_key(north: bool, east: bool, south: bool, west: bool,
		north_west: bool = true, north_east: bool = true, south_west: bool = true, south_east: bool = true) -> String:
	var mask: int = (0 if north else 1) | (0 if east else 2) | (0 if south else 4) | (0 if west else 8)
	var key: String = KEY_BY_OPEN_MASK[mask]
	if key != "c":
		return key
	var open_diagonals: PackedStringArray = PackedStringArray()
	if not north_west:
		open_diagonals.append("in_tl")
	if not north_east:
		open_diagonals.append("in_tr")
	if not south_west:
		open_diagonals.append("in_bl")
	if not south_east:
		open_diagonals.append("in_br")
	return open_diagonals[0] if open_diagonals.size() == 1 else "c"


## Contract-only 9-slice key for the four side neighbours (true = same semantic group continues there).
## Used as the fallback for a missing extension key.
static func slice_key(up: bool, down: bool, left: bool, right: bool) -> String:
	var vertical: String = "t" if not up else ("b" if not down else "")
	var horizontal: String = "l" if not left else ("r" if not right else "")
	if vertical.is_empty() and horizontal.is_empty():
		return "c"
	return vertical + horizontal


## Integer hash of a cell (non-negative, 31-bit), stable across runs and platforms. Identical to the
## reference tools/art/build_environment_review.py tile_hash (Python ints; no overflow for map-sized x/y).
static func variant_hash(x: int, y: int, salt: int = 0) -> int:
	var h: int = (x * 73856093) ^ (y * 19349663) ^ (salt * 83492791)
	return (h ^ (h >> 13)) & 0x7FFFFFFF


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
	return other == semantic or (connects_with.get(semantic, []) as Array).has(other)


static func _parse_coords(value: Variant) -> Vector2i:
	if typeof(value) == TYPE_ARRAY and (value as Array).size() == 2:
		var a: Array = value
		if (typeof(a[0]) == TYPE_FLOAT or typeof(a[0]) == TYPE_INT) \
				and (typeof(a[1]) == TYPE_FLOAT or typeof(a[1]) == TYPE_INT) and a[0] >= 0 and a[1] >= 0:
			return Vector2i(int(a[0]), int(a[1]))
	return NONE


static func _in_grid(coords: Vector2i, grid: Vector2i) -> bool:
	return coords.x >= 0 and coords.y >= 0 and coords.x < grid.x and coords.y < grid.y
