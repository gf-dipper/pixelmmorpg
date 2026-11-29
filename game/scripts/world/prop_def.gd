class_name PropDef
extends RefCounted
## One multi-tile prop asset (docs/specs/M1_SCALE_BPLUS.md 2.):
##   game/assets/props/<id>/<id>.json + PNG(s)
##   {"id", "variants": [png, ...], "size": [w, h], "pivot": [x, y], "footprint": [w, h],
##    "collision": {"rect": [x, y, w, h]}, "frames": n, "fps": f, "biomes": [...]}
## - size: one frame in px (every variant has the same size; animated props: `frames` frames side by side),
## - pivot: the foot point inside the frame = the Node origin = the y-sort point,
## - footprint: tiles covered on the map; the pivot sits on the bottom edge of the footprint, horizontally
##   in its middle,
## - collision.rect: relative to the pivot (px); missing -> the whole footprint collides; "collision": null ->
##   no collision at all (e.g. the walkable victory portal),
## - optional: "door_variants": {"<door column>": png} (houses: the image with the door in that column of the
##   block, 0-based; missing column -> variants[0]), "shadow": {"ellipse": [dx, dy, rx, ry]} (engine-drawn
##   ground shadow relative to the pivot), "anchor" (see pivot_on). Unknown fields (height_px, note, walkable,
##   door_rect, main_building, wall_h) are ignored.
## Pure data, no Node. Also builds code-drawn placeholders (B+ size) for missing assets, and wraps the
## legacy single-PNG props (64x64 Everflame strip, 64x32 portal sheet) as fallbacks.

const PROPS_ROOT: String = "res://assets/props"
const T: int = MapData.TILE_SIZE
## Hash salt of the variant choice (TilesetDef.variant_hash, the reference tile_hash).
const VARIANT_SALT: int = 11
const ANCHOR_BOTTOM_CENTER: String = "cell_bottom_center"
const ANCHOR_BOTTOM_LEFT: String = "cell_bottom_left"
const ANCHOR_BOTTOM_RIGHT: String = "cell_bottom_right"
const ANCHORS: PackedStringArray = [ANCHOR_BOTTOM_CENTER, ANCHOR_BOTTOM_LEFT, ANCHOR_BOTTOM_RIGHT]

var id: String = ""
## Absolute paths of the variant PNGs (empty for placeholders: `images` holds the generated ones).
var variant_paths: PackedStringArray = PackedStringArray()
## Generated variant images (placeholders only).
var images: Array[Image] = []
var size: Vector2i = Vector2i(T, T)
var pivot: Vector2i = Vector2i(T / 2, T)
var footprint: Vector2i = Vector2i.ONE
## Collision relative to the pivot; `has_collision_rect` false = the whole footprint.
var collision_rect: Rect2 = Rect2()
var has_collision_rect: bool = false
## "collision": null in the JSON: the prop never collides.
var no_collision: bool = false
## Door column -> index into variant_paths ("door_variants").
var door_variants: Dictionary = {}
## Ground shadow ellipse relative to the pivot: (dx, dy, rx, ry); has_shadow false = none.
var shadow: Vector4 = Vector4.ZERO
var has_shadow: bool = false
var frames: int = 1
var fps: float = 0.0
## Where the pivot sits on the footprint (optional JSON "anchor"): ANCHOR_BOTTOM_CENTER (default, the contract),
## "cell_bottom_left" or "cell_bottom_right" (e.g. a gate whose pivot is the left pillar's foot and whose
## sprite reaches to the right).
var anchor: String = ANCHOR_BOTTOM_CENTER
var biomes: PackedStringArray = PackedStringArray()
var is_placeholder: bool = false
## Legacy one-file asset (pre-B+ format), see legacy_shrine / legacy_portal.
var is_legacy: bool = false
var errors: PackedStringArray = PackedStringArray()


static func json_path(prop_id: String, root: String = PROPS_ROOT) -> String:
	return root.path_join(prop_id).path_join("%s.json" % prop_id)


## Loads `<root>/<id>/<id>.json`; null when the descriptor does not exist or is unusable.
static func load_id(prop_id: String, root: String = PROPS_ROOT) -> PropDef:
	var path: String = json_path(prop_id, root)
	if not FileAccess.file_exists(path):
		return null
	var def: PropDef = from_dict(JsonData.load_dict(path), path.get_base_dir(), prop_id)
	if not def.errors.is_empty():
		push_warning("PropDef %s: %s" % [prop_id, "; ".join(def.errors)])
	if def.variant_paths.is_empty():
		return null
	return def


