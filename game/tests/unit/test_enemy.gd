extends "res://tests/framework/test_case.gd"
## Enemy AI (pure EnemyBrain) and enemy.tscn: configuration from creatures.json, windup -> attack order
## and telegraph_time, cooldown, charge + stunned, leash, death. Fixed delta, seeded RNG.

const ENEMY_SCENE: String = "res://scenes/entities/enemy.tscn"
const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const DT: float = 1.0 / 60.0
const S := EnemyBrain.State

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func _creature(id: String) -> Dictionary:
	return CreatureDb.find(id)


## Steps a brain with a static target; returns [state per tick].
func _run_brain(brain: EnemyBrain, self_pos: Vector2, target: Vector2, ticks: int, line_clear: bool = true) -> Array[int]:
	var states: Array[int] = []
	for i: int in ticks:
		brain.step(DT, self_pos, target, true, line_clear)
		states.append(brain.state)
	return states


func test_creatures_json_has_the_combat_fields() -> void:
	for id: String in ["sporeling", "crypt_sporeling", "spore_mother"]:
		var c: Dictionary = _creature(id)
		assert_false(c.is_empty(), "%s exists" % id)
		for key: String in ["hp", "damage", "move_speed", "attack_cooldown", "aggro_range", "attack_range", "attacks", "hurtbox"]:
			assert_true(c.has(key), "%s.%s" % [id, key])


func test_enemy_configure_reads_hp_and_damage_from_data() -> void:
	for id: String in ["sporeling", "crypt_sporeling"]:
		var data: Dictionary = _creature(id)
		var enemy: Enemy = _spawn_enemy(data, Vector2(200, 200))
		assert_eq(enemy.creature_id, id, "id")
		assert_eq(enemy.get_health(), int(data["hp"]), "%s hp from data" % id)
		assert_eq(enemy.get_max_health(), int(data["hp"]), "%s max hp" % id)
		assert_eq(enemy.brain.move_speed, float(data["move_speed"]), "%s speed" % id)
		assert_eq(enemy.brain.aggro_range, float(data["aggro_range"]), "%s aggro" % id)
		var shape: CircleShape2D = enemy.hurtbox.get_shape_node().shape as CircleShape2D
		assert_eq(shape.radius, float(data["hurtbox"]["size"][0]), "%s hurtbox radius" % id)
		assert_eq(enemy.collision_layer, PhysicsLayers.bit(PhysicsLayers.ENEMY), "enemy layer")
		assert_eq(enemy.hurtbox.collision_layer, PhysicsLayers.bit(PhysicsLayers.ENEMY), "hurtbox on the enemy layer")
		assert_eq(enemy.attack_hitbox.collision_layer, PhysicsLayers.bit(PhysicsLayers.ENEMY_ATTACK), "hitbox on enemy_attack")


func test_configure_before_or_after_entering_tree() -> void:
	var data: Dictionary = _creature("sporeling")
	var late: Enemy = (load(ENEMY_SCENE) as PackedScene).instantiate() as Enemy
	_add(late)
	late.configure(data)
	assert_eq(late.get_health(), 30, "configure after add_child works")
	assert_eq((late.hurtbox.get_shape_node().shape as CircleShape2D).radius, 10.0, "shapes applied")


func test_brain_windup_then_attack_with_telegraph_time() -> void:
	var data: Dictionary = _creature("sporeling")
	var brain: EnemyBrain = EnemyBrain.new()
	brain.configure(data, Vector2.ZERO, 1)
	var order: Array[int] = []
	brain.state_changed.connect(func(s: EnemyBrain.State, _p: EnemyBrain.State) -> void: order.append(s))
	var states: Array[int] = _run_brain(brain, Vector2.ZERO, Vector2(0, 24), 120)
	var windup_start: int = states.find(S.WINDUP)
	var attack_start: int = states.find(S.ATTACK)
	assert_true(windup_start >= 0, "windup happens")
	assert_true(attack_start > windup_start, "attack after windup")
	var windup_seconds: float = float(attack_start - windup_start) * DT
	assert_true(absf(windup_seconds - float(data["telegraph_time"])) < DT * 0.5,
		"windup lasts telegraph_time %s s, got %s" % [data["telegraph_time"], windup_seconds])
	assert_eq(order.slice(0, 4), [S.CHASE, S.WINDUP, S.ATTACK, S.RECOVERY] as Array[int], "chase -> windup -> attack -> recovery")
	var active: int = states.count(S.ATTACK)
	assert_eq(active, int(ceil(0.15 / DT - 0.0001)), "active for 0.15 s")


