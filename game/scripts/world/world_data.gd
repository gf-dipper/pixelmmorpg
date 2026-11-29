class_name WorldData
extends RefCounted
## Read-only access to the World Designer's data (game/data/world/): locations, legend, creatures,
## NPCs and the parsed maps (cached). The code never hardcodes content (A-005).

const ROOT: String = "res://data/world"
const ENEMY_SCENE: String = "res://scenes/entities/enemy.tscn"
const BOSS_SCENE_PATTERN: String = "res://scenes/entities/boss_%s.tscn"

var legend: Dictionary = {}
## id -> locations.json entry, in file order (see location_ids).
var locations: Dictionary = {}
var location_ids: PackedStringArray = PackedStringArray()
var creatures: Dictionary = {}
var npcs: Array[Dictionary] = []

var _maps: Dictionary = {}


static func load_from(root: String = ROOT) -> WorldData:
	var data: WorldData = WorldData.new()
	data.legend = JsonData.load_dict(root.path_join("legend.json"))
	for entry: Dictionary in _entries(JsonData.load_dict(root.path_join("locations.json"))):
		var id: String = str(entry.get("id", ""))
		data.locations[id] = entry
		data.location_ids.append(id)
	for entry: Dictionary in _entries(JsonData.load_dict(root.path_join("creatures.json"))):
		data.creatures[str(entry.get("id", ""))] = entry
	for entry: Dictionary in _entries(JsonData.load_dict(root.path_join("npcs.json"))):
		data.npcs.append(entry)
	return data


func has_location(id: String) -> bool:
	return locations.has(id)


func location(id: String) -> Dictionary:
	return locations.get(id, {})


func creature(id: String) -> Dictionary:
	return creatures.get(id, {})


func npcs_in(location_id: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for npc: Dictionary in npcs:
		if str(npc.get("location", "")) == location_id:
			result.append(npc)
	return result


## The town where the player starts and respawns (locations.json "respawn_point": true).
func respawn_location_id() -> String:
	for id: String in location_ids:
		if bool(locations[id].get("respawn_point", false)):
			return id
	return location_ids[0] if not location_ids.is_empty() else ""


## Parsed (and size-validated) map of a location, cached.
func map_for(location_id: String) -> MapData:
	if not _maps.has(location_id):
		var map: MapData = MapData.for_location(location(location_id), legend)
		if not map.is_valid():
			push_warning("WorldData: map '%s': %s" % [location_id, "; ".join(map.errors)])
		_maps[location_id] = map
	return _maps[location_id]


## Scene for a creature by role (docs/specs/M1_INTERFACES.md 4.): enemy/elite -> enemy.tscn,
## boss -> boss_<id>.tscn. Returns "" for unknown roles.
static func scene_for_creature(creature_entry: Dictionary) -> String:
	match str(creature_entry.get("role", "")):
		"enemy", "elite":
			return ENEMY_SCENE
		"boss":
			return BOSS_SCENE_PATTERN % str(creature_entry.get("id", ""))
	return ""


static func _entries(doc: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var raw: Variant = doc.get("entries", [])
	if typeof(raw) == TYPE_ARRAY:
		for entry: Variant in raw:
			if typeof(entry) == TYPE_DICTIONARY:
				result.append(entry)
	return result
