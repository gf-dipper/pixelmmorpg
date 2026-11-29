class_name Enemy
extends CharacterBody2D
## Regular creature (sporeling, crypt_sporeling): thin Node around the pure EnemyBrain + Health.
## configure(creature) takes one entry of game/data/world/creatures.json (M1_INTERFACES 4.).
## The target is the first node of the "player" group. The spawn point is the position at the first
## physics tick (or set_spawn()). Node origin = feet.
##
## Per tick: perception -> EnemyBrain.step() -> velocity (+ knockback) -> move_and_slide -> presentation.

## Emitted once at the moment of death (the node frees itself after the death animation).
signal died(creature_id: String)
signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal state_changed(state_name: String)

const GROUP: StringName = &"enemies"
const KNOCKBACK_TIME: float = 0.1
const FLASH_TIME: float = 0.1
const HURT_ANIM_TIME: float = 0.2
## Without a death animation the body blinks for this long, then disappears.
const DEATH_FALLBACK_TIME: float = 0.6
## Used when an attack entry has no "knockback" field (px).
const DEFAULT_ATTACK_KNOCKBACK: float = 4.0
const PLACEHOLDER_TINTS: Dictionary = {
	"sporeling": CombatFx.COLOR_RED_LIGHT,
	"crypt_sporeling": CombatFx.COLOR_VIOLET,
}
## Telegraph pulse frequency (flashes per second) during a windup.
const TELEGRAPH_BLINK_HZ: float = 8.0

## When false the creature stands still (tests, cutscenes); combat still works.
@export var ai_enabled: bool = true

var creature: Dictionary = {}
var creature_id: String = ""
var brain: EnemyBrain = EnemyBrain.new()
var health: Health = Health.new(1)
var hurtbox_radius: float = 10.0
var spawn_position: Vector2 = Vector2.ZERO
var simulation_tick: int = 0

var _configured: bool = false
var _spawn_set: bool = false
var _knockback_velocity: Vector2 = Vector2.ZERO
var _knockback_left: float = 0.0
var _flash_left: float = 0.0
var _hurt_anim_left: float = 0.0
var _death_left: float = 0.0
var _restart_animation: bool = false

@onready var _visual: Node2D = $Visual
@onready var _shadow: GroundShadow = $Visual/Shadow
@onready var _sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D
@onready var _telegraph: Node2D = $Visual/Telegraph
@onready var _feet: CollisionShape2D = $FeetCollision
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var attack_hitbox: Hitbox = $AttackHitbox


func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = PhysicsLayers.bit(PhysicsLayers.ENEMY)
	collision_mask = PhysicsLayers.mask([PhysicsLayers.WORLD, PhysicsLayers.PLAYER, PhysicsLayers.ENEMY])
	hurtbox.set_team(PhysicsLayers.ENEMY)
	hurtbox.accept_hit = _accept_hit
	attack_hitbox.set_team(PhysicsLayers.ENEMY)
	attack_hitbox.source = self
	_sprite.material = CombatFx.make_flash_material()
	brain.state_changed.connect(_on_brain_state_changed)
	brain.attack_started.connect(_on_attack_started)
	brain.attack_activated.connect(func(_attack: Dictionary) -> void: attack_hitbox.activate())
	brain.attack_deactivated.connect(func(_attack: Dictionary) -> void: attack_hitbox.deactivate())
	if _configured:
		_apply_configuration()


## Sets the creature data (creatures.json entry). Can be called before or after adding to the tree.
func configure(creature_data: Dictionary) -> void:
	creature = creature_data.duplicate(true)
	creature_id = str(creature.get("id", "enemy"))
	health = Health.new(int(creature.get("hp", 10)))
	health.health_changed.connect(func(current: int, maximum: int) -> void: health_changed.emit(current, maximum))
	var hurt: Dictionary = creature.get("hurtbox", {}) if typeof(creature.get("hurtbox", {})) == TYPE_DICTIONARY else {}
	hurtbox_radius = CombatGeometry.read_size(hurt.get("size", null), Vector2(10, 10)).x
	brain.configure(creature, spawn_position, creature_id.hash())
	_configured = true
	if is_node_ready():
		_apply_configuration()


## Overrides the spawn point (patrol centre, leash origin). Default: position at the first tick.
func set_spawn(at: Vector2) -> void:
	spawn_position = at
	brain.set_spawn(at)
	_spawn_set = true


func _physics_process(delta: float) -> void:
	physics_step(delta)


func _process(_delta: float) -> void:
	_visual.position = global_position.round() - global_position


