class_name Direction4
extends RefCounted
## The four cardinal directions used by movement, facing, animation and (later) attacks.
## The enum values match the sprite sheet row order (ART_BIBLE 6.): down, left, right, up.
## Pure helper, no scene dependency.

enum Dir { NONE = -1, DOWN = 0, LEFT = 1, RIGHT = 2, UP = 3 }

const ALL: Array[Dir] = [Dir.DOWN, Dir.LEFT, Dir.RIGHT, Dir.UP]
const NAMES: PackedStringArray = ["down", "left", "right", "up"]
const VECTORS: Array[Vector2i] = [Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1)]


static func is_valid(dir: int) -> bool:
	return dir >= 0 and dir < NAMES.size()


## Unit grid vector of a direction (screen space: +y is down). NONE -> (0, 0).
static func to_vector(dir: int) -> Vector2i:
	return VECTORS[dir] if is_valid(dir) else Vector2i.ZERO


## Lower-case name used in data files and animation names ("down", "left", ...). NONE -> "".
static func to_name(dir: int) -> String:
	return NAMES[dir] if is_valid(dir) else ""


## Inverse of to_name(). Unknown names -> NONE.
static func from_name(dir_name: String) -> Dir:
	var index: int = NAMES.find(dir_name.to_lower())
	return index as Dir if index >= 0 else Dir.NONE


## Exact cardinal vector -> direction. Anything else (diagonal, zero) -> NONE.
static func from_vector(v: Vector2i) -> Dir:
	var index: int = VECTORS.find(v)
	return index as Dir if index >= 0 else Dir.NONE


static func opposite(dir: int) -> Dir:
	match dir:
		Dir.DOWN:
			return Dir.UP
		Dir.UP:
			return Dir.DOWN
		Dir.LEFT:
			return Dir.RIGHT
		Dir.RIGHT:
			return Dir.LEFT
	return Dir.NONE


## "<base>_<direction>", e.g. animation_name("walk", Dir.UP) == "walk_up".
static func animation_name(base: String, dir: int) -> String:
	return "%s_%s" % [base, to_name(dir)]
