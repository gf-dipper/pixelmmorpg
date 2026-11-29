extends "res://tests/framework/test_case.gd"
## QA (TASK-M1-Q1): extra guards for the locked M1 display/render decisions and forward-compatible
## consistency checks for input actions and imported textures.
## Sources: GDD D-008, D-009, D-015; ARCHITECTURE A-004, A-008, A-009; ART_BIBLE 3., 8.
## Test plan IDs: RND-001..RND-004, INP-001, GFX-010 (docs/qa/M1_TEST_PLAN.md).
## Only touches ProjectSettings, InputMap and files - no game classes (they do not exist yet).

const BASE_W: int = 640
const BASE_H: int = 360
const TARGET_RESOLUTIONS: Array[Vector2i] = [Vector2i(1280, 720), Vector2i(1920, 1080)]
const MOVE_DIRECTIONS: Array[String] = ["up", "down", "left", "right"]


# RND-001 (A-008, D-015)
func test_internal_resolution_is_640x360() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_width"), BASE_W, "viewport width")
	assert_eq(ProjectSettings.get_setting("display/window/size/viewport_height"), BASE_H, "viewport height")


# RND-002 (A-008): default window 1280x720 = exactly 2x the internal resolution
func test_default_window_is_1280x720_integer_multiple() -> void:
	var w: int = ProjectSettings.get_setting("display/window/size/window_width_override")
	var h: int = ProjectSettings.get_setting("display/window/size/window_height_override")
	assert_eq(w, 1280, "window width override")
	assert_eq(h, 720, "window height override")
	assert_eq(w % BASE_W, 0, "window width must be an integer multiple of 640")
	assert_eq(h % BASE_H, 0, "window height must be an integer multiple of 360")
	assert_eq(w * BASE_H, h * BASE_W, "horizontal and vertical scale must be equal")


# RND-003 (D-015): both target resolutions scale by the same integer factor (2x, 3x) without letterbox
func test_target_resolutions_are_exact_integer_scales() -> void:
	var w: int = ProjectSettings.get_setting("display/window/size/viewport_width")
	var h: int = ProjectSettings.get_setting("display/window/size/viewport_height")
	for res: Vector2i in TARGET_RESOLUTIONS:
		assert_eq(res.x % w, 0, "%s: width not an integer multiple of %d" % [res, w])
		assert_eq(res.y % h, 0, "%s: height not an integer multiple of %d" % [res, h])
		assert_eq(res.x * h, res.y * w, "%s: non-uniform scale" % res)


# RND-004 (A-009): Compatibility renderer on desktop and mobile, feature tag present
func test_compatibility_renderer() -> void:
	assert_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method"), "gl_compatibility",
		"desktop renderer")
	assert_eq(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile"), "gl_compatibility",
		"mobile renderer")
	var features: PackedStringArray = ProjectSettings.get_setting("application/config/features")
	assert_true(features.has("GL Compatibility"), "config/features must contain 'GL Compatibility'")
	assert_true(features.has("4.7"), "config/features must contain '4.7'")


# ARCHITECTURE 5.: the project warns on untyped declarations (warn=1 or error=2, never ignore=0)
func test_untyped_declaration_warning_enabled() -> void:
	var level: int = ProjectSettings.get_setting("debug/gdscript/warnings/untyped_declaration")
	assert_true(level >= 1, "untyped_declaration warning must be enabled, got %d" % level)


# INP-001 (D-008): forward-compatible. If any 'move_*' action is defined, all four directions must exist,
# every one must have at least one event, and no key/button may drive two directions.
func test_move_actions_consistent_when_defined() -> void:
	for problem: String in _move_action_problems("move_"):
		fail(problem)
	assert_true(true, "move_* action consistency checked")


# Self-test of the INP-001 checker with temporary actions under a private prefix (removed afterwards).
func test_move_action_checker_detects_problems() -> void:
	var prefix: String = "qa_selftest_move_"
	assert_eq(_move_action_problems(prefix).size(), 0, "no actions with the private prefix -> no problems")
	InputMap.add_action(prefix + "up")
	InputMap.add_action(prefix + "down")
	InputMap.add_action(prefix + "left")
	InputMap.action_add_event(prefix + "up", _key(KEY_W))
	InputMap.action_add_event(prefix + "down", _key(KEY_W))  # conflict with up
	# left has no events, right is missing
	var problems: PackedStringArray = _move_action_problems(prefix)
	for dir: String in ["up", "down", "left"]:
		InputMap.erase_action(prefix + dir)
	assert_eq(problems.size(), 3, "expected conflict + empty + missing, got %s" % problems)
	assert_true(" ".join(problems).contains("missing input action %sright" % prefix), "missing right reported")
	assert_true(" ".join(problems).contains("%sleft has no input events" % prefix), "empty left reported")
	assert_true(" ".join(problems).contains("is bound to both"), "key conflict reported")


