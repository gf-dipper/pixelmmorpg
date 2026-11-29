class_name CreatureDb
extends RefCounted
## Read access to game/data/world/creatures.json (World Designer data, read-only here).

const DEFAULT_PATH: String = "res://data/world/creatures.json"


## All entries (dictionaries) of the file; [] if missing or invalid.
static func load_entries(path: String = DEFAULT_PATH) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var doc: Dictionary = JsonData.load_dict(path)
	var entries: Variant = doc.get("entries", [])
	if typeof(entries) != TYPE_ARRAY:
		return out
	for entry: Variant in entries:
		if typeof(entry) == TYPE_DICTIONARY:
			out.append(entry)
	return out


## The entry with this id, or {} if not found.
static func find(creature_id: String, path: String = DEFAULT_PATH) -> Dictionary:
	for entry: Dictionary in load_entries(path):
		if str(entry.get("id", "")) == creature_id:
			return entry
	return {}
