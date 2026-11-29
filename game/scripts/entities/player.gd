class_name Player
extends CharacterBody2D
## Playable character: thin Node around the pure FourDirInput + MovementModel + PlayerCombatModel logic.
## Flow per physics tick (A-006): local input -> CombatIntent -> simulate_intent() -> velocity -> move_and_slide.
## A network/server layer can later call simulate_intent() with remote intents and disable local input.
##
## Node origin = feet (sprite pivot, ART_BIBLE 6.). The visual and the camera are snapped to whole
## pixels every frame so nothing jitters, while the physics position stays exact.
## Combat (TASK-M1-P2): directed attack with a separate hitbox (AttackHitbox), dodge with i-frames,
## Hurtbox separate from the feet collider, hurt flash + knockback, death and respawn (D-014).

signal facing_changed(facing: Direction4.Dir)
signal moving_changed(is_moving: bool)
## Emitted once when hp reaches 0.
signal died()
signal health_changed(current: int, maximum: int)
## Emitted for every landed hit on the player (after hp changed).
signal damaged(amount: int)
signal respawned()
## Emitted after every heal (D-021): source "regen" (out of combat, no number shown) or "shrine"
## (Everflame full heal: green "+N" number and a short green flash).
signal healed(amount: int, source: String)
signal attack_started(direction: Direction4.Dir)
signal dodge_started(direction: Direction4.Dir)

const ACTION_UP: StringName = &"move_up"
const ACTION_DOWN: StringName = &"move_down"
const ACTION_LEFT: StringName = &"move_left"
const ACTION_RIGHT: StringName = &"move_right"
const ACTION_ATTACK: StringName = &"attack"
const ACTION_DODGE: StringName = &"dodge"
const GROUP: StringName = &"player"
## Hurt i-frame flicker: the sprite is hidden every other block of this many ticks.
const FLICKER_TICKS: int = 3

@export var character_name: String = "player"
@export_file("*.json") var config_path: String = "res://data/player.json"
## When false, local keyboard input is ignored and `external_intent` drives the character
## (network/server state, cutscenes, AI, tests).
@export var input_enabled: bool = true
## Movement intent used while input_enabled is false (Direction4.Dir, NONE = stand still).
var external_intent: int = Direction4.Dir.NONE
## Attack intent while input_enabled is false (held = repeated at the cooldown).
var external_attack: bool = false
## Dodge intent while input_enabled is false (one-shot: consumed by the next tick).
var external_dodge: bool = false
## Number of simulated physics ticks (useful for networking/replays and tests).
var simulation_tick: int = 0

var model: MovementModel = null
var combat: PlayerCombatModel = null
var input_state: FourDirInput = FourDirInput.new()
var sprite_result: CharacterSpriteLoader.LoadResult = null

var _was_moving: bool = false
## Movement intent of the last simulated tick (see is_moving_by_intent()).
var _last_move_intent: int = Direction4.Dir.NONE
var _restart_animation: bool = false

@onready var _visual: Node2D = $Visual
@onready var _sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D
@onready var _slash: SlashEffect = $Visual/SlashEffect
@onready var _camera: Camera2D = $Camera2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var attack_hitbox: Hitbox = $AttackHitbox


func _ready() -> void:
	add_to_group(GROUP)
	_ensure_models()
	model.facing_changed.connect(_on_model_facing_changed)
	combat.attack_started.connect(_on_attack_started)
	combat.attack_hitbox_changed.connect(_on_attack_hitbox_changed)
	combat.dodge_started.connect(_on_dodge_started)
	combat.hurt.connect(_on_hurt)
	combat.died.connect(_on_died)
	combat.healed.connect(_on_healed)
	combat.health_changed.connect(func(current: int, maximum: int) -> void: health_changed.emit(current, maximum))
	_setup_combat_nodes()
	_apply_sprite(CharacterSpriteLoader.load_character(character_name))
	_sprite.material = CombatFx.make_flash_material()
	_camera.top_level = true
	_snap_presentation()
	_update_animation()


func _physics_process(delta: float) -> void:
	physics_step(delta)


func _process(_delta: float) -> void:
	_snap_presentation()


## One simulation tick driven by the local input. Public so tests can step deterministically.
func physics_step(delta: float) -> void:
	simulate_intent(read_combat_intent(), delta)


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


## Movement + attack + dodge intent of this tick (local input or the external_* fields).
func read_combat_intent() -> CombatIntent:
	var intent: CombatIntent = CombatIntent.create(read_input_intent())
	if input_enabled:
		intent.attack = Input.is_action_pressed(ACTION_ATTACK)
		intent.dodge = Input.is_action_just_pressed(ACTION_DODGE)
	else:
		intent.attack = external_attack
		intent.dodge = external_dodge
		external_dodge = false
	return intent


