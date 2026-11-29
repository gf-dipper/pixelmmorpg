extends "res://tests/framework/test_case.gd"
## TilesetDef: descriptor parsing (contract 3.), 9-slice neighbour rule, deterministic variants,
## placeholder atlas.

const SLICE: Dictionary = {"tl": [0, 1], "t": [1, 1], "tr": [2, 1], "l": [0, 2], "c": [1, 2], "r": [2, 2],
	"bl": [0, 3], "b": [1, 3], "br": [2, 3]}

var _legend: Dictionary = {}


func before_each() -> void:
	_legend = JsonData.load_dict("res://data/world/legend.json")


func _def() -> TilesetDef:
	return TilesetDef.from_dict({
		"tile_size": 32,
		"image": "village_tiles.png",
		"tiles": {
			"ground": [[0, 0], [1, 0], [2, 0]],
			"ground_decor": [[3, 0], [4, 0]],
			"path": SLICE,
			"house": {"t": [5, 1], "c": [6, 2], "b": [5, 3], "br": [6, 3]},
			"house_door": [[7, 1]],
			"tree": [[5, 0], [6, 0]],
		},
	}, "res://assets/tiles/village", "village")


func test_parses_lists_and_nine_slices() -> void:
	var def: TilesetDef = _def()
	assert_true(def.errors.is_empty(), "no errors: %s" % "; ".join(def.errors))
	assert_eq(def.image_path, "res://assets/tiles/village/village_tiles.png", "image next to the JSON")
	assert_false(def.is_nine_slice("ground"), "ground is a list")
	assert_true(def.is_nine_slice("path"), "path is a 9-slice")
	assert_false(def.has_semantic("water"), "water not provided")
	assert_eq(def.all_atlas_coords().size(), 3 + 2 + 9 + 4 + 1 + 2, "unique coords")


func test_invalid_entries_are_reported_not_fatal() -> void:
	var def: TilesetDef = TilesetDef.from_dict({"tiles": {
		"ground": [[0, 0], "x"], "wall": {"...9-slice...": []}, "water": 5}}, "res://x", "crypt")
	assert_eq(def.errors.size(), 3, "three problems reported")
	assert_true(def.has_semantic("ground"), "valid part kept")
	assert_false(def.has_semantic("wall"), "empty 9-slice dropped")


func test_slice_key_for_every_neighbour_combination() -> void:
	assert_eq(TilesetDef.slice_key(true, true, true, true), "c", "surrounded")
	assert_eq(TilesetDef.slice_key(false, true, false, true), "tl", "top-left corner")
	assert_eq(TilesetDef.slice_key(false, true, true, true), "t", "top edge")
	assert_eq(TilesetDef.slice_key(false, true, true, false), "tr", "top-right")
	assert_eq(TilesetDef.slice_key(true, true, false, true), "l", "left")
	assert_eq(TilesetDef.slice_key(true, true, true, false), "r", "right")
	assert_eq(TilesetDef.slice_key(true, false, false, true), "bl", "bottom-left")
	assert_eq(TilesetDef.slice_key(true, false, true, true), "b", "bottom")
	assert_eq(TilesetDef.slice_key(true, false, true, false), "br", "bottom-right")


func test_nine_slice_atlas_on_a_path_block() -> void:
	var map: MapData = MapData.from_text(".....\n.===.\n.===.\n.===.\n.....", _legend)
	var def: TilesetDef = _def()
	assert_eq(def.atlas_for(map, 1, 1), Vector2i(0, 1), "tl")
	assert_eq(def.atlas_for(map, 2, 1), Vector2i(1, 1), "t")
	assert_eq(def.atlas_for(map, 3, 1), Vector2i(2, 1), "tr")
	assert_eq(def.atlas_for(map, 1, 2), Vector2i(0, 2), "l")
	assert_eq(def.atlas_for(map, 2, 2), Vector2i(1, 2), "c")
	assert_eq(def.atlas_for(map, 3, 2), Vector2i(2, 2), "r")
	assert_eq(def.atlas_for(map, 1, 3), Vector2i(0, 3), "bl")
	assert_eq(def.atlas_for(map, 2, 3), Vector2i(1, 3), "b")
	assert_eq(def.atlas_for(map, 3, 3), Vector2i(2, 3), "br")
	assert_eq(def.atlas_for(map, 0, 0), TilesetDef.NONE, "ground is drawn by the ground layer")


