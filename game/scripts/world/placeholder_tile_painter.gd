extends RefCounted
## Paints the placeholder tile atlas (no PNG asset) from the studio base palette
## (art/palettes/studio_base.hex). Flat, readable shapes: each semantic has its own colour family,
## the ground is tinted per biome, 9-slice pieces get a darker border on the open sides.
## Used by TilesetDef.create_placeholder(); layout passed in so the two stay in sync.

const T: int = 32

# Palette (studio_base.hex).
const C_OUTLINE: Color = Color("1c1826")
const C_GRASS: Color = Color("4f8f3c")
const C_GRASS_DARK: Color = Color("2f6633")
const C_GRASS_LIGHT: Color = Color("80b84a")
const C_FOLIAGE_DEEP: Color = Color("1d4027")
const C_FOLIAGE_DARKEST: Color = Color("0f2419")
const C_LEAF_LIGHT: Color = Color("bfe07a")
const C_FLOWER: Color = Color("e6c25a")
const C_EARTH: Color = Color("a07a55")
const C_EARTH_DARK: Color = Color("75523a")
const C_EARTH_LIGHT: Color = Color("c9a77c")
const C_STONE_DARKEST: Color = Color("1e2226")
const C_STONE_DARK: Color = Color("383e44")
const C_STONE: Color = Color("5b636a")
const C_STONE_LIGHT: Color = Color("848d93")
const C_STONE_PALE: Color = Color("b3bbbe")
const C_WOOD_DARK: Color = Color("4f2c19")
const C_WOOD: Color = Color("7a4625")
const C_WOOD_LIGHT: Color = Color("a86a3a")
const C_WATER_DEEP: Color = Color("14386b")
const C_WATER: Color = Color("1f61a3")
const C_WATER_LIGHT: Color = Color("3a93d1")
const C_WATER_FOAM: Color = Color("78c6ee")
const C_ROOF: Color = Color("b0283a")
const C_ROOF_DARK: Color = Color("70182b")
const C_VIOLET_DARK: Color = Color("2d1640")
const C_VIOLET: Color = Color("53296e")
const C_VIOLET_LIGHT: Color = Color("8545a3")
const C_SPORE: Color = Color("3fd1c4")
const C_STEEL_DARK: Color = Color("3e4458")


