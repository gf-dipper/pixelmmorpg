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
	assert_eq(def.atlas_for(map, 2, 1), Vector2i(5, 1), "roof top edge")
	assert_eq(def.atlas_for(map, 1, 1), Vector2i(6, 2), "missing 'tl' -> 'c'")
	assert_eq(def.atlas_for(map, 2, 2), Vector2i(7, 1), "door has its own tile")
	# The door counts as house: the wall left of it is a bottom edge "b", not a corner "br".
	var wide: MapData = MapData.from_text(".......\n.HHHHH.\n.HHDHH.\n.......", _legend)
	assert_eq(def.atlas_for(wide, 2, 2), Vector2i(5, 3), "door does not cut the house wall")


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
