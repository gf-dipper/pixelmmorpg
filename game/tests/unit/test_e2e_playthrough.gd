extends "res://tests/framework/test_case.gd"
## M1 end-to-end playthrough (TASK-M1-Q3; E2E-001 automated part, LOC-002, BOS-001, BOS-003, BOS-004, ENM-009).
## The bot (res://tests/e2e/e2e_bot.gd) starts the REAL GameFlow and moves only through the player's input
## API (input_enabled = false + external_intent / external_attack / external_dodge): BFS over the MapData
## walkable cells to the exit, fights every creature that hunts it, walks out of telegraphs, side-steps the
## spore volley, kills the Spore Mother, enters the victory portal and must end up in the town.
## Fixed 1/60 s per physics tick; time is sped up (time_scale + ticks/s), results are identical at any speed.
## The full run with an intentional death is test_e2e_death_playthrough.gd (CI since TASK-M1-Q4, after the
## BUG-0001 fix) and the with_death run of tools/qa/run_e2e.sh.

const Bot := preload("res://tests/e2e/e2e_bot.gd")
const SPEED: int = 32
const TOWN: String = "lantern_hollow"
const ROUTE: Array[String] = ["lantern_hollow", "whispering_wilds", "spore_crypt", "mycelium_sanctum", "lantern_hollow"]
## Game-time budget of the whole run (the bot needs ~72 s).
const MAX_GAME_SECONDS: float = 240.0

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _flow(start_location: String = "") -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	if start_location != "":
		flow.configure(DevArgs.parse(PackedStringArray(["--start-location=" + start_location])))
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(flow)
	_nodes.append(flow)
	return flow


func _print_report(title: String, bot: RefCounted) -> void:
	print("  --- %s ---" % title)
	for line: String in bot.call("summary_lines"):
		print("  " + line)


func _segment_ids(bot: RefCounted) -> Array[String]:
	var ids: Array[String] = []
	for seg: Dictionary in bot.get("segments"):
		ids.append(str(seg["id"]))
	return ids


func test_full_playthrough_with_player_input_only() -> void:
	var flow: GameFlow = _flow()
	var bot: RefCounted = Bot.new(flow)
	var ok: bool = await bot.call("run_ticks", int(MAX_GAME_SECONDS * 60.0),
		func() -> bool: return bool(bot.get("victory")) and flow.current_location_id == TOWN, SPEED)
	_print_report("E2E full playthrough", bot)
	assert_true(ok, "playthrough finished: %s" % bot.get("failure"))
	if not ok:
		for line: String in bot.get("events"):
			print("    " + line)
		return
	assert_true(flow.victory_reached, "victory reached")
	assert_eq(flow.current_location_id, TOWN, "back in the town")
	assert_eq(MapData.pixel_to_cell(flow.player.global_position), Vector2i(19, 15), "on P after the portal")
	assert_true(flow.defeated_bosses.has("spore_mother"), "Spore Mother defeated")
	assert_eq(_segment_ids(bot), ROUTE, "route town -> forest -> crypt -> sanctum -> town (LOC-002)")
	var segments: Array[Dictionary] = bot.get("segments")
	assert_true(int(segments[1]["kills"]) >= 3, "at least 3 creatures defeated in the forest (E2E-001), got %s" % segments[1]["kills"])
	assert_true(int(segments[2]["kills"]) >= 1, "creatures defeated in the crypt, got %s" % segments[2]["kills"])
	var patterns: Dictionary = bot.get("boss_patterns_seen")
	assert_true(patterns.has("slam_aoe") and patterns.has("projectile"), "both boss patterns used in the fight (BOS-001): %s" % patterns)
	assert_eq(int(bot.get("boss_damage_taken")), 0, "every boss attack was evaded by input alone (BOS-003)")
	assert_eq(int(bot.get("total_deaths")), 0, "the optimal bot does not die")
	assert_false(flow.is_player_dead(), "alive at the end")


func test_boss_fight_from_the_sanctum_entrance() -> void:
	var flow: GameFlow = _flow("mycelium_sanctum")
	var bot: RefCounted = Bot.new(flow)
	var ok: bool = await bot.call("run_ticks", 60 * 90,
		func() -> bool: return bool(bot.get("victory")) and flow.current_location_id == TOWN, SPEED)
	_print_report("E2E boss fight", bot)
	assert_true(ok, "boss fight finished: %s" % bot.get("failure"))
	var fight: float = float(int(bot.get("boss_fight_ticks"))) / 60.0
	assert_true(fight > 5.0 and fight < 90.0, "boss fight took %.2f s" % fight)
	assert_true(flow.victory_reached and flow.current_location_id == TOWN, "portal -> town with victory (BOS-004)")


## Same inputs -> same outcome, independent of the frame pacing (speed x16 vs x32): tick-exact event logs.
func test_playthrough_is_deterministic() -> void:
	var logs: Array[PackedStringArray] = []
	var ticks: Array[int] = []
	for speed: int in [16, 32]:
		var flow: GameFlow = _flow("spore_crypt")
		var bot: RefCounted = Bot.new(flow)
		var ok: bool = await bot.call("run_ticks", 60 * 60,
			func() -> bool: return flow.current_location_id == "mycelium_sanctum", speed)
		assert_true(ok, "crypt crossed at x%d: %s" % [speed, bot.get("failure")])
		logs.append(bot.get("events"))
		ticks.append(int(bot.get("tick_count")))
		after_each()
	assert_eq(ticks[0], ticks[1], "same tick count")
	assert_eq(logs[0], logs[1], "same event log (kills, damage, transitions at the same ticks)")
