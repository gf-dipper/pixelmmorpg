extends "res://tests/framework/test_case.gd"
## PropPlacer (docs/specs/M1_SCALE_BPLUS.md 4.): the pure placement rule on all 4 real maps (every T/H/D/o/S/W
## cell covered, lone tree vs forest wall, house blocks with the door column, the shrine and portal blocks,
## the explicit locations.json props), determinism, jitter, collision clipping, asset id fallbacks, biome
## filtering and placeholders. Block sizes come from the map (old and B+ maps both work).

const T: int = 32

var _world: WorldData = null
var _legend: Dictionary = {}


func before_each() -> void:
	_world = WorldData.load_from()
	_legend = _world.legend


func _place(id: String, library: PropLibrary = null) -> PropPlacer:
	var lib: PropLibrary = library if library != null else PropLibrary.create()
	return PropPlacer.place(_world.map_for(id), str(_world.location(id)["biome"]), lib,
		_world.location(id).get("props", []))


func _map(text: String) -> MapData:
	return MapData.from_text(text, _legend)


static func _cell_pivot(cell: Vector2i) -> Vector2:
	return Vector2(cell.x * T + T / 2, (cell.y + 1) * T)


static func _explicit_cells(entry: Dictionary) -> Dictionary:
	var cells: Dictionary = {}
	for raw: Variant in entry.get("props", []):
		if typeof(raw) == TYPE_DICTIONARY and typeof((raw as Dictionary).get("cell")) == TYPE_ARRAY:
			var c: Array = (raw as Dictionary)["cell"]
			cells[Vector2i(int(c[0]), int(c[1]))] = str((raw as Dictionary).get("id", ""))
	return cells


func test_every_prop_cell_of_the_real_maps_is_covered() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		var placer: PropPlacer = _place(id)
		var explicit: Dictionary = _explicit_cells(_world.location(id))
		var wrong: Array[String] = []
		for y: int in map.height:
			for x: int in map.width:
				var cell: Vector2i = Vector2i(x, y)
				var glyph: String = map.glyph_at(cell)
				if not "THDoSW".contains(glyph):
					continue
				var owner: int = placer.owner_of(cell)
				if owner < 0:
					wrong.append("%s'%s' uncovered" % [cell, glyph])
					continue
				var p: Dictionary = placer.placements[owner]
				var kind: String = str(p["kind"])
				var expected: String = ""
				if explicit.has(cell) and kind == "explicit":
					continue
				match glyph:
					"T":
						expected = "tree" if PropPlacer.is_lone_tree(map, cell) else "forest_tree"
					"H", "D":
						expected = "house"
					"o":
						expected = "obstacle"
					"S":
						expected = "shrine"
					"W":
						expected = "portal"
				if kind != expected:
					wrong.append("%s'%s' is %s, expected %s" % [cell, glyph, kind, expected])
				if not (p["def"] is PropDef):
					wrong.append("%s no PropDef" % cell)
		assert_true(wrong.is_empty(), "%s: %d wrong cells: %s" % [id, wrong.size(), ", ".join(wrong.slice(0, 8))])


