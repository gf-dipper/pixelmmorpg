class_name BossSporeMother
extends CharacterBody2D
## The Spore Mother boss (creatures.json "spore_mother", WORLD.md 4.3): thin Node around BossBrain.
## Dormant until activate() (called by the world when the player enters the arena; a hit also wakes it).
## Patterns: slam_aoe (ground ring telegraph = exact hitbox radius, centred on the feet) and projectile
## (3 orbs in a fan aimed at the player at release time; they vanish on the world layer).
## Node origin = feet. Projectiles are added to `projectile_parent` (default: this node's parent).

signal died(creature_id: String)
signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal activated()
signal state_changed(state_name: String)

const GROUP: StringName = &"bosses"
const FLASH_TIME: float = 0.1
const HURT_ANIM_TIME: float = 0.2
const DEATH_FALLBACK_TIME: float = 1.0
## Used when an attack entry has no "knockback" field (px).
const DEFAULT_SLAM_KNOCKBACK: float = 6.0
const TELEGRAPH_BLINK_HZ: float = 6.0
const DEFAULT_CREATURE_ID: String = "spore_mother"

var creature: Dictionary = {}
var creature_id: String = DEFAULT_CREATURE_ID
var display_name: String = ""
var brain: BossBrain = BossBrain.new()
var health: Health = Health.new(1)
var hurtbox_radius: float = 28.0
var spawn_position: Vector2 = Vector2.ZERO
var projectile_parent: Node = null
var simulation_tick: int = 0
## Projectiles fired so far (tests, debugging).
var projectiles_fired: int = 0

var _configured: bool = false
var _spawn_set: bool = false
var _flash_left: float = 0.0
var _hurt_anim_left: float = 0.0
var _death_left: float = 0.0
var _restart_animation: bool = false

@onready var _visual: Node2D = $Visual
@onready var _shadow: GroundShadow = $Visual/Shadow
@onready var _ring: SlamTelegraph = $Visual/SlamTelegraph
@onready var _orbs: Node2D = $Visual/VolleyTelegraph
@onready var _sprite: AnimatedSprite2D = $Visual/AnimatedSprite2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var slam_hitbox: Hitbox = $SlamHitbox


func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = PhysicsLayers.bit(PhysicsLayers.ENEMY)
	collision_mask = PhysicsLayers.mask([PhysicsLayers.WORLD, PhysicsLayers.PLAYER])
	hurtbox.set_team(PhysicsLayers.ENEMY)
	hurtbox.accept_hit = _accept_hit
	slam_hitbox.set_team(PhysicsLayers.ENEMY)
	slam_hitbox.source = self
	slam_hitbox.push_from_center = true
	_sprite.material = CombatFx.make_flash_material()
	_ring.hide_ring()
	brain.state_changed.connect(_on_brain_state_changed)
	brain.attack_started.connect(_on_attack_started)
	brain.attack_activated.connect(_on_attack_activated)
	brain.attack_deactivated.connect(_on_attack_deactivated)
	if not _configured:
		# Usable straight from the editor / a test room without the world loader.
		configure(_default_creature())
	_apply_configuration()


func configure(creature_data: Dictionary) -> void:
	creature = creature_data.duplicate(true)
	creature_id = str(creature.get("id", DEFAULT_CREATURE_ID))
	display_name = str(creature.get("name", creature_id))
	health = Health.new(int(creature.get("hp", 100)))
	health.health_changed.connect(func(current: int, maximum: int) -> void: health_changed.emit(current, maximum))
	var raw_hurt: Variant = creature.get("hurtbox", {})
	var hurt: Dictionary = raw_hurt if typeof(raw_hurt) == TYPE_DICTIONARY else {}
	hurtbox_radius = CombatGeometry.read_size(hurt.get("size", null), Vector2(28, 28)).x
	brain.configure(creature, spawn_position)
	_configured = true
	if is_node_ready():
		_apply_configuration()


## Wakes the boss (M1_INTERFACES 4.: the world calls it when the player enters the arena).
func activate() -> void:
	if brain.state != BossBrain.State.DORMANT:
		return
	if not _spawn_set:
		set_spawn(global_position)
	brain.activate()
	activated.emit()


func set_spawn(at: Vector2) -> void:
	spawn_position = at
	brain.spawn_position = at
	_spawn_set = true


func is_active() -> bool:
	return brain.is_active()


