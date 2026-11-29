class_name CharacterSpriteLoader
extends RefCounted
## Builds SpriteFrames for a character from the asset convention (ART_BIBLE 6., TASK-M1-P1):
##   game/assets/characters/<name>/<name>.json
##   {"frame_size": [64, 64], "pivot": [32, 60], "directions": ["down", "left", "right", "up"],
##    "animations": {"walk": {"file": "player_walk.png", "frames": 6, "fps": 10, "loop": true}, ...}}
## One sheet per animation: rows = directions (in the "directions" order), columns = frames.
## "directions" may list a subset (M1_INTERFACES 2.: e.g. the boss only has ["down"]); it must contain
## "down", and every missing direction reuses the "down" row. "loop": false is honoured (death, attack).
## Animation names in the result: "<animation>_<direction>", e.g. "walk_down".
##
## Use with an AnimatedSprite2D whose `centered` is false and `offset` = result.offset, so the
## pivot pixel (the feet) lands exactly on the node origin.
## If the asset is missing or broken, a clearly visible code-drawn placeholder is returned
## (never a crash, never a committed PNG).

const ASSET_ROOT: String = "res://assets/characters"
const DEFAULT_FRAME_SIZE: Vector2i = Vector2i(64, 64)
const DEFAULT_PIVOT: Vector2i = Vector2i(32, 60)

## Placeholder look: a 16x40 body standing on the pivot, with a direction arrow above the head.
const PLACEHOLDER_BODY_SIZE: Vector2i = Vector2i(16, 40)
const PLACEHOLDER_BODY_COLOR: Color = Color(0.86, 0.18, 0.74)
const PLACEHOLDER_OUTLINE_COLOR: Color = Color(0.25, 0.04, 0.22)
const PLACEHOLDER_MARK_COLOR: Color = Color(1.0, 0.86, 0.2)
const PLACEHOLDER_ANIMATIONS: Dictionary = {
	"idle": {"frames": 1, "fps": 1.0},
	"walk": {"frames": 2, "fps": 6.0},
}


## Result of a load. `frames` is never null for load_character() / build_placeholder().
class LoadResult:
	extends RefCounted
	var frames: SpriteFrames = null
	## Offset for an AnimatedSprite2D with centered = false (= -pivot).
	var offset: Vector2 = Vector2.ZERO
	var frame_size: Vector2i = DEFAULT_FRAME_SIZE
	var pivot: Vector2i = DEFAULT_PIVOT
	var is_placeholder: bool = false
	var errors: PackedStringArray = PackedStringArray()


static func descriptor_path(character_name: String, root: String = ASSET_ROOT) -> String:
	return root.path_join(character_name).path_join("%s.json" % character_name)


## Main entry point. Always returns usable frames (real sheets or the placeholder).
static func load_character(character_name: String, root: String = ASSET_ROOT) -> LoadResult:
	var path: String = descriptor_path(character_name, root)
	if not FileAccess.file_exists(path):
		var missing: LoadResult = build_placeholder()
		missing.errors.append("descriptor not found: %s" % path)
		return missing
	var definition: Dictionary = JsonData.load_dict(path)
	var result: LoadResult = build_from_definition(definition, path.get_base_dir())
	if result.frames == null:
		var fallback: LoadResult = build_placeholder()
		fallback.errors = result.errors
		push_warning("CharacterSpriteLoader: '%s' unusable, using placeholder: %s" % [character_name, "; ".join(result.errors)])
		return fallback
	if not result.errors.is_empty():
		push_warning("CharacterSpriteLoader: '%s' loaded with problems: %s" % [character_name, "; ".join(result.errors)])
	return result


