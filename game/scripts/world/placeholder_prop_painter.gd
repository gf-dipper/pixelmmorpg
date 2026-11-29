extends RefCounted
## Code-drawn placeholder props in the B+ size (docs/specs/M1_SCALE_BPLUS.md 4.7), used when
## game/assets/props/<id>/ is missing. Flat, readable shapes from the studio base palette, binary alpha,
## 1 px dark outline: they show the intended proportion (tree ~64x90 next to a 49 px character, house wall
## 2 tiles + roof on the whole block, Everflame ~96 px) until the Art Director's assets arrive.
## make_def(id, footprint, door_col) -> PropDef (is_placeholder = true, `images` = the variants).

const T: int = 32

const C_OUTLINE: Color = Color("1c1826")
const C_SHADOW: Color = Color("0f2419")
const C_FOLIAGE_DEEP: Color = Color("1d4027")
const C_GRASS_DARK: Color = Color("2f6633")
const C_GRASS: Color = Color("4f8f3c")
const C_GRASS_LIGHT: Color = Color("80b84a")
const C_LEAF_LIGHT: Color = Color("bfe07a")
const C_WOOD_DARK: Color = Color("4f2c19")
const C_WOOD: Color = Color("7a4625")
const C_WOOD_LIGHT: Color = Color("a86a3a")
const C_EARTH_LIGHT: Color = Color("c9a77c")
const C_PLASTER: Color = Color("e0c9a0")
const C_ROOF: Color = Color("b0283a")
const C_ROOF_DARK: Color = Color("70182b")
const C_STONE_DARKEST: Color = Color("1e2226")
const C_STONE_DARK: Color = Color("383e44")
const C_STONE: Color = Color("5b636a")
const C_STONE_LIGHT: Color = Color("848d93")
const C_STONE_PALE: Color = Color("b3bbbe")
const C_GOLD: Color = Color("b88a2e")
const C_FLAME: Color = Color("e6c25a")
const C_FLAME_HOT: Color = Color("fff0a8")
const C_FLAME_RED: Color = Color("e0513e")
const C_SPORE: Color = Color("3fd1c4")
const C_SPORE_LIGHT: Color = Color("a8fff2")
const C_VIOLET: Color = Color("53296e")
const C_BONE: Color = Color("d8d0b8")
const C_PRODUCE: Color = Color("e0513e")
const C_WINDOW: Color = Color("e6c25a")

## Collision (relative to the pivot) of the placeholder props: the trunk / the foot of the object.
const TRUNK: Rect2 = Rect2(-8, -8, 16, 8)
const OLD_TRUNK: Rect2 = Rect2(-12, -10, 24, 10)
const SMALL_FOOT: Rect2 = Rect2(-11, -12, 22, 12)
const LAMP_FOOT: Rect2 = Rect2(-5, -6, 10, 6)
const PILLAR_FOOT: Rect2 = Rect2(-12, -14, 24, 14)


## Placeholder definition for `prop_id` covering `footprint` tiles (houses, shrine, portal use it;
## 1x1 props ignore it). `door_col` = the door column inside a house block (-1 = none).
static func make_def(prop_id: String, footprint: Vector2i = Vector2i.ONE, door_col: int = -1) -> PropDef:
	var def: PropDef = PropDef.new()
	def.id = prop_id
	def.is_placeholder = true
	def.footprint = Vector2i(maxi(1, footprint.x), maxi(1, footprint.y))
	def.has_collision_rect = true
	if prop_id == "tree_old":
		_shape(def, Vector2i(96, 128), OLD_TRUNK)
		def.footprint = Vector2i.ONE
		def.images.append(_tree(96, 128, 44, 2, 0))
	elif prop_id == "tree_pine":
		_shape(def, Vector2i(48, 96), TRUNK)
		def.footprint = Vector2i.ONE
		for v: int in 3:
			def.images.append(_pine(48, 96, v))
	elif prop_id.begins_with("tree_") or prop_id == "forest_wall":
		_shape(def, Vector2i(64, 96), TRUNK)
		def.footprint = Vector2i.ONE
		for v: int in 3:
			def.images.append(_tree(64, 96 - v * 8, 30 - v * 2, 1, v))
	elif prop_id.begins_with("house_"):
		var w: int = def.footprint.x * T
		var h: int = def.footprint.y * T + T  # + chimney headroom
		def.size = Vector2i(w, h)
		def.pivot = Vector2i(w / 2, h)
		def.collision_rect = PropDef.footprint_rect(def.footprint)
		def.images.append(_house(def.footprint, door_col))
	elif prop_id == "respawn_shrine":
		var w: int = maxi(96, def.footprint.x * T)
		def.size = Vector2i(w, 112)
		def.pivot = Vector2i(w / 2, 112)
		def.has_collision_rect = false
		def.frames = 4
		def.fps = 6.0
		def.images.append(_shrine(w, 112, 4))
	elif prop_id == "victory_portal":
		var w: int = maxi(T, def.footprint.x * T)
		def.size = Vector2i(w, 64)
		def.pivot = Vector2i(w / 2, 64)
		def.collision_rect = Rect2()
		def.frames = 2
		def.images.append(_portal(w, 64))
	elif prop_id == "lamp_post":
		_shape(def, Vector2i(16, 64), LAMP_FOOT)
		def.images.append(_lamp())
	elif prop_id == "crypt_pillar":
		_shape(def, Vector2i(32, 80), PILLAR_FOOT)
		def.images.append(_pillar())
	elif prop_id == "barrel":
		_shape(def, Vector2i(32, 48), SMALL_FOOT)
		def.images.append(_barrel())
	elif prop_id == "crate_stack":
		_shape(def, Vector2i(32, 48), SMALL_FOOT)
		def.images.append(_crates(2))
	elif prop_id == "produce_crate":
		_shape(def, Vector2i(48, 32), Rect2(-14, -12, 28, 12))
		def.images.append(_produce())
	elif prop_id == "rock" or prop_id == "crypt_rubble":
		_shape(def, Vector2i(32, 32), SMALL_FOOT)
		def.images.append(_rock(prop_id == "crypt_rubble"))
	elif prop_id == "crypt_bones":
		_shape(def, Vector2i(32, 32), SMALL_FOOT)
		def.images.append(_bones())
	else:
		# crate and anything unknown: a 1-tile box.
		_shape(def, Vector2i(32, 32), SMALL_FOOT)
		def.images.append(_crates(1))
	return def