## Applies a movement-only intent for one tick (kept for callers of the M1.B API).
func simulate(intent: int, delta: float) -> void:
	simulate_intent(CombatIntent.create(intent), delta)


## Applies a full intent for one tick (authoritative simulation step).
func simulate_intent(intent: CombatIntent, delta: float) -> void:
	simulation_tick += 1
	_last_move_intent = intent.move
	combat.engaged = is_engaged_by_creatures()
	velocity = combat.step(intent, delta)
	move_and_slide()
	# Intent-based: walking into a wall still plays the walk animation (classic RPG feel).
	var moving: bool = model.is_moving()
	if moving != _was_moving:
		_was_moving = moving
		moving_changed.emit(moving)
	_update_animation()
	_update_flash()
	_snap_presentation()


# --- combat API (M1_INTERFACES 4.) -------------------------------------------

## Full hp, alive, at `at_position`. No item or XP loss (D-014).
func respawn(at_position: Vector2) -> void:
	global_position = at_position
	velocity = Vector2.ZERO
	combat.respawn()
	hurtbox.enabled = true
	attack_hitbox.deactivate()
	_sprite.visible = true
	_restart_animation = true
	_update_animation()
	_update_flash()
	_snap_presentation()
	respawned.emit()


## Creates the movement and combat models on first use, so the public queries work even before the
## Player enters the scene tree (e.g. GameFlow binds the HUD before add_child).
func _ensure_models() -> void:
	if model != null and combat != null:
		return
	var config: Dictionary = JsonData.load_dict(config_path)
	if model == null:
		model = MovementModel.from_config(config)
	if combat == null:
		combat = PlayerCombatModel.from_config(config, model)


func is_dead() -> bool:
	_ensure_models()
	return combat.is_dead()


func get_health() -> int:
	_ensure_models()
	return combat.health.hp


func get_max_health() -> int:
	_ensure_models()
	return combat.health.max_hp


func is_invulnerable() -> bool:
	_ensure_models()
	return combat.is_invulnerable()


func attack_hitbox_active() -> bool:
	return combat.attack_hitbox_active()


func cooldown_remaining() -> float:
	return combat.cooldown_remaining()


## "normal", "attack", "dodge", "hurt", "dead"
func get_state_name() -> String:
	return combat.get_state_name()


## Applies a hit directly (scripted damage, tests). Same rules as a Hitbox hit. Returns true if it landed.
func apply_damage(info: DamageInfo) -> bool:
	return hurtbox.receive_hit(info)


## Everflame (D-021): heals to full if the feet are within the shrine radius of one of the
## `shrine_pivots` (world positions). GameFlow calls it every physics tick. Returns the hp healed.
func try_shrine_heal(shrine_pivots: Array[Vector2]) -> int:
	_ensure_models()
	return combat.try_shrine_heal(global_position, shrine_pivots)


## D-021 combat check (b) + (c): true while a living creature of the "enemies" group is engaging
## the player (RegenModel.ENGAGING_STATES) or an active, living boss ("bosses" group) is present.
## Duck-typed: get_state_name(), is_dead(), is_active() are optional. Only the current location is in
## the tree, so creatures of other locations never count.
func is_engaged_by_creatures() -> bool:
	if not is_inside_tree():
		return false
	var tree: SceneTree = get_tree()
	for boss: Node in tree.get_nodes_in_group(&"bosses"):
		if _creature_alive(boss) and boss.has_method(&"is_active") and bool(boss.call(&"is_active")):
			return true
	for enemy: Node in tree.get_nodes_in_group(&"enemies"):
		if _creature_alive(enemy) and enemy.has_method(&"get_state_name") \
				and RegenModel.is_engaging_state(str(enemy.call(&"get_state_name"))):
			return true
	return false


static func _creature_alive(creature: Node) -> bool:
	if not is_instance_valid(creature) or creature.is_queued_for_deletion():
		return false
	return not (creature.has_method(&"is_dead") and bool(creature.call(&"is_dead")))


func get_facing() -> Direction4.Dir:
	return model.facing


func is_moving() -> bool:
	return _was_moving


## True when the last simulated tick moved the character by its own will: walking (a movement intent
## in the "normal" state) or dodging. False while standing still, attacking, being knocked back
## ("hurt") or dead. GameFlow only changes location on deliberate movement (BUG-0002).
func is_moving_by_intent() -> bool:
	if combat == null:
		return false
	var state: String = combat.get_state_name()
	if state == "dodge":
		return true
	return state == "normal" and _last_move_intent != Direction4.Dir.NONE


## Direction of the last tick's deliberate movement (BUG-0006): the dodge direction while dodging,
## the walk intent while walking, Direction4.Dir.NONE otherwise (see is_moving_by_intent()).
func deliberate_direction() -> Direction4.Dir:
	if not is_moving_by_intent():
		return Direction4.Dir.NONE
	if combat.get_state_name() == "dodge":
		return combat.dodge.direction
	return _last_move_intent as Direction4.Dir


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


