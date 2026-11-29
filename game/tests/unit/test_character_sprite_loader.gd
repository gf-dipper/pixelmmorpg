extends "res://tests/framework/test_case.gd"
## CharacterSpriteLoader: JSON convention -> SpriteFrames, pivot offset, placeholder fallback.
## Test sheets are generated at runtime into user:// (no PNG committed).

const ROOT: String = "user://test_character_sprites"
const NAME: String = "testguy"
const FRAME: int = 64

var _created: PackedStringArray = PackedStringArray()


func after_each() -> void:
	for path: String in _created:
		DirAccess.remove_absolute(path)
	_created.clear()
	DirAccess.remove_absolute(ROOT.path_join(NAME))


func test_missing_asset_gives_placeholder() -> void:
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character("does_not_exist", ROOT)
	assert_not_null(result.frames, "placeholder frames")
	assert_true(result.is_placeholder, "flagged as placeholder")
	assert_false(result.errors.is_empty(), "reason reported")
	assert_eq(result.offset, Vector2(-32, -60), "placeholder pivot offset")
	for dir: int in Direction4.ALL:
		for base: String in ["idle", "walk"]:
			var anim: StringName = StringName(Direction4.animation_name(base, dir))
			assert_true(result.frames.has_animation(anim), "placeholder has %s" % anim)
	assert_eq(result.frames.get_frame_count(&"walk_left"), 2, "placeholder walk has 2 frames")
	assert_false(result.frames.has_animation(&"default"), "no stray default animation")


func test_placeholder_frame_is_64_and_stands_on_pivot() -> void:
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.build_placeholder()
	var tex: Texture2D = result.frames.get_frame_texture(&"idle_down", 0)
	assert_eq(tex.get_size(), Vector2(64, 64), "placeholder canvas")
	var img: Image = tex.get_image()
	assert_true(img.get_pixel(32, 59).a > 0.5, "body touches the feet row (y=59)")
	assert_true(img.get_pixel(32, 60).a < 0.5, "nothing below the pivot")
	assert_true(img.get_pixel(0, 0).a < 0.5, "transparent background")


func test_placeholder_directions_differ() -> void:
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.build_placeholder()
	var down: PackedByteArray = result.frames.get_frame_texture(&"idle_down", 0).get_image().get_data()
	var up: PackedByteArray = result.frames.get_frame_texture(&"idle_up", 0).get_image().get_data()
	var left: PackedByteArray = result.frames.get_frame_texture(&"idle_left", 0).get_image().get_data()
	assert_true(down != up and down != left and up != left, "direction indicator visible")


func test_loads_generated_sheet() -> void:
	_write_sheet("testguy_walk.png", 6, 4)
	_write_sheet("testguy_idle.png", 4, 4)
	_write_json({
		"frame_size": [64, 64], "pivot": [32, 60], "directions": ["down", "left", "right", "up"],
		"animations": {
			"idle": {"file": "testguy_idle.png", "frames": 4, "fps": 4, "loop": true},
			"walk": {"file": "testguy_walk.png", "frames": 6, "fps": 10, "loop": true}}})
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(NAME, ROOT)
	assert_false(result.is_placeholder, "real sheet used: %s" % "; ".join(result.errors))
	assert_true(result.errors.is_empty(), "no errors: %s" % "; ".join(result.errors))
	assert_eq(result.offset, Vector2(-32, -60), "offset puts pivot on origin")
	assert_eq(result.frame_size, Vector2i(64, 64), "frame size")
	assert_eq(result.frames.get_animation_names().size(), 8, "2 animations x 4 directions")
	assert_eq(result.frames.get_frame_count(&"walk_down"), 6, "walk frames")
	assert_eq(result.frames.get_frame_count(&"idle_up"), 4, "idle frames")
	assert_eq(result.frames.get_animation_speed(&"walk_right"), 10.0, "walk fps")
	assert_true(result.frames.get_animation_loop(&"idle_left"), "loop")
	var atlas: AtlasTexture = result.frames.get_frame_texture(&"walk_left", 2) as AtlasTexture
	assert_not_null(atlas, "frames are atlas regions")
	if atlas != null:
		assert_eq(atlas.region, Rect2(128, 64, 64, 64), "walk_left frame 2 = row 1, column 2")
		var px: Color = atlas.atlas.get_image().get_pixel(int(atlas.region.position.x) + 5, int(atlas.region.position.y) + 5)
		assert_true(px.is_equal_approx(_cell_color(2, 1)), "region shows the right cell")


