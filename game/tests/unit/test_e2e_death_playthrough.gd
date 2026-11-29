extends "res://tests/framework/test_case.gd"
## M1 end-to-end playthrough WITH an intentional death at the boss (TASK-M1-Q4; E2E-001 ">= 1 death and
## respawn", BOS-006, DTH-001, D-014; regression for BUG-0001 and BUG-0005 in the real game loop).
## Same input-only bot as test_e2e_playthrough.gd: it walks town -> forest -> crypt -> sanctum, stands in
## front of the Spore Mother until it dies, respawns in the town (D-014), walks the whole route again and
## must win. Every tick the HUD boss bar is checked: it is hidden outside the sanctum and while the player
## is dead, and when visible it shows the live boss's current HP (BUG-0001: stale bar / SCRIPT ERROR on
## re-entry). The respawn must take exactly 90 physics ticks at x32 (BUG-0005).
## The CI runner fails on any SCRIPT ERROR in the log, so the BUG-0001 crash would fail this file too.

const Bot := preload("res://tests/e2e/e2e_bot.gd")
const SPEED: int = 32
const TOWN: String = "lantern_hollow"
const SANCTUM: String = "mycelium_sanctum"
const ROUTE: Array[String] = [
	"lantern_hollow", "whispering_wilds", "spore_crypt", "mycelium_sanctum",
	"lantern_hollow", "whispering_wilds", "spore_crypt", "mycelium_sanctum", "lantern_hollow",
]
## Game-time budget (the bot needs ~138 s).
const MAX_GAME_SECONDS: float = 360.0
const RESPAWN_TICKS: int = 90

var _nodes: Array[Node] = []
var _bar_outside_sanctum: Array[String] = []
var _bar_outside_ticks: int = 0
var _bar_while_dead: int = 0
var _bar_mismatch: Array[String] = []
var _bar_seen_before_death: bool = false
var _bar_seen_after_respawn: bool = false
var _bar_hp_dropped_after_respawn: bool = false
var _min_bar_hp_after_respawn: int = 1 << 30


func before_each() -> void:
	_bar_outside_sanctum.clear()
	_bar_outside_ticks = 0
	_bar_while_dead = 0
	_bar_mismatch.clear()
	_bar_seen_before_death = false
	_bar_seen_after_respawn = false
	_bar_hp_dropped_after_respawn = false
	_min_bar_hp_after_respawn = 1 << 30


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _flow() -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(flow)
	_nodes.append(flow)
	return flow


## Per-tick HUD invariants (BUG-0001).
func _check_boss_bar(flow: GameFlow, bot: RefCounted) -> void:
	var hud: Node = flow.hud
	var bar: Control = hud.get("boss_bar")
	if not bar.visible:
		return
	var where: String = "%s @tick %d" % [flow.current_location_id, int(bot.get("tick_count"))]
	if flow.current_location_id != SANCTUM:
		_bar_outside_ticks += 1
		if _bar_outside_sanctum.size() < 3:
			_bar_outside_sanctum.append(where)
	if flow.is_player_dead():
		_bar_while_dead += 1
	var boss: Variant = hud.get("boss")
	if boss == null or not is_instance_valid(boss):
		if _bar_mismatch.size() < 5:
			_bar_mismatch.append("%s: visible without a live boss" % where)
		return
	var shown: Vector2i = hud.call("get_boss_bar_values")
	var actual: Vector2i = Vector2i(int(boss.call("get_health")), int(boss.call("get_max_health")))
	if shown != actual and _bar_mismatch.size() < 5:
		_bar_mismatch.append("%s: shown %s, boss %s" % [where, shown, actual])
	if int(bot.get("total_deaths")) == 0:
		_bar_seen_before_death = true
	else:
		_bar_seen_after_respawn = true
		_min_bar_hp_after_respawn = mini(_min_bar_hp_after_respawn, shown.x)
		if shown.x < shown.y:
			_bar_hp_dropped_after_respawn = true


func _segment_ids(bot: RefCounted) -> Array[String]:
	var ids: Array[String] = []
	for seg: Dictionary in bot.get("segments"):
		ids.append(str(seg["id"]))
	return ids


func test_full_playthrough_with_death_at_the_boss() -> void:
	var flow: GameFlow = _flow()
	var bot: RefCounted = Bot.new(flow)
	bot.set("die_in_location", SANCTUM)
	var ok: bool = await bot.call("run_ticks", int(MAX_GAME_SECONDS * 60.0),
		func() -> bool:
			_check_boss_bar(flow, bot)
			return bool(bot.get("victory")) and flow.current_location_id == TOWN, SPEED)
	print("  --- E2E playthrough with death ---")
	for line: String in bot.call("summary_lines"):
		print("  " + line)
	assert_true(ok, "playthrough with death finished: %s" % bot.get("failure"))
	if not ok:
		for line: String in bot.get("events"):
			print("    " + line)
		return
	assert_eq(int(bot.get("total_deaths")), 1, "exactly one (intentional) death")
	assert_eq(bot.get("respawn_ticks"), [RESPAWN_TICKS] as Array[int], "death -> town respawn in exactly 90 ticks (BUG-0005)")
	assert_eq(_segment_ids(bot), ROUTE, "route: ... sanctum (death) -> town respawn -> whole route again -> town")
	assert_true(flow.victory_reached, "victory reached after the respawn")
	assert_true(flow.defeated_bosses.has("spore_mother"), "Spore Mother defeated")
	assert_eq(flow.current_location_id, TOWN, "back in the town")
	assert_eq(MapData.pixel_to_cell(flow.player.global_position), Vector2i(19, 15), "on P after the portal")
	assert_eq(flow.player.get_health(), flow.player.get_max_health(), "full hp (respawn restored it, no damage after)")
	# BUG-0001 in the real game loop.
	assert_true(_bar_seen_before_death, "boss bar shown in the first fight")
	assert_true(_bar_seen_after_respawn, "boss bar shown again in the fight after the respawn")
	assert_true(_bar_hp_dropped_after_respawn, "boss bar follows the new boss's damage (min %d)" % _min_bar_hp_after_respawn)
	assert_eq(_bar_outside_ticks, 0, "no boss bar outside the sanctum (first: %s)" % [_bar_outside_sanctum])
	assert_eq(_bar_while_dead, 0, "no boss bar while the player is dead")
	assert_true(_bar_mismatch.is_empty(), "visible boss bar always shows the live boss's hp: %s" % [_bar_mismatch])
	assert_false(bool((flow.hud.get("boss_bar") as Control).visible), "boss bar hidden after the victory")
