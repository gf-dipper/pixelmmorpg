extends "res://tests/framework/test_case.gd"
## D-021 Everflame heal: a living, wounded player within heal.shrine_radius px of the respawn_shrine
## pivot is healed to full at once; far away nothing happens; dead players are not healed. In the
## game (GameFlow in the town) the HUD shows one green "+N" number, regen ticks show none.

const DT: float = 1.0 / 60.0
const HUD_SCENE: String = "res://scenes/ui/hud.tscn"
const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"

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


func _model() -> PlayerCombatModel:
	return PlayerCombatModel.from_config(JsonData.load_dict("res://data/player.json"))


func _pivots(at: Vector2) -> Array[Vector2]:
	var out: Array[Vector2] = [at]
	return out


func test_full_heal_near_the_shrine() -> void:
	var m: PlayerCombatModel = _model()
	m.receive_hit(DamageInfo.create(65))
	var shrine: Vector2 = Vector2(656, 448)
	var events: Array[String] = []
	m.healed.connect(func(amount: int, source: String) -> void: events.append("%s:%d" % [source, amount]))
	assert_eq(m.try_shrine_heal(shrine + Vector2(0, 20), _pivots(shrine)), 65, "healed by 65")
	assert_eq(m.health.hp, 100, "full hp")
	assert_eq(events, ["shrine:65"] as Array[String], "one heal signal, source shrine")
	assert_true(m.heal_flash_left > 0.0, "green flash started")
	assert_eq(m.try_shrine_heal(shrine + Vector2(0, 20), _pivots(shrine)), 0, "nothing to heal at full hp")
	assert_eq(events.size(), 1, "no extra signal at full hp")


func test_heal_even_right_after_a_hit() -> void:
	# The village is a safe zone: the out-of-combat delay does not apply to the Everflame.
	var m: PlayerCombatModel = _model()
	m.receive_hit(DamageInfo.create(10))
	assert_false(m.regen.is_out_of_combat(), "in combat")
	assert_eq(m.try_shrine_heal(Vector2(10, 0), _pivots(Vector2.ZERO)), 10, "healed anyway")


func test_radius_boundary() -> void:
	var m: PlayerCombatModel = _model()
	var shrine: Vector2 = Vector2(100, 100)
	m.receive_hit(DamageInfo.create(20))
	var r: float = m.regen.shrine_radius
	assert_eq(r, 97.0, "radius from player.json")
	assert_eq(m.try_shrine_heal(shrine + Vector2(r + 1.0, 0), _pivots(shrine)), 0, "radius + 1 px: too far")
	assert_eq(m.try_shrine_heal(shrine + Vector2(69, 69), _pivots(shrine)), 0, "97.6 px diagonal: too far")
	assert_eq(m.health.hp, 80, "unchanged far away")
	assert_eq(m.try_shrine_heal(shrine + Vector2(0, -r), _pivots(shrine)), 20, "radius px north: inside (inclusive)")
	assert_eq(m.health.hp, 100, "full")


func test_far_away_no_heal_and_no_shrine_no_heal() -> void:
	var m: PlayerCombatModel = _model()
	m.receive_hit(DamageInfo.create(30))
	assert_eq(m.try_shrine_heal(Vector2(500, 500), _pivots(Vector2.ZERO)), 0, "far away")
	var none: Array[Vector2] = []
	assert_eq(m.try_shrine_heal(Vector2.ZERO, none), 0, "no shrine in the location")
	assert_eq(m.health.hp, 70, "still 70")


func test_dead_player_is_not_healed() -> void:
	var m: PlayerCombatModel = _model()
	m.receive_hit(DamageInfo.create(500))
	assert_true(m.is_dead(), "dead")
	assert_eq(m.try_shrine_heal(Vector2.ZERO, _pivots(Vector2.ZERO)), 0, "no heal when dead")
	assert_eq(m.health.hp, 0, "still 0")
	assert_true(m.is_dead(), "still dead")


func test_numeric_shrine_heal_amount() -> void:
	var r: RegenModel = RegenModel.from_config({"shrine_heal": 15, "shrine_radius": 56})
	var h: Health = Health.new(100)
	h.apply_damage(DamageInfo.create(40))
	assert_eq(r.try_shrine_heal(h, Vector2.ZERO, _pivots(Vector2.ZERO)), 15, "partial heal of 15")
	assert_eq(h.hp, 75, "75/100")