static func _shape(def: PropDef, size: Vector2i, collision: Rect2) -> void:
	def.size = size
	def.pivot = Vector2i(size.x / 2, size.y)
	def.collision_rect = collision


# --- drawing helpers ---------------------------------------------------------

static func _image(w: int, h: int) -> Image:
	var img: Image = Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


## Filled rectangle with a 1 px outline.
static func _box(img: Image, rect: Rect2i, fill: Color, outline: Color = C_OUTLINE) -> void:
	img.fill_rect(rect, outline)
	if rect.size.x > 2 and rect.size.y > 2:
		img.fill_rect(rect.grow(-1), fill)


## Filled ellipse (centre cx, cy; radii rx, ry) with an outline ring, clipped to the image.
static func _ellipse(img: Image, cx: float, cy: float, rx: float, ry: float, fill: Color,
		outline: Color = C_OUTLINE) -> void:
	for y: int in range(floori(cy - ry - 1), ceili(cy + ry + 2)):
		for x: int in range(floori(cx - rx - 1), ceili(cx + rx + 2)):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			var d: float = Vector2((x + 0.5 - cx) / (rx + 1.0), (y + 0.5 - cy) / (ry + 1.0)).length()
			var inner: float = Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length()
			if inner <= 1.0:
				img.set_pixel(x, y, fill)
			elif d <= 1.0:
				img.set_pixel(x, y, outline)


