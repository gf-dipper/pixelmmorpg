class_name GameFlow
extends Node
## The M1 game loop (docs/specs/M1_INTERFACES.md 4.): owns the persistent player, the HUD, the
## dialogue box and the current Location; switches locations through the exit zones, respawns
## the player in the town after death (D-014: no loss), activates the boss and the victory portal.
## Run state that outlives a location (defeated bosses, victory) lives here, not in the scenes.
##
## Combat API (LP-C) is used duck-typed, so the flow also runs before it exists:
## Player: signal died, respawn(pos), is_dead(), try_shrine_heal(pivots); boss: activate(), signal died(creature_id);
## HUD (res://scenes/ui/hud.tscn): bind_player(player), bind_boss(boss).

signal location_changed(location_id: String)
signal player_respawned(at_position: Vector2)
signal boss_defeated(creature_id: String)
signal victory()

const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const LOCATION_SCENE: String = "res://scenes/world/location.tscn"
const HUD_SCENE: String = "res://scenes/ui/hud.tscn"
const DialogueBox := preload("res://scripts/world/dialogue_box.gd")
const ACTION_INTERACT: StringName = &"interact"
## Delay between the player's death and the respawn in the town (seconds of simulation time:
## counted in physics ticks, 1.5 s = 90 ticks at 60 Hz, independent of the frame rate - BUG-0005).
const RESPAWN_DELAY: float = 1.5
const VICTORY_BANNER_SECONDS: float = 6.0
const VICTORY_TEXT: String = "Győzelem!"
## Victory banner on the 640x360 canvas: whole-pixel box in the upper third of the screen, so it
## never covers the player (camera centre) or the Everflame next to the town's P tile.
const VICTORY_LABEL_RECT: Rect2i = Rect2i(0, 40, 640, 32)
## Tolerance when comparing accumulated tick time with a delay (float sum of 1/60 steps).
const TICK_EPSILON: float = 0.000001

var world: WorldData = null
var player: Player = null
var hud: Node = null
var current_location: Location = null
var current_location_id: String = ""
## creature id -> true for every boss defeated in this run (kept until the game is closed).
var defeated_bosses: Dictionary = {}
var respawn_delay: float = RESPAWN_DELAY
var victory_reached: bool = false
var dialogue: DialogueState = DialogueState.new()
var dialogue_box: CanvasLayer = null
var victory_label: Label = null
var args: DevArgs = null

var _respawn_pending: bool = false
## Simulation time since the death (sum of physics deltas); the respawn fires at respawn_delay.
var _respawn_elapsed: float = 0.0
## Engine physics frame of the death: that tick is not counted, whether the death happened before or
## after GameFlow's own _physics_process in it (always exactly respawn_delay of ticks afterwards).
var _respawn_death_frame: int = -1
var _transition_pending: bool = false
## Simulation time the victory banner stays visible (0 = hidden / not counting).
var _victory_time_left: float = 0.0
## player.input_enabled before the dialogue froze it (restored at its end - BUG-0003).
var _input_before_dialogue: bool = true


func _init() -> void:
	name = "GameFlow"


## Optional, before adding to the tree: command line options (start location, spawn, ...).
func configure(dev_args: DevArgs) -> void:
	args = dev_args


func _ready() -> void:
	if args == null:
		args = DevArgs.new()
	world = WorldData.load_from()
	_create_player()
	_create_ui()
	_create_hud()
	if args.boss_defeated:
		for id: String in world.creatures.keys():
			if str(world.creature(id).get("role", "")) == "boss":
				defeated_bosses[id] = true
	start(args.start_location, args.spawn_cell)
	if not args.open_dialogue.is_empty() and current_location != null:
		var npc: Node2D = current_location.get_npc(args.open_dialogue)
		if npc != null:
			open_dialogue_with(npc)
		else:
			push_warning("GameFlow: --dialogue: no NPC '%s' in %s" % [args.open_dialogue, current_location_id])


