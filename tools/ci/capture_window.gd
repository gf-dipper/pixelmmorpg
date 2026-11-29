extends SceneTree
## Reproducible screenshot capture of the real game window (after integer scaling).
## Usage (see tools/ci/capture_m1_screens.sh):
##   xvfb-run -a -s "-screen 0 1920x1080x24" godot --path game --rendering-driver opengl3 \
##     --resolution 1920x1080 -s <abs>/tools/ci/capture_window.gd -- --start-location=<id> [--spawn=x,y]
## Environment:
##   SHOT_OUT   absolute output path without extension (writes <out>.png = window, <out>_internal.png = 640x360)
##   SHOT_STEPS comma-separated input script, e.g. "wait:40,move_right:20,attack:1,wait:5"
##              (<action>:<frames> holds the action for N physics frames; wait:<frames> idles)

func _initialize() -> void:
	var packed: PackedScene = load(ProjectSettings.get_setting("application/run/main_scene"))
	root.add_child(packed.instantiate())
	var steps: String = OS.get_environment("SHOT_STEPS")
	if steps.is_empty():
		steps = "wait:40"
	for step: String in steps.split(",", false):
		var parts: PackedStringArray = step.split(":")
		var action: String = parts[0]
		var frames: int = int(parts[1]) if parts.size() > 1 else 1
		if action != "wait":
			Input.action_press(action)
		for i in frames:
			await physics_frame
		if action != "wait":
			Input.action_release(action)
	await process_frame
	await RenderingServer.frame_post_draw
	var out: String = OS.get_environment("SHOT_OUT")
	root.get_texture().get_image().save_png(out + "_internal.png")
	var window: Image = DisplayServer.screen_get_image(DisplayServer.window_get_current_screen())
	var size: Vector2i = DisplayServer.window_get_size()
	if window != null:
		window = window.get_region(Rect2i(DisplayServer.window_get_position(), size))
		window.save_png(out + ".png")
	print("CAPTURED %s window=%s" % [out, size])
	quit()
