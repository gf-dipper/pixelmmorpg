class_name Projectile
extends Area2D
## Straight-flying enemy projectile (boss spore volley). Travels on the ground plane (the orb is drawn
## a few px above its shadow), hits the player's Hurtbox once and disappears; disappears on anything
## of the "world" layer (walls, pillars) or after `max_range` px / `lifetime` s.
## Layer: enemy_attack. Mask: player (hurtboxes) + world (bodies).
## A hurtbox that rejects the hit (dodge i-frames) is flown through.

signal finished(reason: String)

const ORB_ROOT: String = "res://assets/effects"
const ORB_NAME: String = "spore_orb"
const ORB_HEIGHT: int = 12

var direction: Vector2 = Vector2.RIGHT
var speed: float = 120.0
var max_range: float = 288.0
var lifetime: float = 2.4
var radius: float = 6.0
var damage: int = 12
var source: Object = null
var source_id: String = ""
var knockback: float = 4.0

var travelled: float = 0.0
var age: float = 0.0
var is_finished: bool = false
## "hit", "wall", "range"
var finish_reason: String = ""

var _sprite: AnimatedSprite2D = null


## Call before adding to the tree. `attack`: the creatures.json attack entry (pattern "projectile").
func setup(start: Vector2, dir: Vector2, attack: Dictionary, owner_object: Object = null) -> void:
	position = start # the caller sets global_position again once the node is in the tree
	direction = dir.normalized() if dir != Vector2.ZERO else Vector2.DOWN
	speed = float(attack.get("projectile_speed", speed))
	max_range = float(attack.get("projectile_range", max_range))
	lifetime = float(attack.get("active_time", max_range / maxf(speed, 1.0)))
	damage = int(attack.get("damage", damage))
	var hitbox: Variant = attack.get("hitbox", {})
	if typeof(hitbox) == TYPE_DICTIONARY:
		radius = CombatGeometry.read_size((hitbox as Dictionary).get("size", null), Vector2(radius, radius)).x
	source = owner_object
	source_id = str(attack.get("id", ""))
	knockback = float(attack.get("knockback", knockback))


func _ready() -> void:
	monitoring = true
	monitorable = false
	collision_layer = PhysicsLayers.bit(PhysicsLayers.ENEMY_ATTACK)
	collision_mask = PhysicsLayers.mask([PhysicsLayers.PLAYER, PhysicsLayers.WORLD])
	var shape: CollisionShape2D = CollisionShape2D.new()
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	shape.shape = circle
	add_child(shape)
	var shadow: GroundShadow = GroundShadow.new()
	shadow.size = Vector2i(int(radius * 2.0), 4)
	add_child(shadow)
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(ORB_NAME, ORB_ROOT)
	if not result.is_placeholder and result.frames != null:
		var anim: StringName = CombatFx.pick_animation(result.frames, ["idle", "fly", "loop", "default"], Direction4.Dir.DOWN)
		if anim == &"":
			var names: PackedStringArray = result.frames.get_animation_names()
			anim = StringName(names[0]) if not names.is_empty() else &""
		_sprite = AnimatedSprite2D.new()
		_sprite.sprite_frames = result.frames
		_sprite.centered = true
		_sprite.position = Vector2(0, -ORB_HEIGHT)
		add_child(_sprite)
		if anim != &"":
			_sprite.play(anim)
	queue_redraw()


func _physics_process(delta: float) -> void:
	step(delta)


## One tick: collision check at the current position, then move. Public for deterministic tests.
func step(delta: float) -> void:
	if is_finished:
		return
	if _check_collisions():
		return
	var distance: float = speed * delta
	global_position += direction * distance
	travelled += distance
	age += delta
	if travelled >= max_range - AttackTimeline.EPSILON or age >= lifetime - AttackTimeline.EPSILON:
		finish("range")


func finish(reason: String) -> void:
	if is_finished:
		return
	is_finished = true
	finish_reason = reason
	finished.emit(reason)
	set_deferred("monitoring", false)
	queue_free()


func _check_collisions() -> bool:
	if _touches_world():
		finish("wall")
		return true
	for area: Area2D in get_overlapping_areas():
		var hurtbox: Hurtbox = area as Hurtbox
		if hurtbox == null:
			continue
		var info: DamageInfo = DamageInfo.create(damage, source, source_id, direction, knockback)
		if hurtbox.receive_hit(info):
			finish("hit")
			return true
	return false


## Shape query against the world layer at the current position (static bodies, tile maps). A direct
## query is used instead of the Area2D body list so a wall is detected on the very tick it is touched.
func _touches_world() -> bool:
	if not is_inside_tree():
		return false
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	var query: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	query.shape = circle
	query.transform = Transform2D(0.0, global_position)
	query.collision_mask = PhysicsLayers.bit(PhysicsLayers.WORLD)
	query.collide_with_areas = false
	query.collide_with_bodies = true
	return not get_world_2d().direct_space_state.intersect_shape(query, 1).is_empty()


func _draw() -> void:
	if _sprite != null:
		return
	# Placeholder orb: dark outline, glowing core, highlight pixel (whole pixels).
	var c: Vector2 = Vector2(0, -ORB_HEIGHT)
	draw_circle(c, 5.0, CombatFx.COLOR_DARK, true, -1.0, false)
	draw_circle(c, 4.0, CombatFx.COLOR_GREEN_LIGHT, true, -1.0, false)
	draw_circle(c, 2.0, CombatFx.COLOR_GOLD_LIGHT, true, -1.0, false)
	draw_rect(Rect2(c + Vector2(-2, -3), Vector2(1, 1)), CombatFx.COLOR_WHITE, true)
