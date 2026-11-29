class_name WorldBuilder
extends RefCounted
## Builds the TileSet and fills the tile layers of one location at runtime (Godot 4.7 TileMapLayer).
## - Source 0: the biome tileset PNG (TilesetDef from <biome>_tiles.json), when present.
## - Source 1: the code-generated palette placeholder atlas (always present; fallback per semantic).
## - Ground layer: the biome ground on every cell (under objects and markers).
## - World layer: path, decor, water, walls, bridges (terrain under markers). Trees, houses and "o" are
##   props (PropPlacer + WorldProps), the tile layer shows the ground under them.
##   Every non-walkable cell gets a full-tile collision polygon (physics layer "world"), via an
##   alternative tile, so an atlas tile can be used both with and without collision - except the cells whose
##   collision is a prop's (`prop_collision_cells`: lone trees, "o", the shrine). The house blocks and the
##   dense tree blocks keep the tile collision (nobody walks behind a roof or into a forest wall).

const SOURCE_TILESET: int = 0
const SOURCE_PLACEHOLDER: int = 1
const PHYSICS_LAYER: int = 0
const HALF: float = MapData.TILE_SIZE / 2.0

var map: MapData = null
var biome: String = ""
## The real tileset (null when missing or unusable).
var tileset: TilesetDef = null
var placeholder: TilesetDef = null
var tile_set: TileSet = null
var warnings: PackedStringArray = PackedStringArray()

var _collision_alternatives: Dictionary = {}
var _fallback_semantics: Dictionary = {}
var _prop_collision_cells: Dictionary = {}


## Loads the biome tileset from `tiles_root` (if present) and builds the TileSet.
static func create(location_map: MapData, biome_name: String, tiles_root: String = TilesetDef.TILES_ROOT) -> WorldBuilder:
	return WorldBuilder.new(location_map, biome_name, TilesetDef.load_biome(biome_name, tiles_root))


func _init(location_map: MapData, biome_name: String, real_tileset: TilesetDef = null) -> void:
	map = location_map
	biome = biome_name
	tileset = real_tileset
	placeholder = TilesetDef.create_placeholder(biome_name)
	_build_tile_set()


func uses_placeholder_only() -> bool:
	return tileset == null


## Fills both layers (assigns the shared TileSet). Existing cells are cleared.
## `prop_collision_cells` (cell -> true, PropPlacer.tile_free_cells): non-walkable cells without a tile collider.
func populate(ground: TileMapLayer, world: TileMapLayer, prop_collision_cells: Dictionary = {}) -> void:
	_prop_collision_cells = prop_collision_cells
	ground.tile_set = tile_set
	world.tile_set = tile_set
	ground.clear()
	world.clear()
	world.collision_enabled = true
	for y: int in map.height:
		for x: int in map.width:
			var cell: Vector2i = Vector2i(x, y)
			_set_ground(ground, cell)
			_set_world(world, cell)
	if tileset != null and not _fallback_semantics.is_empty():
		warnings.append("'%s' tileset has no tiles for: %s (placeholder used)" % [biome, ", ".join(PackedStringArray(_fallback_semantics.keys()))])
		push_warning("WorldBuilder: %s" % warnings[warnings.size() - 1])


## True if the world-layer cell has a collision polygon (test/debug helper).
static func cell_has_collision(world: TileMapLayer, cell: Vector2i) -> bool:
	var data: TileData = world.get_cell_tile_data(cell)
	return data != null and data.get_collision_polygons_count(PHYSICS_LAYER) > 0


func _set_ground(ground: TileMapLayer, cell: Vector2i) -> void:
	var atlas: Vector2i = TilesetDef.NONE
	if tileset != null:
		atlas = tileset.ground_atlas_for(cell.x, cell.y)
	if atlas != TilesetDef.NONE:
		ground.set_cell(cell, SOURCE_TILESET, atlas)
	else:
		ground.set_cell(cell, SOURCE_PLACEHOLDER, placeholder.ground_atlas_for(cell.x, cell.y))


