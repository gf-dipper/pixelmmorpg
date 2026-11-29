class_name Location
extends Node2D
## One playable location built at runtime from game/data/world/ (locations.json entry + map + legend):
## tile layers (WorldBuilder), multi-tile props (PropPlacer + WorldProps: trees, houses, "o", the shrine,
## the victory portal), NPCs, creature spawns and the trigger zones (exits, portal, boss arena) on the
## "trigger" physics layer.
## Draw order: Entities is y-sorted and Entities/Props is a y-sorted child of it, so the props are sorted
## together with the characters by their pivot (feet) y: a character above a tree's pivot is drawn behind it.
## Knows nothing about the game flow: it reports events through signals, GameFlow decides.
##
## Usage: var loc := LOCATION_SCENE.instantiate() as Location; loc.setup(entry, world, options);
## add it to the tree (the content is built in _ready, so spawned scenes are ready before configure()).
## options: "defeated" (Array of creature ids not to spawn: defeated bosses), "portal_active" (bool).

signal exit_entered(connection: Dictionary)
signal portal_entered()
signal arena_entered()
signal boss_died(creature_id: String)
signal creature_died(creature_id: String)

const NPC_SCENE: String = "res://scenes/entities/npc.tscn"
const PlaceholderCreature := preload("res://scripts/world/placeholder_creature.gd")
## Boss arena = walkable cells farther than this (Manhattan, tiles) from any exit tile.
const ARENA_EXIT_MARGIN: int = 2
const EXIT_GLYPHS: Array[String] = ["<", ">"]

var location_id: String = ""
var data: Dictionary = {}
var map: MapData = null
var builder: WorldBuilder = null
var boss: Node = null
var portal: Node2D = null
var npcs: Array[Node2D] = []
var creatures: Array[Node] = []
var shrines: Array[Node2D] = []
## Every prop Node (Entities/Props children, the portal included).
var props: Array[Node2D] = []
var prop_placer: PropPlacer = null
var exit_areas: Array[Area2D] = []
var portal_area: Area2D = null
var arena_area: Area2D = null
var arena_triggered: bool = false

var _world: WorldData = null
var _options: Dictionary = {}
var _built: bool = false

@onready var ground_layer: TileMapLayer = $Ground
@onready var world_layer: TileMapLayer = $World
## Flat floor decals under everything y-sorted: the props' ground shadows (the portal y-sorts with the props).
@onready var floor_props: Node2D = $FloorProps
@onready var entities: Node2D = $Entities
@onready var props_root: Node2D = $Entities/Props
@onready var triggers: Node2D = $Triggers


func setup(location: Dictionary, world: WorldData, options: Dictionary = {}) -> void:
	data = location
	location_id = str(location.get("id", ""))
	name = "Location_%s" % location_id
	_world = world
	_options = options
	map = world.map_for(location_id)
	if is_node_ready() and not _built:
		_build()


func _ready() -> void:
	if _world != null and not _built:
		_build()


func display_name() -> String:
	return str(data.get("name", location_id))


func camera_bounds() -> Rect2i:
	return Rect2i(Vector2i.ZERO, map.pixel_size())


func player_spawn_cell() -> Vector2i:
	return map.first_glyph(MapData.PLAYER_SPAWN_GLYPH)


## Arrival cell + facing for a zone glyph (see MapData.arrival).
func arrival(glyph: String) -> Dictionary:
	return map.arrival(glyph)


## Puts the (persistent) player into this location's y-sorted entity layer at `feet`.
func add_player(player: Node2D, feet: Vector2) -> void:
	var parent: Node = player.get_parent()
	if parent != null:
		parent.remove_child(player)
	player.position = feet
	entities.add_child(player)


func release_player(player: Node2D) -> void:
	if player.get_parent() == entities:
		entities.remove_child(player)


func set_portal_active(active: bool) -> void:
	if portal != null:
		portal.call("set_active", active)


func is_portal_active() -> bool:
	return portal != null and bool(portal.call("is_active"))


## The connection of the exit zone `body` currently overlaps ({} if none). Uses the areas' overlap
## lists (updated every physics step), so GameFlow can re-check a player who stays inside a zone.
func exit_connection_under(body: Node2D) -> Dictionary:
	if body == null or not is_instance_valid(body):
		return {}
	for area: Area2D in exit_areas:
		if is_instance_valid(area) and area.is_inside_tree() and area.overlaps_body(body):
			return area.get_meta("connection", {})
	return {}


