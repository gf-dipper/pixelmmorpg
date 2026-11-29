extends SceneTree
## Full M1 playthrough (E2E-001, automated) with the input-only bot (e2e_bot.gd).
## Town -> Whispering Wilds -> Spore Crypt -> Mycelium Sanctum (Spore Mother) -> victory portal -> town.
##
## Usage (from the repo root, see tools/qa/run_e2e.sh):
##   godot --headless --path game -s res://tests/e2e/run_playthrough.gd -- [--speed=8] [--max-seconds=900]
##       [--start-location=<id>] [--events]
## Exit code 0 = victory and back in the town, 1 = failure (message on stdout), 2 = setup error.
## Prints "E2E RESULT: PASS|FAIL", the per-location table and a machine-readable "E2E JSON: {...}" line.

const Bot := preload("res://tests/e2e/e2e_bot.gd")

var _started: bool = false


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _run() -> void:
	var speed: int = 8
	var max_seconds: float = 900.0
	var start_location: String = ""
	var print_events: bool = false
	var trace: int = 0
	var die_in: String = ""
	for arg: String in OS.get_cmdline_user_args():
		if arg.begins_with("--speed="):
			speed = maxi(int(arg.get_slice("=", 1)), 1)
		elif arg.begins_with("--max-seconds="):
			max_seconds = float(arg.get_slice("=", 1))
		elif arg.begins_with("--start-location="):
			start_location = arg.get_slice("=", 1)
		elif arg == "--events":
			print_events = true
		elif arg.begins_with("--die-in="):
			die_in = arg.get_slice("=", 1)
		elif arg.begins_with("--trace="):
			trace = int(arg.get_slice("=", 1))

	var flow: GameFlow = GameFlow.new()
	if start_location != "":
		flow.configure(DevArgs.parse(PackedStringArray(["--start-location=" + start_location])))
	root.add_child(flow)
	if flow.player == null or flow.current_location == null:
		print("E2E RESULT: FAIL setup: GameFlow did not start")
		quit(2)
		return
	var bot: RefCounted = Bot.new(flow)
	bot.set("trace_ticks", trace)
	bot.set("die_in_location", die_in)
	var wall_start: int = Time.get_ticks_msec()
	var town: String = flow.world.respawn_location_id()
	var ok: bool = await bot.call("run_ticks", int(max_seconds * 60.0),
		func() -> bool: return bool(bot.get("victory")) and flow.current_location_id == town, speed)
	var wall_ms: int = Time.get_ticks_msec() - wall_start

	var lines: PackedStringArray = bot.call("summary_lines")
	if print_events or not ok:
		for line: String in bot.get("events"):
			print("  " + line)
	for line: String in lines:
		print(line)
	var player_cell: Vector2i = MapData.pixel_to_cell(flow.player.global_position)
	var final_checks: bool = ok and flow.victory_reached and flow.current_location_id == town \
		and flow.defeated_bosses.has("spore_mother") and not flow.is_player_dead()
	var result: Dictionary = {
		"pass": final_checks,
		"failure": str(bot.get("failure")),
		"game_seconds": float(int(bot.get("tick_count"))) / 60.0,
		"ticks": int(bot.get("tick_count")),
		"wall_ms": wall_ms,
		"speed": speed,
		"damage": int(bot.get("total_damage")),
		"hits": int(bot.get("hits_taken")),
		"kills": int(bot.get("total_kills")),
		"deaths": int(bot.get("total_deaths")),
		"attacks": int(bot.get("attacks")),
		"dodges": int(bot.get("dodges")),
		"boss_fight_seconds": float(int(bot.get("boss_fight_ticks"))) / 60.0,
		"boss_damage_taken": int(bot.get("boss_damage_taken")),
		"boss_patterns": bot.get("boss_patterns_seen"),
		"hits_by_source": bot.get("hits_by_source"),
		"respawn_ticks": bot.get("respawn_ticks"),
		"ttk": bot.call("ttk_table"),
		"events": bot.get("events"),
		"segments": bot.get("segments"),
		"final_location": flow.current_location_id,
		"final_cell": [player_cell.x, player_cell.y],
		"final_hp": flow.player.get_health(),
	}
	print("E2E JSON: " + JSON.stringify(result))
	print("wall clock: %.1f s (speed x%d)" % [float(wall_ms) / 1000.0, speed])
	if final_checks:
		print("E2E RESULT: PASS")
	else:
		print("E2E RESULT: FAIL %s" % str(bot.get("failure")))
	quit(0 if final_checks else 1)