## Returns the atlas image (atlas_size cells of 32x32, RGBA8).
static func paint(biome: String, lists: Dictionary, slices: Dictionary, atlas_size: Vector2i) -> Image:
	var img: Image = Image.create_empty(atlas_size.x * T, atlas_size.y * T, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var colors: Dictionary = biome_colors(biome)
	var index: int = 0
	for coords: Vector2i in lists["ground"]:
		_ground(img, coords, colors, index)
		index += 1
	index = 0
	for coords: Vector2i in lists["ground_decor"]:
		_decor(img, coords, colors, index)
		index += 1
	index = 0
	for coords: Vector2i in lists["tree"]:
		_tree(img, coords, index)
		index += 1
	index = 0
	for coords: Vector2i in lists["prop_obstacle"]:
		_obstacle(img, coords, colors, index)
		index += 1
	for coords: Vector2i in lists["house_door"]:
		_door(img, coords)
	for coords: Vector2i in lists["bridge"]:
		_bridge(img, coords)
	for semantic: String in slices.keys():
		var column: int = slices[semantic]
		for i: int in 9:
			var coords: Vector2i = Vector2i(column + i % 3, 1 + floori(i / 3.0))
			_slice(img, coords, semantic, i, colors)
	return img


## Biome tint for the ground, path, wall and obstacle families.
static func biome_colors(biome: String) -> Dictionary:
	match biome:
		"forest":
			return {"ground": C_GRASS_DARK, "ground_dark": C_FOLIAGE_DEEP, "ground_light": C_GRASS,
				"decor": C_LEAF_LIGHT, "decor2": C_FLOWER, "wall": C_STONE, "wall_edge": C_STONE_DARK,
				"path": C_EARTH_DARK, "path_edge": C_WOOD_DARK, "obstacle": C_STONE_LIGHT}
		"crypt":
			return {"ground": C_STONE_DARK, "ground_dark": C_STONE_DARKEST, "ground_light": C_STONE,
				"decor": C_STONE_LIGHT, "decor2": C_SPORE, "wall": C_STONE_LIGHT, "wall_edge": C_STONE_DARKEST,
				"path": C_STONE, "path_edge": C_STONE_DARKEST, "obstacle": C_STONE_PALE}
		"crypt_sanctum":
			return {"ground": C_VIOLET_DARK, "ground_dark": C_OUTLINE, "ground_light": C_VIOLET,
				"decor": C_SPORE, "decor2": C_VIOLET_LIGHT, "wall": C_STONE, "wall_edge": C_STONE_DARKEST,
				"path": C_VIOLET, "path_edge": C_OUTLINE, "obstacle": C_STONE_LIGHT}
		_:
			return {"ground": C_GRASS, "ground_dark": C_GRASS_DARK, "ground_light": C_GRASS_LIGHT,
				"decor": C_LEAF_LIGHT, "decor2": C_FLOWER, "wall": C_WOOD, "wall_edge": C_WOOD_DARK,
				"path": C_EARTH, "path_edge": C_EARTH_DARK, "obstacle": C_WOOD}


static func _origin(coords: Vector2i) -> Vector2i:
	return coords * T


static func _rect(img: Image, coords: Vector2i, x: int, y: int, w: int, h: int, color: Color) -> void:
	img.fill_rect(Rect2i(_origin(coords) + Vector2i(x, y), Vector2i(w, h)), color)


## Deterministic speckles (2x1 px) so ground variants are distinguishable.
static func _speckles(img: Image, coords: Vector2i, color: Color, count: int, seed_value: int) -> void:
	var s: int = seed_value
	for i: int in count:
		s = (s * 1103515245 + 12345) & 0x7FFFFFFF
		var x: int = (s >> 8) % (T - 2)
		s = (s * 1103515245 + 12345) & 0x7FFFFFFF
		var y: int = (s >> 8) % (T - 1)
		_rect(img, coords, x, y, 2, 1, color)


static func _ground(img: Image, coords: Vector2i, colors: Dictionary, variant: int) -> void:
	_rect(img, coords, 0, 0, T, T, colors["ground"])
	_speckles(img, coords, colors["ground_dark"], 6 + variant * 2, 17 + variant * 101)
	_speckles(img, coords, colors["ground_light"], 3 + variant, 991 + variant * 37)


static func _decor(img: Image, coords: Vector2i, colors: Dictionary, variant: int) -> void:
	# Transparent background: drawn over the ground layer.
	var spots: Array[Vector2i] = [Vector2i(6, 7), Vector2i(20, 5), Vector2i(12, 19), Vector2i(25, 22), Vector2i(4, 26)]
	for i: int in spots.size():
		var p: Vector2i = spots[(i + variant) % spots.size()]
		var color: Color = colors["decor"] if i % 2 == 0 else colors["decor2"]
		_rect(img, coords, p.x, p.y + 1, 3, 1, color)
		_rect(img, coords, p.x + 1, p.y, 1, 3, color)


static func _tree(img: Image, coords: Vector2i, variant: int) -> void:
	_rect(img, coords, 13, 22, 6, 10, C_WOOD_DARK)
	_rect(img, coords, 14, 22, 3, 10, C_WOOD)
	var inset: int = 1 + variant
	_rect(img, coords, inset + 2, 1, T - 2 * inset - 4, 24, C_FOLIAGE_DARKEST)
	_rect(img, coords, inset, 4, T - 2 * inset, 17, C_FOLIAGE_DARKEST)
	_rect(img, coords, inset + 3, 2, T - 2 * inset - 6, 21, C_FOLIAGE_DEEP)
	_rect(img, coords, inset + 1, 5, T - 2 * inset - 2, 14, C_FOLIAGE_DEEP)
	_rect(img, coords, inset + 5, 4, 8, 6, C_GRASS_DARK)
	_rect(img, coords, inset + 6, 5, 4, 3, C_GRASS)


static func _obstacle(img: Image, coords: Vector2i, colors: Dictionary, variant: int) -> void:
	var base: Color = colors["obstacle"]
	if variant == 0:
		# Barrel / pillar block.
		_rect(img, coords, 6, 4, 20, 26, C_OUTLINE)
		_rect(img, coords, 7, 5, 18, 24, base)
		_rect(img, coords, 7, 10, 18, 2, C_STEEL_DARK)
		_rect(img, coords, 7, 22, 18, 2, C_STEEL_DARK)
		_rect(img, coords, 9, 6, 3, 15, base.lightened(0.25))
	else:
		# Rock / crate.
		_rect(img, coords, 4, 10, 24, 20, C_OUTLINE)
		_rect(img, coords, 5, 11, 22, 18, base.darkened(0.15))
		_rect(img, coords, 7, 12, 10, 6, base.lightened(0.2))


static func _door(img: Image, coords: Vector2i) -> void:
	_rect(img, coords, 0, 0, T, T, C_WOOD_LIGHT)
	_rect(img, coords, 7, 6, 18, 26, C_WOOD_DARK)
	_rect(img, coords, 9, 8, 14, 24, C_WOOD)
	_rect(img, coords, 15, 8, 1, 24, C_WOOD_DARK)
	_rect(img, coords, 20, 19, 2, 2, C_FLOWER)
	_rect(img, coords, 14, 1, 4, 4, C_FLOWER)


static func _bridge(img: Image, coords: Vector2i) -> void:
	_rect(img, coords, 0, 0, T, T, C_WOOD_LIGHT)
	for y: int in range(0, T, 6):
		_rect(img, coords, 0, y, T, 1, C_WOOD_DARK)
	_rect(img, coords, 0, 0, T, 2, C_WOOD)
	_rect(img, coords, 0, T - 2, T, 2, C_WOOD)


## 9-slice piece `index` (0..8 = tl, t, tr, l, c, r, bl, b, br).
static func _slice(img: Image, coords: Vector2i, semantic: String, index: int, colors: Dictionary) -> void:
	var fill: Color
	var edge: Color
	match semantic:
		"path":
			fill = colors["path"]
			edge = colors["path_edge"]
		"wall":
			fill = colors["wall"]
			edge = colors["wall_edge"]
		"water":
			fill = C_WATER
			edge = C_WATER_DEEP
		_:
			# House: the top row of the block is roof, the rest is the wall.
			fill = C_ROOF if index < 3 else C_WOOD_LIGHT
			edge = C_ROOF_DARK if index < 3 else C_WOOD_DARK
	_rect(img, coords, 0, 0, T, T, fill)
	match semantic:
		"path":
			_speckles(img, coords, C_EARTH_LIGHT if colors["path"] == C_EARTH else fill.lightened(0.15), 5, 333 + index)
		"wall":
			for y: int in range(0, T, 8):
				_rect(img, coords, 0, y, T, 1, edge)
				var shift: int = 0 if (y >> 3) % 2 == 0 else 8
				for x: int in range(shift, T, 16):
					_rect(img, coords, x, y, 1, 8, edge)
		"water":
			_rect(img, coords, 4, 9, 9, 1, C_WATER_LIGHT)
			_rect(img, coords, 18, 21, 9, 1, C_WATER_LIGHT)
			_rect(img, coords, 7, 8, 3, 1, C_WATER_FOAM)
		_:
			if index < 3:
				for y: int in range(3, T, 6):
					_rect(img, coords, 0, y, T, 1, edge)
			else:
				_rect(img, coords, 0, T - 4, T, 4, C_STONE)
				_rect(img, coords, 10, 8, 8, 8, C_WATER_DEEP)
	# Darker border on the open sides.
	var row: int = floori(index / 3.0)
	var col: int = index % 3
	if row == 0:
		_rect(img, coords, 0, 0, T, 2, edge)
	if row == 2:
		_rect(img, coords, 0, T - 2, T, 2, edge)
	if col == 0:
		_rect(img, coords, 0, 0, 2, T, edge)
	if col == 2:
		_rect(img, coords, T - 2, 0, 2, T, edge)
