class_name Player
extends CharacterBody2D
## Playable character: thin Node around the pure FourDirInput + MovementModel logic.
## Flow per physics tick (A-006): local input -> intent (Direction4) -> simulate() -> velocity -> move_and_slide.
## A network/server layer can later call simulate() with remote intents and disable local input.
##
## Node origin = feet (sprite pivot, ART_BIBLE 6.). The visual and the camera are snapped to whole
## pixels every frame so nothing jitters, while the physics position stays exact.

signal facing_changed(facing: Direction4.Dir)
signal moving_changed(is_moving: bool)

const ACTION_UP: StringName = &"move_up"
const ACTION_DOWN: StringName = &"move_down"
const ACTION_LEFT: StringName = &"move_left"
const ACTION_RIGHT: StringName = &"move_right"

@export var character_name: String = "player"
@export_file("*.json") var config_path: String = "res://data/player.json"
## When false, local keyboard input is ignored and `external_intent` drives the character
## (network/server state, cutscenes, AI, tests).
@export var input_enabled: bool = true
## Movement intent used while input_enabled is false (Direction4.Dir, NONE = stand still).
var external_intent: int = Direction4.Dir.NONE
## Number of simulated physics ticks (useful for networking/replays and tests).
var simulation_tick: int = 0

var model: MovementModel = null
var input_state: FourDirInput = FourDirInput.new()
var sprite_result: CharacterSpriteLoader.LoadResult = null

var _was_moving: bool = false

@onready var _visual: Node2D = $Visual
@onready var _sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D
@onready var _camera: Camera2D = $Camera2D


func _ready() -> void:
	if model == null:
		model = MovementModel.from_config(JsonData.load_dict(config_path))
	model.facing_changed.connect(_on_model_facing_changed)
	_apply_sprite(CharacterSpriteLoader.load_character(character_name))
	_camera.top_level = true
	_snap_presentation()
	_update_animation()


func _physics_process(delta: float) -> void:
	physics_step(delta)


func _process(_delta: float) -> void:
	_snap_presentation()


## One simulation tick driven by the local input. Public so tests can step deterministically.
func physics_step(delta: float) -> void:
	simulate(read_input_intent(), delta)


## Returns this tick's movement intent: local input (press-order tracked) or external_intent.
func read_input_intent() -> Direction4.Dir:
	if not input_enabled:
		input_state.clear()
		return external_intent as Direction4.Dir if Direction4.is_valid(external_intent) else Direction4.Dir.NONE
	input_state.sync(
		Input.is_action_pressed(ACTION_DOWN),
		Input.is_action_pressed(ACTION_LEFT),
		Input.is_action_pressed(ACTION_RIGHT),
		Input.is_action_pressed(ACTION_UP))
	return input_state.get_active()


## Applies a movement intent for one tick (authoritative simulation step).
func simulate(intent: int, _delta: float) -> void:
	simulation_tick += 1
	velocity = model.step(intent)
	move_and_slide()
	# Intent-based: walking into a wall still plays the walk animation (classic RPG feel).
	var moving: bool = model.is_moving()
	if moving != _was_moving:
		_was_moving = moving
		moving_changed.emit(moving)
	_update_animation()
	_snap_presentation()


func get_facing() -> Direction4.Dir:
	return model.facing


func is_moving() -> bool:
	return _was_moving


func get_camera() -> Camera2D:
	return _camera


## Restricts the camera to the map area (pixels). Called by the level loader.
func set_camera_limits(bounds: Rect2i) -> void:
	_camera.limit_left = bounds.position.x
	_camera.limit_top = bounds.position.y
	_camera.limit_right = bounds.end.x
	_camera.limit_bottom = bounds.end.y


## Name of the animation currently requested, e.g. "walk_left".
func get_animation_name() -> String:
	return String(_sprite.animation)


func _apply_sprite(result: CharacterSpriteLoader.LoadResult) -> void:
	sprite_result = result
	_sprite.sprite_frames = result.frames
	_sprite.centered = false
	_sprite.offset = result.offset


func _update_animation() -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var base: String = "walk" if _was_moving else "idle"
	var anim: StringName = StringName(Direction4.animation_name(base, model.facing))
	if not _sprite.sprite_frames.has_animation(anim):
		# Fallback: missing idle -> first walk frame, missing walk -> idle.
		var alt: StringName = StringName(Direction4.animation_name("idle" if _was_moving else "walk", model.facing))
		if not _sprite.sprite_frames.has_animation(alt):
			return
		anim = alt
	if _sprite.animation != anim:
		_sprite.play(anim)
	elif not _sprite.is_playing():
		_sprite.play(anim)


## Whole-pixel presentation: visual and camera sit on round(global_position).
func _snap_presentation() -> void:
	var pixel_pos: Vector2 = global_position.round()
	_visual.position = pixel_pos - global_position
	_camera.global_position = pixel_pos


func _on_model_facing_changed(facing: Direction4.Dir) -> void:
	facing_changed.emit(facing)
