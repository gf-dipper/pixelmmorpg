extends SceneTree
## Headless test runner.
## Usage: godot --headless --path game -s res://tests/framework/runner.gd
## Discovers res://tests/unit/**/test_*.gd, runs every test_* method,
## exits with code 0 on success and 1 on any failure.

const TEST_ROOT: String = "res://tests/unit"

var _started: bool = false


# Tests run from the first main-loop iteration, not in _initialize(): by then the root viewport is
# inside the tree, so nodes added by tests get _ready(). Tests may `await` frames
# (e.g. `await get_tree().physics_frame`), the runner awaits every test method.
func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run_all()
	return false


func _run_all() -> void:
	var files: PackedStringArray = PackedStringArray()
	_collect_test_files(TEST_ROOT, files)
	files.sort()

	var total: int = 0
	var failed: int = 0
	var assertions: int = 0

	for path: String in files:
		var script: GDScript = load(path) as GDScript
		if script == null or not script.can_instantiate():
			print("FAIL  %s: could not load script" % path)
			failed += 1
			total += 1
			continue
		var instance: Object = script.new()
		for method: Dictionary in script.get_script_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_"):
				continue
			total += 1
			instance.call("clear_results")
			instance.call("before_each")
			# Test methods may be coroutines (e.g. `await` physics frames in scene tests).
			await instance.call(name)
			instance.call("after_each")
			assertions += int(instance.call("get_assertion_count"))
			var failures: PackedStringArray = instance.call("get_failures")
			if failures.is_empty():
				print("PASS  %s::%s" % [path.get_file(), name])
			else:
				failed += 1
				for message: String in failures:
					print("FAIL  %s::%s: %s" % [path.get_file(), name, message])

	print("")
	print("Tests: %d, passed: %d, failed: %d, assertions: %d" % [total, total - failed, failed, assertions])
	if total == 0:
		print("FAIL  no tests found under %s" % TEST_ROOT)
		failed = 1
	quit(1 if failed > 0 else 0)


func _collect_test_files(dir_path: String, out: PackedStringArray) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	for sub: String in dir.get_directories():
		_collect_test_files(dir_path.path_join(sub), out)
	for file: String in dir.get_files():
		if file.begins_with("test_") and file.ends_with(".gd"):
			out.append(dir_path.path_join(file))
