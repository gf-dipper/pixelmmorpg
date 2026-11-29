class_name Hurtbox
extends Area2D
## The vulnerable area of an entity: a separate Area2D, never the movement collider (GDD 5.1).
## Lives on the owner's body layer (player / enemy) and is found by Hitboxes (they monitor, it is
## only monitorable). The owner decides whether a hit is accepted (i-frames, dead) via `accept_hit`.

## Emitted for every hit that the owner accepted.
signal hit_received(info: DamageInfo)

## Set by the owner: func(info: DamageInfo) -> bool. Returns true if the hit landed.
## When unset, every hit is accepted.
var accept_hit: Callable = Callable()
## Disabled hurtboxes ignore every hit (dead entity).
var enabled: bool = true


func _init() -> void:
	monitoring = false
	monitorable = true
	collision_mask = 0


## Configures the layer: `team_layer` is PhysicsLayers.PLAYER or PhysicsLayers.ENEMY.
func set_team(team_layer: int) -> void:
	collision_layer = PhysicsLayers.bit(team_layer)
	collision_mask = 0


func set_circle(radius: float, center: Vector2) -> void:
	var circle: CircleShape2D = CircleShape2D.new()
	circle.radius = radius
	_set_shape(circle, center)


func set_rect(size: Vector2, center: Vector2) -> void:
	var rect: RectangleShape2D = RectangleShape2D.new()
	rect.size = size
	_set_shape(rect, center)


func get_shape_node() -> CollisionShape2D:
	for child: Node in get_children():
		if child is CollisionShape2D:
			return child as CollisionShape2D
	return null


## Called by a Hitbox (or a projectile). Returns true if the hit landed.
func receive_hit(info: DamageInfo) -> bool:
	if not enabled or info == null:
		return false
	var landed: bool = true
	if accept_hit.is_valid():
		landed = bool(accept_hit.call(info))
	if landed:
		hit_received.emit(info)
	return landed


func _set_shape(shape: Shape2D, center: Vector2) -> void:
	var node: CollisionShape2D = get_shape_node()
	if node == null:
		node = CollisionShape2D.new()
		node.name = "Shape"
		add_child(node)
	node.shape = shape
	node.position = center
