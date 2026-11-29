extends "res://tests/framework/test_case.gd"
## MapData on the four real M1 maps (LOC-006, LOC-007 data side) and on small synthetic maps.

const MARKERS: Array[String] = ["E", "L", "B", "N", "<", ">", "W"]

var _world: WorldData = null


func before_each() -> void:
	_world = WorldData.load_from()


func test_four_locations_are_defined() -> void:
	assert_eq(_world.location_ids.size(), 4, "4 M1 locations")
	assert_eq(_world.respawn_location_id(), "lantern_hollow", "the town is the respawn location")


func test_every_map_loads_with_the_declared_size() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		assert_true(map.is_valid(), "%s map valid: %s" % [id, "; ".join(map.errors)])
		var size: Array = _world.location(id)["size_tiles"]
		assert_eq(map.size(), Vector2i(int(size[0]), int(size[1])), "%s size = size_tiles" % id)


func test_exactly_one_player_spawn_in_the_slice() -> void:
	var count: int = 0
	for id: String in _world.location_ids:
		count += _world.map_for(id).find_glyph("P").size()
	assert_eq(count, 1, "one P in the whole slice")
	assert_eq(_world.map_for("lantern_hollow").first_glyph("P"), Vector2i(19, 15), "P in the town square")


func test_every_connection_via_and_arrive_via_exists() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		for connection: Dictionary in _world.location(id)["connections"]:
			var via: String = connection["via"]
			var to: String = connection["to"]
			assert_false(map.find_glyph(via).is_empty(), "%s: via '%s' exists" % [id, via])
			assert_true(_world.has_location(to), "%s: target %s exists" % [id, to])
			var target: MapData = _world.map_for(to)
			var arrive: String = connection["arrive_via"]
			assert_false(target.find_glyph(arrive).is_empty(), "%s -> %s: arrive_via '%s' exists" % [id, to, arrive])


func test_every_spawn_marker_exists_and_creature_is_known() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		for spawn: Dictionary in _world.location(id)["spawns"]:
			assert_false(map.find_glyph(spawn["marker"]).is_empty(), "%s: marker %s exists" % [id, spawn["marker"]])
			assert_false(_world.creature(spawn["creature"]).is_empty(), "%s: creature %s known" % [id, spawn["creature"]])


func test_npc_spawn_tiles_point_to_n() -> void:
	assert_eq(_world.npcs_in("lantern_hollow").size(), 3, "3 NPCs in the town")
	for npc: Dictionary in _world.npcs:
		var map: MapData = _world.map_for(npc["location"])
		var tile: Array = npc["spawn_tile"]
		assert_eq(map.glyph_at(Vector2i(int(tile[0]), int(tile[1]))), "N", "%s stands on N" % npc["id"])
	var n_count: int = 0
	for id: String in _world.location_ids:
		n_count += _world.map_for(id).find_glyph("N").size()
	assert_eq(n_count, _world.npcs.size(), "every N has an NPC")


## From P (town) or the entrance (other maps) every marker is reachable on foot.
func test_all_markers_reachable_by_bfs() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		var start: Vector2i = map.first_glyph("P")
		if start == MapData.NO_CELL:
			start = map.arrival("<")["cell"]
		assert_true(map.is_walkable(start), "%s: start %s walkable" % [id, start])
		var reach: Dictionary = map.reachable_from(start)
		for glyph: String in MARKERS:
			for cell: Vector2i in map.find_glyph(glyph):
				assert_true(reach.has(cell), "%s: %s at %s reachable" % [id, glyph, cell])


func test_arrival_points_are_next_to_the_zone_and_not_on_a_trigger() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		for glyph: String in ["<", ">"]:
			if map.find_glyph(glyph).is_empty():
				continue
			var arrival: Dictionary = map.arrival(glyph)
			var cell: Vector2i = arrival["cell"]
			assert_true(map.is_walkable(cell), "%s %s: arrival walkable" % [id, glyph])
			assert_false(map.is_trigger(cell), "%s %s: arrival not on a trigger (LOC-005)" % [id, glyph])
			var facing: Vector2i = arrival["facing"]
			assert_eq(map.glyph_at(cell - facing), glyph, "%s %s: arrival adjacent to the zone" % [id, glyph])
	# Concrete: entering the forest from the town lands just east of its west exit.
	var wilds: MapData = _world.map_for("whispering_wilds")
	assert_eq(wilds.arrival("<")["cell"], Vector2i(1, 17), "forest arrival from the town")
	assert_eq(wilds.arrival("<")["facing"], Vector2i(1, 0), "facing into the map")
	assert_eq(_world.map_for("lantern_hollow").arrival(">")["cell"], Vector2i(38, 16), "town arrival from the forest")