func test_hud_heal_number_is_green_with_plus() -> void:
	var hud: Hud = (load(HUD_SCENE) as PackedScene).instantiate() as Hud
	_add(hud)
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	player.input_enabled = false
	_add(player)
	hud.bind_player(player)
	player.apply_damage(DamageInfo.create(40))
	assert_eq(hud.active_damage_numbers().size(), 1, "red damage number")
	assert_eq(player.try_shrine_heal(_pivots(player.global_position)), 40, "shrine heal through the Player API")
	assert_eq(hud.get_player_bar_values(), Vector2i(100, 100), "bar back to full")
	var numbers: Array[Node] = hud.active_damage_numbers()
	assert_eq(numbers.size(), 2, "one heal number added")
	var heal_number: Node = numbers[1]
	assert_eq(str(heal_number.call("get_text")), "+40", "+40")
	assert_eq(heal_number.get("color"), CombatFx.COLOR_GREEN_LIGHT, "green")
	assert_eq(numbers[0].get("color"), CombatFx.COLOR_RED_LIGHT, "damage number stays red")


func test_regen_ticks_show_no_number() -> void:
	var hud: Hud = (load(HUD_SCENE) as PackedScene).instantiate() as Hud
	_add(hud)
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	player.input_enabled = false
	_add(player)
	hud.bind_player(player)
	player.apply_damage(DamageInfo.create(20))
	for number: Node in hud.active_damage_numbers():
		number.free()
	var healed: Array[String] = []
	player.healed.connect(func(_amount: int, source: String) -> void: healed.append(source))
	for i: int in 360 + 60:
		player.simulate_intent(CombatIntent.create(), DT)
	assert_eq(player.get_health(), 82, "regen: +2 hp after 7 s")
	assert_eq(hud.get_player_bar_values(), Vector2i(82, 100), "HP bar follows the regen")
	assert_eq(healed, ["regen", "regen"] as Array[String], "two regen events")
	assert_eq(hud.active_damage_numbers().size(), 0, "no floating number for regen ticks")


## Every walkable cell of the 1-cell ring around the S block (8 neighbours, corners included) and
## the P cell: their feet point (MapData.cell_feet) must be within shrine_radius of the real pivot.
func test_radius_covers_every_walkable_cell_around_the_s_block() -> void:
	var world: WorldData = WorldData.load_from()
	var map: MapData = world.map_for(world.respawn_location_id())
	var block: Array[Vector2i] = map.find_glyph("S")
	assert_eq(block.size(), 6, "3x2 S block")
	var lo: Vector2i = block[0]
	var hi: Vector2i = block[0]
	for c: Vector2i in block:
		lo = Vector2i(mini(lo.x, c.x), mini(lo.y, c.y))
		hi = Vector2i(maxi(hi.x, c.x), maxi(hi.y, c.y))
	assert_eq(hi - lo, Vector2i(2, 1), "3 wide, 2 high")
	# Pivot: the bottom edge of the middle bottom cell (respawn_shrine.json pivot (48, 108) is drawn there).
	var pivot: Vector2 = Vector2((lo.x + 1) * MapData.TILE_SIZE + (MapData.TILE_SIZE >> 1), (hi.y + 1) * MapData.TILE_SIZE)
	var radius: float = _model().regen.shrine_radius
	var checked: int = 0
	var worst: float = 0.0
	for y: int in range(lo.y - 1, hi.y + 2):
		for x: int in range(lo.x - 1, hi.x + 2):
			var cell: Vector2i = Vector2i(x, y)
			if block.has(cell) or not map.is_walkable(cell):
				continue
			var d: float = MapData.cell_feet(cell).distance_to(pivot)
			worst = maxf(worst, d)
			checked += 1
			assert_true(d <= radius, "ring cell %s: %.1f px <= %.0f" % [cell, d, radius])
	assert_true(checked >= 10, "most ring cells are walkable (%d)" % checked)
	assert_true(worst > 96.0, "the corner cells set the radius (worst %.1f px)" % worst)
	var p_cell: Vector2i = map.first_glyph(MapData.PLAYER_SPAWN_GLYPH)
	assert_true(MapData.cell_feet(p_cell).distance_to(pivot) <= radius, "P cell inside the radius")
	# The pivot used here is the one the game uses.
	var flow: GameFlow = GameFlow.new()
	_add(flow)
	assert_eq(flow.current_location.shrine_positions()[0], pivot, "same pivot as the placed Everflame")


func test_game_flow_heals_near_the_town_shrine() -> void:
	var flow: GameFlow = GameFlow.new()
	_add(flow)
	assert_eq(flow.current_location_id, "lantern_hollow", "in the town")
	var shrines: Array[Vector2] = flow.current_location.shrine_positions()
	assert_eq(shrines.size(), 1, "one Everflame in the town")
	var player: Player = flow.player
	player.input_enabled = false
	player.apply_damage(DamageInfo.create(50))
	await _ticks(3)
	# The P tile (~64 px from the pivot) is inside the radius: the player heals right where they stand.
	assert_true(player.global_position.distance_to(shrines[0]) <= 97.0, "P is inside the radius")
	assert_eq(player.get_health(), 100, "full heal on P")
	var texts: Array[String] = []
	for number: Node in flow.hud.call("active_damage_numbers"):
		texts.append(str(number.call("get_text")))
	assert_true(texts.has("+50"), "green +50 on the HUD (%s)" % [texts])
