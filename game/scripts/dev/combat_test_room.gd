extends Node2D
## Developer combat test room (TASK-M1-P2). Not game content: player + 2 sporelings + 1 crypt sporeling
## + the Spore Mother in a pillared arena, with the HUD, so combat can be tried without the world.
## Walls/pillars are StaticBody2D on the "world" layer (sizes in 32 px tiles). The boss wakes when the
## player comes within BOSS_WAKE_DISTANCE. Dead creatures respawn after RESPAWN_DELAY, the player
## respawns at the start after PLAYER_RESPAWN_DELAY (D-014: no penalty).

const TILE: int = 32
const ROOM_TILES: Vector2i = Vector2i(44, 26)
const WALL_COLOR: Color = Color("5b636a")
const WALL_EDGE_COLOR: Color = Color("1e2226")
const ENEMY_SCENE: PackedScene = preload("res://scenes/entities/enemy.tscn")
const BOSS_SCENE: PackedScene = preload("res://scenes/entities/boss_spore_mother.tscn")
const PLAYER_START: Vector2 = Vector2(5 * 32 + 16, 13 * 32 + 16)
const BOSS_WAKE_DISTANCE: float = 260.0
const RESPAWN_DELAY: float = 5.0
const PLAYER_RESPAWN_DELAY: float = 1.5
## Partition wall between the field and the boss arena (with a 4-tile gap), plus the 4 arena pillars.
const OBSTACLES: Array[Rect2i] = [
	Rect2i(28, 1, 1, 10),
	Rect2i(28, 15, 1, 10),
	Rect2i(32, 8, 1, 1),
	Rect2i(40, 8, 1, 1),
	Rect2i(32, 17, 1, 1),
	Rect2i(40, 17, 1, 1),
	Rect2i(9, 9, 2, 1),
	Rect2i(17, 18, 1, 2),
]
## creature id -> spawn points (px, feet).
const SPAWNS: Array[Dictionary] = [
	{"id": "sporeling", "at": Vector2(13 * 32, 6 * 32)},
	{"id": "sporeling", "at": Vector2(14 * 32, 20 * 32)},
	{"id": "crypt_sporeling", "at": Vector2(22 * 32, 13 * 32)},
]
const BOSS_SPAWN: Vector2 = Vector2(36 * 32, 13 * 32)

@onready var floor_node: Node2D = $Floor
@onready var obstacles_root: Node2D = $Obstacles
@onready var entities: Node2D = $Entities
@onready var player: Player = $Entities/Player
@onready var hud: Hud = $Hud

var boss: BossSporeMother = null
var _player_dead_time: float = -1.0


func _ready() -> void:
	floor_node.set("size_in_tiles", ROOM_TILES)
	for rect: Rect2i in _border_walls(ROOM_TILES):
		_add_obstacle(rect)
	for rect: Rect2i in OBSTACLES:
		_add_obstacle(rect)
	player.global_position = PLAYER_START
	player.set_camera_limits(Rect2i(Vector2i.ZERO, ROOM_TILES * TILE))
	player.died.connect(func() -> void: _player_dead_time = 0.0)
	hud.bind_player(player)
	for spawn: Dictionary in SPAWNS:
		spawn_enemy(str(spawn["id"]), spawn["at"])
	spawn_boss()


func _physics_process(delta: float) -> void:
	if boss != null and is_instance_valid(boss) and not boss.is_active() and not boss.is_dead():
		if player.global_position.distance_to(boss.global_position) <= BOSS_WAKE_DISTANCE:
			boss.activate()
	if _player_dead_time >= 0.0:
		_player_dead_time += delta
		if _player_dead_time >= PLAYER_RESPAWN_DELAY:
			_player_dead_time = -1.0
			player.respawn(PLAYER_START)


func spawn_enemy(creature_id: String, at: Vector2) -> Enemy:
	var enemy: Enemy = ENEMY_SCENE.instantiate() as Enemy
	enemy.configure(CreatureDb.find(creature_id))
	enemy.position = at
	entities.add_child(enemy)
	enemy.died.connect(func(id: String) -> void: _respawn_later(func() -> void: spawn_enemy(id, at)))
	return enemy


func spawn_boss() -> BossSporeMother:
	boss = BOSS_SCENE.instantiate() as BossSporeMother
	boss.configure(CreatureDb.find("spore_mother"))
	boss.position = BOSS_SPAWN
	entities.add_child(boss)
	hud.bind_boss(boss)
	boss.died.connect(func(_id: String) -> void: _respawn_later(spawn_boss))
	return boss


func _respawn_later(callback: Callable) -> void:
	get_tree().create_timer(RESPAWN_DELAY, false, true).timeout.connect(callback)


func _border_walls(size: Vector2i) -> Array[Rect2i]:
	return [
		Rect2i(0, 0, size.x, 1),
		Rect2i(0, size.y - 1, size.x, 1),
		Rect2i(0, 1, 1, size.y - 2),
		Rect2i(size.x - 1, 1, 1, size.y - 2),
	]


func _add_obstacle(tiles: Rect2i) -> StaticBody2D:
	var pixels: Rect2i = Rect2i(tiles.position * TILE, tiles.size * TILE)
	var body: StaticBody2D = StaticBody2D.new()
	body.name = "Obstacle_%d_%d" % [tiles.position.x, tiles.position.y]
	body.collision_layer = PhysicsLayers.bit(PhysicsLayers.WORLD)
	body.collision_mask = 0
	body.position = Vector2(pixels.position)
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(pixels.size)
	var collision: CollisionShape2D = CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(pixels.size) / 2.0
	body.add_child(collision)
	var edge: ColorRect = ColorRect.new()
	edge.size = Vector2(pixels.size)
	edge.color = WALL_EDGE_COLOR
	edge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(edge)
	var fill: ColorRect = ColorRect.new()
	fill.position = Vector2(1, 1)
	fill.size = Vector2(pixels.size - Vector2i(2, 2))
	fill.color = WALL_COLOR
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(fill)
	obstacles_root.add_child(body)
	return body
