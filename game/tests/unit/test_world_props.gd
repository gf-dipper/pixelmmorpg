extends "res://tests/framework/test_case.gd"
## Prop assets and nodes (docs/specs/M1_SCALE_BPLUS.md 2., 4.): the JSON descriptor (PropDef: variants, size,
## pivot, footprint, collision, frames/fps, biomes), the legacy fallbacks (64x64 Everflame strip, 64x32 portal
## sheet), the animated shrine node, the victory portal's two states (new one-sprite format and legacy
## per-cell format), the StaticBody2D collision on the world layer.
## Uses temporary asset roots under user://, so it does not depend on which assets the Art Director has delivered.

const VictoryPortal := preload("res://scripts/world/victory_portal.gd")
const LoopingSprite := preload("res://scripts/world/looping_sprite.gd")
const TMP: String = "user://test_world_props"

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()


func _png(path: String, size: Vector2i, colour: Color = Color("5b636a")) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var img: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	img.fill(colour)
	img.save_png(path)


func _json(path: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var file: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(data))
	file.close()


func test_descriptor_is_read() -> void:
	var root: String = TMP + "_json"
	_png(root + "/tree_oak/tree_oak_a.png", Vector2i(64, 96))
	_png(root + "/tree_oak/tree_oak_b.png", Vector2i(64, 96))
	_json(root + "/tree_oak/tree_oak.json", {"id": "tree_oak",
		"variants": ["tree_oak_a.png", "tree_oak_b.png", "tree_oak_missing.png"],
		"size": [64, 96], "pivot": [32, 92], "footprint": [1, 1], "collision": {"rect": [-8, -6, 16, 8]},
		"frames": 1, "fps": 0, "biomes": ["village", "forest"]})
	var library: PropLibrary = PropLibrary.create(root)
	var def: PropDef = library.find("tree_oak")
	assert_not_null(def, "descriptor found")
	if def == null:
		return
	assert_eq(def.variant_count(), 2, "missing variant file dropped")
	assert_true(def.errors.size() == 1, "and reported: %s" % [def.errors])
	assert_eq(def.size, Vector2i(64, 96), "size")
	assert_eq(def.pivot, Vector2i(32, 92), "pivot")
	assert_eq(def.collision_rect, Rect2(-8, -6, 16, 8), "collision rect")
	assert_true(def.allows_biome("forest") and not def.allows_biome("crypt"), "biomes")
	var picks: Dictionary = {}
	for x: int in 20:
		var v: int = def.variant_for_cell(Vector2i(x, 3))
		assert_eq(v, def.variant_for_cell(Vector2i(x, 3)), "deterministic")
		picks[v] = true
	assert_eq(picks.size(), 2, "both variants used")
	assert_true(library.find("tree_pine") == null, "missing id -> null")
	var placement: Dictionary = {"id": "tree_oak", "kind": "tree", "anchor": Vector2i(3, 4), "block": Rect2i(3, 4, 1, 1),
		"pivot_px": Vector2(112, 160), "variant": 1, "collision_rect": Rect2(-8, -6, 16, 6), "def": def, "placeholder": false}
	var node: Node2D = WorldProps.make_prop(placement)
	_nodes.append(node)
	assert_eq(node.position, Vector2(112, 160), "origin = pivot")
	var sprite: Sprite2D = node.get_node("Sprite") as Sprite2D
	assert_eq(sprite.offset, Vector2(-32, -92), "sprite drawn above the pivot")
	assert_false(sprite.centered, "not centred")
	assert_false(sprite.has_meta("placeholder"), "real texture")
	var body: StaticBody2D = node.get_node("Collision") as StaticBody2D
	assert_eq(body.collision_layer, PhysicsLayers.bit(PhysicsLayers.WORLD), "world layer")
	var shape: CollisionShape2D = body.get_child(0) as CollisionShape2D
	assert_eq((shape.shape as RectangleShape2D).size, Vector2(16, 6), "trunk size")
	assert_eq(shape.position, Vector2(0, -3), "trunk centre relative to the pivot")