func test_brain_waits_attack_cooldown_between_attacks() -> void:
	var data: Dictionary = _creature("sporeling")
	var brain: EnemyBrain = EnemyBrain.new()
	brain.configure(data, Vector2.ZERO, 1)
	var starts: Array[int] = []
	var tick: Array[int] = [0]
	brain.attack_started.connect(func(_a: Dictionary) -> void: starts.append(tick[0]))
	for i: int in 400:
		tick[0] = i
		brain.step(DT, Vector2.ZERO, Vector2(0, 24), true)
	assert_true(starts.size() >= 2, "attacks repeatedly")
	var attack: Dictionary = data["attacks"][0]
	var cycle: float = float(attack["windup"]) + float(attack["active_time"]) + float(attack["recovery"]) + float(data["attack_cooldown"])
	var gap: float = float(starts[1] - starts[0]) * DT
	assert_true(absf(gap - cycle) <= DT * 1.5, "start-to-start = attack length + attack_cooldown (%s), got %s" % [cycle, gap])


func test_brain_patrols_chases_and_leashes() -> void:
	var data: Dictionary = _creature("sporeling")
	var brain: EnemyBrain = EnemyBrain.new()
	brain.configure(data, Vector2.ZERO, 7)
	# Target far away: idle/patrol only, never leaving patrol_radius.
	var pos: Vector2 = Vector2.ZERO
	var max_dist: float = 0.0
	for i: int in 600:
		pos += brain.step(DT, pos, Vector2(1000, 1000), true) * DT
		max_dist = maxf(max_dist, pos.length())
		assert_true(brain.state == S.IDLE or brain.state == S.PATROL, "no aggro at 1400 px")
	assert_true(max_dist <= float(data["patrol_radius"]) + 1.0, "patrol stays within patrol_radius (%s)" % max_dist)
	# Target inside aggro_range -> chase.
	brain.step(DT, pos, pos + Vector2(100, 0), true)
	assert_eq(brain.state, S.CHASE, "chases inside aggro_range")
	# Target beyond leash_range from the spawn -> return.
	brain.step(DT, Vector2(250, 0), Vector2(320, 0), true)
	assert_eq(brain.state, S.RETURN, "returns when the target is beyond leash_range")
	var v: Vector2 = brain.step(DT, Vector2(250, 0), Vector2(320, 0), true)
	assert_true(v.x < 0.0, "walks back towards the spawn")


func test_patrol_is_deterministic_with_seed() -> void:
	var data: Dictionary = _creature("sporeling")
	var paths: Array[Vector2] = []
	for run: int in 2:
		var brain: EnemyBrain = EnemyBrain.new()
		brain.configure(data, Vector2.ZERO, 42)
		var pos: Vector2 = Vector2.ZERO
		for i: int in 300:
			pos += brain.step(DT, pos, Vector2(5000, 0), true) * DT
		paths.append(pos)
	assert_eq(paths[0], paths[1], "same seed -> same patrol")


func test_crypt_sporeling_charges_and_is_stunned() -> void:
	var data: Dictionary = _creature("crypt_sporeling")
	var brain: EnemyBrain = EnemyBrain.new()
	brain.configure(data, Vector2.ZERO, 3)
	var charge: Dictionary = brain.find_pattern("charge")
	assert_false(charge.is_empty(), "has a charge")
	var pos: Vector2 = Vector2.ZERO
	var target: Vector2 = Vector2(120, 0) # aligned, inside 64..160
	var states: Array[int] = []
	var travelled: float = 0.0
	for i: int in 150:
		var v: Vector2 = brain.step(DT, pos, target, true, true)
		if brain.state == S.ATTACK:
			travelled += v.length() * DT
		pos += v * DT
		states.append(brain.state)
	var windup_ticks: int = states.count(S.WINDUP)
	assert_true(absf(windup_ticks * DT - float(charge["windup"])) <= DT, "charge windup %s s" % charge["windup"])
	assert_true(states.has(S.ATTACK), "charges")
	assert_true(absf(travelled - float(charge["charge_distance"])) <= 1.0, "charges charge_distance px, got %s" % travelled)
	assert_true(states.has(S.STUNNED), "stunned after the charge")
	var stunned_ticks: int = states.count(S.STUNNED)
	assert_true(absf(stunned_ticks * DT - float(charge["recovery"])) <= DT, "stunned for the recovery time")


