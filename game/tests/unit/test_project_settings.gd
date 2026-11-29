extends "res://tests/framework/test_case.gd"
## Guards the locked rendering/engine decisions (GDD D-009, D-010; ARCHITECTURE A-001, A-004).


func test_engine_is_pinned_stable_4_7_2() -> void:
	var info: Dictionary = Engine.get_version_info()
	assert_eq(info["major"], 4, "engine major")
	assert_eq(info["minor"], 7, "engine minor")
	assert_eq(info["patch"], 2, "engine patch")
	assert_eq(info["status"], "stable", "engine status")


func test_nearest_neighbor_texture_filter() -> void:
	# 0 == CanvasItem.TEXTURE_FILTER_NEAREST at project level
	assert_eq(ProjectSettings.get_setting("rendering/textures/canvas_textures/default_texture_filter"), 0,
		"default canvas texture filter must be nearest")


func test_integer_viewport_scaling() -> void:
	assert_eq(ProjectSettings.get_setting("display/window/stretch/mode"), "viewport", "stretch mode")
	assert_eq(ProjectSettings.get_setting("display/window/stretch/scale_mode"), "integer", "scale mode")


func test_pixel_snap_enabled() -> void:
	assert_true(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_transforms_to_pixel"), "transform snap")
	assert_true(ProjectSettings.get_setting("rendering/2d/snap/snap_2d_vertices_to_pixel"), "vertex snap")


func test_base_resolution_is_multiple_of_tile_size() -> void:
	var width: int = ProjectSettings.get_setting("display/window/size/viewport_width")
	var height: int = ProjectSettings.get_setting("display/window/size/viewport_height")
	assert_eq(width % 32, 0, "viewport width must be a multiple of the 32px tile")
	assert_eq(height % 8, 0, "viewport height must be a multiple of 8px")
