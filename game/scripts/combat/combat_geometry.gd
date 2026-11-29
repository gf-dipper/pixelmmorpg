class_name CombatGeometry
extends RefCounted
## Shared hitbox placement rules (creatures.json "conventions"). Pure math.
## All positions are local to the entity's feet (the Node origin). The body centre is the centre
## of the hurtbox. Sizes are [width, depth] for an entity facing down and are rotated with the facing.


## Size of a facing-down [width, depth] rect when facing `dir` (left/right swap the axes).
static func rotated_size(size: Vector2, dir: int) -> Vector2:
	if dir == Direction4.Dir.LEFT or dir == Direction4.Dir.RIGHT:
		return Vector2(size.y, size.x)
	return size


## Centre of a rect hitbox that starts at the front edge of a body (origin "front").
## `body_center`: hurtbox centre, `front_distance`: from the body centre to its front edge.
static func front_rect_center(body_center: Vector2, dir: int, front_distance: float, size: Vector2) -> Vector2:
	var forward: Vector2 = Vector2(Direction4.to_vector(dir))
	return body_center + forward * (front_distance + size.y * 0.5)


## Centre of a rect placed `offset` px from the body centre in the facing direction (player attack).
static func offset_center(body_center: Vector2, dir: int, offset: float) -> Vector2:
	return body_center + Vector2(Direction4.to_vector(dir)) * offset


## Dominant-axis direction from `from` to `to` (ties prefer the vertical axis). Zero -> NONE.
static func direction_towards(from: Vector2, to: Vector2) -> Direction4.Dir:
	var d: Vector2 = to - from
	if d == Vector2.ZERO:
		return Direction4.Dir.NONE
	if absf(d.x) > absf(d.y):
		return Direction4.Dir.RIGHT if d.x > 0.0 else Direction4.Dir.LEFT
	return Direction4.Dir.DOWN if d.y > 0.0 else Direction4.Dir.UP


## Reads a JSON [x, y] / [r] array into a Vector2 (single value -> (v, v)).
static func read_size(raw: Variant, fallback: Vector2) -> Vector2:
	if typeof(raw) == TYPE_ARRAY:
		var arr: Array = raw
		if arr.size() >= 2:
			return Vector2(float(arr[0]), float(arr[1]))
		if arr.size() == 1:
			return Vector2(float(arr[0]), float(arr[0]))
	return fallback
