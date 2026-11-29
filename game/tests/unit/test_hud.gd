extends "res://tests/framework/test_case.gd"
## HUD: player bar follows health_changed, boss bar only while a living boss is bound, floating damage
## numbers appear (via the "hud" group) and disappear, whole-pixel placement, combat test room boots.

const HUD_SCENE: String = "res://scenes/ui/hud.tscn"
const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const BOSS_SCENE: String = "res://scenes/entities/boss_spore_mother.tscn"
const ROOM_SCENE: String = "res://scenes/dev/combat_test.tscn"

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func test_player_bar_follows_health() -> void:
	var hud: Hud = _spawn_hud()
	var player: Player = _spawn(PLAYER_SCENE) as Player
	player.input_enabled = false
	hud.bind_player(player)
	assert_true(hud.player_bar.visible, "player bar visible")
	assert_eq(hud.get_player_bar_values(), Vector2i(100, 100), "100/100")
	player.apply_damage(DamageInfo.create(30))
	assert_eq(hud.get_player_bar_values(), Vector2i(70, 100), "70/100 after a hit")
	assert_eq(int(hud.player_bar.call("fill_width")), 54, "fill = floor(78 * 0.7)")
	player.respawn(Vector2.ZERO)
	assert_eq(hud.get_player_bar_values(), Vector2i(100, 100), "full after respawn")
	assert_eq(hud.player_bar.position, hud.player_bar.position.round(), "whole-pixel position")
	assert_true(hud.player_bar.position.x < 64 and hud.player_bar.position.y < 32, "top-left corner")


func test_bind_player_before_entering_tree() -> void:
	var hud: Hud = (load(HUD_SCENE) as PackedScene).instantiate() as Hud
	var player: Player = _spawn(PLAYER_SCENE) as Player
	hud.bind_player(player)
	_add(hud)
	assert_eq(hud.get_player_bar_values(), Vector2i(100, 100), "binding works before add_child")


func test_boss_bar_only_with_living_boss() -> void:
	var hud: Hud = _spawn_hud()
	assert_false(hud.is_boss_bar_visible(), "hidden without a boss")
	var boss: BossSporeMother = _spawn(BOSS_SCENE) as BossSporeMother
	hud.bind_boss(boss)
	assert_true(hud.is_boss_bar_visible(), "visible with a bound boss")
	var max_hp: int = boss.get_max_health()
	assert_true(max_hp > 45, "boss max hp from creatures.json")
	assert_eq(hud.get_boss_bar_values(), Vector2i(max_hp, max_hp), "boss hp")
	boss.apply_damage(DamageInfo.create(45))
	assert_eq(hud.get_boss_bar_values(), Vector2i(max_hp - 45, max_hp), "boss hp follows")
	var bar_pos: Vector2 = hud.boss_bar.position
	assert_eq(bar_pos, bar_pos.round(), "whole-pixel position")
	assert_true(bar_pos.y > 300.0, "at the bottom of the 640x360 screen (y=%s)" % bar_pos.y)
	boss.apply_damage(DamageInfo.create(9999))
	assert_false(hud.is_boss_bar_visible(), "hidden when the boss dies")
	hud.bind_boss(null)
	assert_false(hud.is_boss_bar_visible(), "unbind keeps it hidden")


func test_damage_numbers_float_and_disappear() -> void:
	var hud: Hud = _spawn_hud()
	var player: Player = _spawn(PLAYER_SCENE) as Player
	player.input_enabled = false
	player.apply_damage(DamageInfo.create(7)) # reaches the HUD through the "hud" group
	var numbers: Array[Node] = hud.active_damage_numbers()
	assert_eq(numbers.size(), 1, "one damage number")
	var number: Node2D = numbers[0] as Node2D
	assert_eq(str(number.call("get_text")), "7", "shows the amount")
	var start_y: float = number.position.y
	number.call("step", 0.3)
	assert_true(number.position.y < start_y, "rises")
	assert_eq(number.position, number.position.round(), "whole pixels")
	number.call("step", 0.5)
	assert_true(number.is_queued_for_deletion(), "removed after its lifetime")


func test_pixel_font_metrics() -> void:
	assert_eq(HudPixelFont.text_width("100/100"), 27, "7 glyphs of 3 px + 6 gaps")
	assert_eq(HudPixelFont.text_width("12", 2), 14, "scale 2")
	assert_eq(HudPixelFont.normalize("Spóraanya"), "SPORAANYA", "accents mapped")


func test_combat_test_room_boots() -> void:
	var room: Node = _spawn(ROOM_SCENE)
	await (Engine.get_main_loop() as SceneTree).physics_frame
	assert_not_null(room.get_node_or_null("Entities/Player"), "player")
	assert_not_null(room.get_node_or_null("Hud"), "hud")
	var enemies: int = 0
	var bosses: int = 0
	for child: Node in room.get_node("Entities").get_children():
		if child is Enemy:
			enemies += 1
		elif child is BossSporeMother:
			bosses += 1
	assert_eq(enemies, 3, "2 sporelings + 1 crypt sporeling")
	assert_eq(bosses, 1, "the boss")
	var hud: Hud = room.get_node("Hud") as Hud
	assert_true(hud.player_bar.visible and hud.is_boss_bar_visible(), "HUD bound to player and boss")


# --- helpers ---------------------------------------------------------------

func _spawn_hud() -> Hud:
	return _spawn(HUD_SCENE) as Hud


func _spawn(path: String) -> Node:
	var node: Node = (load(path) as PackedScene).instantiate()
	_add(node)
	return node


func _add(node: Node) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(node)
	_nodes.append(node)
