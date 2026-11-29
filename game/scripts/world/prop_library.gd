class_name PropLibrary
extends RefCounted
## Looks up prop assets by id (game/assets/props/<id>/<id>.json, PropDef) with a per-library cache,
## the legacy pre-B+ files as a fallback (respawn_shrine_anim.png / respawn_shrine.png, the 64x32
## victory_portal.png) and code-drawn placeholders for everything else (placeholder_prop_painter.gd).
## Tests inject definitions with from_defs() (no file access).

const PlaceholderPropPainter := preload("res://scripts/world/placeholder_prop_painter.gd")
## Legacy (pre-B+) prop files, used when the new JSON descriptor is missing.
const LEGACY_SHRINE_ANIM: String = "respawn_shrine/respawn_shrine_anim.png"
const LEGACY_SHRINE: String = "respawn_shrine/respawn_shrine.png"
const LEGACY_PORTAL: String = "victory_portal/victory_portal.png"
const LEGACY_SHRINE_FRAME: int = 64
const LEGACY_SHRINE_FPS: float = 6.0
const LEGACY_PORTAL_FRAME: int = 32

## Asset root ("" = injected definitions only, nothing is read from disk).
var root: String = PropDef.PROPS_ROOT
var _cache: Dictionary = {}
var _placeholders: Dictionary = {}


static func create(props_root: String = PropDef.PROPS_ROOT) -> PropLibrary:
	var library: PropLibrary = PropLibrary.new()
	library.root = props_root
	return library


## A library that only knows `defs` (id -> PropDef); every other id is missing.
static func from_defs(defs: Dictionary) -> PropLibrary:
	var library: PropLibrary = PropLibrary.new()
	library.root = ""
	for key: Variant in defs.keys():
		library._cache[str(key)] = defs[key]
	return library


## The real asset of `prop_id` (new JSON format, else the legacy file), or null.
func find(prop_id: String) -> PropDef:
	if _cache.has(prop_id):
		return _cache[prop_id]
	var def: PropDef = null
	if not root.is_empty():
		def = PropDef.load_id(prop_id, root)
		if def == null:
			def = _legacy(prop_id)
	_cache[prop_id] = def
	return def


func has(prop_id: String) -> bool:
	return find(prop_id) != null


## Code-drawn placeholder for `prop_id` (cached per id, footprint and door column).
func placeholder(prop_id: String, footprint: Vector2i = Vector2i.ONE, door_col: int = -1) -> PropDef:
	var key: String = "%s|%d|%d|%d" % [prop_id, footprint.x, footprint.y, door_col]
	if not _placeholders.has(key):
		_placeholders[key] = PlaceholderPropPainter.make_def(prop_id, footprint, door_col)
	return _placeholders[key]


func _legacy(prop_id: String) -> PropDef:
	if prop_id == "respawn_shrine":
		var anim: String = root.path_join(LEGACY_SHRINE_ANIM)
		var texture: Texture2D = WorldBuilder.load_texture(anim)
		if texture != null and texture.get_height() == LEGACY_SHRINE_FRAME \
				and texture.get_width() >= 2 * LEGACY_SHRINE_FRAME and texture.get_width() % LEGACY_SHRINE_FRAME == 0:
			return _legacy_def(prop_id, anim, texture.get_width() / LEGACY_SHRINE_FRAME, LEGACY_SHRINE_FPS)
		if texture != null:
			push_warning("PropLibrary: %s is not a row of 64x64 frames, using the static shrine" % anim)
		var still: String = root.path_join(LEGACY_SHRINE)
		if WorldBuilder.load_texture(still) != null:
			return _legacy_def(prop_id, still, 1, 0.0)
	elif prop_id == "victory_portal":
		var sheet: String = root.path_join(LEGACY_PORTAL)
		var portal: Texture2D = WorldBuilder.load_texture(sheet)
		if portal != null and portal.get_height() == LEGACY_PORTAL_FRAME:
			var def: PropDef = _legacy_def(prop_id, sheet, 2, 0.0)
			def.size = Vector2i(LEGACY_PORTAL_FRAME, LEGACY_PORTAL_FRAME)
			def.pivot = Vector2i(LEGACY_PORTAL_FRAME / 2, LEGACY_PORTAL_FRAME)
			def.footprint = Vector2i.ONE
			def.has_collision_rect = true
			def.collision_rect = Rect2()
			return def
	return null


## Legacy Everflame: N x 64x64 frames, origin at the bottom middle of the frame; no collision rect
## (the whole S block collides).
static func _legacy_def(prop_id: String, path: String, frame_count: int, rate: float) -> PropDef:
	var def: PropDef = PropDef.new()
	def.id = prop_id
	def.is_legacy = true
	def.variant_paths.append(path)
	def.size = Vector2i(LEGACY_SHRINE_FRAME, LEGACY_SHRINE_FRAME)
	def.pivot = Vector2i(LEGACY_SHRINE_FRAME / 2, LEGACY_SHRINE_FRAME)
	def.footprint = Vector2i(2, 2)
	def.frames = frame_count
	def.fps = rate
	return def
