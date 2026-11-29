class_name DevArgs
extends RefCounted
## Developer / QA command line switches, read from the user arguments after "--"
## (OS.get_cmdline_user_args()). Pure parser, see docs/ARCHITECTURE.md "Világ és játékfolyam".
##
##   godot --path game -- --start-location=spore_crypt --spawn=20,27
##   --start-location=<id>      start in this location (locations.json id) instead of the town
##   --spawn=<x>,<y>            start on this tile (must be walkable; default: P / arrival point)
##   --boss-defeated            treat every boss as defeated (victory portal active)
##   --dialogue=<npc_id>        open this NPC's dialogue right away (screenshots of the dialogue box)
##   --dev-scene=<name|res://>  load a developer test room instead of the game
##                              (movement_test, combat_test or a res:// .tscn path)
##   --qa-screenshot=<path.png> save the 640x360 frame after N frames, then quit
##   --qa-frames=<n>            frames to wait before the screenshot (default 30)

const DEV_SCENES: Dictionary = {
	"movement_test": "res://scenes/dev/movement_test.tscn",
	"combat_test": "res://scenes/dev/combat_test.tscn",
}
const DEFAULT_SCREENSHOT_FRAMES: int = 30

var start_location: String = ""
var spawn_cell: Vector2i = MapData.NO_CELL
var boss_defeated: bool = false
var open_dialogue: String = ""
var dev_scene: String = ""
var screenshot_path: String = ""
var screenshot_frames: int = DEFAULT_SCREENSHOT_FRAMES
var errors: PackedStringArray = PackedStringArray()


static func from_os() -> DevArgs:
	return parse(OS.get_cmdline_user_args())


static func parse(args: PackedStringArray) -> DevArgs:
	var result: DevArgs = DevArgs.new()
	for arg: String in args:
		var key: String = arg
		var value: String = ""
		var eq: int = arg.find("=")
		if eq != -1:
			key = arg.substr(0, eq)
			value = arg.substr(eq + 1)
		match key:
			"--start-location":
				result.start_location = value
			"--spawn":
				result.spawn_cell = _parse_cell(value)
				if result.spawn_cell == MapData.NO_CELL:
					result.errors.append("--spawn expects <x>,<y>, got '%s'" % value)
			"--boss-defeated":
				result.boss_defeated = true
			"--dialogue":
				result.open_dialogue = value
			"--dev-scene":
				result.dev_scene = DEV_SCENES.get(value, value) if not value.is_empty() else ""
			"--qa-screenshot":
				result.screenshot_path = value
			"--qa-frames":
				if value.is_valid_int() and int(value) > 0:
					result.screenshot_frames = int(value)
				else:
					result.errors.append("--qa-frames expects a positive integer, got '%s'" % value)
			_:
				result.errors.append("unknown argument '%s'" % arg)
	return result


static func _parse_cell(value: String) -> Vector2i:
	var parts: PackedStringArray = value.split(",")
	if parts.size() != 2 or not parts[0].strip_edges().is_valid_int() or not parts[1].strip_edges().is_valid_int():
		return MapData.NO_CELL
	var cell: Vector2i = Vector2i(int(parts[0]), int(parts[1]))
	return cell if cell.x >= 0 and cell.y >= 0 else MapData.NO_CELL