func test_markers_on_the_path_continue_the_path() -> void:
	var map: MapData = MapData.from_text(".....\n=====\n==P==\n=====\n.....", _legend)
	var def: TilesetDef = _def()
	assert_eq(def.atlas_for(map, 2, 2), Vector2i(1, 2), "P cell is path centre")
	assert_eq(def.atlas_for(map, 2, 1), Vector2i(1, 1), "path above P is a top edge, not cut by P")


func test_missing_slice_key_falls_back_to_centre_and_door_joins_house() -> void:
	var map: MapData = MapData.from_text(".....\n.HHH.\n.HDH.\n.....", _legend)
	var def: TilesetDef = _def()
	assert_eq(_house_slice(def, map, 2, 1), Vector2i(5, 1), "roof top edge")
	assert_eq(_house_slice(def, map, 1, 1), Vector2i(6, 2), "missing 'tl' -> 'c'")
	assert_eq(_house_slice(def, map, 2, 2), Vector2i(7, 1), "door has its own tile")
	# The door counts as house: the wall left of it is a bottom edge "b", not a corner "br".
	var wide: MapData = MapData.from_text(".......\n.HHHHH.\n.HHDHH.\n.......", _legend)
	assert_eq(_house_slice(def, wide, 2, 2), Vector2i(5, 3), "door does not cut the house wall")
	# B+ (M1_SCALE_BPLUS 4.6): houses, doors, trees and "o" are props, the tile layer draws ground there.
	var props: MapData = MapData.from_text(".THDo.", _legend)
	for x: int in range(1, 5):
		assert_eq(def.atlas_for(props, x, 0), TilesetDef.NONE, "prop cell %d has no world tile" % x)


## The house 9-slice piece (still resolvable for a tile-kit, though atlas_for() leaves prop cells to the props).
static func _house_slice(def: TilesetDef, map: MapData, x: int, y: int) -> Vector2i:
	var cell: Vector2i = Vector2i(x, y)
	return def.atlas_for_semantic(map, cell, map.terrain_semantic_at(cell))


func test_map_border_counts_as_connected() -> void:
	var map: MapData = MapData.from_text("===\n===", _legend)
	assert_eq(_def().atlas_for(map, 1, 0), Vector2i(1, 2), "top row at the map border is centre")


func test_variants_are_deterministic_and_varied() -> void:
	var def: TilesetDef = _def()
	var seen: Dictionary = {}
	for y: int in 20:
		for x: int in 20:
			var a: Vector2i = def.ground_atlas_for(x, y)
			assert_eq(def.ground_atlas_for(x, y), a, "same cell same variant")
			seen[a] = true
	assert_eq(seen.size(), 3, "all three ground variants used")
	assert_eq(TilesetDef.variant_hash(3, 7, 11), TilesetDef.variant_hash(3, 7, 11), "hash stable")
	assert_true(TilesetDef.variant_hash(3, 7) != TilesetDef.variant_hash(7, 3), "hash not symmetric")
	assert_true(TilesetDef.variant_hash(-5, -9) >= 0, "non-negative for negative cells")


func test_clamp_to_grid_drops_out_of_range_coords() -> void:
	var def: TilesetDef = _def()
	def.clamp_to_grid(Vector2i(6, 4))
	assert_false(def.has_semantic("house_door"), "door at x=7 dropped")
	assert_eq((def.tiles["tree"] as Array).size(), 1, "tree variant at x=6 dropped, x=5 kept")
	assert_false((def.tiles["house"] as Dictionary).has("c"), "house c at x=6 dropped")


