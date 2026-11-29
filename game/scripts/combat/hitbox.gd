class_name Hitbox
extends Area2D
## A short-lived attack area (GDD 5.1: separate from the hurtbox). While `active`, every overlapping
## Hurtbox of the target team receives the hit once per activation (a hurtbox that rejected the hit,
## e.g. during i-frames, is retried on the next tick while the hitbox is still live).
## Layer: player_attack or enemy_attack; mask: the opposing body layer (enemy or player).

## Emitted for every landed hit.
signal hit_landed(hurtbox: Hurtbox, info: DamageInfo)

## Template of the hit. `direction` is overwritten per victim when `push_from_center` is set.
var damage: int = 0
var knockback: float = 0.0
var source: Object = null
var source_id: String = ""
## Fixed push direction (attacker facing). Used unless push_from_center is true.
var push_direction: Vector2 = Vector2.ZERO
## AoE attacks push away from the hitbox centre instead of a fixed direction.
var push_from_center: bool = false
var active: bool = false

var _already_hit: Array[Hurtbox] = []


func _init() -> void:
	monitoring = true
	monitorable = false


## `attacker_team`: PhysicsLayers.PLAYER (hits enemies) or PhysicsLayers.ENEMY (hits the player).
func set_team(attacker_team: int) -> void:
	if attacker_team == PhysicsLayers.PLAYER:
		collision_layer = PhysicsLayers.bit(PhysicsLayers.PLAYER_ATTACK)
		collision_mask = PhysicsLayers.bit(PhysicsLayers.ENEMY)
	else:
		collision_layer = PhysicsLayers.bit(PhysicsLayers.ENEMY_ATTACK)
		collision_mask = PhysicsLayers.bit(PhysicsLayers.PLAYER)


func set_rect(size: Vector2, center: Vector2) -> void:
	var shape_node: CollisionShape2D = _shape_node()
	var rect: RectangleShape2D = shape_node.shape as RectangleShape2D
	if rect == null:
		rect = RectangleShape2D.new()
		shape_node.shape = rect
	rect.size = size
	shape_node.position = center


func set_circle(radius: float, center: Vector2) -> void:
	var shape_node: CollisionShape2D = _shape_node()
	var circle: CircleShape2D = shape_node.shape as CircleShape2D
	if circle == null:
		circle = CircleShape2D.new()
		shape_node.shape = circle
	circle.radius = radius
	shape_node.position = center


func get_shape_node() -> CollisionShape2D:
	return _shape_node()


## Centre of the shape in global coordinates (slash effect, damage numbers).
func get_global_center() -> Vector2:
	return to_global(_shape_node().position)


func activate() -> void:
	active = true
	_already_hit.clear()
	# The shape stays enabled all the time (overlaps are always up to date), `active` gates the hits,
	# so a hit lands on the very first active tick.
	apply_overlaps()


func deactivate() -> void:
	active = false


func has_hit(hurtbox: Hurtbox) -> bool:
	return _already_hit.has(hurtbox)


func _physics_process(_delta: float) -> void:
	if active:
		apply_overlaps()


## Hits every overlapping hurtbox not yet hit in this activation. Returns the number of new hits.
func apply_overlaps() -> int:
	var count: int = 0
	if not active or not is_inside_tree():
		return 0
	for area: Area2D in get_overlapping_areas():
		var hurtbox: Hurtbox = area as Hurtbox
		if hurtbox == null or _already_hit.has(hurtbox) or _is_own(hurtbox):
			continue
		var info: DamageInfo = make_damage_info(hurtbox)
		if hurtbox.receive_hit(info):
			_already_hit.append(hurtbox)
			count += 1
			hit_landed.emit(hurtbox, info)
	return count


func make_damage_info(hurtbox: Hurtbox) -> DamageInfo:
	var dir: Vector2 = push_direction
	if push_from_center:
		dir = hurtbox.global_position - get_global_center()
	return DamageInfo.create(damage, source, source_id, dir, knockback)


func _is_own(hurtbox: Hurtbox) -> bool:
	return source != null and source is Node and (source as Node).is_ancestor_of(hurtbox)


func _shape_node() -> CollisionShape2D:
	for child: Node in get_children():
		if child is CollisionShape2D:
			return child as CollisionShape2D
	var node: CollisionShape2D = CollisionShape2D.new()
	node.name = "Shape"
	add_child(node)
	return node
