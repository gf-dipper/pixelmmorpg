extends "res://tests/framework/test_case.gd"
## BUG-0007 regression: engine-drawn ground visuals (z_index -1: slam ring, creature telegraph,
## ground shadows) must render above the location's tile layers in every real location.

const LOCATION_SCENE: String = "res://scenes/world/location.tscn"
const GROUND_VISUAL_Z: int = -1


func test_tile_layers_are_below_ground_visuals() -> void:
	var location: Node = (load(LOCATION_SCENE) as PackedScene).instantiate()
	for layer_name: String in ["Ground", "World"]:
		var layer: CanvasItem = location.get_node(layer_name) as CanvasItem
		assert_not_null(layer, "%s layer exists" % layer_name)
		if layer != null:
			assert_true(layer.z_index < GROUND_VISUAL_Z,
				"%s z_index (%d) must be below ground visuals (%d)" % [layer_name, layer.z_index, GROUND_VISUAL_Z])
			assert_false(layer.z_as_relative and layer.z_index >= GROUND_VISUAL_Z, "%s not relative above" % layer_name)
	location.free()


func test_entity_ground_visuals_stay_above_floor_props() -> void:
	# Shadows and telegraphs keep z -1; floor props (z 0) and characters stay above them.
	for path: String in ["res://scenes/entities/player.tscn", "res://scenes/entities/enemy.tscn",
			"res://scenes/entities/boss_spore_mother.tscn"]:
		var node: Node = (load(path) as PackedScene).instantiate()
		var found: bool = false
		for child: Node in node.find_children("*", "CanvasItem", true, false):
			if (child as CanvasItem).z_index == GROUND_VISUAL_Z:
				found = true
		assert_true(found, "%s has a ground visual at z %d" % [path, GROUND_VISUAL_Z])
		node.free()
