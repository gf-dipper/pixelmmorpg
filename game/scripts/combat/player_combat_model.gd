class_name PlayerCombatModel
extends RefCounted
## Pure player combat simulation (A-006, QA 7.1): attack, dodge, hurt, death, respawn.
## step(intent, delta) -> velocity. No Node, no Input: the Player node feeds a CombatIntent and
## applies the result; tests drive it with a fixed delta.
## Values come from game/data/player.json ("max_hp", "attack", "dodge", "hurt", "heal", "hurtbox_size").
## Healing (D-021): out-of-combat regeneration and the Everflame full heal live in RegenModel.

signal attack_started(direction: Direction4.Dir)
## The attack hitbox goes live (true) or off (false).
signal attack_hitbox_changed(active: bool)
signal dodge_started(direction: Direction4.Dir)
signal hurt(info: DamageInfo)
signal died()
signal respawned()
signal health_changed(current: int, maximum: int)
## Emitted after a heal of `amount` hp; `source` is "regen" (out of combat) or "shrine" (Everflame).
signal healed(amount: int, source: String)

enum State { NORMAL, ATTACK, DODGE, HURT, DEAD }

const STATE_NAMES: PackedStringArray = ["normal", "attack", "dodge", "hurt", "dead"]
const DEFAULT_MAX_HP: int = 100

var movement: MovementModel = null
var health: Health = null
var attack: AttackTimeline = null
var dodge: DodgeModel = null
var regen: RegenModel = null

# Attack (player.json "attack").
var attack_damage: int = 10
## [width, depth] for facing down, rotated with the facing.
var attack_hitbox_size: Vector2 = Vector2(28, 20)
## Distance from the body centre to the hitbox centre in the facing direction.
var attack_offset: float = 20.0
var attack_knockback: float = 6.0
## Facing locked at the start of the current attack.
var attack_direction: Direction4.Dir = Direction4.Dir.DOWN

# Hurt (player.json "hurt").
var hurt_invulnerable_time: float = 0.4
var hurt_knockback: float = 4.0
## Movement is locked and the knockback travels during this time.
var hurt_stagger_time: float = 0.15
var hurt_flash_time: float = 0.1

## [width, height] of the hurtbox; its bottom edge is on the feet.
var hurtbox_size: Vector2 = Vector2(12, 20)

var hurt_time_left: float = 0.0
## Remaining hurt i-frames (not dodge i-frames): drives the flicker.
var hurt_invulnerable_left: float = 0.0
var flash_left: float = 0.0
## Short green flash after an Everflame heal (the hurt flash has priority).
var heal_flash_left: float = 0.0
var heal_flash_time: float = 0.25
## Set by the owner before every step(): a creature is engaging the player or an active, living
## boss is present (D-021 "no healing in combat"). Keeps the regeneration timer at 0.
var engaged: bool = false
var knockback_velocity: Vector2 = Vector2.ZERO


static func from_config(config: Dictionary, movement_model: MovementModel = null) -> PlayerCombatModel:
	var model: PlayerCombatModel = PlayerCombatModel.new()
	model.movement = movement_model if movement_model != null else MovementModel.from_config(config)
	model.health = Health.new(int(config.get("max_hp", DEFAULT_MAX_HP)))
	var a: Dictionary = _dict(config, "attack")
	model.attack_damage = int(a.get("damage", model.attack_damage))
	model.attack_hitbox_size = CombatGeometry.read_size(a.get("hitbox_size", null), model.attack_hitbox_size)
	model.attack_offset = float(a.get("hitbox_offset", model.attack_offset))
	model.attack_knockback = float(a.get("knockback", model.attack_knockback))
	model.attack = AttackTimeline.create(
		float(a.get("windup", 0.1)), float(a.get("active_time", 0.12)),
		float(a.get("recovery", 0.08)), float(a.get("cooldown", 0.35)))
	model.dodge = DodgeModel.from_config(_dict(config, "dodge"))
	model.regen = RegenModel.from_config(_dict(config, "heal"))
	var h: Dictionary = _dict(config, "hurt")
	model.hurt_invulnerable_time = float(h.get("invulnerable_time", model.hurt_invulnerable_time))
	model.hurt_knockback = float(h.get("knockback", model.hurt_knockback))
	model.hurt_stagger_time = float(h.get("stagger_time", model.hurt_stagger_time))
	model.hurt_flash_time = float(h.get("flash_time", model.hurt_flash_time))
	model.hurtbox_size = CombatGeometry.read_size(config.get("hurtbox_size", null), model.hurtbox_size)
	model._connect_signals()
	return model


static func _dict(config: Dictionary, key: String) -> Dictionary:
	var raw: Variant = config.get(key, {})
	return raw if typeof(raw) == TYPE_DICTIONARY else {}


# Bound methods, not lambdas: a lambda would capture `self` and form a RefCounted cycle (leak).
func _connect_signals() -> void:
	attack.activated.connect(_on_attack_activated)
	attack.deactivated.connect(_on_attack_deactivated)
	health.health_changed.connect(_on_health_changed)


func _on_attack_activated() -> void:
	attack_hitbox_changed.emit(true)


func _on_attack_deactivated() -> void:
	attack_hitbox_changed.emit(false)


func _on_health_changed(current: int, maximum: int) -> void:
	health_changed.emit(current, maximum)


