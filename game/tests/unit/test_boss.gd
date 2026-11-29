extends "res://tests/framework/test_case.gd"
## Spore Mother: pattern choice by distance, slam hitbox radius = data = telegraph ring, slam damage,
## volley fan (3 orbs, spread_deg), projectiles vanish on the world layer, dormant until activate(),
## health_changed / died. Fixed delta, no randomness.

const BOSS_SCENE: String = "res://scenes/entities/boss_spore_mother.tscn"
const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const DT: float = 1.0 / 60.0
const S := BossBrain.State

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _data() -> Dictionary:
	return CreatureDb.find("spore_mother")


func _attack(pattern: String) -> Dictionary:
	for attack: Dictionary in _data()["attacks"]:
		if attack["pattern"] == pattern:
			return attack
	return {}


func test_pattern_choice_by_distance() -> void:
	var brain: BossBrain = BossBrain.new()
	brain.configure(_data())
	var slam_max: float = float(_attack("slam_aoe")["use_when_distance"][1])
	assert_eq(slam_max, 96.0, "data: slam up to 96 px")
	for d: float in [0.0, 40.0, 95.0, 96.0]:
		assert_eq(brain.choose_pattern(d), "slam_aoe", "slam at %s px" % d)
	for d: float in [96.5, 150.0, 320.0, 500.0]:
		assert_eq(brain.choose_pattern(d), "projectile", "volley at %s px" % d)


func test_brain_dormant_until_activated_then_attacks() -> void:
	var brain: BossBrain = BossBrain.new()
	brain.configure(_data())
	for i: int in 120:
		brain.step(DT, Vector2.ZERO, Vector2(0, 50), true)
	assert_eq(brain.state, S.DORMANT, "dormant without activate()")
	brain.activate()
	var states: Array[int] = []
	for i: int in 200:
		brain.step(DT, Vector2.ZERO, Vector2(0, 50), true)
		states.append(brain.state)
	var windup: int = states.find(S.WINDUP)
	var attack: int = states.find(S.ATTACK)
	assert_true(windup >= 0 and attack > windup, "windup then attack")
	assert_true(absf((attack - windup) * DT - float(_attack("slam_aoe")["windup"])) <= DT * 0.5, "slam telegraph = windup")


func test_slam_hitbox_radius_equals_data_and_ring() -> void:
	var boss: BossSporeMother = _spawn_boss(Vector2(300, 300))
	var radius: float = float(_attack("slam_aoe")["hitbox"]["size"][0])
	var shape_node: CollisionShape2D = boss.slam_hitbox.get_shape_node()
	var circle: CircleShape2D = shape_node.shape as CircleShape2D
	assert_not_null(circle, "slam hitbox is a circle")
	assert_eq(circle.radius, radius, "hitbox radius = data (%s)" % radius)
	var ring: SlamTelegraph = boss.get_slam_telegraph()
	assert_eq(ring.radius, circle.radius, "telegraph ring radius = hitbox radius")
	assert_eq(ring.global_position.round(), boss.slam_hitbox.get_global_center().round(), "ring centred on the hitbox")
	assert_eq(boss.slam_hitbox.collision_layer, PhysicsLayers.bit(PhysicsLayers.ENEMY_ATTACK), "enemy_attack layer")


func test_slam_ring_fills_and_hits_player_inside() -> void:
	var boss: BossSporeMother = _spawn_boss(Vector2(300, 300))
	var player: Player = _spawn_player(Vector2(300, 350))
	await _ticks(1)
	boss.activate()
	boss.brain.cooldown_left = 0.0
	await _ticks(2)
	assert_eq(boss.get_state_name(), "windup", "slam windup")
	assert_eq(boss.brain.current_pattern(), "slam_aoe", "slam chosen at 50 px")
	var ring: SlamTelegraph = boss.get_slam_telegraph()
	assert_true(ring.visible, "ring visible during the windup")
	await _ticks(30)
	assert_true(ring.progress > 0.4 and ring.progress < 0.6, "ring half filled at half windup (%s)" % ring.progress)
	assert_eq(player.get_health(), 100, "no damage before the slam")
	await _ticks(36)
	assert_eq(player.get_health(), 100 - int(_attack("slam_aoe")["damage"]), "slam damage inside the ring")


