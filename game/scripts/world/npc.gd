extends Node2D
## Non-player character (M1: dialogue only). Thin Node: data comes from npcs.json via configure(),
## GameFlow decides when to talk (distance check + the "interact" action).
## Sprite: game/assets/characters/npc_<id>/npc_<id>.json (64x64, "idle" in the "down" row,
## "directions": ["down"]); falls back to a code-drawn palette placeholder.
## Node origin = feet. Blocks movement with a small feet body on the "world" layer; the
## InteractArea sits on the "interactable" layer for a future player interaction sensor.

const INTERACT_RADIUS: float = 40.0
const FRAME_SIZE: Vector2i = Vector2i(64, 64)
const PIVOT: Vector2i = Vector2i(32, 60)
const ROBE_COLORS: Array[Color] = [Color("b0283a"), Color("35408a"), Color("2f6633"), Color("8545a3"), Color("b88a2e")]

var npc_id: String = ""
var display_name: String = ""
var dialogue: PackedStringArray = PackedStringArray()
var facing: String = "down"
var sprite_is_placeholder: bool = true

var _prompt: Label = null

@onready var _sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D


func configure(entry: Dictionary) -> void:
	npc_id = str(entry.get("id", ""))
	display_name = str(entry.get("name", npc_id))
	facing = str(entry.get("facing", "down"))
	dialogue = PackedStringArray()
	var raw: Variant = entry.get("dialogue", [])
	if typeof(raw) == TYPE_ARRAY:
		for line: Variant in raw:
			dialogue.append(str(line))
	name = "Npc_%s" % npc_id
	if is_node_ready():
		_apply_sprite()


func _ready() -> void:
	_prompt = PixelUi.make_label("[E]", 9, PixelUi.COLOR_NAME)
	_prompt.name = "Prompt"
	_prompt.position = Vector2(-10, -66)
	_prompt.size = Vector2(20, 12)
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prompt.visible = false
	add_child(_prompt)
	_apply_sprite()


func can_interact(from: Vector2) -> bool:
	return not dialogue.is_empty() and global_position.distance_to(from) <= INTERACT_RADIUS


func set_prompt_visible(value: bool) -> void:
	if _prompt != null:
		_prompt.visible = value


func is_prompt_visible() -> bool:
	return _prompt != null and _prompt.visible


func _apply_sprite() -> void:
	if npc_id.is_empty():
		return
	var asset_name: String = "npc_%s" % npc_id
	var frames: SpriteFrames = null
	var offset: Vector2 = -Vector2(PIVOT)
	var path: String = CharacterSpriteLoader.descriptor_path(asset_name)
	if FileAccess.file_exists(path):
		# The shared loader (if it supports down-only sheets) first, then a local down-only reader.
		var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(asset_name)
		if not result.is_placeholder and result.frames != null:
			frames = result.frames
			offset = result.offset
		else:
			var definition: Dictionary = JsonData.load_dict(path)
			frames = _down_only_frames(definition, path.get_base_dir())
			var pivot: Variant = definition.get("pivot", [PIVOT.x, PIVOT.y])
			if typeof(pivot) == TYPE_ARRAY and (pivot as Array).size() == 2:
				offset = -Vector2(float(pivot[0]), float(pivot[1]))
	sprite_is_placeholder = frames == null
	if frames == null:
		frames = _placeholder_frames()
		offset = -Vector2(PIVOT)
	_sprite.sprite_frames = frames
	_sprite.centered = false
	_sprite.offset = offset
	var wanted: Array[StringName] = [StringName("idle_%s" % facing), &"idle_down", &"idle"]
	for anim: StringName in wanted:
		if frames.has_animation(anim):
			_sprite.play(anim)
			return
	var names: PackedStringArray = frames.get_animation_names()
	if not names.is_empty():
		_sprite.play(StringName(names[0]))


## Reads a descriptor whose sheets have only the "down" row ("directions": ["down"]).
static func _down_only_frames(definition: Dictionary, base_dir: String) -> SpriteFrames:
	var animations: Variant = definition.get("animations", {})
	if typeof(animations) != TYPE_DICTIONARY:
		return null
	var size_raw: Variant = definition.get("frame_size", [FRAME_SIZE.x, FRAME_SIZE.y])
	var frame_size: Vector2i = FRAME_SIZE
	if typeof(size_raw) == TYPE_ARRAY and (size_raw as Array).size() == 2:
		frame_size = Vector2i(int(size_raw[0]), int(size_raw[1]))
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	for key: Variant in (animations as Dictionary).keys():
		var spec: Variant = animations[key]
		if typeof(spec) != TYPE_DICTIONARY:
			continue
		var texture: Texture2D = WorldBuilder.load_texture(base_dir.path_join(str(spec.get("file", ""))))
		if texture == null:
			continue
		var anim: StringName = StringName("%s_down" % str(key))
		frames.add_animation(anim)
		frames.set_animation_speed(anim, float(spec.get("fps", 4)))
		frames.set_animation_loop(anim, bool(spec.get("loop", true)))
		var count: int = mini(int(spec.get("frames", 1)), floori(float(texture.get_width()) / frame_size.x))
		for i: int in count:
			var atlas: AtlasTexture = AtlasTexture.new()
			atlas.atlas = texture
			atlas.region = Rect2(i * frame_size.x, 0, frame_size.x, frame_size.y)
			frames.add_frame(anim, atlas)
	return frames if not frames.get_animation_names().is_empty() else null


## Code-drawn NPC placeholder: robe colour by id, 2-frame idle (1 px bob), pivot (32, 60).
func _placeholder_frames() -> SpriteFrames:
	var robe: Color = ROBE_COLORS[TilesetDef.string_seed(npc_id) % ROBE_COLORS.size()]
	var frames: SpriteFrames = SpriteFrames.new()
	frames.remove_animation(&"default")
	frames.add_animation(&"idle_down")
	frames.set_animation_speed(&"idle_down", 2.0)
	frames.set_animation_loop(&"idle_down", true)
	for bob: int in 2:
		var img: Image = Image.create_empty(FRAME_SIZE.x, FRAME_SIZE.y, false, Image.FORMAT_RGBA8)
		img.fill(Color(0, 0, 0, 0))
		var top: int = 22 + bob
		img.fill_rect(Rect2i(23, top + 10, 18, 29 - bob), Color("1c1826"))
		img.fill_rect(Rect2i(24, top + 11, 16, 27 - bob), robe)
		img.fill_rect(Rect2i(25, top - 1, 14, 13), Color("1c1826"))
		img.fill_rect(Rect2i(26, top, 12, 11), Color("f0b896"))
		img.fill_rect(Rect2i(26, top, 12, 3), Color("55302a"))
		img.fill_rect(Rect2i(28, top + 5, 2, 2), Color("1c1826"))
		img.fill_rect(Rect2i(34, top + 5, 2, 2), Color("1c1826"))
		img.fill_rect(Rect2i(30, top - 8, 4, 5), Color("e6c25a"))
		frames.add_frame(&"idle_down", ImageTexture.create_from_image(img))
	return frames