func test_lone_tree_vs_forest_wall_rule() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		var placer: PropPlacer = _place(id)
		var wrong: Array[String] = []
		for p: Dictionary in placer.by_kind("tree"):
			var cell: Vector2i = p["anchor"]
			if not PropPlacer.is_lone_tree(map, cell):
				wrong.append("%s tree on a dense cell" % cell)
			if p["pivot_px"] != _cell_pivot(cell):
				wrong.append("%s pivot %s" % [cell, p["pivot_px"]])
			if (p["cells"] as Array) != [cell]:
				wrong.append("%s cells %s" % [cell, p["cells"]])
			var rect: Rect2 = p["collision_rect"]
			if not rect.has_area() or rect.get_area() >= T * T:
				wrong.append("%s trunk collision %s (must be a part of the cell)" % [cell, rect])
			if not placer.tile_free_cells.has(cell):
				wrong.append("%s lone tree keeps a tile collider" % cell)
		var dense: int = 0
		for p: Dictionary in placer.by_kind("forest_tree"):
			var anchor: Vector2i = p["anchor"]
			if (p["collision_rect"] as Rect2).has_area():
				wrong.append("%s forest tree has its own collision" % anchor)
			for cell: Vector2i in p["cells"]:
				dense += 1
				if maxi(absi(cell.x - anchor.x), absi(cell.y - anchor.y)) > 1:
					wrong.append("%s owned by the far tree %s" % [cell, anchor])
				if placer.tile_free_cells.has(cell):
					wrong.append("%s forest wall cell lost its tile collider" % cell)
			var offset: Vector2 = (p["pivot_px"] as Vector2) - _cell_pivot(anchor)
			if absf(offset.x) > PropPlacer.JITTER or offset.y > 0.0 or offset.y < -PropPlacer.JITTER:
				wrong.append("%s jitter %s out of range" % [anchor, offset])
			if offset != offset.round():
				wrong.append("%s jitter %s not whole pixels" % [anchor, offset])
		var trees: int = placer.by_kind("forest_tree").size()
		if dense > 0:
			# About one tree per 2x2 cells (plus the gap fillers on thin strips).
			assert_true(trees * 5 >= dense and trees * 2 <= dense,
				"%s: %d forest trees for %d dense cells (~1 per 2x2)" % [id, trees, dense])
		assert_true(wrong.is_empty(), "%s: %s" % [id, ", ".join(wrong.slice(0, 8))])


func test_forest_wall_on_a_synthetic_block() -> void:
	var map: MapData = _map("TTTTTT\nTTTTTT\nTTTTTT\nTTTTTT\n......")
	var placer: PropPlacer = PropPlacer.place(map, "forest", PropLibrary.from_defs({}))
	assert_eq(placer.by_kind("tree").size(), 0, "no lone trees in a block")
	var trees: Array[Dictionary] = placer.by_kind("forest_tree")
	assert_true(trees.size() >= 5 and trees.size() <= 9, "about 24 / 4 = 6 trees, got %d" % trees.size())
	var jittered: int = 0
	for p: Dictionary in trees:
		if (p["pivot_px"] as Vector2) != _cell_pivot(p["anchor"]):
			jittered += 1
	assert_true(jittered > 0, "the jitter moves some trees")
	assert_eq(placer.tile_free_cells.size(), 0, "the whole block keeps its tile collision")
	var single: MapData = _map(".....\n.T.T.\n..T..\n.....")
	var lone: PropPlacer = PropPlacer.place(single, "village", PropLibrary.from_defs({}))
	assert_eq(lone.by_kind("tree").size(), 3, "three lone trees (no side neighbours)")
	var pair: PropPlacer = PropPlacer.place(_map("....\n.TT.\n...."), "village", PropLibrary.from_defs({}))
	assert_eq(pair.by_kind("tree").size(), 2, "a pair: 1 side neighbour each -> 2 lone trees")
	var line: PropPlacer = PropPlacer.place(_map(".....\n.TTT.\n....."), "village", PropLibrary.from_defs({}))
	assert_eq(line.by_kind("tree").size(), 2, "the ends of a 3-line are lone")
	assert_eq(line.by_kind("forest_tree").size(), 1, "the middle (2 neighbours) is a wall tree")


func test_houses_take_the_block_size_and_door_column_from_the_map() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		var placer: PropPlacer = _place(id)
		for p: Dictionary in placer.by_kind("house"):
			var block: Rect2i = p["block"]
			assert_eq((p["cells"] as Array).size(), block.size.x * block.size.y, "%s: rectangular block %s" % [id, block])
			assert_eq(p["pivot_px"], PropPlacer.block_pivot(block), "%s: pivot = bottom middle of %s" % [id, block])
			var door_col: int = int(p["door_col"])
			assert_true(door_col >= 0 and map.glyph_at(Vector2i(block.position.x + door_col, block.position.y)) == "D"
				or map.glyph_at(Vector2i(block.position.x + door_col, block.end.y - 1)) == "D",
				"%s: door column %d of %s is a D" % [id, door_col, block])
			var candidates: PackedStringArray = p["candidates"]
			assert_eq(candidates[0], "house_%dx%d_d%d" % [block.size.x, block.size.y, door_col], "%s: door variant first" % id)
			assert_eq(candidates[1], "house_%dx%d" % [block.size.x, block.size.y], "%s: then the size" % id)
			assert_false((p["collision_rect"] as Rect2).has_area(), "%s: houses collide by tiles" % id)
		var house_cells: int = map.find_glyph("H").size() + map.find_glyph("D").size()
		var covered: int = 0
		for p: Dictionary in placer.by_kind("house"):
			covered += (p["cells"] as Array).size()
		assert_eq(covered, house_cells, "%s: every H/D cell in a house" % id)