func test_placeholder_covers_every_drawable_semantic() -> void:
	var def: TilesetDef = TilesetDef.create_placeholder("crypt")
	assert_true(def.is_placeholder, "placeholder flag")
	assert_not_null(def.image, "generated image")
	assert_eq(def.image.get_size(), TilesetDef.PLACEHOLDER_ATLAS_SIZE * 32, "atlas size")
	for semantic: String in ["ground", "ground_decor", "path", "wall", "tree", "house", "house_door", "water",
			"bridge", "prop_obstacle"]:
		assert_true(def.has_semantic(semantic), "placeholder has %s" % semantic)
	var ground_color: Color = def.image.get_pixel(0, 0)
	assert_eq(def.image.get_pixel(TilesetDef.PLACEHOLDER_BLANK.x * 32 + 5, 5).a, 0.0, "blank tile transparent")
	var village: TilesetDef = TilesetDef.create_placeholder("village")
	assert_true(village.image.get_pixel(0, 0) != ground_color, "ground tinted per biome")


func test_missing_biome_descriptor_returns_null() -> void:
	assert_eq(TilesetDef.load_biome("no_such_biome"), null, "missing -> null")


# --- Extension keys, connects_with, nine_slice_variants (ART_BIBLE 7.1, reference: tools/art/envlib.py) ---

const EXT_KEYS: Array[String] = ["tl", "t", "tr", "l", "c", "r", "bl", "b", "br",
	"v", "h", "v_t", "v_b", "h_l", "h_r", "single", "in_tl", "in_tr", "in_bl", "in_br"]


## A path 9-slice where every key (contract + extension) has its own cell: column = index in EXT_KEYS.
func _ext_def(extra: Dictionary = {}) -> TilesetDef:
	var path: Dictionary = {}
	for i: int in EXT_KEYS.size():
		path[EXT_KEYS[i]] = [i, 1]
	var descriptor: Dictionary = {"tile_size": 32, "image": "x.png", "tiles": {
		"ground": [[0, 0]], "path": path, "water": {"c": [0, 2], "t": [1, 2]}, "bridge": {"c": [0, 3], "h": [1, 3]},
		"house": {"c": [0, 4], "b": [1, 4], "bl": [2, 4], "br": [3, 4]},
		"house_door": {"c": [0, 5], "b": [1, 5], "t": [2, 5]}}}
	descriptor.merge(extra, true)
	return TilesetDef.from_dict(descriptor, "res://x", "village")


func _key_cell(key: String) -> Vector2i:
	return Vector2i(EXT_KEYS.find(key), 1)


func test_nine_key_matches_the_reference_table() -> void:
	# nine_key(N, E, S, W, NW, NE, SW, SE): true = same family.
	assert_eq(TilesetDef.nine_key(true, true, true, true), "c", "closed")
	assert_eq(TilesetDef.nine_key(false, true, true, true), "t", "N open")
	assert_eq(TilesetDef.nine_key(true, true, false, true), "b", "S open")
	assert_eq(TilesetDef.nine_key(true, true, true, false), "l", "W open")
	assert_eq(TilesetDef.nine_key(true, false, true, true), "r", "E open")
	assert_eq(TilesetDef.nine_key(false, true, true, false), "tl", "N+W")
	assert_eq(TilesetDef.nine_key(false, false, true, true), "tr", "N+E")
	assert_eq(TilesetDef.nine_key(true, true, false, false), "bl", "S+W")
	assert_eq(TilesetDef.nine_key(true, false, false, true), "br", "S+E")
	assert_eq(TilesetDef.nine_key(true, false, true, false), "v", "W+E: vertical strip")
	assert_eq(TilesetDef.nine_key(false, true, false, true), "h", "N+S: horizontal strip")
	assert_eq(TilesetDef.nine_key(false, false, true, false), "v_t", "N+W+E: top end")
	assert_eq(TilesetDef.nine_key(true, false, false, false), "v_b", "S+W+E: bottom end")
	assert_eq(TilesetDef.nine_key(false, true, false, false), "h_l", "N+S+W: left end")
	assert_eq(TilesetDef.nine_key(false, false, false, true), "h_r", "N+S+E: right end")
	assert_eq(TilesetDef.nine_key(false, false, false, false), "single", "all open")
	assert_eq(TilesetDef.nine_key(true, true, true, true, false, true, true, true), "in_tl", "NW diagonal open")
	assert_eq(TilesetDef.nine_key(true, true, true, true, true, false, true, true), "in_tr", "NE diagonal open")
	assert_eq(TilesetDef.nine_key(true, true, true, true, true, true, false, true), "in_bl", "SW diagonal open")
	assert_eq(TilesetDef.nine_key(true, true, true, true, true, true, true, false), "in_br", "SE diagonal open")
	assert_eq(TilesetDef.nine_key(true, true, true, true, false, false, true, true), "c", "two open diagonals -> c")
	assert_eq(TilesetDef.nine_key(false, true, true, true, false, true, true, true), "t", "diagonals ignored on an edge")


