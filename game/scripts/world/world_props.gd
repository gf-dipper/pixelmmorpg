class_name WorldProps
extends RefCounted
## Prop visuals that are separate images, not tiles (docs/specs/M1_INTERFACES.md 3.):
## - respawn_shrine.png 64x64 (the 2x2 "S" block, the Everflame),
## - victory_portal.png 64x32 = two 32x32 frames side by side: inactive, active.
## Missing PNG -> code-drawn palette placeholder. Collision of the shrine comes from the world tile layer.

const SHRINE_TEXTURE: String = "res://assets/props/respawn_shrine/respawn_shrine.png"
const PORTAL_TEXTURE: String = "res://assets/props/victory_portal/victory_portal.png"
const T: int = MapData.TILE_SIZE


## Shrine sprite for a 2x2 block whose top-left cell is `top_left`. The Node origin is the bottom
## edge of the block (for y-sorting with characters); the sprite is drawn above it.
static func make_shrine(top_left: Vector2i) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = "RespawnShrine"
	var texture: Texture2D = WorldBuilder.load_texture(SHRINE_TEXTURE)
	if texture == null:
		texture = ImageTexture.create_from_image(_paint_shrine())
		sprite.set_meta("placeholder", true)
	sprite.texture = texture
	sprite.centered = false
	sprite.offset = Vector2(0, -2 * T)
	sprite.position = MapData.cell_to_pixel(top_left) + Vector2(0, 2 * T)
	return sprite


## Portal frames texture (64x32: inactive | active).
static func portal_texture() -> Texture2D:
	var texture: Texture2D = WorldBuilder.load_texture(PORTAL_TEXTURE)
	if texture == null:
		texture = ImageTexture.create_from_image(_paint_portal())
	return texture


static func _paint_shrine() -> Image:
	var img: Image = Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Warm light pool on the ground (dithered, binary alpha).
	for y: int in range(44, 64):
		for x: int in range(4, 60):
			var d: float = Vector2((x - 32) / 28.0, (y - 54) / 10.0).length()
			if d < 1.0 and (x + y) % 2 == 0:
				img.set_pixel(x, y, Color("e6c25a"))
	img.fill_rect(Rect2i(18, 50, 28, 10), Color("1e2226"))
	img.fill_rect(Rect2i(19, 51, 26, 8), Color("5b636a"))
	img.fill_rect(Rect2i(25, 22, 14, 30), Color("1e2226"))
	img.fill_rect(Rect2i(26, 23, 12, 28), Color("848d93"))
	img.fill_rect(Rect2i(27, 24, 3, 26), Color("b3bbbe"))
	img.fill_rect(Rect2i(21, 14, 22, 10), Color("3d2614"))
	img.fill_rect(Rect2i(22, 15, 20, 8), Color("b88a2e"))
	img.fill_rect(Rect2i(24, 4, 16, 12), Color("e0513e"))
	img.fill_rect(Rect2i(27, 2, 10, 12), Color("e6c25a"))
	img.fill_rect(Rect2i(30, 5, 4, 8), Color("fff0a8"))
	return img


static func _paint_portal() -> Image:
	var img: Image = Image.create_empty(64, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for frame: int in 2:
		var ox: int = frame * 32
		var rim: Color = Color("383e44") if frame == 0 else Color("3fd1c4")
		var core: Color = Color("1e2226") if frame == 0 else Color("a8fff2")
		img.fill_rect(Rect2i(ox + 3, 6, 26, 22), Color("1c1826"))
		img.fill_rect(Rect2i(ox + 4, 7, 24, 20), rim)
		img.fill_rect(Rect2i(ox + 8, 10, 16, 14), core)
		if frame == 1:
			img.fill_rect(Rect2i(ox + 14, 2, 4, 6), Color("a8fff2"))
			img.fill_rect(Rect2i(ox + 12, 13, 8, 8), Color("ffffff"))
	return img