## Builds frames from an already parsed descriptor. `base_dir` is where the sheet files are.
## On a fatal problem `frames` is null and `errors` explains why. Broken single animations are
## skipped (listed in `errors`) as long as at least one animation is usable.
static func build_from_definition(definition: Dictionary, base_dir: String) -> LoadResult:
	var result: LoadResult = LoadResult.new()
	if definition.is_empty():
		result.errors.append("empty or invalid descriptor")
		return result

	result.frame_size = _read_vector2i(definition, "frame_size", DEFAULT_FRAME_SIZE, result.errors)
	result.pivot = _read_vector2i(definition, "pivot", DEFAULT_PIVOT, result.errors)
	if result.frame_size.x <= 0 or result.frame_size.y <= 0:
		result.errors.append("frame_size must be positive")
		return result
	result.offset = -Vector2(result.pivot)

	var rows: Array[int] = _read_direction_rows(definition, result.errors)
	if rows.is_empty():
		return result

	var animations: Variant = definition.get("animations", {})
	if typeof(animations) != TYPE_DICTIONARY or (animations as Dictionary).is_empty():
		result.errors.append("'animations' must be a non-empty object")
		return result

	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	for anim_name: Variant in (animations as Dictionary).keys():
		var spec: Variant = animations[anim_name]
		if typeof(spec) != TYPE_DICTIONARY:
			result.errors.append("animation '%s' is not an object" % str(anim_name))
			continue
		_add_sheet_animation(frames, str(anim_name), spec, base_dir, result.frame_size, rows, result.errors)

	if frames.get_animation_names().is_empty():
		result.errors.append("no usable animation")
		return result
	result.frames = frames
	return result


## Code-drawn placeholder: idle (1 frame) and walk (2 frames, 1 px bob) in all four directions.
static func build_placeholder() -> LoadResult:
	var result: LoadResult = LoadResult.new()
	result.is_placeholder = true
	result.frame_size = DEFAULT_FRAME_SIZE
	result.pivot = DEFAULT_PIVOT
	result.offset = -Vector2(DEFAULT_PIVOT)
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	for base: String in PLACEHOLDER_ANIMATIONS.keys():
		var spec: Dictionary = PLACEHOLDER_ANIMATIONS[base]
		for dir: int in Direction4.ALL:
			var anim: StringName = StringName(Direction4.animation_name(base, dir))
			frames.add_animation(anim)
			frames.set_animation_speed(anim, float(spec["fps"]))
			frames.set_animation_loop(anim, true)
			for frame_index: int in int(spec["frames"]):
				var bob: int = 1 if frame_index % 2 == 1 else 0
				frames.add_frame(anim, ImageTexture.create_from_image(_draw_placeholder_frame(dir, bob)))
	result.frames = frames
	return result


static func _add_sheet_animation(frames: SpriteFrames, anim_name: String, spec: Dictionary, base_dir: String,
		frame_size: Vector2i, rows: Array[int], errors: PackedStringArray) -> void:
	var file: String = str(spec.get("file", ""))
	var frame_count: int = int(spec.get("frames", 0))
	var fps: float = float(spec.get("fps", 0.0))
	var loop: bool = bool(spec.get("loop", true))
	if file.is_empty() or frame_count <= 0 or fps <= 0.0:
		errors.append("animation '%s' needs file, frames > 0 and fps > 0" % anim_name)
		return
	var texture: Texture2D = _load_texture(base_dir.path_join(file))
	if texture == null:
		errors.append("animation '%s': sheet not found: %s" % [anim_name, base_dir.path_join(file)])
		return
	var needed: Vector2i = Vector2i(frame_size.x * frame_count, frame_size.y * rows.size())
	if texture.get_width() < needed.x or texture.get_height() < needed.y:
		errors.append("animation '%s': sheet %dx%d smaller than required %dx%d" % [
			anim_name, texture.get_width(), texture.get_height(), needed.x, needed.y])
		return
	for dir: int in Direction4.ALL:
		# Missing directions fall back to the "down" row (validated to exist).
		var row: int = rows.find(dir)
		if row < 0:
			row = rows.find(Direction4.Dir.DOWN)
		var anim: StringName = StringName(Direction4.animation_name(anim_name, dir))
		frames.add_animation(anim)
		frames.set_animation_speed(anim, fps)
		frames.set_animation_loop(anim, loop)
		for column: int in frame_count:
			var atlas: AtlasTexture = AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(Vector2(column * frame_size.x, row * frame_size.y), Vector2(frame_size))
			frames.add_frame(anim, atlas)


