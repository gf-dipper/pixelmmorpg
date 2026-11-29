extends "res://tests/framework/test_case.gd"
## WorldProps: the animated Everflame (respawn_shrine_anim.png, 4 x 64x64 frames) and the victory
## portal's two states (victory_portal.png, 2 x 32x32: inactive | active) from the real assets.

const VictoryPortal := preload("res://scripts/world/victory_portal.gd")
const LoopingSprite := preload("res://scripts/world/looping_sprite.gd")

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			node.free()
	_nodes.clear()


func test_shrine_uses_the_animated_strip() -> void:
	var shrine: Sprite2D = WorldProps.make_shrine(Vector2i(19, 12))
	_nodes.append(shrine)
	assert_true(shrine.has_meta("animated"), "animated strip used")
	assert_false(shrine.has_meta("placeholder"), "real asset, not the placeholder")
	assert_eq(shrine.hframes, 4, "4 flame frames")
	assert_eq(shrine.texture.get_size(), Vector2(256, 64), "256x64 strip")
	assert_eq(shrine.position, Vector2(19 * 32, 14 * 32), "origin at the bottom of the 2x2 block")
	assert_eq(shrine.offset, Vector2(0, -64), "drawn above the origin")
	assert_eq(float(shrine.get("fps")), WorldProps.SHRINE_FPS, "flicker rate")


func test_shrine_animation_loops_over_the_frames() -> void:
	assert_eq(LoopingSprite.frame_at(0.0, 6.0, 4), 0, "starts on frame 0 (= the static image)")
	assert_eq(LoopingSprite.frame_at(0.17, 6.0, 4), 1, "second frame after 1/6 s")
	assert_eq(LoopingSprite.frame_at(0.5, 6.0, 4), 3, "fourth frame")
	assert_eq(LoopingSprite.frame_at(0.7, 6.0, 4), 0, "wraps around")
	assert_eq(LoopingSprite.frame_at(5.0, 6.0, 1), 0, "single frame stays")
	var shrine: Sprite2D = WorldProps.make_shrine(Vector2i(0, 0))
	_nodes.append(shrine)
	shrine.call("_process", 0.2)
	assert_eq(shrine.frame, 1, "_process advances the frame")
	shrine.call("_process", 0.5)
	assert_eq(shrine.frame, 0, "and loops (0.7 s)")


func test_portal_has_an_inactive_and_an_active_frame() -> void:
	var texture: Texture2D = WorldProps.portal_texture()
	assert_eq(texture.get_size(), Vector2(64, 32), "real 64x32 portal sheet")
	var portal: Node2D = VictoryPortal.new()
	_nodes.append(portal)
	portal.call("setup", [Vector2i(9, 2), Vector2i(10, 2)], texture)
	var sprites: Array[Node] = portal.get_children()
	assert_eq(sprites.size(), 2, "one sprite per W cell")
	for sprite: Sprite2D in sprites:
		assert_eq(sprite.hframes, 2, "two states")
		assert_eq(sprite.frame, 0, "inactive frame first")
	portal.call("set_active", true)
	for sprite: Sprite2D in sprites:
		assert_eq(sprite.frame, 1, "active frame after activation")
	var image: Image = texture.get_image()
	assert_true(image.get_region(Rect2i(0, 0, 32, 32)).get_data() != image.get_region(Rect2i(32, 0, 32, 32)).get_data(),
		"the two frames differ")
