class_name CombatFx
extends RefCounted
## Shared presentation helpers for combat entities: flash material (hurt / telegraph tint without
## touching the sprite alpha), animation fallback, palette colours. No game logic here.

## Palette colours (art/palettes/studio_base.hex).
const COLOR_OUTLINE: Color = Color("0d0b14")
const COLOR_DARK: Color = Color("1c1826")
const COLOR_WHITE: Color = Color("f4f1f8")
const COLOR_RED: Color = Color("b0283a")
const COLOR_RED_LIGHT: Color = Color("e0513e")
const COLOR_GREEN: Color = Color("4f8f3c")
const COLOR_GREEN_LIGHT: Color = Color("80b84a")
const COLOR_GOLD: Color = Color("e6c25a")
const COLOR_GOLD_LIGHT: Color = Color("fff0a8")
const COLOR_MAGIC: Color = Color("3fd1c4")
const COLOR_MAGIC_LIGHT: Color = Color("a8fff2")
const COLOR_VIOLET: Color = Color("8545a3")
const COLOR_VIOLET_DARK: Color = Color("53296e")
## Telegraph tint of a winding-up creature.
const COLOR_TELEGRAPH: Color = Color("fff0a8")

const FLASH_SHADER: Shader = preload("res://scripts/combat/flash.gdshader")


## A new ShaderMaterial (one per sprite) that can tint the sprite towards a colour; alpha is kept.
static func make_flash_material() -> ShaderMaterial:
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = FLASH_SHADER
	material.set_shader_parameter("flash_amount", 0.0)
	material.set_shader_parameter("flash_color", COLOR_WHITE)
	return material


static func set_flash(sprite: CanvasItem, amount: float, color: Color = COLOR_WHITE) -> void:
	if sprite == null:
		return
	var material: ShaderMaterial = sprite.material as ShaderMaterial
	if material == null:
		return
	material.set_shader_parameter("flash_amount", clampf(amount, 0.0, 1.0))
	material.set_shader_parameter("flash_color", color)


## First existing "<base>_<dir>" of `bases` (in order), or &"" if none exists.
static func pick_animation(frames: SpriteFrames, bases: Array[String], facing: int) -> StringName:
	if frames == null:
		return &""
	for base: String in bases:
		var anim: StringName = StringName(Direction4.animation_name(base, facing))
		if frames.has_animation(anim):
			return anim
	return &""


## Plays `anim` on the sprite; restarts it when `restart` is set.
static func play(sprite: AnimatedSprite2D, anim: StringName, restart: bool = false) -> void:
	if sprite == null or anim == &"":
		return
	if sprite.animation != anim or restart:
		sprite.play(anim)
		if restart:
			sprite.frame = 0
	elif not sprite.is_playing() and sprite.sprite_frames.get_animation_loop(anim):
		sprite.play(anim)


## Length in seconds of a non-looping animation base ("death"), or `fallback` if it is missing.
static func animation_length(frames: SpriteFrames, base: String, facing: int, fallback: float) -> float:
	if frames == null:
		return fallback
	var anim: StringName = StringName(Direction4.animation_name(base, facing))
	if not frames.has_animation(anim):
		return fallback
	var fps: float = frames.get_animation_speed(anim)
	if fps <= 0.0:
		return fallback
	return float(frames.get_frame_count(anim)) / fps


## Asks the HUD (group "hud", if any) to show a floating damage number at a world position.
static func show_damage_number(context: Node, world_position: Vector2, amount: int, on_player: bool) -> void:
	if context == null or not context.is_inside_tree():
		return
	context.get_tree().call_group(&"hud", &"show_damage_number", world_position, amount, on_player)


## Green floating "+N" heal number through the "hud" group (D-021, Everflame). No-op without a HUD.
static func show_heal_number(context: Node, world_position: Vector2, amount: int) -> void:
	if context == null or not context.is_inside_tree():
		return
	context.get_tree().call_group(&"hud", &"show_heal_number", world_position, amount)