func _physics_process(delta: float) -> void:
	_step_timers(delta)
	_check_exit_overlap()
	_check_shrine_heal()
	if current_location != null and player != null:
		current_location.update_prompts(player.global_position, dialogue.is_open() or is_player_dead())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(ACTION_INTERACT) and not event.is_echo():
		if interact():
			get_viewport().set_input_as_handled()


## Starts the run: `location_id` (default/unknown: the town) at `spawn_cell` (default: P or the entrance).
func start(location_id: String = "", spawn_cell: Vector2i = MapData.NO_CELL) -> bool:
	var id: String = location_id
	if not world.has_location(id):
		if not id.is_empty():
			push_warning("GameFlow: unknown start location '%s', starting in the town" % id)
		id = world.respawn_location_id()
	return change_location(id, _default_arrival_glyph(id), spawn_cell)


## Loads `location_id` and places the player next to its `arrive_via` zone ("P" = on the P tile),
## or on `spawn_cell` if it is a walkable tile. Immediate (do not call from a physics callback;
## the trigger handlers defer it).
func change_location(location_id: String, arrive_via: String = "P", spawn_cell: Vector2i = MapData.NO_CELL) -> bool:
	if not world.has_location(location_id):
		push_error("GameFlow: unknown location '%s'" % location_id)
		_transition_pending = false
		return false
	dialogue.close()
	_hide_boss_bar()
	if current_location != null:
		current_location.release_player(player)
		remove_child(current_location)
		current_location.queue_free()
		current_location = null
	var packed: PackedScene = load(LOCATION_SCENE) as PackedScene
	var location: Location = packed.instantiate() as Location
	location.setup(world.location(location_id), world, {
		"defeated": defeated_bosses.keys(),
		"portal_active": is_location_cleared(location_id),
	})
	add_child(location)
	location.exit_entered.connect(_on_exit_zone_entered)
	location.portal_entered.connect(_on_portal_entered)
	location.arena_entered.connect(_on_arena_entered)
	location.boss_died.connect(_on_boss_died)
	current_location = location
	current_location_id = location_id

	var cell: Vector2i = MapData.NO_CELL
	var facing: Vector2i = Vector2i(0, 1)
	if spawn_cell != MapData.NO_CELL:
		if location.map.is_walkable(spawn_cell):
			cell = spawn_cell
		else:
			push_warning("GameFlow: spawn %s in %s is not walkable, using the arrival point" % [spawn_cell, location_id])
	if cell == MapData.NO_CELL:
		var arrival: Dictionary = location.arrival(arrive_via)
		if arrival["cell"] == MapData.NO_CELL:
			arrival = location.arrival(_default_arrival_glyph(location_id))
		cell = arrival["cell"]
		facing = arrival["facing"]
	if cell == MapData.NO_CELL:
		push_error("GameFlow: no arrival point in %s" % location_id)
		cell = Vector2i.ZERO
	location.add_player(player, MapData.cell_feet(cell))
	player.model.set_facing(Direction4.from_vector(facing))
	player.set_camera_limits(location.camera_bounds())
	_transition_pending = false
	location_changed.emit(location_id)
	return true


## True when every boss spawned by the location is defeated (vacuously true without bosses).
func is_location_cleared(location_id: String) -> bool:
	for raw: Variant in world.location(location_id).get("spawns", []):
		if typeof(raw) != TYPE_DICTIONARY:
			continue
		var creature_id: String = str((raw as Dictionary).get("creature", ""))
		if str(world.creature(creature_id).get("role", "")) == "boss" and not defeated_bosses.has(creature_id):
			return false
	return true


func is_player_dead() -> bool:
	return player != null and player.has_method("is_dead") and bool(player.call("is_dead"))


func is_respawn_pending() -> bool:
	return _respawn_pending


## "E": advances an open dialogue, or starts talking to the nearest NPC in range.
func interact() -> bool:
	if dialogue.is_open():
		dialogue.advance()
		return true
	if current_location == null or player == null or is_player_dead():
		return false
	var npc: Node2D = current_location.nearest_interactable(player.global_position)
	if npc == null:
		return false
	open_dialogue_with(npc)
	return true


