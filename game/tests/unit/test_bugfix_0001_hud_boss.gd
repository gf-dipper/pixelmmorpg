extends "res://tests/framework/test_case.gd"
## Regression tests for BUG-0001: the boss HP bar must not outlive the boss / its location, and
## re-binding after the previous boss was freed must work without a SCRIPT ERROR.

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _add(node: Node) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(node)
	_nodes.append(node)


func _ticks(count: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in count:
		await tree.physics_frame
	await tree.process_frame


func _boss() -> Node2D:
	var packed: PackedScene = load("res://scenes/entities/boss_spore_mother.tscn") as PackedScene
	return packed.instantiate() as Node2D


func _hud() -> Hud:
	var hud: Hud = (load("res://scenes/ui/hud.tscn") as PackedScene).instantiate() as Hud
	_add(hud)
	return hud


func _player() -> Player:
	return (load("res://scenes/entities/player.tscn") as PackedScene).instantiate() as Player


func test_rebind_after_the_old_boss_was_freed() -> void:
	var hud: Hud = _hud()
	var old_boss: Node2D = _boss()
	_add(old_boss)
	hud.bind_boss(old_boss)
	assert_true(hud.is_boss_bar_visible(), "bar shown for the first boss")
	old_boss.free()
	var new_boss: Node2D = _boss()
	_add(new_boss)
	hud.bind_boss(new_boss)  # used to fail in _disconnect() with a freed argument
	assert_eq(hud.boss, new_boss, "new boss bound")
	assert_true(hud.is_boss_bar_visible(), "bar shown for the new boss")
	new_boss.call("apply_damage", DamageInfo.create(50, null, "test", Vector2.ZERO, 0.0))
	assert_eq(hud.get_boss_bar_values(),
		Vector2i(int(new_boss.call("get_health")), int(new_boss.call("get_max_health"))), "bar follows the new boss")
	new_boss.call("apply_damage", DamageInfo.create(100000, null, "test", Vector2.ZERO, 0.0))
	assert_false(hud.is_boss_bar_visible(), "bar hidden when the new boss dies")


func test_bar_hidden_when_the_boss_leaves_the_tree() -> void:
	var hud: Hud = _hud()
	var boss: Node2D = _boss()
	_add(boss)
	hud.bind_boss(boss)
	assert_true(hud.is_boss_bar_visible(), "bar shown")
	boss.get_parent().remove_child(boss)
	assert_false(hud.is_boss_bar_visible(), "bar hidden when the boss's location is unloaded")
	assert_eq(hud.boss, null, "the removed boss is forgotten")
	boss.free()
	hud.bind_boss(null)
	assert_false(hud.is_boss_bar_visible(), "bind_boss(null) after that is safe")


func test_bind_player_after_the_old_player_was_freed() -> void:
	var hud: Hud = _hud()
	var old_player: Player = _player()
	_add(old_player)
	hud.bind_player(old_player)
	old_player.free()
	var player: Player = _player()
	_add(player)
	hud.bind_player(player)
	assert_eq(hud.player, player, "new player bound")


func test_game_flow_hides_the_boss_bar_on_death_and_location_change() -> void:
	var flow: GameFlow = GameFlow.new()
	flow.respawn_delay = 0.1
	_add(flow)
	flow.player.input_enabled = false
	flow.change_location("mycelium_sanctum", "<")
	var hud: Hud = flow.hud as Hud
	flow.player.global_position = MapData.cell_feet(Vector2i(9, 11))
	await _ticks(3)
	assert_true(hud.is_boss_bar_visible(), "bar shown in the arena")
	flow.player.apply_damage(DamageInfo.create(100000, null, "test", Vector2.ZERO, 0.0))
	assert_false(hud.is_boss_bar_visible(), "bar hidden as soon as the player died")
	await _ticks(10)
	assert_eq(flow.current_location_id, "lantern_hollow", "respawned in the town")
	assert_false(hud.is_boss_bar_visible(), "no boss bar in the town")
	# Back into the arena: the new boss instance is bound.
	flow.change_location("mycelium_sanctum", "<")
	flow.player.global_position = MapData.cell_feet(Vector2i(9, 11))
	await _ticks(3)
	var boss: Node = flow.current_location.boss
	assert_eq(hud.boss, boss, "the new boss is bound")
	assert_true(hud.is_boss_bar_visible(), "bar shown again")
	# Leaving the location (exit, portal) hides it too.
	flow.change_location("spore_crypt", ">")
	assert_false(hud.is_boss_bar_visible(), "bar hidden after leaving the sanctum")