## One simulation tick. Public so tests can step deterministically.
func physics_step(delta: float) -> void:
	if not _configured:
		return
	simulation_tick += 1
	if not _spawn_set:
		set_spawn(global_position)
	health.step(delta)
	_flash_left = maxf(_flash_left - delta, 0.0)
	_hurt_anim_left = maxf(_hurt_anim_left - delta, 0.0)
	if is_dead():
		_death_left -= delta
		_update_presentation()
		if _death_left <= 0.0:
			queue_free()
		return

	var desired: Vector2 = Vector2.ZERO
	if ai_enabled:
		var target: Node2D = find_target()
		var has_target: bool = target != null
		var target_pos: Vector2 = target.global_position if has_target else global_position
		var line_clear: bool = true
		if has_target and brain.wants_line_check(global_position, target_pos):
			line_clear = _line_clear(target_pos)
		desired = brain.step(delta, global_position, target_pos, has_target, line_clear)
	var charging: bool = brain.state == EnemyBrain.State.ATTACK and brain.current_pattern() == EnemyBrain.PATTERN_CHARGE
	if _knockback_left > 0.0:
		_knockback_left = maxf(_knockback_left - delta, 0.0)
		if not charging:
			desired += _knockback_velocity
	velocity = desired
	move_and_slide()
	if charging and _was_blocked(desired):
		brain.notify_blocked()
	_update_presentation()


## The living player (group "player"), or null.
func find_target() -> Node2D:
	if not is_inside_tree():
		return null
	var node: Node = get_tree().get_first_node_in_group(&"player")
	var target: Node2D = node as Node2D
	if target == null:
		return null
	if target.has_method(&"is_dead") and bool(target.call(&"is_dead")):
		return null
	return target


func is_dead() -> bool:
	return health.is_dead()


func get_health() -> int:
	return health.hp


func get_max_health() -> int:
	return health.max_hp


func get_state_name() -> String:
	return brain.get_state_name()


func get_facing() -> Direction4.Dir:
	return brain.facing


## True while the telegraph is shown (windup).
func is_telegraphing() -> bool:
	return brain.state == EnemyBrain.State.WINDUP


func attack_hitbox_active() -> bool:
	return attack_hitbox.active


## Centre of the hurtbox relative to the feet.
func body_center() -> Vector2:
	return Vector2(0.0, -hurtbox_radius)


## Applies a hit directly (scripted damage, tests). Returns true if it landed.
func apply_damage(info: DamageInfo) -> bool:
	return hurtbox.receive_hit(info)


func get_animation_name() -> String:
	return String(_sprite.animation)


# --- internals ---------------------------------------------------------------

func _apply_configuration() -> void:
	hurtbox.set_circle(hurtbox_radius, body_center())
	var feet: CircleShape2D = CircleShape2D.new()
	feet.radius = maxf(round(hurtbox_radius * 0.6), 4.0)
	_feet.shape = feet
	_feet.position = Vector2(0.0, -feet.radius)
	_shadow.size = Vector2i(int(hurtbox_radius * 2.0) + 2, maxi(int(hurtbox_radius * 0.6), 4))
	attack_hitbox.source_id = creature_id
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(creature_id)
	_sprite.sprite_frames = result.frames
	_sprite.centered = false
	_sprite.offset = result.offset
	# Until ART-C delivers the sheet, tint the shared placeholder so creatures are told apart.
	_sprite.self_modulate = PLACEHOLDER_TINTS.get(creature_id, CombatFx.COLOR_RED_LIGHT) if result.is_placeholder else Color.WHITE
	_update_presentation()


func _accept_hit(info: DamageInfo) -> bool:
	if not health.apply_damage(info):
		return false
	_flash_left = FLASH_TIME
	CombatFx.show_damage_number(self, global_position + Vector2(0, -hurtbox_radius * 2.0 - 12.0), info.amount, false)
	damaged.emit(info.amount)
	if health.is_dead():
		_die()
		return true
	_hurt_anim_left = HURT_ANIM_TIME
	if info.direction != Vector2.ZERO and info.knockback > 0.0:
		_knockback_velocity = info.direction * (info.knockback / KNOCKBACK_TIME)
		_knockback_left = KNOCKBACK_TIME
	return true


func _die() -> void:
	brain.kill()
	attack_hitbox.deactivate()
	hurtbox.enabled = false
	# Corpses do not block anyone.
	collision_layer = 0
	collision_mask = PhysicsLayers.bit(PhysicsLayers.WORLD)
	_knockback_left = 0.0
	_death_left = CombatFx.animation_length(_sprite.sprite_frames, "death", brain.facing, DEATH_FALLBACK_TIME)
	_restart_animation = true
	died.emit(creature_id)