## Outward direction of the exit zone of `connection` (the map border it lies on, see
## MapData.exit_direction; BUG-0006). Direction4.Dir.NONE if unknown.
func exit_direction(connection: Dictionary) -> Direction4.Dir:
	var via: String = str(connection.get("via", ""))
	for area: Area2D in exit_areas:
		if is_instance_valid(area) and str((area.get_meta("connection", {}) as Dictionary).get("via", "")) == via:
			return area.get_meta("exit_direction", Direction4.Dir.NONE) as Direction4.Dir
	return map.exit_direction(via) if map != null and not via.is_empty() else Direction4.Dir.NONE


func has_boss_spawn() -> bool:
	for spawn: Dictionary in _spawns():
		if str(_world.creature(str(spawn.get("creature", ""))).get("role", "")) == "boss":
			return true
	return false


func get_npc(npc_id: String) -> Node2D:
	for npc: Node2D in npcs:
		if is_instance_valid(npc) and str(npc.get("npc_id")) == npc_id:
			return npc
	return null


## The closest NPC that can be talked to from `from` (feet position), or null.
func nearest_interactable(from: Vector2) -> Node2D:
	var best: Node2D = null
	var best_dist: float = INF
	for npc: Node2D in npcs:
		if not is_instance_valid(npc) or not bool(npc.call("can_interact", from)):
			continue
		var d: float = npc.global_position.distance_to(from)
		if d < best_dist:
			best_dist = d
			best = npc
	return best


## Shows the "[E]" prompt over the NPC the player could talk to (none while `hidden`).
func update_prompts(from: Vector2, hidden: bool = false) -> void:
	var target: Node2D = null if hidden else nearest_interactable(from)
	for npc: Node2D in npcs:
		if is_instance_valid(npc):
			npc.call("set_prompt_visible", npc == target)


# --- building ---------------------------------------------------------------

func _build() -> void:
	_built = true
	var biome: String = str(data.get("biome", ""))
	prop_placer = PropPlacer.place(map, biome, PropLibrary.create(), data.get("props", []))
	builder = WorldBuilder.create(map, biome)
	builder.populate(ground_layer, world_layer, prop_placer.tile_free_cells)
	_build_props()
	_build_triggers()
	_spawn_npcs()
	_spawn_creatures()
	set_portal_active(bool(_options.get("portal_active", false)))


func _build_props() -> void:
	for placement: Dictionary in prop_placer.placements:
		var node: Node2D = WorldProps.make_prop(placement)
		props_root.add_child(node)
		props.append(node)
		var shadow: Node2D = WorldProps.make_shadow(placement)
		if shadow != null:
			floor_props.add_child(shadow)
		match str(placement["kind"]):
			"shrine":
				shrines.append(node)
			"portal":
				portal = node


## World positions of the Everflame pivots (the shrine prop nodes sit on their pivot). D-021 heal.
func shrine_positions() -> Array[Vector2]:
	var out: Array[Vector2] = []
	for shrine: Node2D in shrines:
		if is_instance_valid(shrine):
			out.append(shrine.global_position if shrine.is_inside_tree() else shrine.position)
	return out


