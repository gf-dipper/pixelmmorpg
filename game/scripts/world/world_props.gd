class_name WorldProps
extends RefCounted
## Builds the prop Nodes from PropPlacer placements (docs/specs/M1_SCALE_BPLUS.md 4.1):
## - a Node2D whose origin is the prop's pivot (the y-sort point), placed under the Location's y-sorted
##   Entities/Props node, so characters and props sort together (a character above the pivot is drawn
##   behind the canopy / roof, below it in front);
## - the sprite: Sprite2D (or the looping sprite when frames > 1 and fps > 0), offset = -pivot,
##   hframes = frames; placeholder props use the code-drawn image of the PropDef;
## - the collision: a StaticBody2D on the "world" physics layer with the placement's collision_rect
##   (relative to the pivot); none when the rect is empty (houses and forest walls collide by tiles);
## - the victory portal: victory_portal.gd (frame 0 inactive, 1 active), see make_portal.
## Missing textures fall back to the placeholder, never crash.

const LoopingSprite := preload("res://scripts/world/looping_sprite.gd")
const VictoryPortal := preload("res://scripts/world/victory_portal.gd")
const PlaceholderPropPainter := preload("res://scripts/world/placeholder_prop_painter.gd")


## The prop Node of `placement` (PropPlacer). The portal kind returns a victory_portal.gd node.
static func make_prop(placement: Dictionary) -> Node2D:
	if str(placement.get("kind", "")) == "portal":
		return make_portal(placement)
	var def: PropDef = placement["def"]
	var anchor: Vector2i = placement["anchor"]
	var root: Node2D = Node2D.new()
	root.name = "%s_%d_%d" % [str(placement["id"]), anchor.x, anchor.y]
	root.position = placement["pivot_px"]
	root.set_meta("prop_id", str(placement["id"]))
	root.set_meta("kind", str(placement["kind"]))
	if bool(placement.get("placeholder", false)):
		root.set_meta("placeholder", true)
	var sprite: Sprite2D = make_sprite(def, int(placement.get("variant", 0)), placement)
	root.add_child(sprite)
	var rect: Rect2 = placement.get("collision_rect", Rect2())
	if rect.has_area():
		root.add_child(make_body(rect))
	return root


## The sprite of `def` (variant `variant`), offset so the pivot is at the Node origin.
static func make_sprite(def: PropDef, variant: int, placement: Dictionary = {}) -> Sprite2D:
	var texture: Texture2D = def.texture(variant)
	var used: PropDef = def
	if texture == null:
		push_warning("WorldProps: %s has no usable texture, using the placeholder" % def.id)
		used = PlaceholderPropPainter.make_def(def.id, (placement.get("block", Rect2i(0, 0, 1, 1)) as Rect2i).size,
			int(placement.get("door_col", -1)))
		texture = used.texture(0)
	var animated: bool = used.frames > 1 and used.fps > 0.0
	var sprite: Sprite2D = LoopingSprite.new() if animated else Sprite2D.new()
	sprite.name = "Sprite"
	sprite.texture = texture
	sprite.centered = false
	sprite.hframes = used.frames
	sprite.offset = -Vector2(used.pivot)
	if animated:
		sprite.set("fps", used.fps)
		sprite.set_meta("animated", true)
	if used.is_placeholder:
		sprite.set_meta("placeholder", true)
	return sprite


## The asset's ground shadow ("shadow": {"ellipse": [dx, dy, rx, ry]}, relative to the pivot) as an engine-drawn
## GroundShadow, or null. The Location puts it under FloorProps, so it is always drawn below the characters.
static func make_shadow(placement: Dictionary) -> Node2D:
	var def: PropDef = placement.get("def")
	if def == null or not def.has_shadow:
		return null
	var shadow: GroundShadow = GroundShadow.new()
	var anchor: Vector2i = placement.get("anchor", Vector2i.ZERO)
	shadow.name = "Shadow_%s_%d_%d" % [str(placement.get("id", "")), anchor.x, anchor.y]
	shadow.size = Vector2i(roundi(def.shadow.z * 2.0), roundi(def.shadow.w * 2.0))
	shadow.position = (placement["pivot_px"] as Vector2) + Vector2(def.shadow.x, def.shadow.y)
	return shadow


## StaticBody2D on the "world" layer covering `rect` (relative to the parent's origin).
static func make_body(rect: Rect2) -> StaticBody2D:
	var body: StaticBody2D = StaticBody2D.new()
	body.name = "Collision"
	body.collision_layer = PhysicsLayers.bit(PhysicsLayers.WORLD)
	body.collision_mask = 0
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = rect.size
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.position = rect.get_center()
	body.add_child(collision)
	return body


## The victory portal of a "W" placement: one sprite for the whole block (new format, frames 0/1),
## or the legacy one-32x32-sprite-per-cell sheet.
static func make_portal(placement: Dictionary) -> Node2D:
	var portal: Node2D = VictoryPortal.new()
	portal.name = "VictoryPortal"
	portal.call("setup_placement", placement)
	return portal