func test_charge_needs_clear_line() -> void:
	var brain: EnemyBrain = EnemyBrain.new()
	brain.configure(_creature("crypt_sporeling"), Vector2.ZERO, 3)
	brain.step(DT, Vector2.ZERO, Vector2(120, 0), true, false)
	assert_eq(brain.state, S.CHASE, "no charge through a wall")
	brain.step(DT, Vector2.ZERO, Vector2(120, 0), true, true)
	assert_eq(brain.state, S.WINDUP, "charge windup with a clear line")
	assert_eq(brain.current_pattern(), "charge", "charge chosen")


func test_enemy_scene_hits_player_after_telegraph() -> void:
	var player: Player = _spawn_player(Vector2(400, 324))
	var enemy: Enemy = _spawn_enemy(_creature("sporeling"), Vector2(400, 300))
	var windup_tick: Array[int] = [-1]
	var attack_tick: Array[int] = [-1]
	enemy.state_changed.connect(func(s: String) -> void:
		if s == "windup" and windup_tick[0] < 0:
			windup_tick[0] = enemy.simulation_tick
		elif s == "attack" and attack_tick[0] < 0:
			attack_tick[0] = enemy.simulation_tick)
	await _ticks(50)
	assert_true(windup_tick[0] > 0 and attack_tick[0] > windup_tick[0], "windup then attack")
	assert_eq(attack_tick[0] - windup_tick[0], 30, "0.5 s telegraph = 30 ticks")
	assert_eq(player.get_health(), 100 - int(_creature("sporeling")["damage"]), "player took the headbutt damage")


func test_enemy_hit_flash_damage_and_death() -> void:
	var enemy: Enemy = _spawn_enemy(_creature("sporeling"), Vector2(200, 200))
	enemy.ai_enabled = false
	var died: Array[String] = []
	var damaged: Array[int] = []
	enemy.died.connect(func(id: String) -> void: died.append(id))
	enemy.damaged.connect(func(a: int) -> void: damaged.append(a))
	assert_true(enemy.apply_damage(DamageInfo.create(10, null, "player", Vector2.RIGHT, 6.0)), "hit lands")
	assert_eq(enemy.get_health(), 20, "30 - 10")
	await _ticks(1)
	var material: ShaderMaterial = (enemy.get_node("Visual/AnimatedSprite2D") as CanvasItem).material as ShaderMaterial
	assert_eq(float(material.get_shader_parameter("flash_amount")), 1.0, "white flash on hit")
	enemy.apply_damage(DamageInfo.create(25))
	assert_true(enemy.is_dead(), "dead")
	assert_eq(died, ["sporeling"] as Array[String], "died(creature_id) once")
	assert_eq(damaged, [10, 25] as Array[int], "damaged per hit")
	assert_false(enemy.hurtbox.enabled, "no more hits")
	await _ticks(60)
	assert_false(is_instance_valid(enemy), "freed after the death animation")


func test_enemy_hitbox_size_follows_data_and_facing() -> void:
	var data: Dictionary = _creature("sporeling")
	var enemy: Enemy = _spawn_enemy(data, Vector2(200, 200))
	enemy.brain.facing = Direction4.Dir.LEFT
	enemy.call("_on_attack_started", data["attacks"][0])
	var rect: RectangleShape2D = enemy.attack_hitbox.get_shape_node().shape as RectangleShape2D
	assert_eq(rect.size, Vector2(24, 32), "32x24 rotated for left")
	var center: Vector2 = enemy.attack_hitbox.get_shape_node().position
	assert_eq(center, Vector2(-10 - 12, -10), "starts at the front edge (radius 10), centred in depth")


# --- helpers ---------------------------------------------------------------

func _spawn_enemy(data: Dictionary, at: Vector2) -> Enemy:
	var enemy: Enemy = (load(ENEMY_SCENE) as PackedScene).instantiate() as Enemy
	enemy.configure(data)
	enemy.position = at
	_add(enemy)
	return enemy


func _spawn_player(at: Vector2) -> Player:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	player.position = at
	player.input_enabled = false
	_add(player)
	return player


func _add(node: Node) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(node)
	_nodes.append(node)


func _ticks(ticks: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in ticks:
		await tree.physics_frame
	await tree.process_frame