func _build_triggers() -> void:
	for raw: Variant in data.get("connections", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var connection: Dictionary = raw
		var via: String = str(connection.get("via", ""))
		var cells: Array[Vector2i] = map.find_glyph(via)
		if cells.is_empty():
			push_warning("Location %s: connection via '%s' has no tiles" % [location_id, via])
			continue
		if via == "W":
			portal_area = _make_trigger("PortalTrigger", cells)
			portal_area.body_entered.connect(_on_portal_body_entered)
		else:
			var area: Area2D = _make_trigger("Exit_%s" % str(connection.get("to", "")), cells)
			area.body_entered.connect(_on_exit_body_entered.bind(connection))
			area.set_meta("connection", connection)
			area.set_meta("exit_direction", map.exit_direction(via))
			exit_areas.append(area)
	if has_boss_spawn():
		var arena_cells: Array[Vector2i] = _arena_cells()
		if not arena_cells.is_empty():
			arena_area = _make_trigger("ArenaTrigger", arena_cells)
			arena_area.body_entered.connect(_on_arena_body_entered)


func _arena_cells() -> Array[Vector2i]:
	var exits: Array[Vector2i] = []
	for glyph: String in EXIT_GLYPHS:
		exits.append_array(map.find_glyph(glyph))
	var cells: Array[Vector2i] = []
	for y: int in map.height:
		for x: int in map.width:
			var cell: Vector2i = Vector2i(x, y)
			if not map.is_walkable(cell):
				continue
			var near_exit: bool = false
			for exit_cell: Vector2i in exits:
				if absi(exit_cell.x - x) + absi(exit_cell.y - y) <= ARENA_EXIT_MARGIN:
					near_exit = true
					break
			if not near_exit:
				cells.append(cell)
	return cells


func _make_trigger(trigger_name: String, cells: Array[Vector2i]) -> Area2D:
	var area: Area2D = Area2D.new()
	area.name = trigger_name
	area.collision_layer = PhysicsLayers.bit(PhysicsLayers.TRIGGER)
	area.collision_mask = PhysicsLayers.bit(PhysicsLayers.PLAYER)
	area.monitorable = false
	for run: Rect2i in MapData.row_runs(cells):
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(run.size * MapData.TILE_SIZE)
		var collision: CollisionShape2D = CollisionShape2D.new()
		collision.shape = shape
		collision.position = Vector2(run.position * MapData.TILE_SIZE) + shape.size / 2.0
		area.add_child(collision)
	triggers.add_child(area)
	return area


func _spawn_npcs() -> void:
	var packed: PackedScene = load(NPC_SCENE) as PackedScene
	for entry: Dictionary in _world.npcs_in(location_id):
		var tile: Variant = entry.get("spawn_tile", [])
		if typeof(tile) != TYPE_ARRAY or (tile as Array).size() != 2:
			push_warning("Location %s: NPC '%s' has no spawn_tile" % [location_id, entry.get("id", "")])
			continue
		var cell: Vector2i = Vector2i(int(tile[0]), int(tile[1]))
		if map.glyph_at(cell) != "N":
			push_warning("Location %s: NPC '%s' spawn_tile %s is not an 'N' tile" % [location_id, entry.get("id", ""), cell])
		var npc: Node2D = packed.instantiate() as Node2D
		npc.position = MapData.cell_feet(cell)
		npc.call("configure", entry)
		entities.add_child(npc)
		npcs.append(npc)


func _spawn_creatures() -> void:
	var defeated: Array = _options.get("defeated", [])
	for spawn: Dictionary in _spawns():
		var creature_id: String = str(spawn.get("creature", ""))
		var entry: Dictionary = _world.creature(creature_id)
		if entry.is_empty():
			push_warning("Location %s: unknown creature '%s'" % [location_id, creature_id])
			continue
		var is_boss: bool = str(entry.get("role", "")) == "boss"
		if is_boss and defeated.has(creature_id):
			continue
		for cell: Vector2i in map.find_glyph(str(spawn.get("marker", ""))):
			var node: Node2D = _instantiate_creature(entry)
			node.position = MapData.cell_feet(cell)
			entities.add_child(node)
			if node.has_method("configure"):
				node.call("configure", entry)
			if node.has_signal("died"):
				if is_boss:
					node.connect("died", _on_boss_died)
				else:
					node.connect("died", _on_creature_died)
			creatures.append(node)
			if is_boss:
				boss = node


func _instantiate_creature(entry: Dictionary) -> Node2D:
	var path: String = WorldData.scene_for_creature(entry)
	if not path.is_empty() and ResourceLoader.exists(path):
		var packed: PackedScene = load(path) as PackedScene
		if packed != null:
			var node: Node2D = packed.instantiate() as Node2D
			if node != null:
				return node
			push_warning("Location: %s root is not a Node2D" % path)
	var placeholder: Node2D = PlaceholderCreature.new()
	placeholder.set_meta("placeholder", true)
	return placeholder


func _spawns() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for raw: Variant in data.get("spawns", []):
		if typeof(raw) == TYPE_DICTIONARY:
			result.append(raw)
	return result


# --- signals ---------------------------------------------------------------

static func _is_player(body: Node) -> bool:
	return body is Player or body.is_in_group("player")


func _on_exit_body_entered(body: Node2D, connection: Dictionary) -> void:
	if _is_player(body):
		exit_entered.emit(connection)


func _on_portal_body_entered(body: Node2D) -> void:
	if _is_player(body):
		portal_entered.emit()


func _on_arena_body_entered(body: Node2D) -> void:
	if _is_player(body) and not arena_triggered:
		arena_triggered = true
		arena_entered.emit()


func _on_boss_died(creature_id: String) -> void:
	boss_died.emit(creature_id)


func _on_creature_died(creature_id: String) -> void:
	creature_died.emit(creature_id)
