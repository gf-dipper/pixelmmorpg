extends "res://tests/framework/test_case.gd"
## WorldBuilder: collision exactly on the non-walkable cells (LOC-009 data side), ground on every
## cell, real tileset PNG + JSON used when present, placeholder fallback per semantic.

const TMP_ROOT: String = "user://test_world_builder_tiles"

var _world: WorldData = null
var _nodes: Array[Node] = []


func before_each() -> void:
	_world = WorldData.load_from()


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()


func _layers() -> Array[TileMapLayer]:
	var ground: TileMapLayer = TileMapLayer.new()
	var world: TileMapLayer = TileMapLayer.new()
	_nodes.append(ground)
	_nodes.append(world)
	return [ground, world]


func test_collision_only_on_non_walkable_cells_for_every_location() -> void:
	for id: String in _world.location_ids:
		var map: MapData = _world.map_for(id)
		var builder: WorldBuilder = WorldBuilder.new(map, str(_world.location(id)["biome"]))
		var layers: Array[TileMapLayer] = _layers()
		builder.populate(layers[0], layers[1])
		var wrong: Array[String] = []
		for y: int in map.height:
			for x: int in map.width:
				var cell: Vector2i = Vector2i(x, y)
				if WorldBuilder.cell_has_collision(layers[1], cell) == map.is_walkable(cell):
					wrong.append("%s'%s'" % [cell, map.glyph_at(cell)])
				if layers[0].get_cell_source_id(cell) == -1:
					wrong.append("%s no ground" % cell)
		assert_true(wrong.is_empty(), "%s: wrong cells: %s" % [id, ", ".join(wrong.slice(0, 10))])
		assert_true(layers[1].get_cell_tile_data(Vector2i(0, 0)) != null, "%s: corner has a tile" % id)


func test_tile_set_physics_layer_is_world() -> void:
	var builder: WorldBuilder = WorldBuilder.new(_world.map_for("spore_crypt"), "crypt")
	assert_eq(builder.tile_set.get_physics_layers_count(), 1, "one physics layer")
	assert_eq(builder.tile_set.get_physics_layer_collision_layer(0), PhysicsLayers.bit(PhysicsLayers.WORLD), "world layer")
	assert_eq(builder.tile_set.get_physics_layer_collision_mask(0), 0, "no mask")
	assert_eq(builder.tile_set.tile_size, Vector2i(32, 32), "32 px tiles")


func test_shrine_cells_collide_without_a_visible_tile_of_their_own() -> void:
	var map: MapData = _world.map_for("lantern_hollow")
	var builder: WorldBuilder = WorldBuilder.new(map, "village")
	var layers: Array[TileMapLayer] = _layers()
	builder.populate(layers[0], layers[1])
	assert_true(WorldBuilder.cell_has_collision(layers[1], Vector2i(19, 12)), "shrine blocks")
	assert_false(WorldBuilder.cell_has_collision(layers[1], Vector2i(19, 15)), "P free")


func test_missing_tileset_uses_placeholder_only() -> void:
	var builder: WorldBuilder = WorldBuilder.create(_world.map_for("lantern_hollow"), "village", TMP_ROOT + "_none")
	assert_true(builder.uses_placeholder_only(), "placeholder only")
	assert_true(builder.tile_set.has_source(WorldBuilder.SOURCE_PLACEHOLDER), "placeholder source")
	assert_false(builder.tile_set.has_source(WorldBuilder.SOURCE_TILESET), "no real source")


func test_real_tileset_is_used_when_present() -> void:
	var dir: String = TMP_ROOT.path_join("village")
	DirAccess.make_dir_recursive_absolute(dir)
	var image: Image = Image.create_empty(4 * 32, 4 * 32, false, Image.FORMAT_RGBA8)
	image.fill(Color("4f8f3c"))
	image.save_png(dir.path_join("village_tiles.png"))
	var descriptor: Dictionary = {"tile_size": 32, "image": "village_tiles.png", "tiles": {
		"ground": [[0, 0], [1, 0]],
		"path": {"tl": [0, 1], "t": [1, 1], "tr": [2, 1], "l": [0, 2], "c": [1, 2], "r": [2, 2],
			"bl": [0, 3], "b": [1, 3], "br": [2, 3]},
		"tree": [[2, 0], [3, 0]],
		"house_door": [[9, 9]],
	}}
	var file: FileAccess = FileAccess.open(dir.path_join("village_tiles.json"), FileAccess.WRITE)
	file.store_string(JSON.stringify(descriptor))
	file.close()

	var map: MapData = _world.map_for("lantern_hollow")
	var builder: WorldBuilder = WorldBuilder.create(map, "village", TMP_ROOT)
	assert_false(builder.uses_placeholder_only(), "real tileset loaded")
	assert_false(builder.tileset.has_semantic("house_door"), "out-of-atlas door dropped")
	var layers: Array[TileMapLayer] = _layers()
	builder.populate(layers[0], layers[1])
	assert_eq(layers[0].get_cell_source_id(Vector2i(5, 5)), WorldBuilder.SOURCE_TILESET, "ground from the PNG")
	assert_eq(layers[1].get_cell_source_id(Vector2i(19, 15)), WorldBuilder.SOURCE_TILESET, "path from the PNG")
	assert_eq(layers[1].get_cell_source_id(Vector2i(0, 0)), WorldBuilder.SOURCE_TILESET, "tree from the PNG")
	assert_true(WorldBuilder.cell_has_collision(layers[1], Vector2i(0, 0)), "real tree tile collides")
	var water: Vector2i = map.first_glyph("~")
	assert_eq(layers[1].get_cell_source_id(water), WorldBuilder.SOURCE_PLACEHOLDER, "missing water -> placeholder")
	assert_true(WorldBuilder.cell_has_collision(layers[1], water), "placeholder water collides")
	var walkable_path: Vector2i = Vector2i(20, 15)
	assert_false(WorldBuilder.cell_has_collision(layers[1], walkable_path), "path tile without collision")
	DirAccess.remove_absolute(dir.path_join("village_tiles.png"))
	DirAccess.remove_absolute(dir.path_join("village_tiles.json"))
