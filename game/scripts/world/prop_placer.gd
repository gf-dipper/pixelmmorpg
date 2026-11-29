class_name PropPlacer
extends RefCounted
## Pure placement rule of the multi-tile props (docs/specs/M1_SCALE_BPLUS.md 4.), no Node:
##   MapData + biome + PropLibrary + locations.json "props" -> a list of placements.
## Rules:
## - lone "T" (at most 1 side neighbour is "T") -> tree_oak / tree_pine at the cell's pivot (bottom middle);
##   the village is mostly oak, the forest mixed (cell hash). Collision: the trunk only, the cell's tile
##   collision is dropped (tile_free_cells).
## - dense "T" (2+ side neighbours are "T", the forest wall) -> about one tree per 2x2 cells (every other
##   cell of every other row, shifted per row pair), a deterministic +-8 px x / 0..-8 px y jitter, plus a
##   tree on every dense cell that is still farther than 1 cell (Chebyshev) from a tree. Ids: forest_wall,
##   then the biome tree. No prop collision: the whole block keeps its tile collision.
## - "H"/"D" block (4-connected) -> one house_<w>x<h> on the bounding box (pivot: bottom edge, middle);
##   ids tried: house_<w>x<h>_d<door column>, house_<w>x<h>, else a placeholder house drawn on the block; the
##   asset's "door_variants"[door column] picks the image with the door in the right column.
##   No prop collision: the block keeps its tile collision.
## - "o" -> a small prop by biome (crypt / sanctum: pillar or dekor), cell hash; collision from the asset,
##   tile collision dropped.
## - "S" block -> respawn_shrine on the bottom middle of the block; collision from the asset or the whole
##   block, tile collision dropped.
## - "W" block -> victory_portal (no collision, the cells are walkable).
## - locations.json "props": [{"id", "cell": [x, y]}] -> the explicit prop replaces the default one on that
##   (non-walkable) cell; its pivot is the cell's bottom middle (or the asset's "anchor", PropDef.pivot_on), so a
##   wide sprite (e.g. crypt_gate, pivot on the left pillar's foot) may reach over the neighbouring cells.
## An asset with "collision": null never collides (its cells are then only blocked on the map).
## Every prop collision is clipped to the prop's own non-walkable cells: the map stays the single source of
## walkability (BFS, spawns, the E2E bot), a prop never blocks a walkable cell.
##
## A placement is a Dictionary:
##   id: String (the asset id used, or the placeholder's id), candidates: PackedStringArray (ids tried, in order),
##   kind: String (tree | forest_tree | house | obstacle | shrine | portal | explicit),
##   anchor: Vector2i (the cell the prop stands on: bottom middle cell of the block),
##   block: Rect2i (cells of the footprint on the map), cells: Array[Vector2i] (map cells it stands for),
##   pivot_px: Vector2 (world px, integer), variant: int, door_col: int (-1 if none),
##   collision_rect: Rect2 (relative to the pivot; empty = no prop collision),
##   placeholder: bool, def: PropDef.

const T: int = MapData.TILE_SIZE
const TREE_GLYPH: String = "T"
const HOUSE_GLYPHS: String = "HD"
const DOOR_GLYPH: String = "D"
const OBSTACLE_GLYPH: String = "o"
const SHRINE_GLYPH: String = "S"
const PORTAL_GLYPH: String = "W"
const FOREST_WALL_ID: String = "forest_wall"
const SHRINE_ID: String = "respawn_shrine"
const PORTAL_ID: String = "victory_portal"
const OAK_ID: String = "tree_oak"
const PINE_ID: String = "tree_pine"
## Jitter of the forest-wall trees (px): x in [-JITTER, JITTER], y in [-JITTER, 0] (the trunk stays in the block).
const JITTER: int = 8
## Hash salts (TilesetDef.variant_hash).
const SALT_SPECIES: int = 13
const SALT_JITTER_X: int = 17
const SALT_JITTER_Y: int = 19
const SALT_OBSTACLE: int = 23
## Village: 1 in VILLAGE_PINE_EVERY trees is a pine, the rest oak. Elsewhere 50/50.
const VILLAGE_PINE_EVERY: int = 5
## Default "o" prop ids per biome (filtered by the assets' "biomes" field when the assets exist).
const OBSTACLE_IDS: Dictionary = {
	"village": ["barrel", "crate", "crate_stack", "produce_crate", "lamp_post"],
	"forest": ["rock", "crate", "barrel"],
	"crypt": ["crypt_pillar", "crypt_bones", "crypt_rubble"],
	"crypt_sanctum": ["crypt_pillar", "crypt_bones", "crypt_rubble"],
}
## Every id this rule may look up (for the hand-over list and the tests).
const ALL_OBSTACLE_IDS: Array[String] = ["barrel", "crate", "crate_stack", "rock", "produce_crate", "lamp_post",
	"crypt_pillar", "crypt_bones", "crypt_rubble"]

