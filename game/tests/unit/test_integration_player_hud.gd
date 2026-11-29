extends "res://tests/framework/test_case.gd"
## Regression (M1 integration): GameFlow binds the HUD to the Player before the Player enters the tree.
## The Player's health queries must work before _ready() without SCRIPT ERRORs.

const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const HUD_SCENE: String = "res://scenes/ui/hud.tscn"


func test_player_health_queries_work_before_entering_tree() -> void:
	var player: Node = (load(PLAYER_SCENE) as PackedScene).instantiate()
	assert_true(player.get_max_health() > 0, "max health available before _ready")
	assert_eq(player.get_health(), player.get_max_health(), "full health before _ready")
	assert_false(player.is_dead(), "not dead before _ready")
	player.free()


func test_hud_can_bind_player_before_add_child() -> void:
	var player: Node = (load(PLAYER_SCENE) as PackedScene).instantiate()
	var hud: Node = (load(HUD_SCENE) as PackedScene).instantiate()
	hud.call("bind_player", player)
	assert_eq(player.get_health(), player.get_max_health(), "binding must not change health")
	hud.free()
	player.free()