func test_animated_prop_uses_the_looping_sprite() -> void:
	var root: String = TMP + "_anim"
	_png(root + "/respawn_shrine/respawn_shrine.png", Vector2i(96 * 4, 96))
	_json(root + "/respawn_shrine/respawn_shrine.json", {"id": "respawn_shrine", "variants": ["respawn_shrine.png"],
		"size": [96, 96], "pivot": [48, 92], "footprint": [3, 2], "frames": 4, "fps": 6})
	var def: PropDef = PropLibrary.create(root).find("respawn_shrine")
	assert_not_null(def, "found")
	if def == null:
		return
	assert_false(def.has_collision_rect, "no rect -> whole footprint")
	assert_eq(def.effective_collision(), Rect2(-48, -64, 96, 64), "3x2 footprint around the pivot")
	var sprite: Sprite2D = WorldProps.make_sprite(def, 0)
	_nodes.append(sprite)
	assert_true(sprite.has_meta("animated"), "animated")
	assert_eq(sprite.hframes, 4, "4 frames")
	assert_eq(float(sprite.get("fps")), 6.0, "fps from the JSON")
	sprite.call("_process", 0.2)
	assert_eq(sprite.frame, 1, "advances")


func test_legacy_shrine_strip_is_the_fallback() -> void:
	var root: String = TMP + "_legacy"
	_png(root + "/respawn_shrine/respawn_shrine_anim.png", Vector2i(256, 64))
	var def: PropDef = PropLibrary.create(root).find("respawn_shrine")
	assert_not_null(def, "legacy strip used")
	if def == null:
		return
	assert_true(def.is_legacy, "legacy")
	assert_eq(def.frames, 4, "4 x 64x64 frames")
	assert_eq(def.fps, PropLibrary.LEGACY_SHRINE_FPS, "flicker rate")
	assert_eq(def.pivot, Vector2i(32, 64), "origin at the bottom middle")
	var bad_root: String = TMP + "_legacy_bad"
	_png(bad_root + "/respawn_shrine/respawn_shrine_anim.png", Vector2i(100, 64))
	_png(bad_root + "/respawn_shrine/respawn_shrine.png", Vector2i(64, 64))
	var still: PropDef = PropLibrary.create(bad_root).find("respawn_shrine")
	assert_not_null(still, "static image when the strip is malformed")
	if still != null:
		assert_eq(still.frames, 1, "one frame")


func test_frame_loop() -> void:
	assert_eq(LoopingSprite.frame_at(0.0, 6.0, 4), 0, "starts on frame 0")
	assert_eq(LoopingSprite.frame_at(0.17, 6.0, 4), 1, "second frame after 1/6 s")
	assert_eq(LoopingSprite.frame_at(0.5, 6.0, 4), 3, "fourth frame")
	assert_eq(LoopingSprite.frame_at(0.7, 6.0, 4), 0, "wraps around")
	assert_eq(LoopingSprite.frame_at(5.0, 6.0, 1), 0, "single frame stays")


func test_portal_new_format_is_one_sprite_with_two_states() -> void:
	var map: MapData = MapData.from_text("....\n.WW.\n....", WorldData.load_from().legend)
	var placer: PropPlacer = PropPlacer.place(map, "crypt_sanctum", PropLibrary.from_defs({}))
	var portal: Node2D = WorldProps.make_prop(placer.by_kind("portal")[0])
	_nodes.append(portal)
	var sprites: Array[Sprite2D] = portal.call("sprites")
	assert_eq(sprites.size(), 1, "one sprite for the W block")
	assert_eq(portal.position, Vector2(64, 64), "origin: bottom middle of the block")
	assert_eq(sprites[0].hframes, 2, "two states")
	assert_eq(sprites[0].frame, 0, "inactive first")
	portal.call("set_active", true)
	assert_eq(sprites[0].frame, 1, "active")
	assert_true(bool(portal.call("is_active")), "is_active")
	assert_eq(portal.get_children().filter(func(n: Node) -> bool: return n is StaticBody2D).size(), 0, "no collision")


func test_portal_legacy_sheet_is_one_sprite_per_cell() -> void:
	var root: String = TMP + "_portal"
	_png(root + "/victory_portal/victory_portal.png", Vector2i(64, 32))
	var library: PropLibrary = PropLibrary.create(root)
	var def: PropDef = library.find("victory_portal")
	assert_not_null(def, "legacy sheet")
	if def == null:
		return
	assert_true(def.is_legacy, "legacy")
	var map: MapData = MapData.from_text("....\n.WW.\n....", WorldData.load_from().legend)
	var placer: PropPlacer = PropPlacer.place(map, "crypt_sanctum", library)
	var portal: Node2D = WorldProps.make_prop(placer.by_kind("portal")[0])
	_nodes.append(portal)
	var sprites: Array[Sprite2D] = portal.call("sprites")
	assert_eq(sprites.size(), 2, "one sprite per W cell")
	assert_eq(sprites[0].global_position if sprites[0].is_inside_tree() else portal.position + sprites[0].position,
		Vector2(32, 32), "at the cell's top-left")
	portal.call("set_active", true)
	for sprite: Sprite2D in sprites:
		assert_eq(sprite.frame, 1, "active frame after activation")