func test_volley_fires_three_orbs_in_a_fan() -> void:
	var boss: BossSporeMother = _spawn_boss(Vector2(300, 300))
	var holder: Node2D = Node2D.new()
	_add(holder)
	boss.projectile_parent = holder
	boss.set_spawn(boss.global_position)
	boss.brain.aim_position = boss.global_position + Vector2(200, 0)
	boss.call("_fire_volley", _attack("projectile"))
	assert_eq(boss.projectiles_fired, 3, "3 projectiles")
	var angles: Array[float] = []
	for child: Node in holder.get_children():
		var p: Projectile = child as Projectile
		angles.append(rad_to_deg(p.direction.angle()))
		assert_eq(p.damage, 12, "projectile damage from data")
		assert_eq(p.radius, 6.0, "projectile radius from data")
	angles.sort()
	assert_true(absf(angles[0] + 15.0) < 0.01 and absf(angles[1]) < 0.01 and absf(angles[2] - 15.0) < 0.01,
		"30 degree fan centred on the aim: %s" % [angles])


func test_projectile_disappears_at_wall() -> void:
	var wall: StaticBody2D = _wall(Rect2(100, 0, 16, 200))
	assert_not_null(wall, "wall")
	var holder: Node2D = Node2D.new()
	_add(holder)
	var projectile: Projectile = Projectile.new()
	projectile.setup(Vector2(40, 100), Vector2.RIGHT, _attack("projectile"))
	holder.add_child(projectile)
	projectile.global_position = Vector2(40, 100)
	var reasons: Array[String] = []
	var travelled: Array[float] = [0.0]
	projectile.finished.connect(func(reason: String) -> void:
		reasons.append(reason)
		travelled[0] = projectile.travelled)
	await _ticks(60)
	assert_eq(reasons, ["wall"] as Array[String], "finished on the wall")
	assert_true(travelled[0] < 60.0, "stopped at the wall (%s px), far before its range" % travelled[0])
	assert_false(is_instance_valid(projectile), "projectile freed")


func test_projectile_expires_at_range_and_hits_player_once() -> void:
	var holder: Node2D = Node2D.new()
	_add(holder)
	var projectile: Projectile = Projectile.new()
	projectile.setup(Vector2.ZERO, Vector2.RIGHT, _attack("projectile"))
	var steps: int = 0
	while not projectile.is_finished and steps < 1000:
		projectile.step(DT)
		steps += 1
	assert_eq(projectile.finish_reason, "range", "expires at range")
	assert_true(absf(projectile.travelled - 288.0) <= 2.0 + 0.001, "288 px range")
	projectile.free()
	var player: Player = _spawn_player(Vector2(400, 200))
	var orb: Projectile = Projectile.new()
	orb.setup(Vector2.ZERO, Vector2.DOWN, _attack("projectile"))
	holder.add_child(orb)
	orb.global_position = Vector2(400, 150)
	await _ticks(40)
	assert_eq(player.get_health(), 88, "one orb hit = 12 damage")
	assert_false(is_instance_valid(orb), "orb gone after the hit")


func test_boss_health_signals_and_death() -> void:
	var boss: BossSporeMother = _spawn_boss(Vector2(300, 300))
	var hp: Array[Vector2i] = []
	var died: Array[String] = []
	boss.health_changed.connect(func(c: int, m: int) -> void: hp.append(Vector2i(c, m)))
	boss.died.connect(func(id: String) -> void: died.append(id))
	assert_eq(boss.get_max_health(), int(_data()["hp"]), "hp from data")
	boss.apply_damage(DamageInfo.create(50))
	assert_true(boss.is_active(), "a hit wakes the dormant boss")
	var max_hp: int = int(_data()["hp"])
	assert_eq(hp, [Vector2i(max_hp - 50, max_hp)] as Array[Vector2i], "health_changed")
	boss.apply_damage(DamageInfo.create(1000))
	assert_true(boss.is_dead(), "dead")
	assert_eq(died, ["spore_mother"] as Array[String], "died(creature_id) once")


# --- helpers ---------------------------------------------------------------

func _spawn_boss(at: Vector2) -> BossSporeMother:
	var boss: BossSporeMother = (load(BOSS_SCENE) as PackedScene).instantiate() as BossSporeMother
	boss.configure(_data())
	boss.position = at
	_add(boss)
	return boss


func _spawn_player(at: Vector2) -> Player:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	player.position = at
	player.input_enabled = false
	_add(player)
	return player


func _wall(rect: Rect2) -> StaticBody2D:
	var body: StaticBody2D = StaticBody2D.new()
	body.collision_layer = PhysicsLayers.bit(PhysicsLayers.WORLD)
	body.collision_mask = 0
	body.position = rect.position + rect.size / 2.0
	var shape: CollisionShape2D = CollisionShape2D.new()
	var box: RectangleShape2D = RectangleShape2D.new()
	box.size = rect.size
	shape.shape = box
	body.add_child(shape)
	_add(body)
	return body


func _add(node: Node) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(node)
	_nodes.append(node)


func _ticks(ticks: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in ticks:
		await tree.physics_frame
	await tree.process_frame
