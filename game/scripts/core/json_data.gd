class_name JsonData
extends RefCounted
## Small helpers for reading JSON content files (game/data/, asset descriptors).


## Reads a JSON file whose top level is an object. Missing or invalid file -> {} (with a warning
## unless `quiet`). Never crashes the caller.
static func load_dict(path: String, quiet: bool = false) -> Dictionary:
	if not FileAccess.file_exists(path):
		if not quiet:
			push_warning("JsonData: file not found: %s" % path)
		return {}
	var text: String = FileAccess.get_file_as_string(path)
	var json: JSON = JSON.new()
	if json.parse(text) != OK:
		push_warning("JsonData: parse error in %s line %d: %s" % [path, json.get_error_line(), json.get_error_message()])
		return {}
	if typeof(json.data) != TYPE_DICTIONARY:
		push_warning("JsonData: top level of %s is not an object" % path)
		return {}
	return json.data
