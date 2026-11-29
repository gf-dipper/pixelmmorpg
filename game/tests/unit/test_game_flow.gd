extends "res://tests/framework/test_case.gd"
## GameFlow + Location scene tests: start in the town on P, location chain forwards and backwards
## (LOC-002, LOC-003, LOC-005), real trigger + tile collision with physics frames, death ->
## respawn in the town (DTH-001, D-014), boss arena activation, victory portal only after the
## boss died, NPC dialogue, command line start options, main.tscn boot.
## Works with and without the combat API (LP-C): a missing Player.died is stood in by a user signal.

const D := Direction4.Dir
const CHAIN: Array[String] = ["lantern_hollow", "whispering_wilds", "spore_crypt", "mycelium_sanctum"]

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _flow(args: DevArgs = null) -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	if args != null:
		flow.configure(args)
	_add(flow)
	return flow


func _add(node: Node) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(node)
	_nodes.append(node)


func _cell(flow: GameFlow) -> Vector2i:
	return MapData.pixel_to_cell(flow.player.global_position)


func _connection(flow: GameFlow, to: String) -> Dictionary:
	for connection: Dictionary in flow.current_location.data["connections"]:
		if connection["to"] == to and connection["via"] != "W":
			return connection
	return {}


func _simulate_death(flow: GameFlow) -> void:
	if not flow.player.has_signal("died"):
		flow.player.add_user_signal("died")
		flow.connect_player_signals()
	flow.player.emit_signal("died")