func _set_world(world: TileMapLayer, cell: Vector2i) -> void:
	var source: int = SOURCE_TILESET
	var atlas: Vector2i = TilesetDef.NONE
	if tileset != null:
		atlas = tileset.atlas_for(map, cell.x, cell.y)
	if atlas == TilesetDef.NONE:
		source = SOURCE_PLACEHOLDER
		atlas = placeholder.atlas_for(map, cell.x, cell.y)
		if tileset != null and atlas != TilesetDef.NONE:
			_fallback_semantics[map.terrain_semantic_at(cell)] = true
	var blocking: bool = not map.is_walkable(cell) and not _prop_collision_cells.has(cell)
	if atlas == TilesetDef.NONE:
		if not blocking:
			return
		# Blocking cell without a tile (house, forest wall): invisible collision tile.
		source = SOURCE_PLACEHOLDER
		atlas = TilesetDef.PLACEHOLDER_BLANK
	var alternative: int = _collision_alternative(source, atlas) if blocking else 0
	world.set_cell(cell, source, atlas, alternative)


func _build_tile_set() -> void:
	tile_set = TileSet.new()
	tile_set.tile_size = Vector2i(MapData.TILE_SIZE, MapData.TILE_SIZE)
	tile_set.add_physics_layer()
	tile_set.set_physics_layer_collision_layer(PHYSICS_LAYER, PhysicsLayers.bit(PhysicsLayers.WORLD))
	tile_set.set_physics_layer_collision_mask(PHYSICS_LAYER, 0)
	if tileset != null:
		var texture: Texture2D = load_texture(tileset.image_path)
		if texture == null:
			warnings.append("tileset image missing: %s" % tileset.image_path)
			push_warning("WorldBuilder: %s, using the placeholder tiles" % warnings[warnings.size() - 1])
			tileset = null
		else:
			_add_source(SOURCE_TILESET, tileset, texture)
	var placeholder_texture: ImageTexture = ImageTexture.create_from_image(placeholder.image)
	var source: TileSetAtlasSource = _add_source(SOURCE_PLACEHOLDER, placeholder, placeholder_texture)
	if not source.has_tile(TilesetDef.PLACEHOLDER_BLANK):
		source.create_tile(TilesetDef.PLACEHOLDER_BLANK)


func _add_source(source_id: int, def: TilesetDef, texture: Texture2D) -> TileSetAtlasSource:
	var source: TileSetAtlasSource = TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(MapData.TILE_SIZE, MapData.TILE_SIZE)
	tile_set.add_source(source, source_id)
	def.clamp_to_grid(Vector2i(texture.get_width(), texture.get_height()) / MapData.TILE_SIZE)
	for coords: Vector2i in def.all_atlas_coords():
		if not source.has_tile(coords):
			source.create_tile(coords)
	return source


func _collision_alternative(source_id: int, atlas: Vector2i) -> int:
	var key: String = "%d:%d:%d" % [source_id, atlas.x, atlas.y]
	if _collision_alternatives.has(key):
		return _collision_alternatives[key]
	var source: TileSetAtlasSource = tile_set.get_source(source_id) as TileSetAtlasSource
	var alternative: int = source.create_alternative_tile(atlas)
	var data: TileData = source.get_tile_data(atlas, alternative)
	data.add_collision_polygon(PHYSICS_LAYER)
	data.set_collision_polygon_points(PHYSICS_LAYER, 0, PackedVector2Array([
		Vector2(-HALF, -HALF), Vector2(HALF, -HALF), Vector2(HALF, HALF), Vector2(-HALF, HALF)]))
	_collision_alternatives[key] = alternative
	return alternative


static func load_texture(path: String) -> Texture2D:
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	if FileAccess.file_exists(path):
		var image: Image = Image.load_from_file(path)
		if image != null and not image.is_empty():
			return ImageTexture.create_from_image(image)
	return null
