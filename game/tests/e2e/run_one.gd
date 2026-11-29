extends SceneTree
## QA helper: runs the test_* methods of ONE test file (same protocol as tests/framework/runner.gd).
##   godot --headless --path game -s res://tests/e2e/run_one.gd -- res://tests/unit/test_balance_m1.gd [method]

var _started: bool = false


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.is_empty():
		print("usage: -- res://tests/unit/test_x.gd [method]")
		quit(2)
		return
	var script: GDScript = load(args[0]) as GDScript
	var only: String = args[1] if args.size() > 1 else ""
	var instance: Object = script.new()
	var failed: int = 0
	var total: int = 0
	for method: Dictionary in script.get_script_method_list():
		var name: String = method["name"]
		if not name.begins_with("test_") or (only != "" and name != only):
			continue
		total += 1
		var start: int = Time.get_ticks_msec()
		instance.call("clear_results")
		instance.call("before_each")
		await instance.call(name)
		instance.call("after_each")
		var failures: PackedStringArray = instance.call("get_failures")
		var ms: int = Time.get_ticks_msec() - start
		if failures.is_empty():
			print("PASS  %s (%d ms)" % [name, ms])
		else:
			failed += 1
			for message: String in failures:
				print("FAIL  %s: %s" % [name, message])
	print("Tests: %d, failed: %d" % [total, failed])
	quit(1 if failed > 0 else 0)
