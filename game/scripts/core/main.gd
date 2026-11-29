extends Node2D
## Boot scene and persistent root. Starts the game (GameFlow, beginning in the town) or, with
## `-- --dev-scene=<name>`, a developer test room via load_world(). Also implements the QA
## screenshot switch (`--qa-screenshot=<path.png>`). Command line: see DevArgs.

const TILE_SIZE: int = 32
const CHARACTER_CANVAS: int = 64

signal world_loaded(world: Node)

var current_world: Node = null
var args: DevArgs = null

var _frames: int = 0
var _screenshot_taken: bool = false


func _ready() -> void:
	print("PixelMMORPG boot OK - Godot %s" % Engine.get_version_info().string)
	if args == null:
		args = DevArgs.from_os()
	for message: String in args.errors:
		push_warning("Main: %s" % message)
	if not args.dev_scene.is_empty():
		load_world(args.dev_scene)
	else:
		start_game()
	set_process(not args.screenshot_path.is_empty())


func _process(_delta: float) -> void:
	_frames += 1
	if _frames >= args.screenshot_frames and not _screenshot_taken:
		_screenshot_taken = true
		_take_screenshot(args.screenshot_path)


## Starts the game loop (replaces the current world).
func start_game() -> GameFlow:
	var flow: GameFlow = GameFlow.new()
	flow.configure(args)
	set_world(flow)
	return flow


## Replaces the current world scene with the one at `scene_path`. Returns the new world or null.
func load_world(scene_path: String) -> Node:
	var packed: PackedScene = load(scene_path) as PackedScene if ResourceLoader.exists(scene_path) else null
	if packed == null:
		push_error("Main: cannot load world scene %s" % scene_path)
		return null
	var world: Node = packed.instantiate()
	set_world(world)
	return world


func set_world(world: Node) -> void:
	if current_world != null:
		remove_child(current_world)
		current_world.queue_free()
	current_world = world
	add_child(current_world)
	world_loaded.emit(current_world)


func _take_screenshot(path: String) -> void:
	await RenderingServer.frame_post_draw
	if DisplayServer.get_name() == "headless":
		push_error("Main: --qa-screenshot needs a window (headless renders nothing); use xvfb-run")
	else:
		var image: Image = get_viewport().get_texture().get_image()
		var error: Error = image.save_png(path)
		if error == OK:
			print("QA screenshot saved: %s (%dx%d)" % [path, image.get_width(), image.get_height()])
		else:
			push_error("Main: cannot save screenshot to %s (error %d)" % [path, error])
	get_tree().quit()