# GFX-010 (D-009, ART_BIBLE 8.): every imported PNG under res://assets is lossless and has no mipmaps.
# Vacuous until assets arrive; reads existing .import files, it does not import anything itself.
func test_imported_textures_are_lossless_without_mipmaps() -> void:
	var imports: PackedStringArray = PackedStringArray()
	_collect_imports("res://assets", imports)
	for path: String in imports:
		var cfg: ConfigFile = ConfigFile.new()
		var err: Error = cfg.load(path)
		assert_eq(err, OK, "cannot read %s" % path)
		if err == OK:
			for problem: String in _texture_import_problems(cfg, path):
				fail(problem)
	assert_true(true, "checked %d .import files" % imports.size())


# Self-test of the GFX-010 checker with in-memory import configs.
func test_texture_import_checker_detects_problems() -> void:
	var good: ConfigFile = ConfigFile.new()
	good.set_value("remap", "importer", "texture")
	good.set_value("params", "compress/mode", 0)
	good.set_value("params", "mipmaps/generate", false)
	assert_eq(_texture_import_problems(good, "good").size(), 0, "lossless, no mipmaps -> ok")
	var bad: ConfigFile = ConfigFile.new()
	bad.set_value("remap", "importer", "texture")
	bad.set_value("params", "compress/mode", 2)
	bad.set_value("params", "mipmaps/generate", true)
	assert_eq(_texture_import_problems(bad, "bad").size(), 2, "lossy + mipmaps -> two problems")
	var other: ConfigFile = ConfigFile.new()
	other.set_value("remap", "importer", "font_data_dynamic")
	other.set_value("params", "mipmaps/generate", true)
	assert_eq(_texture_import_problems(other, "other").size(), 0, "non-texture importers are ignored")


func _move_action_problems(prefix: String) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	var defined: PackedStringArray = PackedStringArray()
	for action: StringName in InputMap.get_actions():
		if String(action).begins_with(prefix):
			defined.append(String(action))
	if defined.is_empty():
		return problems
	var seen: Dictionary = {}
	for dir: String in MOVE_DIRECTIONS:
		var action_name: String = prefix + dir
		if not InputMap.has_action(action_name):
			problems.append("missing input action %s (defined: %s)" % [action_name, defined])
			continue
		var events: Array[InputEvent] = InputMap.action_get_events(action_name)
		if events.is_empty():
			problems.append("%s has no input events" % action_name)
		for event: InputEvent in events:
			var key: String = _event_key(event)
			if key.is_empty():
				continue
			if seen.has(key) and seen[key] != action_name:
				problems.append("%s is bound to both %s and %s" % [key, seen[key], action_name])
			seen[key] = action_name
	return problems


func _texture_import_problems(cfg: ConfigFile, path: String) -> PackedStringArray:
	var problems: PackedStringArray = PackedStringArray()
	if cfg.get_value("remap", "importer", "") != "texture":
		return problems
	if cfg.get_value("params", "mipmaps/generate", false) != false:
		problems.append("%s: mipmaps must be off" % path)
	if cfg.get_value("params", "compress/mode", 0) != 0:
		problems.append("%s: compress/mode must be lossless (0)" % path)
	return problems


func _key(code: Key) -> InputEventKey:
	var event: InputEventKey = InputEventKey.new()
	event.physical_keycode = code
	return event


func _event_key(event: InputEvent) -> String:
	if event is InputEventKey:
		var k: InputEventKey = event as InputEventKey
		var code: int = k.physical_keycode if k.physical_keycode != KEY_NONE else k.keycode
		return "key:%d" % code
	if event is InputEventJoypadButton:
		return "joy_button:%d" % (event as InputEventJoypadButton).button_index
	if event is InputEventJoypadMotion:
		var m: InputEventJoypadMotion = event as InputEventJoypadMotion
		return "joy_axis:%d:%d" % [m.axis, int(signf(m.axis_value))]
	return ""


func _collect_imports(dir_path: String, out: PackedStringArray) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_collect_imports(dir_path.path_join(sub), out)
	for file: String in dir.get_files():
		if file.ends_with(".png.import"):
			out.append(dir_path.path_join(file))
