extends "res://tests/framework/test_case.gd"
## DevArgs parsing, DialogueState, NPC scene, WorldData scene mapping, placeholder creature.

const NPC_SCENE: String = "res://scenes/entities/npc.tscn"
const PlaceholderCreature := preload("res://scripts/world/placeholder_creature.gd")

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func test_dev_args_parse() -> void:
	var args: DevArgs = DevArgs.parse(PackedStringArray([
		"--start-location=spore_crypt", "--spawn=12, 7", "--boss-defeated", "--dialogue=scout_liss",
		"--qa-screenshot=/tmp/x.png", "--qa-frames=5", "--dev-scene=movement_test"]))
	assert_true(args.errors.is_empty(), "no errors: %s" % "; ".join(args.errors))
	assert_eq(args.start_location, "spore_crypt", "location")
	assert_eq(args.spawn_cell, Vector2i(12, 7), "spawn")
	assert_true(args.boss_defeated, "boss defeated")
	assert_eq(args.open_dialogue, "scout_liss", "dialogue")
	assert_eq(args.screenshot_path, "/tmp/x.png", "screenshot")
	assert_eq(args.screenshot_frames, 5, "frames")
	assert_eq(args.dev_scene, "res://scenes/dev/movement_test.tscn", "dev scene alias")


func test_dev_args_defaults_and_errors() -> void:
	var empty: DevArgs = DevArgs.parse(PackedStringArray())
	assert_eq(empty.start_location, "", "default location")
	assert_eq(empty.spawn_cell, MapData.NO_CELL, "default spawn")
	assert_eq(empty.screenshot_frames, DevArgs.DEFAULT_SCREENSHOT_FRAMES, "default frames")
	var bad: DevArgs = DevArgs.parse(PackedStringArray(["--spawn=a,b", "--qa-frames=0", "--what"]))
	assert_eq(bad.errors.size(), 3, "3 errors")
	assert_eq(bad.spawn_cell, MapData.NO_CELL, "bad spawn ignored")


func test_dialogue_state_progression() -> void:
	var state: DialogueState = DialogueState.new()
	var seen: Array[String] = []
	var finished: Array[int] = [0]
	state.line_changed.connect(func(_s: String, text: String, _i: int, _t: int) -> void: seen.append(text))
	state.finished.connect(func() -> void: finished[0] += 1)
	assert_false(state.is_open(), "closed initially")
	assert_true(state.start("Liss", PackedStringArray(["a", "b"])), "opens")
	assert_eq(state.current_line(), "a", "first")
	assert_true(state.advance(), "second line")
	assert_false(state.advance(), "closed after the last")
	assert_false(state.advance(), "advance when closed is a no-op")
	assert_eq(seen, ["a", "b"] as Array[String], "lines in order")
	assert_eq(finished[0], 1, "finished once")
	assert_false(state.start("x", PackedStringArray()), "empty dialogue does not open")


func test_npc_scene_configures_and_uses_a_placeholder_without_assets() -> void:
	var npc: Node2D = (load(NPC_SCENE) as PackedScene).instantiate() as Node2D
	npc.call("configure", {"id": "scout_liss", "name": "Liss", "facing": "left", "dialogue": ["x", "y"]})
	npc.position = Vector2(100, 100)
	_add(npc)
	assert_eq(npc.get("display_name"), "Liss", "name")
	assert_eq((npc.get("dialogue") as PackedStringArray).size(), 2, "dialogue lines")
	var sprite: AnimatedSprite2D = npc.get_node("Visual/AnimatedSprite2D")
	assert_not_null(sprite.sprite_frames, "has frames")
	assert_true(sprite.is_playing(), "idle plays")
	assert_true(bool(npc.call("can_interact", Vector2(100, 130))), "in range")
	assert_false(bool(npc.call("can_interact", Vector2(100, 160))), "out of range")
	var body: StaticBody2D = npc.get_node("Body")
	assert_eq(body.collision_layer, PhysicsLayers.bit(PhysicsLayers.WORLD), "blocks like a wall")
	var area: Area2D = npc.get_node("InteractArea")
	assert_eq(area.collision_layer, PhysicsLayers.bit(PhysicsLayers.INTERACTABLE), "interactable layer")


func test_creature_scene_mapping_by_role() -> void:
	assert_eq(WorldData.scene_for_creature({"id": "sporeling", "role": "enemy"}), "res://scenes/entities/enemy.tscn", "enemy")
	assert_eq(WorldData.scene_for_creature({"id": "crypt_sporeling", "role": "elite"}), "res://scenes/entities/enemy.tscn", "elite")
	assert_eq(WorldData.scene_for_creature({"id": "spore_mother", "role": "boss"}), "res://scenes/entities/boss_spore_mother.tscn", "boss")
	assert_eq(WorldData.scene_for_creature({"id": "x", "role": "?"}), "", "unknown")


func test_placeholder_creature_contract() -> void:
	var creature: Node2D = PlaceholderCreature.new()
	_add(creature)
	creature.call("configure", {"id": "spore_mother", "role": "boss", "hp": 450})
	var died: Array[String] = []
	creature.connect("died", func(id: String) -> void: died.append(id))
	creature.call("activate")
	assert_true(bool(creature.get("active")), "activates")
	creature.call("kill")
	creature.call("kill")
	assert_eq(died, ["spore_mother"] as Array[String], "died once with the id")


func _add(node: Node) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(node)
	_nodes.append(node)