func is_dead() -> bool:
	return health.is_dead()


func get_health() -> int:
	return health.hp


func get_max_health() -> int:
	return health.max_hp


func get_display_name() -> String:
	return display_name


func get_state_name() -> String:
	return brain.get_state_name()


func choose_pattern(distance: float) -> String:
	return brain.choose_pattern(distance)


func body_center() -> Vector2:
	return Vector2(0.0, -hurtbox_radius)


## Radius of the slam hitbox from the data (creatures.json attacks[slam_aoe].hitbox.size[0]).
func slam_radius() -> float:
	var slam: Dictionary = brain.find_pattern(BossBrain.PATTERN_SLAM)
	var raw: Variant = slam.get("hitbox", {})
	var def: Dictionary = raw if typeof(raw) == TYPE_DICTIONARY else {}
	return CombatGeometry.read_size(def.get("size", null), Vector2(64, 64)).x


func get_slam_telegraph() -> SlamTelegraph:
	return _ring


func apply_damage(info: DamageInfo) -> bool:
	return hurtbox.receive_hit(info)


func get_animation_name() -> String:
	return String(_sprite.animation)


func _physics_process(delta: float) -> void:
	physics_step(delta)


func _process(_delta: float) -> void:
	_visual.position = global_position.round() - global_position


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
	var target: Node2D = _find_target()
	var has_target: bool = target != null
	var target_pos: Vector2 = target.global_position if has_target else global_position
	velocity = brain.step(delta, global_position, target_pos, has_target)
	move_and_slide()
	_update_presentation()


# --- internals ---------------------------------------------------------------

func _default_creature() -> Dictionary:
	var entry: Dictionary = CreatureDb.find(DEFAULT_CREATURE_ID)
	return entry if not entry.is_empty() else {"id": DEFAULT_CREATURE_ID, "hp": 100}


func _apply_configuration() -> void:
	hurtbox.set_circle(hurtbox_radius, body_center())
	_shadow.size = Vector2i(int(hurtbox_radius * 2.0) + 8, maxi(int(hurtbox_radius * 0.5), 6))
	var radius: float = slam_radius()
	slam_hitbox.set_circle(radius, Vector2.ZERO)
	_ring.position = Vector2.ZERO
	_ring.radius = radius
	_orbs.position = Vector2(0.0, -hurtbox_radius * 2.0 - 24.0)
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(creature_id)
	_sprite.sprite_frames = result.frames
	_sprite.centered = false
	_sprite.offset = result.offset
	# Placeholder until ART-C delivers the 128x128 sheet: green tint, integer 2x scale (pixel-perfect).
	_sprite.self_modulate = CombatFx.COLOR_GREEN_LIGHT if result.is_placeholder else Color.WHITE
	_sprite.scale = Vector2(2, 2) if result.is_placeholder else Vector2.ONE
	_update_presentation()


func _find_target() -> Node2D:
	if not is_inside_tree():
		return null
	var target: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D
	if target == null:
		return null
	if target.has_method(&"is_dead") and bool(target.call(&"is_dead")):
		return null
	return target


func _accept_hit(info: DamageInfo) -> bool:
	if not health.apply_damage(info):
		return false
	if brain.state == BossBrain.State.DORMANT:
		activate()
	_flash_left = FLASH_TIME
	_hurt_anim_left = HURT_ANIM_TIME
	CombatFx.show_damage_number(self, global_position + Vector2(0, -hurtbox_radius * 2.0 - 16.0), info.amount, false)
	damaged.emit(info.amount)
	if health.is_dead():
		_die()
	return true


func _die() -> void:
	brain.kill()
	slam_hitbox.deactivate()
	_ring.hide_ring()
	_orbs.set(&"progress", 0.0)
	hurtbox.enabled = false
	collision_layer = 0
	_death_left = CombatFx.animation_length(_sprite.sprite_frames, "death", Direction4.Dir.DOWN, DEATH_FALLBACK_TIME)
	_restart_animation = true
	died.emit(creature_id)


func _on_attack_started(attack: Dictionary) -> void:
	_restart_animation = true
	slam_hitbox.damage = int(attack.get("damage", creature.get("damage", 1)))
	slam_hitbox.source_id = str(attack.get("id", creature_id))
	# Optional data field "knockback" (px); creatures.json has none yet -> default.
	slam_hitbox.knockback = float(attack.get("knockback", DEFAULT_SLAM_KNOCKBACK))
	if str(attack.get("pattern", "")) == BossBrain.PATTERN_SLAM:
		_ring.show_windup(slam_radius())