## Parses a descriptor. Variant PNGs are resolved against `base_dir`; missing files are dropped (errors).
static func from_dict(data: Dictionary, base_dir: String, fallback_id: String = "") -> PropDef:
	var def: PropDef = PropDef.new()
	def.id = str(data.get("id", fallback_id))
	if def.id.is_empty():
		def.id = fallback_id
	def.size = _vec2i(data.get("size"), Vector2i(T, T))
	def.pivot = _vec2i(data.get("pivot"), Vector2i(def.size.x / 2, def.size.y))
	def.footprint = _vec2i(data.get("footprint"), Vector2i.ONE)
	if def.footprint.x < 1 or def.footprint.y < 1:
		def.errors.append("footprint %s < 1x1" % def.footprint)
		def.footprint = Vector2i.ONE
	var collision: Variant = data.get("collision")
	if data.has("collision") and collision == null:
		def.no_collision = true
	elif typeof(collision) == TYPE_DICTIONARY:
		var rect: Variant = (collision as Dictionary).get("rect")
		if typeof(rect) == TYPE_ARRAY and (rect as Array).size() == 4:
			def.collision_rect = Rect2(float(rect[0]), float(rect[1]), float(rect[2]), float(rect[3]))
			def.has_collision_rect = true
		else:
			def.errors.append("collision.rect is not [x, y, w, h]")
	var anchor_raw: String = str(data.get("anchor", ANCHOR_BOTTOM_CENTER))
	if ANCHORS.has(anchor_raw):
		def.anchor = anchor_raw
	else:
		def.errors.append("unknown anchor '%s' (using %s)" % [anchor_raw, ANCHOR_BOTTOM_CENTER])
	def.frames = maxi(1, int(data.get("frames", 1)))
	def.fps = maxf(0.0, float(data.get("fps", 0.0)))
	var raw_biomes: Variant = data.get("biomes", [])
	if typeof(raw_biomes) == TYPE_ARRAY:
		for biome: Variant in raw_biomes:
			def.biomes.append(str(biome))
	var variants: Variant = data.get("variants", [])
	if typeof(variants) != TYPE_ARRAY or (variants as Array).is_empty():
		def.errors.append("no variants")
	else:
		for file: Variant in variants:
			var path: String = base_dir.path_join(str(file))
			if ResourceLoader.exists(path) or FileAccess.file_exists(path):
				def.variant_paths.append(path)
			else:
				def.errors.append("variant missing: %s" % path)
	var doors: Variant = data.get("door_variants", {})
	if typeof(doors) == TYPE_DICTIONARY:
		for key: Variant in (doors as Dictionary).keys():
			var door_path: String = base_dir.path_join(str(doors[key]))
			if not (ResourceLoader.exists(door_path) or FileAccess.file_exists(door_path)):
				def.errors.append("door variant missing: %s" % door_path)
				continue
			var index: int = def.variant_paths.find(door_path)
			if index == -1:
				index = def.variant_paths.size()
				def.variant_paths.append(door_path)
			def.door_variants[int(str(key))] = index
	var shadow_raw: Variant = data.get("shadow")
	if typeof(shadow_raw) == TYPE_DICTIONARY:
		var ellipse: Variant = (shadow_raw as Dictionary).get("ellipse")
		if typeof(ellipse) == TYPE_ARRAY and (ellipse as Array).size() == 4:
			def.shadow = Vector4(float(ellipse[0]), float(ellipse[1]), float(ellipse[2]), float(ellipse[3]))
			def.has_shadow = def.shadow.z > 0.0 and def.shadow.w > 0.0
	return def


func variant_count() -> int:
	return images.size() if is_placeholder else variant_paths.size()


## Deterministic variant index for a map cell (the reference tile_hash, TilesetDef.variant_hash).
func variant_for_cell(cell: Vector2i) -> int:
	var count: int = variant_count()
	if count <= 1:
		return 0
	return TilesetDef.variant_hash(cell.x, cell.y, VARIANT_SALT) % count


## Variant with the door in column `door_col` ("door_variants"), else the cell-hash variant.
func variant_for_door(door_col: int, cell: Vector2i) -> int:
	if door_variants.has(door_col):
		return int(door_variants[door_col])
	if not door_variants.is_empty():
		return 0
	return variant_for_cell(cell)


## True when the prop is drawn for `biome` (no "biomes" list = every biome).
func allows_biome(biome: String) -> bool:
	return biomes.is_empty() or biomes.has(biome)


## The collision rectangle relative to the pivot: collision.rect, or the whole footprint when missing.
func effective_collision() -> Rect2:
	if no_collision:
		return Rect2()
	if has_collision_rect:
		return collision_rect
	return footprint_rect(footprint)


## Pivot (world px) of this prop on the map block `block` (tiles), by `anchor`.
func pivot_on(block: Rect2i) -> Vector2:
	var y: float = block.end.y * T
	match anchor:
		ANCHOR_BOTTOM_LEFT:
			return Vector2(block.position.x * T, y)
		ANCHOR_BOTTOM_RIGHT:
			return Vector2(block.end.x * T, y)
	return Vector2(block.position.x * T + block.size.x * T / 2, y)


## The footprint of `fp` tiles relative to its pivot (bottom edge, horizontal middle).
static func footprint_rect(fp: Vector2i) -> Rect2:
	return Rect2(-fp.x * T / 2.0, -fp.y * T, fp.x * T, fp.y * T)


## Texture of `variant` (one row of `frames` frames). Placeholders: generated ImageTexture.
func texture(variant: int) -> Texture2D:
	var count: int = variant_count()
	if count == 0:
		return null
	var index: int = posmod(variant, count)
	if is_placeholder:
		return ImageTexture.create_from_image(images[index])
	var tex: Texture2D = WorldBuilder.load_texture(variant_paths[index])
	if tex == null:
		return null
	if tex.get_width() != size.x * frames or tex.get_height() != size.y:
		push_warning("PropDef %s: %s is %dx%d, expected %d frames of %s" % [id, variant_paths[index],
			tex.get_width(), tex.get_height(), frames, size])
	return tex


static func _vec2i(value: Variant, fallback: Vector2i) -> Vector2i:
	if typeof(value) == TYPE_ARRAY and (value as Array).size() == 2:
		return Vector2i(int(value[0]), int(value[1]))
	return fallback
