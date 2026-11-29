extends "res://tests/framework/test_case.gd"
## Player scene combat with real physics frames: the attack hitbox only hits in the facing direction,
## the hurtbox is separate from the feet collider, dodge i-frames vs a live enemy hitbox, death signal,
## respawn, "player" group. Intent via input_enabled = false + external_* (no Input needed).

const PLAYER_SCENE: String = "res://scenes/entities/player.tscn"
const D := Direction4.Dir

var _nodes: Array[Node] = []


func after_each() -> void:
	for node: Node in _nodes:
		if is_instance_valid(node):
			if node.get_parent() != null:
				node.get_parent().remove_child(node)
			node.free()
	_nodes.clear()


func test_player_has_separate_hurtbox_and_hitbox_on_attack_layers() -> void:
	var player: Player = _spawn_player(Vector2(320, 320))
	assert_true(player.is_in_group("player"), "player group")
	assert_not_null(player.hurtbox, "hurtbox")
	assert_not_null(player.attack_hitbox, "attack hitbox")
	assert_true(player.hurtbox != player.get_node("FeetCollision"), "hurtbox is not the feet collider")
	assert_eq(player.hurtbox.collision_layer, PhysicsLayers.bit(PhysicsLayers.PLAYER), "hurtbox on the player layer")
	assert_eq(player.attack_hitbox.collision_layer, PhysicsLayers.bit(PhysicsLayers.PLAYER_ATTACK), "hitbox on player_attack")
	assert_eq(player.attack_hitbox.collision_mask, PhysicsLayers.bit(PhysicsLayers.ENEMY), "hitbox looks for enemy hurtboxes")
	assert_eq(player.get_health(), 100, "100 hp")
	assert_false(player.is_dead(), "alive")


func test_attack_only_hits_in_facing_direction() -> void:
	var player: Player = _spawn_player(Vector2(320, 320))
	player.input_enabled = false
	var body: Vector2 = player.global_position + player.combat.body_center()
	var dummies: Dictionary = {}
	var hits: Dictionary = {}
	for dir: int in Direction4.ALL:
		var dummy: Hurtbox = _dummy_hurtbox(body + Vector2(Direction4.to_vector(dir)) * 22.0)
		dummies[dir] = dummy
		hits[dir] = 0
		dummy.hit_received.connect(func(_info: DamageInfo) -> void: hits[dir] += 1)
	await _ticks(2)
	var expected: Dictionary = {D.DOWN: 0, D.LEFT: 0, D.RIGHT: 0, D.UP: 0}
	for dir: int in Direction4.ALL:
		player.model.set_facing(dir)
		player.external_attack = true
		await _ticks(1)
		player.external_attack = false
		await _ticks(25)
		expected[dir] = 1
		for other: int in Direction4.ALL:
			assert_eq(hits[other], expected[other], "after attacking %s: hits on %s" % [
				Direction4.to_name(dir), Direction4.to_name(other)])


func test_attack_damage_value_reaches_target() -> void:
	var player: Player = _spawn_player(Vector2(320, 320))
	player.input_enabled = false
	player.model.set_facing(D.RIGHT)
	var dummy: Hurtbox = _dummy_hurtbox(player.global_position + player.combat.body_center() + Vector2(22, 0))
	var amounts: Array[int] = []
	dummy.hit_received.connect(func(info: DamageInfo) -> void: amounts.append(info.amount))
	await _ticks(2)
	player.external_attack = true
	await _ticks(1)
	player.external_attack = false
	await _ticks(25)
	assert_eq(amounts, [10] as Array[int], "one hit of 10 damage")


func test_dodge_iframes_ignore_live_enemy_hitbox() -> void:
	var player: Player = _spawn_player(Vector2(320, 320))
	player.input_enabled = false
	player.external_intent = D.NONE
	player.model.set_facing(D.RIGHT)
	# A wide live enemy hitbox covering the whole dodge path.
	var hitbox: Hitbox = _enemy_hitbox(player.global_position + Vector2(20, -10), Vector2(120, 60), 8)
	player.external_dodge = true
	await _ticks(1)
	hitbox.activate()
	await _ticks(12)
	assert_eq(player.get_health(), 100, "no damage during the dodge i-frames")
	assert_eq(player.get_state_name(), "dodge", "still dodging")
	await _ticks(6)
	assert_eq(player.get_health(), 92, "hit lands right after the dodge (hitbox retries)")


