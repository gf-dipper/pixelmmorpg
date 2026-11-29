extends SceneTree
## Reproduction for docs/qa/bugs/BUG-0001-hud-boss-bar-stale-after-death.md (NOT part of the CI suite:
## the runner only discovers res://tests/unit/**/test_*.gd; this script makes the CI log contain a
## SCRIPT ERROR on purpose while the bug is open).
##
##   godot --headless --path game -s res://tests/repro/repro_bug_0001_hud_boss_rebind.gd
## Exit 1 + "REPRODUCED" while the bug exists, exit 0 + "FIXED" when every check passes.

var _started: bool = false
var _problems: PackedStringArray = PackedStringArray()


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _check(ok: bool, message: String) -> void:
	print(("ok    " if ok else "FAIL  ") + message)
	if not ok:
		_problems.append(message)


func _ticks(n: int) -> void:
	for i: int in n:
		await physics_frame
	await process_frame


func _run() -> void:
	var flow: GameFlow = GameFlow.new()
	flow.respawn_delay = 0.1
	root.add_child(flow)
	flow.player.input_enabled = false
	flow.change_location("mycelium_sanctum", "<")
	var hud: Hud = flow.hud as Hud
	# 1) Enter the arena: the boss bar is bound and shown.
	flow.player.global_position = MapData.cell_feet(Vector2i(9, 11))
	await _ticks(3)
	_check(hud.is_boss_bar_visible(), "boss bar visible in the arena")
	# 2) The player dies (lethal scripted hit) -> respawn in the town, the sanctum is freed.
	flow.player.apply_damage(DamageInfo.create(1000, null, "repro", Vector2.ZERO, 0.0))
	await create_timer(0.3).timeout
	await _ticks(2)
	_check(flow.current_location_id == "lantern_hollow", "respawned in the town")
	_check(not hud.is_boss_bar_visible(), "no boss bar in the town after dying to the boss")
	# 3) Back to the sanctum, enter the arena again: the new boss must be bound.
	flow.change_location("mycelium_sanctum", "<")
	flow.player.global_position = MapData.cell_feet(Vector2i(9, 11))
	await _ticks(3)
	var boss: Node = flow.current_location.boss
	boss.call("apply_damage", DamageInfo.create(50, null, "repro", Vector2.ZERO, 0.0))
	await _ticks(1)
	var shown: Vector2i = hud.get_boss_bar_values()
	_check(shown == Vector2i(int(boss.call("get_health")), int(boss.call("get_max_health"))),
		"boss bar follows the new boss (shown %s, boss %d/%d)" % [shown, boss.call("get_health"), boss.call("get_max_health")])
	boss.call("apply_damage", DamageInfo.create(10000, null, "repro", Vector2.ZERO, 0.0))
	await _ticks(1)
	_check(not hud.is_boss_bar_visible(), "boss bar hidden after the boss died")
	if _problems.is_empty():
		print("BUG-0001 FIXED")
		quit(0)
	else:
		print("BUG-0001 REPRODUCED (%d problems)" % _problems.size())
		quit(1)
