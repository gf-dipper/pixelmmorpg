extends "res://tests/framework/test_case.gd"
## The game's tile placement equals the reference implementation (tools/art/build_environment_review.py,
## which draws art/review/environment_review.png) on every cell of all 4 real maps.
## Fixtures: game/tests/fixtures/tileset_expected_<location>.json, generated from the reference by
## tools/ci/gen_tileset_fixtures.py (regenerate after a map / legend / tileset JSON change).

const FIXTURE_DIR: String = "res://tests/fixtures"
const MAX_REPORTED: int = 8

var _world: WorldData = null
var _nodes: Array[Node] = []


func before_each() -> void:
	_world = WorldData.load_from()


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()


func _fixture(location_id: String) -> Dictionary:
	return JsonData.load_dict(FIXTURE_DIR.path_join("tileset_expected_%s.json" % location_id))


static func _expected_cell(fixture: Dictionary, x: int, y: int) -> Vector2i:
	var value: Variant = (fixture["atlas"] as Array)[y][x]
	if typeof(value) != TYPE_ARRAY:
		return TilesetDef.NONE
	return Vector2i(int(value[0]), int(value[1]))


func test_every_location_has_a_fixture_of_the_right_size() -> void:
	assert_eq(_world.location_ids.size(), 4, "4 locations")
	for id: String in _world.location_ids:
		var fixture: Dictionary = _fixture(id)
		var map: MapData = _world.map_for(id)
		assert_eq(str(fixture.get("biome", "")), str(_world.location(id)["biome"]), "%s: biome" % id)
		assert_eq(Vector2i(int(fixture.get("width", 0)), int(fixture.get("height", 0))), map.size(),
			"%s: fixture size = map size (regenerate with tools/ci/gen_tileset_fixtures.py)" % id)


func test_terrain_under_markers_matches_the_reference() -> void:
	for id: String in _world.location_ids:
		var fixture: Dictionary = _fixture(id)
		var map: MapData = _world.map_for(id)
		var terrain: Array = fixture["terrain"]
		var wrong: Array[String] = []
		for y: int in map.height:
			for x: int in map.width:
				var expected: String = str(terrain[y])[x]
				var actual: String = map.terrain_glyph_at(Vector2i(x, y))
				if actual != expected:
					wrong.append("(%d,%d) '%s': %s != %s" % [x, y, map.glyph_at(Vector2i(x, y)), actual, expected])
		assert_true(wrong.is_empty(), "%s: %d terrain cells differ: %s" % [id, wrong.size(),
			", ".join(wrong.slice(0, MAX_REPORTED))])


func test_tileset_def_matches_the_reference_on_every_cell() -> void:
	for id: String in _world.location_ids:
		var fixture: Dictionary = _fixture(id)
		var map: MapData = _world.map_for(id)
		var def: TilesetDef = TilesetDef.load_biome(str(_world.location(id)["biome"]))
		assert_not_null(def, "%s: tileset exists" % id)
		if def == null:
			continue
		assert_true(def.errors.is_empty(), "%s: descriptor clean: %s" % [id, "; ".join(def.errors)])
		var wrong: Array[String] = []
		for y: int in map.height:
			for x: int in map.width:
				var actual: Vector2i = def.atlas_for(map, x, y)
				if actual == TilesetDef.NONE:
					actual = def.ground_atlas_for(x, y)
				var expected: Vector2i = _expected_cell(fixture, x, y)
				if actual != expected:
					wrong.append("(%d,%d) '%s': %s != %s" % [x, y, map.glyph_at(Vector2i(x, y)), actual, expected])
		assert_true(wrong.is_empty(), "%s: %d cells differ from the reference: %s" % [id, wrong.size(),
			", ".join(wrong.slice(0, MAX_REPORTED))])


func test_world_builder_layers_show_the_reference_picture() -> void:
	for id: String in _world.location_ids:
		var fixture: Dictionary = _fixture(id)
		var map: MapData = _world.map_for(id)
		var builder: WorldBuilder = WorldBuilder.create(map, str(_world.location(id)["biome"]))
		assert_false(builder.uses_placeholder_only(), "%s: real tileset" % id)
		var ground: TileMapLayer = TileMapLayer.new()
		var world: TileMapLayer = TileMapLayer.new()
		_nodes.append(ground)
		_nodes.append(world)
		builder.populate(ground, world)
		assert_true(builder.warnings.is_empty(), "%s: no placeholder fallback: %s" % [id, "; ".join(builder.warnings)])
		var wrong: Array[String] = []
		for y: int in map.height:
			for x: int in map.width:
				var cell: Vector2i = Vector2i(x, y)
				# The world layer covers the ground (every M1 tile is fully opaque, ART_BIBLE 7.1).
				var layer: TileMapLayer = world
				if world.get_cell_source_id(cell) != WorldBuilder.SOURCE_TILESET:
					layer = ground
				var source: int = layer.get_cell_source_id(cell)
				var actual: Vector2i = layer.get_cell_atlas_coords(cell)
				var expected: Vector2i = _expected_cell(fixture, x, y)
				if source != WorldBuilder.SOURCE_TILESET or actual != expected:
					wrong.append("(%d,%d) src %d %s != %s" % [x, y, source, actual, expected])
		assert_true(wrong.is_empty(), "%s: %d drawn cells differ: %s" % [id, wrong.size(),
			", ".join(wrong.slice(0, MAX_REPORTED))])