## Dithered ground shadow under a prop (binary alpha).
static func _shadow(img: Image, cx: float, cy: float, rx: float, ry: float) -> void:
	for y: int in range(floori(cy - ry), ceili(cy + ry + 1)):
		for x: int in range(floori(cx - rx), ceili(cx + rx + 1)):
			if x < 0 or y < 0 or x >= img.get_width() or y >= img.get_height():
				continue
			if Vector2((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry).length() <= 1.0 and (x + y) % 2 == 0:
				img.set_pixel(x, y, C_SHADOW)


# --- shapes ------------------------------------------------------------------------

## Broadleaf tree: shadow, trunk, round canopy with a lit upper-left and a dark lower-right.
static func _tree(w: int, h: int, radius: int, trunk_half: int, variant: int) -> Image:
	var img: Image = _image(w, h)
	var cx: float = w / 2.0
	_shadow(img, cx, h - 3, radius * 0.55, 3)
	var trunk_top: int = h - radius - 4
	_box(img, Rect2i(int(cx) - 5 - trunk_half * 2, trunk_top, 10 + trunk_half * 4, h - 2 - trunk_top), C_WOOD)
	img.fill_rect(Rect2i(int(cx) - 3 - trunk_half * 2, trunk_top + 1, 2, h - 4 - trunk_top), C_WOOD_LIGHT)
	var cy: float = radius + 2.0
	_ellipse(img, cx, cy, radius, radius * 0.92, C_GRASS_DARK)
	_ellipse(img, cx - radius * 0.18, cy - radius * 0.2, radius * 0.72, radius * 0.62, C_GRASS, C_GRASS)
	_ellipse(img, cx - radius * 0.35, cy - radius * 0.42, radius * 0.3, radius * 0.24, C_GRASS_LIGHT, C_GRASS_LIGHT)
	# A few leaf clumps so the variants differ.
	for i: int in 3 + variant:
		var a: float = TAU * float(i) / float(3 + variant) + variant
		_ellipse(img, cx + cos(a) * radius * 0.55, cy + sin(a) * radius * 0.5, 4, 3, C_FOLIAGE_DEEP, C_FOLIAGE_DEEP)
	img.set_pixel(int(cx - radius * 0.4), int(cy - radius * 0.5), C_LEAF_LIGHT)
	return img


## Pine: shadow, trunk, three stacked triangles.
static func _pine(w: int, h: int, variant: int) -> Image:
	var img: Image = _image(w, h)
	var cx: int = w / 2
	_shadow(img, cx, h - 3, 12, 3)
	_box(img, Rect2i(cx - 4, h - 22, 8, 20), C_WOOD)
	var tiers: int = 3
	var top: int = 4 + variant * 4
	var bottom: int = h - 18
	var tier_h: int = (bottom - top) / tiers
	for t: int in tiers:
		var y0: int = top + t * tier_h - (t * 4)
		var y1: int = y0 + tier_h + 8
		for y: int in range(y0, mini(y1, h)):
			var half: int = int(float(y - y0) / float(y1 - y0) * (w / 2 - 2 - (tiers - 1 - t) * 3)) + 1
			img.fill_rect(Rect2i(cx - half - 1, y, 2 * half + 2, 1), C_OUTLINE)
			if half > 1:
				img.fill_rect(Rect2i(cx - half, y, half, 1), C_GRASS)
				img.fill_rect(Rect2i(cx, y, half, 1), C_FOLIAGE_DEEP)
	return img


## House covering the whole block: roof over the upper rows, a 2-tile timbered wall at the bottom,
## a door (30x50) in the door column, windows, a chimney in the headroom above the block.
static func _house(fp: Vector2i, door_col: int) -> Image:
	var w: int = fp.x * T
	var block_h: int = fp.y * T
	var img: Image = _image(w, block_h + T)
	var top: int = T  # block top inside the image (chimney headroom above)
	var wall_h: int = mini(64, block_h - 16)
	var wall_top: int = top + block_h - wall_h
	# Chimney.
	_box(img, Rect2i(w - 3 * T / 2 - 10, top - 22, 16, 30), C_STONE)
	# Roof (overhangs the wall by 4 px).
	_box(img, Rect2i(1, top, w - 2, wall_top - top + 4), C_ROOF)
	for y: int in range(top + 6, wall_top, 6):
		img.fill_rect(Rect2i(2, y, w - 4, 1), C_ROOF_DARK)
	img.fill_rect(Rect2i(2, top + 1, w - 4, 2), Color("d84a4a"))
	# Wall.
	_box(img, Rect2i(4, wall_top + 4, w - 8, wall_h - 4), C_PLASTER)
	img.fill_rect(Rect2i(5, block_h + top - 6, w - 10, 5), C_STONE)
	for x: int in range(4, w - 4, T):
		img.fill_rect(Rect2i(x, wall_top + 4, 3, wall_h - 8), C_WOOD)
	# Windows on every other tile column, the door in its column.
	for col: int in fp.x:
		var x0: int = col * T
		if col == door_col:
			_box(img, Rect2i(x0 + 1, top + block_h - 52, 30, 50), C_WOOD)
			img.fill_rect(Rect2i(x0 + 4, top + block_h - 48, 2, 44), C_WOOD_LIGHT)
			img.fill_rect(Rect2i(x0 + 24, top + block_h - 28, 2, 3), C_GOLD)
		elif col % 2 == 1 and absi(col - door_col) > 1 and wall_h >= 40:
			_box(img, Rect2i(x0 + 8, wall_top + 14, 16, 16), C_WINDOW)
			img.fill_rect(Rect2i(x0 + 15, wall_top + 15, 2, 14), C_WOOD_DARK)
	return img


## Everflame: stone base disc, pillar, golden bowl, flame (frames = flicker).
static func _shrine(w: int, h: int, frame_count: int) -> Image:
	var img: Image = _image(w * frame_count, h)
	for f: int in frame_count:
		var ox: int = f * w
		var cx: int = ox + w / 2
		_ellipse(img, cx, h - 14, w / 2.0 - 6, 12, C_STONE_DARK)
		_ellipse(img, cx, h - 16, w / 2.0 - 14, 8, C_STONE, C_STONE)
		_box(img, Rect2i(cx - 9, 40, 18, h - 54), C_STONE_LIGHT)
		img.fill_rect(Rect2i(cx - 7, 41, 3, h - 56), C_STONE_PALE)
		_box(img, Rect2i(cx - 18, 30, 36, 12), C_GOLD)
		var lick: int = [0, 3, 1, 4][f % 4]
		_ellipse(img, cx, 20 - lick / 2.0, 10, 12 + lick / 2.0, C_FLAME_RED, C_FLAME_RED)
		_ellipse(img, cx, 22 - lick / 2.0, 6, 9, C_FLAME, C_FLAME)
		_ellipse(img, cx, 25, 3, 5, C_FLAME_HOT, C_FLAME_HOT)
	return img


## Victory portal (lantern altar): frame 0 inactive, frame 1 active.
static func _portal(w: int, h: int) -> Image:
	var img: Image = _image(w * 2, h)
	for f: int in 2:
		var ox: int = f * w
		var rim: Color = C_STONE_DARK if f == 0 else C_SPORE
		var core: Color = C_STONE_DARKEST if f == 0 else C_SPORE_LIGHT
		_ellipse(img, ox + w / 2.0, h - 8, w / 2.0 - 3, 6, C_STONE)
		_box(img, Rect2i(ox + w / 2 - 14, 10, 28, h - 18), rim)
		_box(img, Rect2i(ox + w / 2 - 9, 16, 18, h - 30), core)
		if f == 1:
			_ellipse(img, ox + w / 2.0, 8, 4, 6, C_SPORE_LIGHT, C_SPORE)
	return img


static func _lamp() -> Image:
	var img: Image = _image(16, 64)
	_shadow(img, 8, 61, 6, 2)
	_box(img, Rect2i(6, 12, 4, 50), C_WOOD_DARK)
	_box(img, Rect2i(2, 2, 12, 12), C_FLAME)
	img.fill_rect(Rect2i(5, 5, 6, 6), C_FLAME_HOT)
	_box(img, Rect2i(4, 58, 8, 5), C_STONE)
	return img


static func _pillar() -> Image:
	var img: Image = _image(32, 80)
	_shadow(img, 16, 77, 13, 3)
	_box(img, Rect2i(6, 10, 20, 66), C_STONE)
	img.fill_rect(Rect2i(8, 12, 4, 62), C_STONE_LIGHT)
	_box(img, Rect2i(3, 4, 26, 9), C_STONE_LIGHT)
	_box(img, Rect2i(3, 70, 26, 8), C_STONE_DARK)
	img.fill_rect(Rect2i(18, 30, 3, 5), C_VIOLET)
	return img


static func _barrel() -> Image:
	var img: Image = _image(32, 48)
	_shadow(img, 16, 45, 12, 3)
	_box(img, Rect2i(6, 14, 20, 33), C_WOOD)
	img.fill_rect(Rect2i(8, 16, 3, 29), C_WOOD_LIGHT)
	img.fill_rect(Rect2i(6, 20, 20, 2), C_STONE_DARK)
	img.fill_rect(Rect2i(6, 38, 20, 2), C_STONE_DARK)
	_ellipse(img, 16, 15, 9, 3, C_WOOD_LIGHT)
	return img


static func _crates(count: int) -> Image:
	var h: int = 32 if count == 1 else 48
	var img: Image = _image(32, h)
	_shadow(img, 16, h - 3, 13, 3)
	_box(img, Rect2i(4, h - 26, 24, 24), C_WOOD_LIGHT)
	img.fill_rect(Rect2i(5, h - 15, 22, 2), C_WOOD)
	if count > 1:
		_box(img, Rect2i(8, h - 44, 18, 19), C_WOOD_LIGHT)
		img.fill_rect(Rect2i(9, h - 36, 16, 2), C_WOOD)
	return img


static func _produce() -> Image:
	var img: Image = _image(48, 32)
	_shadow(img, 24, 29, 20, 3)
	_box(img, Rect2i(4, 12, 40, 18), C_WOOD_LIGHT)
	for i: int in 6:
		_ellipse(img, 9 + i * 6, 11, 3, 3, C_PRODUCE if i % 2 == 0 else C_FLAME)
	return img


static func _rock(rubble: bool) -> Image:
	var img: Image = _image(32, 32)
	_shadow(img, 16, 29, 13, 3)
	_ellipse(img, 16, 20, 12, 9, C_STONE)
	_ellipse(img, 13, 17, 5, 3, C_STONE_LIGHT, C_STONE_LIGHT)
	if rubble:
		_ellipse(img, 25, 26, 4, 3, C_STONE_DARK)
		_ellipse(img, 6, 26, 3, 2, C_STONE_DARK)
	return img


static func _bones() -> Image:
	var img: Image = _image(32, 32)
	_shadow(img, 16, 29, 12, 3)
	_box(img, Rect2i(5, 20, 22, 4), C_BONE)
	_box(img, Rect2i(13, 14, 4, 14), C_BONE)
	_ellipse(img, 22, 16, 5, 4, C_BONE)
	img.fill_rect(Rect2i(20, 16, 2, 2), C_OUTLINE)
	return img