## Returns Direction4 values in sheet row order, or [] on error ("down" required, others optional).
static func _read_direction_rows(definition: Dictionary, errors: PackedStringArray) -> Array[int]:
	var rows: Array[int] = []
	var raw: Variant = definition.get("directions", Direction4.NAMES)
	if typeof(raw) != TYPE_ARRAY and typeof(raw) != TYPE_PACKED_STRING_ARRAY:
		errors.append("'directions' must be an array")
		return rows
	for entry: Variant in raw:
		var dir: int = Direction4.from_name(str(entry))
		if dir == Direction4.Dir.NONE or rows.has(dir):
			errors.append("invalid or duplicate direction '%s'" % str(entry))
			return [] as Array[int]
		rows.append(dir)
	if not rows.has(Direction4.Dir.DOWN):
		errors.append("'directions' must contain 'down' (missing directions reuse the down row)")
		return [] as Array[int]
	return rows


static func _read_vector2i(definition: Dictionary, key: String, fallback: Vector2i, errors: PackedStringArray) -> Vector2i:
	if not definition.has(key):
		return fallback
	var raw: Variant = definition[key]
	if typeof(raw) == TYPE_ARRAY and (raw as Array).size() == 2:
		return Vector2i(int(raw[0]), int(raw[1]))
	errors.append("'%s' must be [x, y]" % key)
	return fallback


static func _load_texture(path: String) -> Texture2D:
	# Imported resources (normal case for committed assets, also works in exports).
	if ResourceLoader.exists(path):
		return load(path) as Texture2D
	# Not imported (yet) or outside res:// (runtime-generated test sheets in user://).
	if FileAccess.file_exists(path):
		var image: Image = Image.load_from_file(path)
		if image != null and not image.is_empty():
			return ImageTexture.create_from_image(image)
	return null


static func _draw_placeholder_frame(dir: int, bob: int) -> Image:
	var size: Vector2i = DEFAULT_FRAME_SIZE
	var image: Image = Image.create_empty(size.x, size.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var body: Rect2i = Rect2i(
		Vector2i(DEFAULT_PIVOT.x - PLACEHOLDER_BODY_SIZE.x / 2, DEFAULT_PIVOT.y - PLACEHOLDER_BODY_SIZE.y - bob),
		PLACEHOLDER_BODY_SIZE)
	image.fill_rect(body, PLACEHOLDER_OUTLINE_COLOR)
	image.fill_rect(body.grow(-1), PLACEHOLDER_BODY_COLOR)
	# Facing mark on the body ("eyes" side) ...
	var eye_y: int = body.position.y + 6
	match dir:
		Direction4.Dir.DOWN:
			image.fill_rect(Rect2i(body.position.x + 4, eye_y, 2, 2), PLACEHOLDER_OUTLINE_COLOR)
			image.fill_rect(Rect2i(body.end.x - 6, eye_y, 2, 2), PLACEHOLDER_OUTLINE_COLOR)
		Direction4.Dir.LEFT:
			image.fill_rect(Rect2i(body.position.x + 2, eye_y, 2, 2), PLACEHOLDER_OUTLINE_COLOR)
		Direction4.Dir.RIGHT:
			image.fill_rect(Rect2i(body.end.x - 4, eye_y, 2, 2), PLACEHOLDER_OUTLINE_COLOR)
	# ... and an arrow above the head pointing in the facing direction.
	var center: Vector2i = Vector2i(DEFAULT_PIVOT.x, body.position.y - 8)
	var v: Vector2i = Direction4.to_vector(dir)
	var side: Vector2i = Vector2i(v.y, v.x)
	for i: int in 4:
		var row_center: Vector2i = center + v * (2 - i)
		for s: int in range(-i, i + 1):
			var p: Vector2i = row_center + side * s
			if p.x >= 0 and p.y >= 0 and p.x < size.x and p.y < size.y:
				image.set_pixelv(p, PLACEHOLDER_MARK_COLOR)
	return image