func test_one_tile_wide_paths_use_strip_keys() -> void:
	var def: TilesetDef = _ext_def()
	assert_true(def.errors.is_empty(), "extension keys accepted: %s" % "; ".join(def.errors))
	var vertical: MapData = MapData.from_text("...\n.=.\n.=.\n.=.\n...", _legend)
	assert_eq(def.atlas_for(vertical, 1, 1), _key_cell("v_t"), "top end")
	assert_eq(def.atlas_for(vertical, 1, 2), _key_cell("v"), "vertical strip")
	assert_eq(def.atlas_for(vertical, 1, 3), _key_cell("v_b"), "bottom end")
	var horizontal: MapData = MapData.from_text(".....\n.===.\n.....", _legend)
	assert_eq(def.atlas_for(horizontal, 1, 1), _key_cell("h_l"), "left end")
	assert_eq(def.atlas_for(horizontal, 2, 1), _key_cell("h"), "horizontal strip")
	assert_eq(def.atlas_for(horizontal, 3, 1), _key_cell("h_r"), "right end")
	var lone: MapData = MapData.from_text("...\n.=.\n...", _legend)
	assert_eq(def.atlas_for(lone, 1, 1), _key_cell("single"), "single tile")


func test_inner_corners_from_one_open_diagonal() -> void:
	var def: TilesetDef = _ext_def()
	# (1,1) has path on all 4 sides, only its NW diagonal is grass.
	var map: MapData = MapData.from_text(".===\n====\n====\n====", _legend)
	assert_eq(def.atlas_for(map, 1, 1), _key_cell("in_tl"), "inner top-left")
	var se: MapData = MapData.from_text("====\n====\n====\n===.", _legend)
	assert_eq(def.atlas_for(se, 2, 2), _key_cell("in_br"), "inner bottom-right")
	var both: MapData = MapData.from_text(".=.\n===\n===", _legend)
	assert_eq(def.atlas_for(both, 1, 1), _key_cell("c"), "two open diagonals -> c")


func test_missing_extension_key_falls_back_to_base_key_then_centre() -> void:
	var slices: Dictionary = {"tl": Vector2i(0, 0), "c": Vector2i(1, 1)}
	assert_eq(TilesetDef.resolved_slice_key(slices, "v_t"), "tl", "v_t (N+W+E open) -> contract key tl")
	assert_eq(TilesetDef.resolved_slice_key(slices, "v"), "c", "v -> base 'l' missing -> c")
	assert_eq(TilesetDef.resolved_slice_key(slices, "in_br"), "c", "inner corner -> c")
	assert_eq(TilesetDef.resolved_slice_key(slices, "b"), "c", "contract key missing -> c")
	assert_eq(TilesetDef.resolved_slice_key({"t": Vector2i.ZERO}, "b"), "", "no c -> empty")
	assert_eq(TilesetDef.base_slice_key("h_r"), "tr", "h_r base")
	assert_eq(TilesetDef.base_slice_key("single"), "tl", "single base")


func test_connects_with_from_the_descriptor() -> void:
	# Default (no "connects_with" key): water continues under the bridge.
	var def: TilesetDef = _ext_def()
	var water_map: MapData = MapData.from_text("~~~~\n~bb~\n~~~~", _legend)
	assert_eq(def.atlas_for(water_map, 1, 0), Vector2i(0, 2), "water above the bridge is centre (default group)")
	# An explicit (empty) connects_with replaces the default: the bridge is a foreign neighbour.
	var strict: TilesetDef = _ext_def({"connects_with": {}})
	assert_true(strict.connects_with.is_empty(), "explicit empty connects_with replaces the default")
	var bank: MapData = MapData.from_text("bb\n~~\n~~", _legend)
	assert_eq(strict.atlas_for(bank, 0, 1), Vector2i(1, 2), "water below a bridge: top edge without connects_with")
	assert_eq(def.atlas_for(bank, 0, 1), Vector2i(0, 2), "water below a bridge: centre with water->bridge")
	# One-directional: bridge does not list water, so a bridge row across water is an 'h' strip.
	var crossing: MapData = MapData.from_text("~~~\nbbb\n~~~", _legend)
	assert_eq(def.atlas_for(crossing, 1, 1), Vector2i(1, 3), "bridge is a 9-slice object: h")