func open_dialogue_with(npc: Node2D) -> void:
	var lines: PackedStringArray = npc.get("dialogue")
	if lines.is_empty():
		return
	if not dialogue.is_open():
		_input_before_dialogue = player.input_enabled
	player.input_enabled = false
	player.external_intent = Direction4.Dir.NONE
	dialogue.start(str(npc.get("display_name")), lines)


## Town respawn (D-014): load the respawn location and put the player on P with full HP.
## The control mode (input_enabled) is left as it is: death does not take it away (BUG-0003).
func respawn_in_town() -> void:
	_respawn_pending = false
	_respawn_elapsed = 0.0
	var town: String = world.respawn_location_id()
	change_location(town, MapData.PLAYER_SPAWN_GLYPH)
	var at: Vector2 = player.global_position
	if player.has_method("respawn"):
		player.call("respawn", at)
	else:
		player.global_position = at
	player_respawned.emit(at)


func show_victory() -> void:
	victory_reached = true
	victory_label.visible = true
	_victory_time_left = VICTORY_BANNER_SECONDS
	victory.emit()


## Connects the player's combat signals (died) if they exist. Idempotent; tests call it again
## after adding a stand-in signal to a player without the combat API.
func connect_player_signals() -> void:
	if player.has_signal("died") and not player.is_connected("died", _on_player_died):
		player.connect("died", _on_player_died)


# --- setup -------------------------------------------------------------------

func _create_player() -> void:
	var packed: PackedScene = load(PLAYER_SCENE) as PackedScene
	player = packed.instantiate() as Player
	connect_player_signals()


func _create_ui() -> void:
	dialogue_box = DialogueBox.new()
	add_child(dialogue_box)
	dialogue.line_changed.connect(dialogue_box.show_line)
	dialogue.finished.connect(_on_dialogue_finished)
	var layer: CanvasLayer = CanvasLayer.new()
	layer.name = "VictoryLayer"
	layer.layer = 15
	add_child(layer)
	victory_label = PixelUi.make_label(VICTORY_TEXT, 22, PixelUi.COLOR_NAME)
	victory_label.name = "VictoryLabel"
	victory_label.position = Vector2(VICTORY_LABEL_RECT.position)
	victory_label.size = Vector2(VICTORY_LABEL_RECT.size)
	victory_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	victory_label.add_theme_color_override("font_outline_color", PixelUi.COLOR_PANEL)
	victory_label.add_theme_constant_override("outline_size", 4)
	victory_label.visible = false
	layer.add_child(victory_label)


func _create_hud() -> void:
	if not ResourceLoader.exists(HUD_SCENE):
		return
	var packed: PackedScene = load(HUD_SCENE) as PackedScene
	if packed == null:
		return
	hud = packed.instantiate()
	add_child(hud)
	if hud.has_method("bind_player"):
		hud.call("bind_player", player)


func _default_arrival_glyph(location_id: String) -> String:
	var map: MapData = world.map_for(location_id)
	for glyph: String in [MapData.PLAYER_SPAWN_GLYPH, "<", ">"]:
		if map.first_glyph(glyph) != MapData.NO_CELL:
			return glyph
	return MapData.PLAYER_SPAWN_GLYPH


## Everflame (D-021): a living player near a shrine of the current location is healed to full.
## Duck-typed: a player without try_shrine_heal() is left alone.
func _check_shrine_heal() -> void:
	if current_location == null or player == null or _respawn_pending or is_player_dead():
		return
	if not player.has_method("try_shrine_heal") or current_location.shrines.is_empty():
		return
	player.call("try_shrine_heal", current_location.shrine_positions())


## Tick-based timers (A-006, BUG-0005): the respawn delay and the victory banner count physics
## deltas (1/60 s per tick, also when tests speed the engine up), not frame time.
func _step_timers(delta: float) -> void:
	if _respawn_pending and Engine.get_physics_frames() != _respawn_death_frame:
		_respawn_elapsed += delta
		if _respawn_elapsed + TICK_EPSILON >= respawn_delay:
			respawn_in_town()
	if _victory_time_left > 0.0:
		_victory_time_left -= delta
		if _victory_time_left <= TICK_EPSILON:
			_victory_time_left = 0.0
			if victory_label != null:
				victory_label.visible = false