func test_house_id_fallback_order() -> void:
	var map: MapData = _map(".....\n.HHH.\n.HDH.\n.....")
	var exact: PropDef = PropDef.new()
	exact.id = "house_3x2_d1"
	exact.variant_paths.append("res://x.png")
	var sized: PropDef = PropDef.new()
	sized.id = "house_3x2"
	sized.variant_paths.append("res://y.png")
	var both: PropPlacer = PropPlacer.place(map, "village", PropLibrary.from_defs({"house_3x2_d1": exact, "house_3x2": sized}))
	assert_eq(str(both.placements[0]["id"]), "house_3x2_d1", "door-column variant first")
	var only_size: PropPlacer = PropPlacer.place(map, "village", PropLibrary.from_defs({"house_3x2": sized}))
	assert_eq(str(only_size.placements[0]["id"]), "house_3x2", "then the plain size")
	assert_false(bool(only_size.placements[0]["placeholder"]), "real asset")
	var none: PropPlacer = PropPlacer.place(map, "village", PropLibrary.from_defs({}))
	var p: Dictionary = none.placements[0]
	assert_true(bool(p["placeholder"]), "placeholder house")
	var def: PropDef = p["def"]
	assert_eq(def.size, Vector2i(3 * T, 2 * T + T), "placeholder drawn on the whole block (+ chimney room)")
	assert_eq(int(p["door_col"]), 1, "door column")
	assert_eq(p["pivot_px"], Vector2(T + 3 * T / 2.0, 3 * T), "bottom middle of the block")


func test_shrine_and_portal_blocks() -> void:
	var map: MapData = _map("......\n.SSS..\n.SSS..\n......\n..WW..")
	var placer: PropPlacer = PropPlacer.place(map, "village", PropLibrary.from_defs({}))
	var shrine: Dictionary = placer.by_kind("shrine")[0]
	assert_eq(shrine["block"], Rect2i(1, 1, 3, 2), "3x2 S block")
	assert_eq(shrine["pivot_px"], Vector2(2 * T + T / 2, 3 * T), "pivot: bottom of the middle cell")
	assert_eq(shrine["collision_rect"], Rect2(-1.5 * T, -2 * T, 3 * T, 2 * T), "placeholder: the whole block collides")
	assert_eq(placer.tile_free_cells.size(), 6, "the shrine cells drop their tile collider")
	var portal: Dictionary = placer.by_kind("portal")[0]
	assert_eq(portal["block"], Rect2i(2, 4, 2, 1), "W block")
	assert_eq(portal["pivot_px"], Vector2(3 * T, 5 * T), "bottom middle of the W block")
	assert_false((portal["collision_rect"] as Rect2).has_area(), "walkable portal")
	assert_eq((portal["def"] as PropDef).frames, 2, "inactive / active frames")
	# Old 2x2 S blocks still work.
	var old: PropPlacer = PropPlacer.place(_map("....\n.SS.\n.SS.\n...."), "village", PropLibrary.from_defs({}))
	assert_eq(old.by_kind("shrine")[0]["pivot_px"], Vector2(2 * T, 3 * T), "2x2 block: bottom middle")


func test_shrine_collision_from_the_asset_is_clipped_to_the_block() -> void:
	var def: PropDef = PropDef.from_dict({"variants": [], "size": [96, 96], "pivot": [48, 92], "footprint": [3, 2],
		"collision": {"rect": [-40, -40, 80, 60]}}, "res://")
	def.variant_paths.append("res://shrine.png")
	var map: MapData = _map("......\n.SSS..\n.SSS..\n......")
	var placer: PropPlacer = PropPlacer.place(map, "village", PropLibrary.from_defs({"respawn_shrine": def}))
	var rect: Rect2 = placer.by_kind("shrine")[0]["collision_rect"]
	assert_eq(rect, Rect2(-40, -40, 80, 40), "the part below the block (walkable) is cut off")