var map: MapData = null
var biome: String = ""
var library: PropLibrary = null
var placements: Array[Dictionary] = []
## Non-walkable cells whose tile collision is replaced by a prop collision (lone trees, "o", "S", explicit
## props on such cells). WorldBuilder.populate() leaves them without a tile collider.
var tile_free_cells: Dictionary = {}
## Cell -> index into `placements` of the prop that stands for it.
var cell_owner: Dictionary = {}
var warnings: PackedStringArray = PackedStringArray()

var _explicit: Dictionary = {}


## `explicit_props`: the locations.json entry's "props" array (may be empty / missing).
static func place(location_map: MapData, biome_name: String, prop_library: PropLibrary,
		explicit_props: Variant = []) -> PropPlacer:
	var placer: PropPlacer = PropPlacer.new()
	placer.map = location_map
	placer.biome = biome_name
	placer.library = prop_library if prop_library != null else PropLibrary.from_defs({})
	placer._read_explicit(explicit_props)
	placer._run()
	return placer


## True when the "T" cell has at most 1 "T" side neighbour.
static func is_lone_tree(location_map: MapData, cell: Vector2i) -> bool:
	if location_map.glyph_at(cell) != TREE_GLYPH:
		return false
	var count: int = 0
	for offset: Vector2i in MapData.NEIGHBOURS:
		if location_map.glyph_at(cell + offset) == TREE_GLYPH:
			count += 1
	return count <= 1


## Pivot (world px) of a block: the bottom edge, horizontally in the middle.
static func block_pivot(block: Rect2i) -> Vector2:
	return Vector2(block.position.x * T + block.size.x * T / 2, block.end.y * T)


## Candidate ids of a house block of `size` tiles with the door in column `door_col` (-1 = no door).
static func house_ids(size: Vector2i, door_col: int) -> PackedStringArray:
	var ids: PackedStringArray = PackedStringArray()
	if door_col >= 0:
		ids.append("house_%dx%d_d%d" % [size.x, size.y, door_col])
	ids.append("house_%dx%d" % [size.x, size.y])
	return ids


## The tree species ids for `cell` in `biome_name` (first = preferred, second = fallback).
static func tree_ids(biome_name: String, cell: Vector2i) -> PackedStringArray:
	var h: int = TilesetDef.variant_hash(cell.x, cell.y, SALT_SPECIES)
	var pine: bool = (h % VILLAGE_PINE_EVERY == 0) if biome_name == "village" else (h % 2 == 0)
	return PackedStringArray([PINE_ID, OAK_ID]) if pine else PackedStringArray([OAK_ID, PINE_ID])


## Placements that cover `cell` (test helper): the owner, or -1.
func owner_of(cell: Vector2i) -> int:
	return int(cell_owner.get(cell, -1))