func get_slash_effect() -> SlashEffect:
	return _slash


# --- internals ---------------------------------------------------------------

func _setup_combat_nodes() -> void:
	hurtbox.set_team(PhysicsLayers.PLAYER)
	hurtbox.set_rect(combat.hurtbox_size, combat.body_center())
	hurtbox.accept_hit = _accept_hit
	attack_hitbox.set_team(PhysicsLayers.PLAYER)
	attack_hitbox.source = self
	attack_hitbox.source_id = character_name
	attack_hitbox.damage = combat.attack_damage
	attack_hitbox.knockback = combat.attack_knockback
	_place_attack_hitbox(model.facing)


func _place_attack_hitbox(dir: Direction4.Dir) -> void:
	attack_hitbox.set_rect(combat.attack_hitbox_rect_size(dir), combat.attack_hitbox_center(dir))
	attack_hitbox.push_direction = Vector2(Direction4.to_vector(dir))


func _accept_hit(info: DamageInfo) -> bool:
	var landed: bool = combat.receive_hit(info)
	if landed:
		CombatFx.show_damage_number(self, global_position + Vector2(0, -combat.hurtbox_size.y - 14.0), info.amount, true)
		damaged.emit(info.amount)
	return landed


func _on_healed(amount: int, source: String) -> void:
	# Regeneration ticks show no number (noise); only the Everflame heal does.
	if source == "shrine":
		CombatFx.show_heal_number(self, global_position + Vector2(0, -combat.hurtbox_size.y - 14.0), amount)
		_update_flash()
	healed.emit(amount, source)


func _on_attack_started(dir: Direction4.Dir) -> void:
	_place_attack_hitbox(dir)
	_restart_animation = true
	attack_started.emit(dir)


func _on_attack_hitbox_changed(active: bool) -> void:
	if active:
		attack_hitbox.activate()
		_slash.position = combat.attack_hitbox_center()
		_slash.play(combat.attack_direction, combat.attack.active_time + combat.attack.recovery)
	else:
		attack_hitbox.deactivate()


func _on_dodge_started(dir: Direction4.Dir) -> void:
	_restart_animation = true
	dodge_started.emit(dir)


func _on_hurt(_info: DamageInfo) -> void:
	_restart_animation = true


func _on_died() -> void:
	hurtbox.enabled = false
	attack_hitbox.deactivate()
	_restart_animation = true
	died.emit()


func _apply_sprite(result: CharacterSpriteLoader.LoadResult) -> void:
	sprite_result = result
	_sprite.sprite_frames = result.frames
	_sprite.centered = false
	_sprite.offset = result.offset


func _update_animation() -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var frames: SpriteFrames = _sprite.sprite_frames
	var bases: Array[String] = []
	match combat.get_state():
		PlayerCombatModel.State.DEAD:
			bases = ["death", "hurt", "idle"]
		PlayerCombatModel.State.DODGE:
			bases = ["dodge", "walk", "idle"]
		PlayerCombatModel.State.HURT:
			bases = ["hurt", "idle"]
		PlayerCombatModel.State.ATTACK:
			bases = ["attack", "idle"]
		_:
			# Missing idle -> walk, missing walk -> idle.
			if _was_moving:
				bases = ["walk", "idle"]
			else:
				bases = ["idle", "walk"]
	var anim: StringName = CombatFx.pick_animation(frames, bases, model.facing)
	CombatFx.play(_sprite, anim, _restart_animation)
	_restart_animation = false


func _update_flash() -> void:
	if combat.is_dead():
		_sprite.visible = true
		var has_death: bool = _sprite.sprite_frames.has_animation(StringName(Direction4.animation_name("death", model.facing)))
		CombatFx.set_flash(_sprite, 0.0 if has_death else 0.55, CombatFx.COLOR_DARK)
		return
	if combat.flash_left > 0.0:
		_sprite.visible = true
		CombatFx.set_flash(_sprite, 1.0, CombatFx.COLOR_WHITE)
		return
	if combat.heal_flash_left > 0.0:
		_sprite.visible = true
		CombatFx.set_flash(_sprite, 0.6, CombatFx.COLOR_GREEN_LIGHT)
		return
	CombatFx.set_flash(_sprite, 0.0)
	# Hurt i-frames: binary flicker (the sprite alpha stays 0/1).
	_sprite.visible = combat.hurt_invulnerable_left <= 0.0 or simulation_tick % (FLICKER_TICKS * 2) < FLICKER_TICKS


## Whole-pixel presentation: visual and camera sit on round(global_position).
func _snap_presentation() -> void:
	var pixel_pos: Vector2 = global_position.round()
	_visual.position = pixel_pos - global_position
	_camera.global_position = pixel_pos


func _on_model_facing_changed(facing: Direction4.Dir) -> void:
	facing_changed.emit(facing)