func test_house_door_is_a_nine_slice_joined_to_the_house() -> void:
	var def: TilesetDef = _ext_def()
	var map: MapData = MapData.from_text(".....\n.HHH.\n.HDH.\n.....", _legend)
	assert_eq(_house_slice(def, map, 2, 2), Vector2i(1, 5), "front door: b")
	assert_eq(_house_slice(def, map, 1, 2), Vector2i(2, 4), "wall left of the door: bl, the door counts as house")
	var back: MapData = MapData.from_text(".....\n.HDH.\n.HHH.\n.....", _legend)
	assert_eq(_house_slice(def, back, 2, 1), Vector2i(2, 5), "back door on the top row: t")


func test_nine_slice_variants_are_hash_picked_like_the_reference() -> void:
	var def: TilesetDef = _ext_def({"nine_slice_variants": {"path": {"c": [[1, 6], [2, 6], [3, 6]]}}})
	assert_true(def.errors.is_empty(), "variants parsed: %s" % "; ".join(def.errors))
	assert_true(def.all_atlas_coords().has(Vector2i(3, 6)), "variant cells are created in the atlas")
	var options: Array[Vector2i] = [Vector2i(1, 6), Vector2i(2, 6), Vector2i(3, 6)]
	var map: MapData = MapData.from_text("=====\n=====\n=====\n=====\n=====", _legend)
	var seen: Dictionary = {}
	for y: int in 5:
		for x: int in 5:
			var expected: Vector2i = options[TilesetDef.variant_hash(x, y, 7) % 3]
			assert_eq(def.atlas_for(map, x, y), expected, "(%d,%d) salt-7 hash pick" % [x, y])
			seen[expected] = true
	assert_eq(seen.size(), 3, "all variants used")


func test_variant_hash_equals_the_reference_tile_hash() -> void:
	# Values from tools/art/build_environment_review.py tile_hash (Python).
	assert_eq(TilesetDef.variant_hash(3, 7), 86388862, "(3,7)")
	assert_eq(TilesetDef.variant_hash(12, 5, 7), 331503440, "(12,5) salt 7")
	assert_eq(TilesetDef.variant_hash(39, 29, 7), 671995501, "(39,29) salt 7")
	assert_eq(TilesetDef.variant_hash(0, 0), 0, "(0,0)")
	assert_eq(TilesetDef.variant_hash(-5, -9), 476275546, "negative cells")


func test_marker_ground_rule_matches_the_reference() -> void:
	var two: MapData = MapData.from_text(".....\n.=E=.\n.....", _legend)
	assert_eq(two.terrain_glyph_at(Vector2i(2, 1)), "=", "marker with 2 path neighbours stands on path")
	var one: MapData = MapData.from_text(".....\n.=N..\n.....", _legend)
	assert_eq(one.terrain_glyph_at(Vector2i(2, 1)), ".", "inner marker with 1 path neighbour on ground")
	var edge: MapData = MapData.from_text(".>.\n.=.\n...", _legend)
	assert_eq(edge.terrain_glyph_at(Vector2i(1, 0)), "=", "edge marker with 1 path neighbour on path")
	var shrine: MapData = MapData.from_text(".....\n.=S..\n.....", _legend)
	assert_eq(shrine.terrain_glyph_at(Vector2i(2, 1)), "=", "S with 1 path neighbour on path")
	var marker_only: MapData = MapData.from_text(".....\n.ENE.\n.....", _legend)
	assert_eq(marker_only.terrain_glyph_at(Vector2i(2, 1)), ".", "other markers do not count as path")
	var bridge: MapData = MapData.from_text(".....\n.bNP.\n.....", _legend)
	assert_eq(bridge.terrain_glyph_at(Vector2i(2, 1)), "=", "bridge and P count as path neighbours")
	assert_eq(bridge.terrain_glyph_at(Vector2i(3, 1)), "=", "P always on path")