func _on_attack_started(attack: Dictionary) -> void:
	var raw_hitbox: Variant = attack.get("hitbox", {})
	var hitbox_def: Dictionary = raw_hitbox if typeof(raw_hitbox) == TYPE_DICTIONARY else {}
	var size: Vector2 = CombatGeometry.read_size(hitbox_def.get("size", null), Vector2(24, 24))
	var origin: String = str(hitbox_def.get("origin", "front"))
	var dir: Direction4.Dir = brain.facing
	attack_hitbox.damage = int(attack.get("damage", creature.get("damage", 1)))
	attack_hitbox.source_id = str(attack.get("id", creature_id))
	attack_hitbox.push_direction = Vector2(Direction4.to_vector(dir))
	# Optional data field "knockback" (px); creatures.json has none yet -> default.
	attack_hitbox.knockback = float(attack.get("knockback", DEFAULT_ATTACK_KNOCKBACK))
	if str(hitbox_def.get("shape", "rect")) == "circle":
		attack_hitbox.set_circle(size.x, body_center())
	elif origin == "self":
		attack_hitbox.set_rect(CombatGeometry.rotated_size(size, dir), body_center())
	else:
		attack_hitbox.set_rect(CombatGeometry.rotated_size(size, dir),
			CombatGeometry.front_rect_center(body_center(), dir, hurtbox_radius, size))
	_restart_animation = true


func _on_brain_state_changed(state: EnemyBrain.State, _previous: EnemyBrain.State) -> void:
	_restart_animation = true
	state_changed.emit(EnemyBrain.STATE_NAMES[state])


func _line_clear(target_pos: Vector2) -> bool:
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	var query: PhysicsRayQueryParameters2D = PhysicsRayQueryParameters2D.create(
		global_position + body_center(), target_pos + body_center(), PhysicsLayers.bit(PhysicsLayers.WORLD), [get_rid()])
	return space.intersect_ray(query).is_empty()


func _was_blocked(desired: Vector2) -> bool:
	if desired == Vector2.ZERO:
		return false
	for i: int in get_slide_collision_count():
		var collision: KinematicCollision2D = get_slide_collision(i)
		if collision.get_normal().dot(desired.normalized()) < -0.5:
			return true
	return false


func _update_presentation() -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var bases: Array[String] = []
	var state: EnemyBrain.State = brain.state
	if is_dead():
		bases = ["death", "hurt", "idle"]
	elif state == EnemyBrain.State.WINDUP:
		bases = ["windup", "idle"]
	elif state == EnemyBrain.State.ATTACK:
		if brain.current_pattern() == EnemyBrain.PATTERN_CHARGE:
			bases = ["charge", "attack", "walk", "idle"]
		else:
			bases = ["attack", "idle"]
	elif state == EnemyBrain.State.STUNNED:
		bases = ["stunned", "hurt", "idle"]
	elif _hurt_anim_left > 0.0:
		bases = ["hurt", "idle"]
	elif velocity.length() > 1.0:
		bases = ["walk", "idle"]
	else:
		bases = ["idle", "walk"]
	CombatFx.play(_sprite, CombatFx.pick_animation(_sprite.sprite_frames, bases, brain.facing), _restart_animation)
	_restart_animation = false
	_update_flash()
	_telegraph.call(&"show_charge", state == EnemyBrain.State.WINDUP and brain.current_pattern() == EnemyBrain.PATTERN_CHARGE,
		brain.facing, float(brain.current_attack.get("charge_distance", 0.0)), body_center())


func _update_flash() -> void:
	_sprite.visible = true
	if is_dead():
		var has_death: bool = _sprite.sprite_frames.has_animation(StringName(Direction4.animation_name("death", brain.facing)))
		if not has_death:
			# Fallback death: dark tint + binary blink, then the node is freed.
			CombatFx.set_flash(_sprite, 0.55, CombatFx.COLOR_DARK)
			_sprite.visible = simulation_tick % 6 < 3
		else:
			CombatFx.set_flash(_sprite, 0.0)
		return
	if _flash_left > 0.0:
		CombatFx.set_flash(_sprite, 1.0, CombatFx.COLOR_WHITE)
	elif brain.state == EnemyBrain.State.WINDUP:
		# Telegraph: a bright pulse, clearly different from the white hit flash.
		var on: bool = int(brain.state_time * TELEGRAPH_BLINK_HZ * 2.0) % 2 == 0
		CombatFx.set_flash(_sprite, 0.7 if on else 0.15, CombatFx.COLOR_TELEGRAPH)
	elif brain.state == EnemyBrain.State.STUNNED:
		CombatFx.set_flash(_sprite, 0.3, CombatFx.COLOR_VIOLET)
	else:
		CombatFx.set_flash(_sprite, 0.0)