func test_explicit_props_override_the_default() -> void:
	var map: MapData = _map("......\n.T..o.\n......\nTTTTTT\nTTTTTT")
	var explicit: Array = [{"id": "tree_old", "cell": [1, 1]}, {"id": "crypt_gate", "cell": [4, 1]},
		{"id": "tree_old", "cell": [2, 2]}, {"id": "tree_old", "cell": [2, 4]}, {"bad": true}]
	var placer: PropPlacer = PropPlacer.place(map, "forest", PropLibrary.from_defs({}), explicit)
	assert_eq(placer.by_kind("tree").size(), 0, "the lone tree was replaced")
	assert_eq(placer.by_kind("obstacle").size(), 0, "the o was replaced")
	var ids: Array[String] = []
	for p: Dictionary in placer.by_kind("explicit"):
		ids.append(str(p["id"]))
	ids.sort()
	assert_eq(ids, ["crypt_gate", "tree_old", "tree_old"], "explicit props placed (the walkable one skipped)")
	assert_eq(placer.warnings.size(), 2, "walkable cell + bad entry reported")
	assert_eq(str(placer.placements[placer.owner_of(Vector2i(1, 1))]["id"]), "tree_old", "owner of the cell")
	assert_true(placer.tile_free_cells.has(Vector2i(1, 1)), "lone cell: prop collision")
	assert_false(placer.tile_free_cells.has(Vector2i(2, 4)), "inside a forest wall: tile collision stays")
	var old: Dictionary = placer.placements[placer.owner_of(Vector2i(1, 1))]
	assert_eq((old["def"] as PropDef).size, Vector2i(96, 128), "tree_old placeholder is C-size")


func test_explicit_props_of_the_real_locations() -> void:
	for id: String in _world.location_ids:
		var placer: PropPlacer = _place(id)
		var explicit: Dictionary = _explicit_cells(_world.location(id))
		for cell: Vector2i in explicit.keys():
			var owner: int = placer.owner_of(cell)
			assert_true(owner >= 0, "%s: explicit %s covered" % [id, cell])
			if owner >= 0:
				assert_eq(str(placer.placements[owner]["candidates"][0]), str(explicit[cell]), "%s: %s id" % [id, cell])


func test_anchor_moves_the_pivot() -> void:
	var gate: PropDef = PropDef.from_dict({"variants": [], "size": [160, 160], "pivot": [16, 156],
		"anchor": "cell_bottom_left", "collision": {"rect": [-12, -10, 24, 10]}}, "res://")
	gate.variant_paths.append("res://gate.png")
	assert_true(gate.errors.has("no variants"), "descriptor without variants is reported")
	var map: MapData = _map("......\n..o...\n......")
	var placer: PropPlacer = PropPlacer.place(map, "crypt", PropLibrary.from_defs({"crypt_gate": gate}),
		[{"id": "crypt_gate", "cell": [2, 1]}])
	var p: Dictionary = placer.by_kind("explicit")[0]
	assert_eq(p["pivot_px"], Vector2(2 * T, 2 * T), "cell_bottom_left: the pivot is the cell's bottom-left corner")
	assert_eq(p["collision_rect"], Rect2(0, -10, 12, 10), "clipped to the own cell")
	var bad: PropDef = PropDef.from_dict({"variants": ["a.png"], "anchor": "nowhere"}, "res://")
	assert_eq(bad.anchor, PropDef.ANCHOR_BOTTOM_CENTER, "unknown anchor -> default")


func test_placement_is_deterministic() -> void:
	for id: String in _world.location_ids:
		var a: PropPlacer = _place(id)
		var b: PropPlacer = _place(id)
		assert_eq(a.placements.size(), b.placements.size(), "%s: same count" % id)
		var same: bool = true
		for i: int in mini(a.placements.size(), b.placements.size()):
			var pa: Dictionary = a.placements[i]
			var pb: Dictionary = b.placements[i]
			if pa["id"] != pb["id"] or pa["pivot_px"] != pb["pivot_px"] or pa["variant"] != pb["variant"] \
					or pa["collision_rect"] != pb["collision_rect"]:
				same = false
		assert_true(same, "%s: identical placements" % id)


