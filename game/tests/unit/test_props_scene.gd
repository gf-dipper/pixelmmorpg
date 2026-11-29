extends "res://tests/framework/test_case.gd"
## Props in the Location scene (docs/specs/M1_SCALE_BPLUS.md 4.1, 5.): the props and the characters share the
## y-sorted Entities parent (Entities/Props is a y-sorted child, Godot sorts nested y-sort children together),
## every prop's origin is its pivot, so a character above the pivot (smaller y) sorts behind the tree and below
## it in front; the trunk is a StaticBody2D the player cannot walk through; missing assets give placeholders.

const LOCATION_SCENE: String = "res://scenes/world/location.tscn"
const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const D := Direction4.Dir

var _nodes: Array[Node] = []
var _world: WorldData = null


func before_each() -> void:
	_world = WorldData.load_from()


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _location(id: String) -> Location:
	var location: Location = (load(LOCATION_SCENE) as PackedScene).instantiate() as Location
	location.setup(_world.location(id), _world, {})
	(Engine.get_main_loop() as SceneTree).root.add_child(location)
	_nodes.append(location)
	return location


func _ticks(count: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in count:
		await tree.physics_frame


func _lone_tree_with_open_cell_below(location: Location) -> Node2D:
	for node: Node2D in location.props:
		if str(node.get_meta("kind", "")) != "tree":
			continue
		var cell: Vector2i = MapData.pixel_to_cell(node.position - Vector2(0, 1))
		var below: Vector2i = cell + Vector2i(0, 1)
		var below2: Vector2i = cell + Vector2i(0, 2)
		if location.map.is_walkable(below) and location.map.is_walkable(below2) \
				and not location.map.is_trigger(below) and not location.map.is_trigger(below2):
			return node
	return null


func test_props_are_built_in_the_shared_y_sorted_parent() -> void:
	for id: String in _world.location_ids:
		var location: Location = _location(id)
		assert_true(location.entities.y_sort_enabled, "%s: Entities y-sorted" % id)
		assert_eq(location.props_root.get_parent(), location.entities, "%s: Props under Entities" % id)
		assert_true(location.props_root.y_sort_enabled, "%s: Props y-sorted (sorted together with the characters)" % id)
		assert_eq(location.props.size(), location.prop_placer.placements.size(), "%s: one node per placement" % id)
		for i: int in location.props.size():
			var node: Node2D = location.props[i]
			assert_eq(node.get_parent(), location.props_root, "%s: prop under Props" % id)
			assert_eq(node.position, location.prop_placer.placements[i]["pivot_px"], "%s: origin = pivot" % id)
			assert_eq(node.z_index, 0, "%s: same z as the characters" % id)
			assert_eq(node.position, node.position.round(), "%s: whole pixels" % id)
	assert_eq(_location("lantern_hollow").shrines.size(), 1, "one shrine")
	assert_not_null(_location("mycelium_sanctum").portal, "portal")


func test_character_above_the_pivot_sorts_behind_below_in_front() -> void:
	var location: Location = _location("lantern_hollow")
	var tree: Node2D = _lone_tree_with_open_cell_below(location)
	assert_not_null(tree, "a lone tree with open ground below")
	if tree == null:
		return
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	location.add_player(player, tree.position + Vector2(20, -6))
	# Same y-sorted hierarchy, same z: Godot draws the lower y first.
	assert_true(location.entities.is_ancestor_of(tree) and location.entities.is_ancestor_of(player), "shared y-sort root")
	assert_eq(player.z_index, tree.z_index, "same z_index")
	assert_false(player.top_level or tree.top_level, "no top_level escape from the sort")
	assert_true(player.global_position.y < tree.global_position.y, "above the pivot -> drawn behind the tree")
	player.position = tree.position + Vector2(0, 20)
	assert_true(player.global_position.y > tree.global_position.y, "below the pivot -> drawn in front")
	var sprite: Sprite2D = tree.get_node("Sprite") as Sprite2D
	assert_true(sprite.offset.y <= -80.0, "the canopy reaches above the character's head (B-size)")


func test_player_cannot_walk_through_the_trunk() -> void:
	var location: Location = _location("lantern_hollow")
	var tree: Node2D = _lone_tree_with_open_cell_below(location)
	assert_not_null(tree, "a lone tree with open ground below")
	if tree == null:
		return
	var cell: Vector2i = MapData.pixel_to_cell(tree.position - Vector2(0, 1))
	assert_false(WorldBuilder.cell_has_collision(location.world_layer, cell), "lone tree cell: no tile collider")
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	var start: Vector2 = Vector2(tree.position.x, MapData.cell_feet(cell + Vector2i(0, 2)).y)
	location.add_player(player, start)
	player.input_enabled = false
	player.external_intent = D.UP
	await _ticks(90)
	player.external_intent = D.NONE
	var trunk: CollisionShape2D = tree.get_node("Collision").get_child(0) as CollisionShape2D
	var trunk_bottom: float = tree.position.y + trunk.position.y + (trunk.shape as RectangleShape2D).size.y / 2.0
	assert_true(player.position.y < start.y - 16.0, "walked up (%s -> %s)" % [start, player.position])
	# The feet collider is 8 px tall above the feet point: blocked at the trunk's bottom edge.
	assert_true(player.position.y - 8.0 >= trunk_bottom - 0.5, "stopped at the trunk: feet %s, trunk bottom %s" % [
		player.position, trunk_bottom])


func test_missing_assets_give_visible_placeholders_without_crashing() -> void:
	var location: Location = _location("whispering_wilds")
	var placeholders: int = 0
	for node: Node2D in location.props:
		var sprite: Sprite2D = node.get_node_or_null("Sprite") as Sprite2D
		if sprite == null:
			continue
		assert_not_null(sprite.texture, "%s has a texture" % node.name)
		if node.has_meta("placeholder"):
			placeholders += 1
			assert_true(sprite.has_meta("placeholder"), "%s: placeholder sprite" % node.name)
	var missing: int = 0
	for p: Dictionary in location.prop_placer.placements:
		if bool(p["placeholder"]):
			missing += 1
	assert_eq(placeholders, missing, "every missing asset is a placeholder node")