func test_direction_row_order_from_json() -> void:
	_write_sheet("testguy_walk.png", 2, 4)
	_write_json({"directions": ["up", "down", "left", "right"],
		"animations": {"walk": {"file": "testguy_walk.png", "frames": 2, "fps": 8}}})
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(NAME, ROOT)
	var atlas: AtlasTexture = result.frames.get_frame_texture(&"walk_up", 0) as AtlasTexture
	assert_not_null(atlas, "walk_up exists")
	if atlas != null:
		assert_eq(atlas.region.position.y, 0.0, "up is row 0 in this descriptor")


func test_broken_json_gives_placeholder() -> void:
	DirAccess.make_dir_recursive_absolute(ROOT.path_join(NAME))
	var path: String = CharacterSpriteLoader.descriptor_path(NAME, ROOT)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string("{ not json")
	f.close()
	_created.append(path)
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(NAME, ROOT)
	assert_true(result.is_placeholder, "broken json -> placeholder")
	assert_not_null(result.frames, "still has frames")


func test_missing_sheet_file_gives_placeholder() -> void:
	_write_json({"animations": {"walk": {"file": "nope.png", "frames": 6, "fps": 10}}})
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(NAME, ROOT)
	assert_true(result.is_placeholder, "no usable sheet -> placeholder")
	assert_false(result.errors.is_empty(), "error reported")


func test_too_small_sheet_is_skipped() -> void:
	_write_sheet("testguy_walk.png", 3, 4)   # descriptor claims 6 frames
	_write_sheet("testguy_idle.png", 4, 4)
	_write_json({"animations": {
		"walk": {"file": "testguy_walk.png", "frames": 6, "fps": 10},
		"idle": {"file": "testguy_idle.png", "frames": 4, "fps": 4}}})
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(NAME, ROOT)
	assert_false(result.is_placeholder, "idle still usable")
	assert_false(result.frames.has_animation(&"walk_down"), "broken walk skipped")
	assert_true(result.frames.has_animation(&"idle_down"), "idle kept")
	assert_eq(result.errors.size(), 1, "one error reported")


func test_invalid_directions_rejected() -> void:
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.build_from_definition(
		{"directions": ["left", "up"], "animations": {"walk": {"file": "x.png", "frames": 1, "fps": 1}}}, ROOT)
	assert_eq(result.frames, null, "directions without 'down' -> no frames")
	assert_false(result.errors.is_empty(), "error reported")


func test_down_only_directions_fill_all_four() -> void:
	_write_sheet("testguy_slam.png", 3, 1)
	_write_json({"frame_size": [64, 64], "pivot": [32, 60], "directions": ["down"],
		"animations": {"slam": {"file": "testguy_slam.png", "frames": 3, "fps": 6, "loop": false}}})
	var result: CharacterSpriteLoader.LoadResult = CharacterSpriteLoader.load_character(NAME, ROOT)
	assert_false(result.is_placeholder, "down-only sheet is usable")
	for dir: int in Direction4.ALL:
		var anim: StringName = StringName(Direction4.animation_name("slam", dir))
		assert_true(result.frames.has_animation(anim), "%s exists" % anim)
		assert_eq(result.frames.get_frame_count(anim), 3, "%s has 3 frames" % anim)
	assert_false(result.frames.get_animation_loop(&"slam_left"), "loop false honoured")
	var atlas: AtlasTexture = result.frames.get_frame_texture(&"slam_up", 1) as AtlasTexture
	assert_eq(atlas.region.position, Vector2(64, 0), "missing direction reuses the down row")


# --- helpers ---------------------------------------------------------------

func _cell_color(column: int, row: int) -> Color:
	return Color8(40 * column + 20, 50 * row + 30, 200, 255)


func _write_sheet(file: String, columns: int, rows: int) -> void:
	DirAccess.make_dir_recursive_absolute(ROOT.path_join(NAME))
	var img: Image = Image.create_empty(columns * FRAME, rows * FRAME, false, Image.FORMAT_RGBA8)
	for row: int in rows:
		for column: int in columns:
			img.fill_rect(Rect2i(column * FRAME, row * FRAME, FRAME, FRAME), _cell_color(column, row))
	var path: String = ROOT.path_join(NAME).path_join(file)
	assert_eq(img.save_png(path), OK, "test sheet written")
	_created.append(path)


func _write_json(data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ROOT.path_join(NAME))
	var path: String = CharacterSpriteLoader.descriptor_path(NAME, ROOT)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data))
	f.close()
	_created.append(path)