func test_tree_species_by_biome() -> void:
	var village: Array[int] = [0, 0]
	var forest: Array[int] = [0, 0]
	for y: int in 40:
		for x: int in 40:
			var v: PackedStringArray = PropPlacer.tree_ids("village", Vector2i(x, y))
			var f: PackedStringArray = PropPlacer.tree_ids("forest", Vector2i(x, y))
			village[0 if v[0] == "tree_oak" else 1] += 1
			forest[0 if f[0] == "tree_oak" else 1] += 1
			assert_eq(v.size(), 2, "the other species is the fallback")
	assert_true(village[0] > village[1] * 2, "village mostly oak: %s" % [village])
	assert_true(forest[0] > 400 and forest[1] > 400, "forest mixed: %s" % [forest])


func test_obstacles_follow_the_biome_and_the_assets() -> void:
	var map: MapData = _map("o.o.o\n.....\no.o.o")
	var none: PropPlacer = PropPlacer.place(map, "crypt", PropLibrary.from_defs({}))
	for p: Dictionary in none.by_kind("obstacle"):
		assert_true(str(p["id"]).begins_with("crypt_"), "crypt placeholder: %s" % p["id"])
		assert_true(bool(p["placeholder"]), "placeholder")
	var rock: PropDef = PropDef.from_dict({"variants": [], "biomes": ["forest"]}, "res://")
	rock.variant_paths.append("res://rock.png")
	var lib: PropLibrary = PropLibrary.from_defs({"rock": rock})
	for p: Dictionary in PropPlacer.place(map, "forest", lib).by_kind("obstacle"):
		assert_eq(str(p["id"]), "rock", "the only forest asset is used everywhere")
	for p: Dictionary in PropPlacer.place(map, "village", lib).by_kind("obstacle"):
		assert_true(str(p["id"]) != "rock", "a forest-only asset is not used in the village")


func test_collisions_never_leave_the_props_own_cells() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		var placer: PropPlacer = _place(id)
		for p: Dictionary in placer.placements:
			var rect: Rect2 = p["collision_rect"]
			if not rect.has_area():
				continue
			var world: Rect2 = Rect2(rect.position + (p["pivot_px"] as Vector2), rect.size)
			var block: Rect2i = p["block"]
			var own: Rect2 = Rect2(Vector2(block.position * T), Vector2(block.size * T))
			assert_true(own.encloses(world), "%s: %s collision %s inside %s" % [id, p["id"], world, own])
			assert_false(map.is_walkable(p["anchor"]), "%s: colliding prop on a non-walkable cell" % id)


func test_missing_assets_give_placeholders_for_every_id() -> void:
	var library: PropLibrary = PropLibrary.create("user://test_props_placer_none")
	var ids: Array[String] = ["tree_oak", "tree_pine", "tree_old", "forest_wall", "house_7x5", "lamp_post",
		"respawn_shrine", "victory_portal", "crypt_gate"]
	ids.append_array(PropPlacer.ALL_OBSTACLE_IDS)
	for prop_id: String in ids:
		assert_true(library.find(prop_id) == null, "%s missing" % prop_id)
		var def: PropDef = library.placeholder(prop_id, Vector2i(7, 5) if prop_id.begins_with("house") else Vector2i.ONE, 3)
		assert_true(def.is_placeholder, "%s placeholder" % prop_id)
		var texture: Texture2D = def.texture(0)
		assert_not_null(texture, "%s texture" % prop_id)
		if texture != null:
			assert_eq(Vector2i(texture.get_size()), Vector2i(def.size.x * def.frames, def.size.y), "%s strip size" % prop_id)
	var tree: PropDef = library.placeholder("tree_oak")
	assert_true(tree.size.y >= 80 and tree.size.y <= 96, "B-size tree (~64x90)")
	assert_eq(tree.variant_count(), 3, "3 tree variants")