func by_kind(kind: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for p: Dictionary in placements:
		if str(p["kind"]) == kind:
			out.append(p)
	return out


# --- rule ------------------------------------------------------------------------

func _read_explicit(raw: Variant) -> void:
	if typeof(raw) != TYPE_ARRAY:
		return
	for entry: Variant in raw:
		if typeof(entry) != TYPE_DICTIONARY:
			warnings.append("props entry is not an object: %s" % str(entry))
			continue
		var prop_id: String = str((entry as Dictionary).get("id", ""))
		var cell_raw: Variant = (entry as Dictionary).get("cell", [])
		if prop_id.is_empty() or typeof(cell_raw) != TYPE_ARRAY or (cell_raw as Array).size() != 2:
			warnings.append("props entry needs \"id\" and \"cell\": [x, y]: %s" % str(entry))
			continue
		var cell: Vector2i = Vector2i(int(cell_raw[0]), int(cell_raw[1]))
		if not map.in_bounds(cell) or map.is_walkable(cell):
			warnings.append("explicit prop '%s' at %s is not on a non-walkable map cell, skipped" % [prop_id, cell])
			continue
		_explicit[cell] = prop_id
	for w: String in warnings:
		push_warning("PropPlacer %s: %s" % [map.location_id, w])


func _run() -> void:
	for cell: Vector2i in _explicit.keys():
		_place_explicit(cell, str(_explicit[cell]))
	_place_houses()
	_place_blocks(SHRINE_GLYPH, SHRINE_ID, "shrine")
	_place_blocks(PORTAL_GLYPH, PORTAL_ID, "portal")
	var dense: Array[Vector2i] = []
	for cell: Vector2i in map.find_glyph(TREE_GLYPH):
		if _explicit.has(cell):
			continue
		if is_lone_tree(map, cell):
			_place_lone_tree(cell)
		else:
			dense.append(cell)
	_place_forest(dense)
	for cell: Vector2i in map.find_glyph(OBSTACLE_GLYPH):
		if not _explicit.has(cell):
			_place_obstacle(cell)


func _place_explicit(cell: Vector2i, prop_id: String) -> void:
	var glyph: String = map.glyph_at(cell)
	# The explicit prop keeps the tile collision where the default would (inside a forest wall or a house).
	var keeps_tiles: bool = HOUSE_GLYPHS.contains(glyph) or (glyph == TREE_GLYPH and not is_lone_tree(map, cell))
	var block: Rect2i = Rect2i(cell, Vector2i.ONE)
	var p: Dictionary = _make(PackedStringArray([prop_id]), "explicit", block, [cell], Vector2.ZERO,
		not keeps_tiles, -1)
	_add(p, not keeps_tiles)


func _place_lone_tree(cell: Vector2i) -> void:
	var p: Dictionary = _make(tree_ids(biome, cell), "tree", Rect2i(cell, Vector2i.ONE), [cell], Vector2.ZERO, true, -1)
	_add(p, true)


func _place_obstacle(cell: Vector2i) -> void:
	var ids: Array = OBSTACLE_IDS.get(biome, OBSTACLE_IDS["village"])
	var available: Array[String] = []
	for prop_id: String in ALL_OBSTACLE_IDS:
		var def: PropDef = library.find(prop_id)
		if def == null:
			continue
		if (def.biomes.is_empty() and ids.has(prop_id)) or (not def.biomes.is_empty() and def.allows_biome(biome)):
			available.append(prop_id)
	var pool: Array = available if not available.is_empty() else ids
	var chosen: String = str(pool[TilesetDef.variant_hash(cell.x, cell.y, SALT_OBSTACLE) % pool.size()])
	var p: Dictionary = _make(PackedStringArray([chosen]), "obstacle", Rect2i(cell, Vector2i.ONE), [cell],
		Vector2.ZERO, true, -1)
	_add(p, true)


func _place_houses() -> void:
	var seen: Dictionary = {}
	for y: int in map.height:
		for x: int in map.width:
			var start: Vector2i = Vector2i(x, y)
			if seen.has(start) or not HOUSE_GLYPHS.contains(map.glyph_at(start)) or map.glyph_at(start).is_empty():
				continue
			var cells: Array[Vector2i] = _flood(start, HOUSE_GLYPHS, seen)
			var block: Rect2i = _bounds(cells)
			if cells.size() != block.size.x * block.size.y:
				warnings.append("house block at %s is not a rectangle, using its bounding box" % block.position)
			var door_col: int = -1
			for cell: Vector2i in cells:
				if map.glyph_at(cell) == DOOR_GLYPH and (door_col == -1 or cell.y == block.end.y - 1):
					door_col = cell.x - block.position.x
			var p: Dictionary = _make(house_ids(block.size, door_col), "house", block, cells, Vector2.ZERO, false, door_col)
			_add(p, false)


func _place_blocks(glyph: String, prop_id: String, kind: String) -> void:
	for zone: Array in map.zones(glyph):
		var cells: Array[Vector2i] = []
		for cell: Vector2i in zone:
			cells.append(cell)
		var block: Rect2i = _bounds(cells)
		var collides: bool = not map.is_walkable(cells[0])
		var p: Dictionary = _make(PackedStringArray([prop_id]), kind, block, cells, Vector2.ZERO, collides, -1)
		_add(p, collides)


## Forest wall: one tree per ~2x2 cells (odd rows, every other column shifted per row pair), then fill the gaps
## so every dense cell has a tree within 1 cell. Each dense cell is owned by the nearest such tree.
func _place_forest(dense: Array[Vector2i]) -> void:
	if dense.is_empty():
		return
	var is_dense: Dictionary = {}
	for cell: Vector2i in dense:
		is_dense[cell] = true
	var anchors: Array[Vector2i] = []
	var has_anchor: Dictionary = {}
	for cell: Vector2i in dense:
		if posmod(cell.y, 2) == 1 and posmod(cell.x, 2) == posmod(cell.y >> 1, 2):
			anchors.append(cell)
			has_anchor[cell] = true
	# Gap filling, bottom row first (the visible edge of a wall is usually its lower side).
	var order: Array[Vector2i] = dense.duplicate()
	order.reverse()
	for cell: Vector2i in order:
		if not _anchor_near(cell, has_anchor):
			anchors.append(cell)
			has_anchor[cell] = true
	anchors.sort_custom(MapData._row_major_less)
	var index_of: Dictionary = {}
	for anchor: Vector2i in anchors:
		var ids: PackedStringArray = PackedStringArray([FOREST_WALL_ID])
		ids.append_array(tree_ids(biome, anchor))
		var jitter: Vector2 = Vector2(
			TilesetDef.variant_hash(anchor.x, anchor.y, SALT_JITTER_X) % (2 * JITTER + 1) - JITTER,
			-(TilesetDef.variant_hash(anchor.x, anchor.y, SALT_JITTER_Y) % (JITTER + 1)))
		var p: Dictionary = _make(ids, "forest_tree", Rect2i(anchor, Vector2i.ONE), [], jitter, false, -1)
		index_of[anchor] = placements.size()
		placements.append(p)
	for cell: Vector2i in dense:
		var best: Vector2i = cell
		if not has_anchor.has(cell):
			for dy: int in [1, 0, -1]:
				for dx: int in [0, -1, 1]:
					var other: Vector2i = cell + Vector2i(dx, dy)
					if has_anchor.has(other) and best == cell:
						best = other
		var owner: int = int(index_of[best])
		(placements[owner]["cells"] as Array).append(cell)
		cell_owner[cell] = owner


static func _anchor_near(cell: Vector2i, has_anchor: Dictionary) -> bool:
	for dy: int in range(-1, 2):
		for dx: int in range(-1, 2):
			if has_anchor.has(cell + Vector2i(dx, dy)):
				return true
	return false


## Builds a placement: resolves the first existing id among `ids` (else a placeholder of ids[0]), the
## variant (cell hash of the anchor), the pivot and the clipped collision.
func _make(ids: PackedStringArray, kind: String, block: Rect2i, cells: Array, offset: Vector2,
		collides: bool, door_col: int) -> Dictionary:
	var def: PropDef = null
	var used: String = ""
	for prop_id: String in ids:
		def = library.find(prop_id)
		if def != null:
			used = prop_id
			break
	var placeholder: bool = def == null
	if placeholder:
		# Houses: the generic house_<w>x<h> placeholder (the door is drawn in door_col).
		used = ids[ids.size() - 1] if kind == "house" else ids[0]
		def = library.placeholder(used, block.size, door_col)
	var anchor: Vector2i = Vector2i(block.position.x + (block.size.x - 1) / 2, block.end.y - 1)
	var pivot: Vector2 = def.pivot_on(block) + offset
	var collision: Rect2 = Rect2()
	if collides and not def.no_collision:
		var own: Rect2 = Rect2(Vector2(block.position * T) - pivot, Vector2(block.size * T))
		collision = def.effective_collision().intersection(own)
		if collision.size.x < 1.0 or collision.size.y < 1.0:
			collision = own
	var cell_list: Array[Vector2i] = []
	for cell: Vector2i in cells:
		cell_list.append(cell)
	return {
		"id": used,
		"candidates": ids,
		"kind": kind,
		"anchor": anchor,
		"block": block,
		"cells": cell_list,
		"pivot_px": pivot,
		"variant": def.variant_for_door(door_col, anchor) if kind == "house" else def.variant_for_cell(anchor),
		"door_col": door_col,
		"collision_rect": collision,
		"placeholder": placeholder,
		"def": def,
	}


func _add(p: Dictionary, frees_tiles: bool) -> void:
	var index: int = placements.size()
	placements.append(p)
	for cell: Vector2i in p["cells"]:
		cell_owner[cell] = index
		if frees_tiles and not map.is_walkable(cell):
			tile_free_cells[cell] = true


func _flood(start: Vector2i, glyphs: String, seen: Dictionary) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var queue: Array[Vector2i] = [start]
	seen[start] = true
	while not queue.is_empty():
		var cell: Vector2i = queue.pop_front()
		cells.append(cell)
		for offset: Vector2i in MapData.NEIGHBOURS:
			var next: Vector2i = cell + offset
			var glyph: String = map.glyph_at(next)
			if not seen.has(next) and not glyph.is_empty() and glyphs.contains(glyph):
				seen[next] = true
				queue.append(next)
	cells.sort_custom(MapData._row_major_less)
	return cells


static func _bounds(cells: Array[Vector2i]) -> Rect2i:
	var lo: Vector2i = cells[0]
	var hi: Vector2i = cells[0]
	for cell: Vector2i in cells:
		lo = Vector2i(mini(lo.x, cell.x), mini(lo.y, cell.y))
		hi = Vector2i(maxi(hi.x, cell.x), maxi(hi.y, cell.y))
	return Rect2i(lo, hi - lo + Vector2i.ONE)
