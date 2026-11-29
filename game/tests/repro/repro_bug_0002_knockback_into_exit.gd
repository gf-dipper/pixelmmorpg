extends SceneTree
## Reproduction for docs/qa/bugs/BUG-0002-knockback-pushes-player-through-exit.md (not in the CI suite).
##
##   godot --headless --path game -s res://tests/repro/repro_bug_0002_knockback_into_exit.gd
## The player arrives in the Spore Crypt from the forest and stands still (no input at all). The
## sporeling of the E spawn at (22,25) aggroes immediately, and its hits (knockback 4 px each) push the
## player into the "<" exit zone 8 px behind the arrival point -> GameFlow loads the forest.
## Exit 1 + "REPRODUCED" while it happens, exit 0 + "FIXED" otherwise.

var _started: bool = false
var _ticks: int = 0
var _hits: Array[int] = []
var _changed_to: String = ""


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _on_damaged(_amount: int) -> void:
	_hits.append(_ticks)


func _on_location_changed(id: String) -> void:
	if _changed_to == "":
		_changed_to = id


func _run() -> void:
	var flow: GameFlow = GameFlow.new()
	flow.configure(DevArgs.parse(PackedStringArray(["--start-location=spore_crypt"])))
	root.add_child(flow)
	flow.player.input_enabled = false
	flow.player.external_intent = Direction4.Dir.NONE
	var start_cell: Vector2i = MapData.pixel_to_cell(flow.player.global_position)
	print("arrived in %s at %s, feet y=%.1f (the '<' zone starts at y=928)" % [
		flow.current_location_id, start_cell, flow.player.global_position.y])
	flow.player.damaged.connect(_on_damaged)
	flow.location_changed.connect(_on_location_changed)
	while _ticks < 900 and _changed_to == "":
		await physics_frame
		_ticks += 1
		flow.player.input_enabled = false
	if _changed_to != "":
		print("hits at ticks %s, location changed to '%s' at tick %d without any player input" % [_hits, _changed_to, _ticks])
		print("BUG-0002 REPRODUCED")
		quit(1)
	else:
		print("hits at ticks %s, still in %s after %d ticks" % [_hits, flow.current_location_id, _ticks])
		print("BUG-0002 FIXED")
		quit(0)