func test_zones_merge_adjacent_same_glyphs() -> void:
	var town: MapData = _world.map_for("lantern_hollow")
	var exits: Array = town.zones(">")
	assert_eq(exits.size(), 1, "the 4 east exit tiles form one zone")
	assert_eq((exits[0] as Array).size(), 4, "4 tiles")
	var shrine: Array = town.zones("S")
	assert_eq(shrine.size(), 1, "one shrine")
	assert_eq((shrine[0] as Array)[0], Vector2i(19, 12), "shrine top-left first")
	var map: MapData = MapData.from_text("#..#\n#<.#\n#.<<\n####", _world.legend)
	assert_eq(map.zones("<").size(), 2, "separate groups are separate zones")


func test_walkability_follows_the_legend() -> void:
	var town: MapData = _world.map_for("lantern_hollow")
	assert_true(town.is_walkable(Vector2i(19, 15)), "P walkable")
	assert_false(town.is_walkable(Vector2i(0, 0)), "tree blocks")
	assert_false(town.is_walkable(Vector2i(19, 12)), "shrine blocks")
	assert_true(town.is_walkable(Vector2i(33, 15)), "bridge walkable")
	assert_false(town.is_walkable(Vector2i(33, 14)), "water blocks")
	assert_false(town.is_walkable(Vector2i(-1, 5)), "outside blocks")


func test_terrain_under_markers() -> void:
	var town: MapData = _world.map_for("lantern_hollow")
	assert_eq(town.terrain_glyph_at(Vector2i(19, 15)), "=", "P on path")
	assert_eq(town.terrain_glyph_at(Vector2i(21, 13)), "=", "Edra on path")
	assert_eq(town.terrain_glyph_at(Vector2i(39, 14)), ".", "exit tile without path neighbour on ground")
	assert_eq(town.terrain_glyph_at(Vector2i(39, 15)), "=", "exit tile on the road")
	var wilds: MapData = _world.map_for("whispering_wilds")
	var e: Vector2i = wilds.first_glyph("E")
	assert_eq(wilds.terrain_glyph_at(e), ".", "enemy spawn on ground")


func test_validation_reports_problems() -> void:
	var ragged: MapData = MapData.from_text("...\n..\n", _world.legend)
	assert_false(ragged.is_valid(), "ragged rows invalid")
	var unknown: MapData = MapData.from_text("..?\n...", _world.legend)
	assert_false(unknown.is_valid(), "unknown glyph invalid")
	var wrong_size: MapData = MapData.from_text("...\n...", _world.legend, Vector2i(4, 2))
	assert_false(wrong_size.is_valid(), "size mismatch invalid")
	var ok: MapData = MapData.from_text("...\r\n...\r\n\r\n", _world.legend, Vector2i(3, 2))
	assert_true(ok.is_valid(), "CRLF and trailing blank lines accepted: %s" % "; ".join(ok.errors))
	var missing: MapData = MapData.load_file("res://data/world/maps/nope.txt", _world.legend)
	assert_false(missing.is_valid(), "missing file invalid")


func test_row_runs_merge_horizontal_neighbours() -> void:
	var runs: Array[Rect2i] = MapData.row_runs([Vector2i(2, 1), Vector2i(0, 1), Vector2i(1, 1), Vector2i(1, 2), Vector2i(5, 1)])
	assert_eq(runs.size(), 3, "3 runs")
	assert_eq(runs[0], Rect2i(0, 1, 3, 1), "merged run")
	assert_eq(runs[1], Rect2i(5, 1, 1, 1), "gap -> new run")
	assert_eq(runs[2], Rect2i(1, 2, 1, 1), "next row")


func test_cell_pixel_helpers() -> void:
	assert_eq(MapData.cell_feet(Vector2i(19, 15)), Vector2(624, 504), "feet inside the tile")
	assert_eq(MapData.pixel_to_cell(Vector2(624, 504)), Vector2i(19, 15), "round trip")
	assert_eq(MapData.cell_center(Vector2i(0, 0)), Vector2(16, 16), "centre")
