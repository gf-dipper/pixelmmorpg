extends SceneTree
## Reproduction for docs/qa/bugs/BUG-0006-knocked-into-exit-zone-any-step-leaves.md (not in the CI suite).
##
##   godot --headless --path game -s res://tests/repro/repro_bug_0006_knockback_exit_step_back.gd
## Edge case of the BUG-0002 fix: the player is knocked back into the Spore Crypt's "<" exit zone (no
## location change - correct), then tries to walk / dodge AWAY from the exit (back into the crypt). The
## fix treats any deliberate movement inside the zone as "taking the exit", so the forest is loaded even
## though the player moved in the opposite direction.
## Each case starts from a fresh GameFlow. Exit 1 + "REPRODUCED" if any away/sideways step changes the
## location, exit 0 + "FIXED" otherwise. The control case (step DOWN into the exit) must change location.

const D := Direction4.Dir

var _started: bool = false
var _problems: int = 0


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _ticks(count: int) -> void:
	for i: int in count:
		await physics_frame


## Fresh flow in the crypt, creatures frozen, player pushed 4 x 4 px down into the "<" zone.
func _knocked_into_zone() -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	flow.configure(DevArgs.parse(PackedStringArray(["--start-location=spore_crypt"])))
	root.add_child(flow)
	for creature: Node in flow.current_location.creatures:
		creature.set("ai_enabled", false)
	var player: Player = flow.player
	player.input_enabled = false
	player.external_intent = D.NONE
	for i: int in 4:
		player.apply_damage(DamageInfo.create(1, null, "qa", Vector2.DOWN, 4.0))
		await _ticks(40)
	return flow


func _case(label: String, intent: int, dodge: bool, expect_leave: bool) -> void:
	var flow: GameFlow = await _knocked_into_zone()
	var player: Player = flow.player
	var in_zone: bool = not flow.current_location.exit_connection_under(player).is_empty()
	var before: String = flow.current_location_id
	var feet_before: float = player.global_position.y
	player.external_intent = intent
	player.external_dodge = dodge
	var trace: PackedStringArray = []
	for t: int in 12:
		await _ticks(1)
		if t == 1:
			player.external_dodge = false
		if flow.current_location_id != before:
			trace.append("t%d:changed" % t)
			break
		trace.append("t%d:y=%.0f,%s,deliberate=%s,zone=%s" % [t, player.global_position.y, player.get_state_name(),
			player.is_moving_by_intent(), not flow.current_location.exit_connection_under(player).is_empty()])
	print("      trace: ", " ".join(trace))
	player.external_intent = D.NONE
	await _ticks(2)
	var left: bool = flow.current_location_id != before
	var ok: bool = in_zone and before == "spore_crypt" and left == expect_leave
	print("%s  %-32s in_zone=%s feet_y=%.1f -> location=%s (expected %s)" % [
		"ok  " if ok else "FAIL", label, in_zone, feet_before, flow.current_location_id,
		"whispering_wilds" if expect_leave else "spore_crypt"])
	if not ok:
		_problems += 1
	root.remove_child(flow)
	flow.free()
	await _ticks(2)


func _run() -> void:
	await _case("control: walk DOWN (into exit)", D.DOWN, false, true)
	await _case("walk UP (away from exit)", D.UP, false, false)
	await _case("walk LEFT (sideways)", D.LEFT, false, false)
	await _case("dodge UP (away from exit)", D.UP, true, false)
	if _problems > 0:
		print("BUG-0006 REPRODUCED (%d problems)" % _problems)
		quit(1)
	else:
		print("BUG-0006 FIXED")
		quit(0)
