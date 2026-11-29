extends Node2D
## Boot scene. Loads the start scene as a child, so Main can stay the persistent root
## (later: level loader / world switching replaces the child via load_world()).

const TILE_SIZE: int = 32
const CHARACTER_CANVAS: int = 64
## Until the vertical slice maps exist, the game boots into the movement test room.
const START_SCENE: String = "res://scenes/dev/movement_test.tscn"

signal world_loaded(world: Node)

var current_world: Node = null


func _ready() -> void:
	print("PixelMMORPG boot OK - Godot %s" % Engine.get_version_info().string)
	load_world(START_SCENE)


## Replaces the current world scene with the one at `scene_path`. Returns the new world or null.
func load_world(scene_path: String) -> Node:
	var packed: PackedScene = load(scene_path) as PackedScene
	if packed == null:
		push_error("Main: cannot load world scene %s" % scene_path)
		return null
	if current_world != null:
		current_world.queue_free()
	current_world = packed.instantiate()
	add_child(current_world)
	world_loaded.emit(current_world)
	return current_world