## One authoritative tick. Returns the velocity (px/s) to apply to the body.
func step(intent: CombatIntent, delta: float) -> Vector2:
	health.step(delta)
	hurt_invulnerable_left = _countdown(hurt_invulnerable_left, delta)
	flash_left = _countdown(flash_left, delta)
	heal_flash_left = _countdown(heal_flash_left, delta)
	var regen_hp: int = regen.step(health, delta, engaged)
	if regen_hp > 0:
		healed.emit(regen_hp, "regen")
	if is_dead():
		movement.locked = true
		movement.step(Direction4.Dir.NONE)
		return Vector2.ZERO
	attack.step(delta)

	if hurt_time_left > 0.0:
		hurt_time_left = _countdown(hurt_time_left, delta)
		dodge.step(delta)
		movement.locked = true
		movement.step(Direction4.Dir.NONE)
		return knockback_velocity

	if intent != null:
		_try_start_actions(intent)

	var dash: Vector2 = dodge.step(delta)
	if dash != Vector2.ZERO:
		movement.locked = true
		movement.step(Direction4.Dir.NONE)
		return dash
	movement.locked = attack.is_busy()
	return movement.step(intent.move if intent != null else Direction4.Dir.NONE)


## Timer countdown that snaps float residue to 0 (exact tick counts on a fixed delta).
static func _countdown(value: float, delta: float) -> float:
	var left: float = value - delta
	return 0.0 if left <= AttackTimeline.EPSILON else left


func _try_start_actions(intent: CombatIntent) -> void:
	var free_to_act: bool = not attack.is_busy() and not dodge.is_dodging()
	if intent.dodge and free_to_act and dodge.can_start():
		var dir: int = intent.move if Direction4.is_valid(intent.move) else movement.facing
		movement.set_facing(dir)
		if dodge.start(dir):
			health.grant_invulnerability(dodge.duration)
			dodge_started.emit(dodge.direction)
		return
	if intent.attack and free_to_act and attack.can_start():
		# The attack goes where the player is pressing at this moment, otherwise the current facing.
		if Direction4.is_valid(intent.move):
			movement.set_facing(intent.move)
		attack_direction = movement.facing
		if attack.start():
			regen.notify_combat()
			attack_started.emit(attack_direction)


## Handles an incoming hit (from the Hurtbox). Returns true if it landed.
func receive_hit(info: DamageInfo) -> bool:
	if not health.apply_damage(info):
		return false
	regen.notify_combat()
	flash_left = hurt_flash_time
	if health.is_dead():
		attack.cancel()
		dodge.cancel()
		hurt_time_left = 0.0
		knockback_velocity = Vector2.ZERO
		died.emit()
		return true
	health.grant_invulnerability(hurt_invulnerable_time)
	hurt_invulnerable_left = hurt_invulnerable_time
	hurt_time_left = hurt_stagger_time
	knockback_velocity = Vector2.ZERO
	if info.direction != Vector2.ZERO and hurt_stagger_time > 0.0:
		knockback_velocity = info.direction * (hurt_knockback / hurt_stagger_time)
	hurt.emit(info)
	return true


## Full hp, alive, all timers cleared (D-014: no penalty).
func respawn() -> void:
	attack.cancel()
	dodge.cancel()
	dodge.cooldown_left = 0.0
	hurt_time_left = 0.0
	hurt_invulnerable_left = 0.0
	flash_left = 0.0
	knockback_velocity = Vector2.ZERO
	heal_flash_left = 0.0
	engaged = false
	movement.locked = false
	regen.reset()
	health.reset()
	respawned.emit()


## Everflame (D-021): full heal when the feet are within regen.shrine_radius px of a shrine pivot.
## Alive and wounded players only. Returns the hp healed (0 if nothing happened).
func try_shrine_heal(feet: Vector2, shrine_pivots: Array[Vector2]) -> int:
	var amount: int = regen.try_shrine_heal(health, feet, shrine_pivots)
	if amount > 0:
		heal_flash_left = heal_flash_time
		healed.emit(amount, "shrine")
	return amount


func get_state() -> State:
	if is_dead():
		return State.DEAD
	if dodge.is_dodging():
		return State.DODGE
	if hurt_time_left > 0.0:
		return State.HURT
	if attack.is_busy():
		return State.ATTACK
	return State.NORMAL


func get_state_name() -> String:
	return STATE_NAMES[get_state()]


func is_dead() -> bool:
	return health.is_dead()


func is_invulnerable() -> bool:
	return health.is_invulnerable()


func attack_hitbox_active() -> bool:
	return attack.is_active()


func cooldown_remaining() -> float:
	return attack.cooldown_remaining()


## Centre of the hurtbox relative to the feet.
func body_center() -> Vector2:
	return Vector2(0.0, -hurtbox_size.y * 0.5)


## Local centre of the attack hitbox for `dir` (default: the current attack direction).
func attack_hitbox_center(dir: int = -2) -> Vector2:
	var d: int = attack_direction if dir == -2 else dir
	return CombatGeometry.offset_center(body_center(), d, attack_offset)


func attack_hitbox_rect_size(dir: int = -2) -> Vector2:
	var d: int = attack_direction if dir == -2 else dir
	return CombatGeometry.rotated_size(attack_hitbox_size, d)
