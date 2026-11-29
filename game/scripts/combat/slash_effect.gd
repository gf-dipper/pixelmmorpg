class_name SlashEffect
extends Node2D
## Sword arc shown on the attack hitbox (M1_INTERFACES 2.): game/assets/effects/slash/slash.json
## (64x64 frames, rows down/left/right/up, pivot 32,32 on the hitbox centre). Without the asset a
## code-drawn arc placeholder is shown (whole pixels, no antialiasing).

const EFFECT_ROOT: String = "res://assets/effects"
const EFFECT_NAME: String = "slash"
const PLACEHOLDER_RADIUS: float = 14.0

var duration: float = 0.15
var direction: Direction4.Dir = Direction4.Dir.DOWN
var uses_asset: bool = false

var _time_left: float = 0.0
var _sprite: AnimatedSprite2D = null
var _anim_base: String = ""


func _ready() -> void:
	visible = false
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(EFFECT_NAME, EFFECT_ROOT)
	if result.is_placeholder or result.frames == null:
		return
	for anim: StringName in result.frames.get_animation_names():
		var text: String = String(anim)
		if text.ends_with("_down"):
			_anim_base = text.trim_suffix("_down")
			break
	if _anim_base.is_empty():
		return
	uses_asset = true
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = result.frames
	_sprite.centered = false
	_sprite.offset = result.offset
	add_child(_sprite)


## Shows the arc facing `dir` for `seconds` (the asset animation plays at its own fps).
func play(dir: Direction4.Dir, seconds: float) -> void:
	direction = dir
	_time_left = seconds
	duration = maxf(seconds, 0.01)
	visible = true
	if uses_asset:
		var anim: StringName = StringName(Direction4.animation_name(_anim_base, dir))
		_sprite.play(anim)
		_sprite.frame = 0
		var fps: float = _sprite.sprite_frames.get_animation_speed(anim)
		if fps > 0.0:
			_time_left = maxf(seconds, float(_sprite.sprite_frames.get_frame_count(anim)) / fps)
	queue_redraw()


func is_playing() -> bool:
	return visible and _time_left > 0.0


func _process(delta: float) -> void:
	if _time_left <= 0.0:
		return
	_time_left -= delta
	if _time_left <= 0.0:
		visible = false
	if not uses_asset:
		queue_redraw()


func _draw() -> void:
	if uses_asset or not visible:
		return
	# Placeholder: a 3 px thick arc around the hitbox centre, swept from one side to the other.
	var forward: Vector2 = Vector2(Direction4.to_vector(direction))
	var progress: float = clampf(1.0 - _time_left / duration, 0.0, 1.0)
	var base_angle: float = forward.angle()
	var sweep: float = PI * 0.9
	var start: float = base_angle - sweep * 0.5
	var end: float = start + sweep * maxf(progress * 1.5, 0.35)
	end = minf(end, base_angle + sweep * 0.5)
	var center: Vector2 = -forward * 6.0
	draw_arc(center, PLACEHOLDER_RADIUS + 1.0, start, end, 12, CombatFx.COLOR_OUTLINE, 5.0, false)
	draw_arc(center, PLACEHOLDER_RADIUS, start, end, 12, CombatFx.COLOR_WHITE, 3.0, false)
	draw_arc(center, PLACEHOLDER_RADIUS - 1.0, start, end, 12, CombatFx.COLOR_MAGIC_LIGHT, 1.0, false)