func _frames(count: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in count:
		await tree.process_frame


func _ticks(count: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in count:
		await tree.physics_frame
	await tree.process_frame


func test_starts_in_the_town_on_p() -> void:
	var flow: GameFlow = _flow()
	assert_eq(flow.current_location_id, "lantern_hollow", "starts in the town")
	assert_eq(_cell(flow), Vector2i(19, 15), "on P")
	assert_eq(flow.player.get_parent(), flow.current_location.entities, "player in the y-sorted entities")
	assert_true(flow.current_location.entities.y_sort_enabled, "y-sort on")
	var camera: Camera2D = flow.player.get_camera()
	assert_eq(Vector2i(camera.limit_right, camera.limit_bottom), Vector2i(1280, 960), "camera limits = map size")
	assert_eq(flow.current_location.npcs.size(), 3, "3 NPCs (LOC-007)")
	assert_eq(flow.current_location.shrines.size(), 1, "one respawn shrine (LOC-007)")
	assert_eq(flow.current_location.creatures.size(), 0, "safe zone: no creatures")
	assert_false(flow.dialogue_box.visible, "dialogue hidden")


func test_location_chain_forwards_and_back() -> void:
	var flow: GameFlow = _flow()
	var order: Array[String] = []
	order.append_array(CHAIN)
	var back: Array[String] = CHAIN.duplicate()
	back.reverse()
	order.append_array(back.slice(1))
	for i: int in range(1, order.size()):
		var target: String = order[i]
		var connection: Dictionary = _connection(flow, target)
		assert_false(connection.is_empty(), "%s has an exit to %s" % [flow.current_location_id, target])
		if connection.is_empty():
			return
		flow._on_exit_entered(connection)
		flow._on_exit_entered(connection)  # a second trigger in the same frame is ignored
		await _frames(2)
		assert_eq(flow.current_location_id, target, "arrived in %s" % target)
		var arrival: Dictionary = flow.current_location.map.arrival(connection["arrive_via"])
		assert_eq(_cell(flow), arrival["cell"], "%s: on the arrival tile" % target)
		assert_false(flow.current_location.map.is_trigger(_cell(flow)), "%s: not on a trigger (LOC-005)" % target)
		assert_eq(flow.player.get_facing(), Direction4.from_vector(arrival["facing"]), "%s: facing into the map" % target)
		var bounds: Rect2i = flow.current_location.camera_bounds()
		assert_eq(flow.player.get_camera().limit_right, bounds.end.x, "%s: camera limit" % target)
	assert_eq(flow.current_location_id, "lantern_hollow", "back in the town")
	assert_eq(_cell(flow), Vector2i(38, 16), "next to the east exit")


func test_walking_into_the_exit_zone_changes_location() -> void:
	var flow: GameFlow = _flow()
	flow.player.global_position = MapData.cell_feet(Vector2i(37, 15))
	flow.player.input_enabled = false
	flow.player.external_intent = D.RIGHT
	for i: int in 90:
		await _ticks(1)
		if flow.current_location_id != "lantern_hollow":
			break
	assert_eq(flow.current_location_id, "whispering_wilds", "walked through the east exit")
	flow.player.external_intent = D.NONE
	assert_eq(_cell(flow), Vector2i(1, 17), "arrived next to the forest's west exit")
	await _ticks(10)
	assert_eq(flow.current_location_id, "whispering_wilds", "no ping-pong back to the town")


func test_tiles_block_the_player() -> void:
	var flow: GameFlow = _flow()
	flow.player.input_enabled = false
	flow.player.external_intent = D.UP
	await _ticks(40)
	var y: float = flow.player.global_position.y
	assert_true(y >= 455.5 and y < 470.0, "stopped south of the shrine, feet y=%s" % y)


func test_death_respawns_on_p_in_the_town() -> void:
	var flow: GameFlow = _flow()
	flow.respawn_delay = 0.1
	flow.change_location("spore_crypt", "<")
	var children: int = flow.get_child_count()
	_simulate_death(flow)
	_simulate_death(flow)  # double death while pending is ignored
	assert_true(flow.is_respawn_pending(), "respawn pending")
	assert_eq(flow.current_location_id, "spore_crypt", "not instant")
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	await tree.create_timer(0.3).timeout
	assert_eq(flow.current_location_id, "lantern_hollow", "respawned in the town")
	assert_eq(_cell(flow), Vector2i(19, 15), "on P")
	assert_false(flow.is_player_dead(), "alive again")
	assert_false(flow.is_respawn_pending(), "nothing pending")
	await _frames(2)
	assert_eq(flow.get_child_count(), children, "no leaked locations (DTH-005)")


func test_default_respawn_delay_is_about_one_and_a_half_seconds() -> void:
	assert_true(absf(GameFlow.RESPAWN_DELAY - 1.5) < 0.01, "1.5 s")


func test_boss_arena_activation() -> void:
	var flow: GameFlow = _flow()
	flow.change_location("mycelium_sanctum", "<")
	var location: Location = flow.current_location
	assert_not_null(location.boss, "boss spawned")
	assert_not_null(location.arena_area, "arena trigger")
	assert_false(location.arena_triggered, "not woken at the entrance")
	await _ticks(3)
	assert_false(location.arena_triggered, "entrance is outside the arena")
	flow.player.global_position = MapData.cell_feet(Vector2i(9, 10))
	await _ticks(3)
	assert_true(location.arena_triggered, "entering the arena wakes the boss")
	if location.boss.has_meta("placeholder"):
		assert_true(bool(location.boss.get("active")), "placeholder boss activated")


func test_victory_portal_only_after_boss_death() -> void:
	var flow: GameFlow = _flow()
	flow.change_location("mycelium_sanctum", "<")
	var location: Location = flow.current_location
	assert_not_null(location.portal, "portal exists")
	assert_false(location.is_portal_active(), "inactive while the boss lives")
	flow._on_portal_entered()
	await _frames(2)
	assert_eq(flow.current_location_id, "mycelium_sanctum", "inactive portal does nothing")

	location.boss.emit_signal("died", "spore_mother")
	assert_true(flow.defeated_bosses.has("spore_mother"), "boss defeated recorded")
	assert_true(location.is_portal_active(), "portal active after the boss died")
	flow._on_portal_entered()
	await _frames(2)
	assert_eq(flow.current_location_id, "lantern_hollow", "portal leads to the town")
	assert_eq(_cell(flow), Vector2i(19, 15), "on P")
	assert_true(flow.victory_reached, "victory")
	assert_true(flow.victory_label.visible, "victory banner shown")

	flow.change_location("mycelium_sanctum", "<")
	assert_eq(flow.current_location.boss, null, "defeated boss stays dead for the run")
	assert_true(flow.current_location.is_portal_active(), "portal stays active")


func test_npc_dialogue_plays_lines_in_order() -> void:
	var flow: GameFlow = _flow()
	assert_false(flow.interact(), "nobody in range on P")
	flow.player.global_position = MapData.cell_feet(Vector2i(21, 14))
	await _ticks(1)
	var edra: Node2D = flow.current_location.get_npc("keeper_edra")
	assert_true(bool(edra.call("is_prompt_visible")), "[E] prompt over Edra")
	var lines: PackedStringArray = edra.get("dialogue")
	assert_eq(lines.size(), 3, "3 lines")
	assert_true(flow.interact(), "talk")
	assert_true(flow.dialogue.is_open(), "open")
	assert_true(flow.dialogue_box.visible, "box visible")
	assert_eq(flow.dialogue_box.call("get_speaker"), "Edra, a mécsesőr", "speaker")
	assert_eq(flow.dialogue_box.call("get_text"), lines[0], "first line")
	assert_false(flow.player.input_enabled, "player frozen while talking")
	flow.interact()
	assert_eq(flow.dialogue_box.call("get_text"), lines[1], "second line")
	flow.interact()
	assert_eq(flow.dialogue_box.call("get_text"), lines[2], "third line")
	flow.interact()
	assert_false(flow.dialogue.is_open(), "closed after the last line")
	assert_false(flow.dialogue_box.visible, "box hidden")
	assert_true(flow.player.input_enabled, "control back")


func test_interact_action_event_drives_the_dialogue() -> void:
	var flow: GameFlow = _flow()
	flow.player.global_position = MapData.cell_feet(Vector2i(21, 14))
	var event: InputEventAction = InputEventAction.new()
	event.action = &"interact"
	event.pressed = true
	flow._unhandled_input(event)
	assert_true(flow.dialogue.is_open(), "E opens the dialogue")


func test_dialogue_box_is_pixel_aligned_inside_the_canvas() -> void:
	var flow: GameFlow = _flow()
	var panel: Control = flow.dialogue_box.get_node("Panel")
	var rect: Rect2 = Rect2(panel.position, panel.size)
	assert_true(Rect2(0, 0, 640, 360).encloses(rect), "inside 640x360")
	assert_eq(rect.position, rect.position.round(), "whole-pixel position")
	assert_eq(rect.size, rect.size.round(), "whole-pixel size")


func test_command_line_start_location_spawn_and_boss_defeated() -> void:
	var flow: GameFlow = _flow(DevArgs.parse(PackedStringArray(["--start-location=spore_crypt", "--spawn=20,27"])))
	assert_eq(flow.current_location_id, "spore_crypt", "start location")
	assert_eq(_cell(flow), Vector2i(20, 27), "spawn tile")
	var sanctum: GameFlow = _flow(DevArgs.parse(PackedStringArray(["--start-location=mycelium_sanctum", "--boss-defeated"])))
	assert_eq(sanctum.current_location_id, "mycelium_sanctum", "sanctum")
	assert_true(sanctum.current_location.is_portal_active(), "portal active")
	assert_eq(sanctum.current_location.boss, null, "no boss")
	var bad: GameFlow = _flow(DevArgs.parse(PackedStringArray(["--start-location=nowhere", "--spawn=0,0"])))
	assert_eq(bad.current_location_id, "lantern_hollow", "unknown location -> town")
	assert_eq(_cell(bad), Vector2i(19, 15), "unwalkable spawn -> P")


func test_creatures_spawn_on_their_markers() -> void:
	var flow: GameFlow = _flow()
	flow.change_location("spore_crypt", "<")
	var map: MapData = flow.current_location.map
	var expected: int = map.find_glyph("E").size() + map.find_glyph("L").size()
	assert_eq(flow.current_location.creatures.size(), expected, "one creature per E/L marker")
	for creature: Node in flow.current_location.creatures:
		var cell: Vector2i = MapData.pixel_to_cell((creature as Node2D).position)
		assert_true(map.glyph_at(cell) in ["E", "L"], "creature on a spawn marker")


func test_main_scene_boots_into_the_game_flow() -> void:
	var packed: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene")) as PackedScene
	var main: Node = packed.instantiate()
	_add(main)
	var flow: GameFlow = main.get_node_or_null("GameFlow") as GameFlow
	assert_not_null(flow, "main starts the GameFlow")
	if flow != null:
		assert_eq(flow.current_location_id, "lantern_hollow", "in the town")
		assert_not_null(flow.player, "player exists")