## A player standing inside an exit zone (e.g. knocked into it) leaves only when they move by their
## own intent (BUG-0002) towards the exit, i.e. the map border the zone lies on (BUG-0006).
## body_entered fires once, so the zone is re-checked every tick.
func _check_exit_overlap() -> void:
	if current_location == null or player == null or _transition_pending or _respawn_pending:
		return
	if not _player_moves_deliberately():
		return
	var connection: Dictionary = current_location.exit_connection_under(player)
	if not connection.is_empty() and _player_moves_towards_exit(connection):
		_on_exit_entered(connection)


## True when the player's deliberate movement (walk intent or dodge) points out of the exit zone.
## An exit without a known direction, or a player without the query, accepts any deliberate step.
func _player_moves_towards_exit(connection: Dictionary) -> bool:
	var outward: Direction4.Dir = current_location.exit_direction(connection)
	if outward == Direction4.Dir.NONE or not player.has_method("deliberate_direction"):
		return true
	return int(player.call("deliberate_direction")) == outward


## Deliberate movement = walking with a movement intent or dodging, not knockback (BUG-0002).
## Duck-typed: a player without the query counts as deliberate (old behaviour).
func _player_moves_deliberately() -> bool:
	if player == null:
		return false
	if not player.has_method("is_moving_by_intent"):
		return true
	return bool(player.call("is_moving_by_intent"))


func _hide_boss_bar() -> void:
	if hud != null and hud.has_method("bind_boss"):
		hud.call("bind_boss", null)


# --- events --------------------------------------------------------------------

## Location.exit_entered: the player's body touched an exit zone. Knockback alone does not change
## the location; _check_exit_overlap() takes over while the player stays in the zone.
func _on_exit_zone_entered(connection: Dictionary) -> void:
	if not _player_moves_deliberately():
		return
	_on_exit_entered(connection)


## Commits a location change through `connection` (also called directly by tests and the poller).
func _on_exit_entered(connection: Dictionary) -> void:
	if _transition_pending or _respawn_pending or is_player_dead():
		return
	if str(connection.get("condition", "")) == "boss_defeated" and not is_location_cleared(current_location_id):
		return
	_transition_pending = true
	change_location.call_deferred(str(connection.get("to", "")), str(connection.get("arrive_via", "P")))


func _on_portal_entered() -> void:
	if _transition_pending or _respawn_pending or is_player_dead():
		return
	if current_location == null or not current_location.is_portal_active():
		return
	_transition_pending = true
	_enter_portal.call_deferred()


func _enter_portal() -> void:
	var target: String = world.respawn_location_id()
	var arrive_via: String = MapData.PLAYER_SPAWN_GLYPH
	for raw: Variant in current_location.data.get("connections", []):
		if typeof(raw) == TYPE_DICTIONARY and str((raw as Dictionary).get("via", "")) == "W":
			target = str(raw.get("to", target))
			arrive_via = str(raw.get("arrive_via", arrive_via))
	if change_location(target, arrive_via):
		show_victory()


func _on_arena_entered() -> void:
	if current_location == null:
		return
	var boss: Node = current_location.boss
	if boss == null or not is_instance_valid(boss):
		return
	if hud != null and hud.has_method("bind_boss"):
		hud.call("bind_boss", boss)
	if boss.has_method("activate"):
		boss.call("activate")


func _on_boss_died(creature_id: String) -> void:
	defeated_bosses[creature_id] = true
	if current_location != null and is_location_cleared(current_location_id):
		current_location.set_portal_active(true)
	boss_defeated.emit(creature_id)


func _on_player_died() -> void:
	if _respawn_pending:
		return
	_respawn_pending = true
	_respawn_elapsed = 0.0
	_respawn_death_frame = Engine.get_physics_frames()
	dialogue.close()
	_hide_boss_bar()


func _on_dialogue_finished() -> void:
	dialogue_box.hide_box()
	if player != null:
		player.input_enabled = _input_before_dialogue