func test_hurt_iframes_block_repeated_hits() -> void:
	var player: Player = _spawn_player(Vector2(320, 320))
	player.input_enabled = false
	var damaged: Array[int] = []
	player.damaged.connect(func(amount: int) -> void: damaged.append(amount))
	assert_true(player.apply_damage(DamageInfo.create(10, null, "test", Vector2.LEFT, 4.0)), "first hit")
	assert_false(player.apply_damage(DamageInfo.create(10)), "second hit inside i-frames rejected")
	await _ticks(30)
	assert_true(player.apply_damage(DamageInfo.create(10)), "hit lands after 0.4 s")
	assert_eq(damaged, [10, 10] as Array[int], "damaged signal per landed hit")
	assert_eq(player.get_health(), 80, "hp 80")


func test_zero_hp_emits_died_and_respawn_restores() -> void:
	var player: Player = _spawn_player(Vector2(320, 320))
	player.input_enabled = false
	var events: Array[String] = []
	var hp_log: Array[Vector2i] = []
	player.died.connect(func() -> void: events.append("died"))
	player.respawned.connect(func() -> void: events.append("respawned"))
	player.health_changed.connect(func(c: int, m: int) -> void: hp_log.append(Vector2i(c, m)))
	player.apply_damage(DamageInfo.create(999))
	assert_true(player.is_dead(), "is_dead")
	assert_eq(events, ["died"] as Array[String], "died emitted once")
	assert_false(player.hurtbox.enabled, "dead hurtbox ignores hits")
	player.external_intent = D.RIGHT
	var pos: Vector2 = player.global_position
	await _ticks(5)
	assert_eq(player.global_position, pos, "the dead body does not move")
	player.external_intent = D.NONE
	player.respawn(Vector2(100, 120))
	assert_false(player.is_dead(), "alive after respawn")
	assert_eq(player.get_health(), player.get_max_health(), "full hp")
	assert_eq(player.global_position, Vector2(100, 120), "moved to the respawn point")
	assert_eq(events, ["died", "respawned"] as Array[String], "respawned emitted")
	assert_eq(hp_log, [Vector2i(0, 100), Vector2i(100, 100)] as Array[Vector2i], "health_changed on death and respawn")
	assert_true(player.apply_damage(DamageInfo.create(5)), "can be hit again")


func test_slash_effect_shown_at_hitbox() -> void:
	var player: Player = _spawn_player(Vector2(320, 320))
	player.input_enabled = false
	player.model.set_facing(D.LEFT)
	player.external_attack = true
	await _ticks(1)
	player.external_attack = false
	await _ticks(7)
	var slash: SlashEffect = player.get_slash_effect()
	assert_true(slash.is_playing(), "slash visible while the hitbox is live")
	assert_eq(slash.position, player.combat.attack_hitbox_center(D.LEFT), "slash on the hitbox centre")
	assert_eq(slash.direction, D.LEFT, "slash faces left")


# --- helpers ---------------------------------------------------------------

func _spawn_player(at: Vector2) -> Player:
	var player: Player = (load(PLAYER_SCENE) as PackedScene).instantiate() as Player
	player.position = at
	_add(player)
	return player


func _dummy_hurtbox(at: Vector2) -> Hurtbox:
	var hurtbox: Hurtbox = Hurtbox.new()
	hurtbox.set_team(PhysicsLayers.ENEMY)
	hurtbox.set_circle(8.0, Vector2.ZERO)
	hurtbox.position = at
	_add(hurtbox)
	return hurtbox


func _enemy_hitbox(at: Vector2, size: Vector2, damage: int) -> Hitbox:
	var hitbox: Hitbox = Hitbox.new()
	hitbox.set_team(PhysicsLayers.ENEMY)
	hitbox.set_rect(size, Vector2.ZERO)
	hitbox.damage = damage
	hitbox.position = at
	_add(hitbox)
	return hitbox


func _add(node: Node) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	tree.root.add_child(node)
	_nodes.append(node)


func _ticks(ticks: int) -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	for i: int in ticks:
		await tree.physics_frame
	await tree.process_frame