func _on_attack_activated(attack: Dictionary) -> void:
	match str(attack.get("pattern", "")):
		BossBrain.PATTERN_SLAM:
			_ring.impact = true
			slam_hitbox.activate()
		BossBrain.PATTERN_PROJECTILE:
			_fire_volley(attack)


func _on_attack_deactivated(attack: Dictionary) -> void:
	if str(attack.get("pattern", "")) == BossBrain.PATTERN_SLAM:
		slam_hitbox.deactivate()
		_ring.hide_ring()


## Spawns projectile_count orbs spread over spread_deg, centred on the aim position.
func _fire_volley(attack: Dictionary) -> void:
	var count: int = maxi(int(attack.get("projectile_count", 3)), 1)
	var spread: float = deg_to_rad(float(attack.get("spread_deg", 30.0)))
	var aim: Vector2 = brain.aim_position - global_position
	if aim == Vector2.ZERO:
		aim = Vector2(Direction4.to_vector(brain.facing))
	var base_angle: float = aim.angle()
	var parent: Node = projectile_parent if projectile_parent != null else get_parent()
	if parent == null:
		return
	for i: int in count:
		var t: float = 0.0 if count == 1 else float(i) / float(count - 1) - 0.5
		var dir: Vector2 = Vector2.RIGHT.rotated(base_angle + spread * t)
		var projectile: Projectile = Projectile.new()
		projectile.name = "SporeOrb_%d_%d" % [simulation_tick, i]
		projectile.setup(global_position + dir * hurtbox_radius, dir, attack, self)
		parent.add_child(projectile)
		projectile.global_position = global_position + dir * hurtbox_radius
		projectiles_fired += 1


func _on_brain_state_changed(state: BossBrain.State, _previous: BossBrain.State) -> void:
	_restart_animation = true
	state_changed.emit(BossBrain.STATE_NAMES[state])


func _update_presentation() -> void:
	if _sprite == null or _sprite.sprite_frames == null:
		return
	var pattern: String = brain.current_pattern()
	var prefix: String = "slam" if pattern == BossBrain.PATTERN_SLAM else "volley"
	var bases: Array[String] = []
	if is_dead():
		bases = ["death", "hurt", "idle"]
	elif brain.state == BossBrain.State.WINDUP:
		bases = [prefix + "_windup", "idle"]
	elif brain.state == BossBrain.State.ATTACK or (brain.state == BossBrain.State.RECOVERY and _sprite.is_playing()):
		bases = [prefix, prefix + "_windup", "idle"]
	elif _hurt_anim_left > 0.0:
		bases = ["hurt", "idle"]
	elif velocity.length() > 1.0:
		bases = ["move", "walk", "idle"]
	else:
		bases = ["idle", "walk"]
	CombatFx.play(_sprite, CombatFx.pick_animation(_sprite.sprite_frames, bases, Direction4.Dir.DOWN), _restart_animation)
	_restart_animation = false
	# Telegraphs.
	if brain.state == BossBrain.State.WINDUP and pattern == BossBrain.PATTERN_SLAM:
		_ring.progress = brain.windup_progress()
	_orbs.set(&"progress", brain.windup_progress() if brain.state == BossBrain.State.WINDUP and pattern == BossBrain.PATTERN_PROJECTILE else 0.0)
	_update_flash()


func _update_flash() -> void:
	_sprite.visible = true
	if is_dead():
		var has_death: bool = _sprite.sprite_frames.has_animation(&"death_down")
		CombatFx.set_flash(_sprite, 0.0 if has_death else 0.55, CombatFx.COLOR_DARK)
		if not has_death:
			_sprite.visible = simulation_tick % 6 < 3
		return
	if _flash_left > 0.0:
		CombatFx.set_flash(_sprite, 1.0, CombatFx.COLOR_WHITE)
	elif brain.state == BossBrain.State.WINDUP:
		var on: bool = int(brain.state_time * TELEGRAPH_BLINK_HZ * 2.0) % 2 == 0
		CombatFx.set_flash(_sprite, 0.6 if on else 0.15, CombatFx.COLOR_TELEGRAPH)
	else:
		CombatFx.set_flash(_sprite, 0.0)
