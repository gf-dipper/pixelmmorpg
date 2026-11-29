extends "res://tests/framework/test_case.gd"
## Smoke tests: main scene and every project script must load without errors.


func test_main_scene_loads_and_instantiates() -> void:
	var path: String = ProjectSettings.get_setting("application/run/main_scene")
	var packed: PackedScene = load(path) as PackedScene
	assert_not_null(packed, "main scene must load: %s" % path)
	if packed == null:
		return
	var node: Node = packed.instantiate()
	assert_not_null(node, "main scene must instantiate")
	if node != null:
		node.free()


func test_all_project_scripts_compile() -> void:
	var scripts: PackedStringArray = PackedStringArray()
	_collect("res://scripts", scripts)
	for path: String in scripts:
		var script: GDScript = load(path) as GDScript
		assert_true(script != null and script.can_instantiate(), "script must compile: %s" % path)


func _collect(dir_path: String, out: PackedStringArray) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_collect(dir_path.path_join(sub), out)
	for file: String in dir.get_files():
		if file.ends_with(".gd"):
			out.append(dir_path.path_join(file))
