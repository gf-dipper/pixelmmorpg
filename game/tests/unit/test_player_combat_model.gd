extends "res://tests/framework/test_case.gd"
## PlayerCombatModel without a scene: data loading, directed attack, cooldown, movement lock,
## dodge i-frames, hurt i-frames + knockback, death and respawn. Fixed delta, deterministic.

const DT: float = 1.0 / 60.0
const D := Direction4.Dir


func _model() -> PlayerCombatModel:
	return PlayerCombatModel.from_config(JsonData.load_dict("res://data/player.json"))


func _run(model: PlayerCombatModel, intent: CombatIntent, ticks: int) -> Vector2:
	var travelled: Vector2 = Vector2.ZERO
	for i: int in ticks:
		travelled += model.step(intent, DT) * DT
	return travelled


func _idle() -> CombatIntent:
	return CombatIntent.create()


func test_values_come_from_player_json() -> void:
	var m: PlayerCombatModel = _model()
	assert_eq(m.movement.move_speed, 120.0, "move_speed kept at 120")
	assert_eq(m.health.max_hp, 100, "max_hp")
	assert_eq(m.attack_damage, 10, "attack damage")
	assert_eq(m.attack_hitbox_size, Vector2(28, 20), "hitbox 28x20")
	assert_eq(m.attack.cooldown, 0.35, "attack cooldown")
	assert_eq(m.attack.windup, 0.1, "attack windup")
	assert_eq(m.attack.active_time, 0.12, "active time")
	assert_eq(m.dodge.duration, 0.25, "dodge duration")
	assert_eq(m.dodge.speed, 160.0, "dodge speed")
	assert_eq(m.dodge.cooldown, 0.8, "dodge cooldown")
	assert_eq(m.hurt_invulnerable_time, 0.4, "hurt i-frames")
	assert_eq(m.hurt_knockback, 4.0, "hurt knockback")


func test_attack_hitbox_is_in_facing_direction() -> void:
	for dir: int in Direction4.ALL:
		var m: PlayerCombatModel = _model()
		m.movement.set_facing(dir)
		m.step(CombatIntent.create(D.NONE, true), DT)
		assert_eq(m.attack_direction, dir, "attack direction = facing %s" % Direction4.to_name(dir))
		var offset: Vector2 = m.attack_hitbox_center() - m.body_center()
		assert_true(offset.normalized().is_equal_approx(Vector2(Direction4.to_vector(dir))),
			"hitbox centre in front (%s): %s" % [Direction4.to_name(dir), offset])
		assert_eq(offset.length(), 20.0, "20 px from the body centre")


func test_attack_phases_and_hitbox_window() -> void:
	var m: PlayerCombatModel = _model()
	var changes: Array[bool] = []
	m.attack_hitbox_changed.connect(func(active: bool) -> void: changes.append(active))
	m.step(CombatIntent.create(D.NONE, true), DT)
	assert_eq(m.get_state_name(), "attack", "attacking")
	assert_false(m.attack_hitbox_active(), "windup: no hitbox yet")
	var active_ticks: int = 0
	for i: int in 30:
		m.step(_idle(), DT)
		if m.attack_hitbox_active():
			active_ticks += 1
	assert_eq(active_ticks, 8, "hitbox live for ceil(0.12 s) on 60 Hz (8 ticks)")
	assert_eq(changes, [true, false] as Array[bool], "hitbox on once, off once")


func test_no_new_attack_during_cooldown() -> void:
	var m: PlayerCombatModel = _model()
	var starts: Array[int] = [0]
	m.attack_started.connect(func(_d: Direction4.Dir) -> void: starts[0] += 1)
	var hold: CombatIntent = CombatIntent.create(D.NONE, true)
	# Holding attack for exactly the cooldown (0.35 s = 21 ticks) yields one attack only.
	for i: int in 21:
		m.step(hold, DT)
	assert_eq(starts[0], 1, "one attack during the cooldown")
	assert_true(absf(m.cooldown_remaining() - DT) < 0.0001, "one tick of cooldown left (the start tick does not advance)")
	m.step(hold, DT)
	assert_eq(starts[0], 2, "the next attack starts right after the cooldown")


func test_movement_locked_during_attack() -> void:
	var m: PlayerCombatModel = _model()
	m.movement.set_facing(D.RIGHT)
	m.step(CombatIntent.create(D.NONE, true), DT)
	var moved: Vector2 = _run(m, CombatIntent.create(D.UP), 10)
	assert_eq(moved, Vector2.ZERO, "no movement in windup/active/recovery")
	assert_eq(m.movement.facing, D.RIGHT, "facing locked during the attack")
	moved = _run(m, CombatIntent.create(D.UP), 20)
	assert_true(moved.y < 0.0, "moves again after the attack")


func test_attack_turns_to_pressed_direction_first() -> void:
	var m: PlayerCombatModel = _model()
	m.movement.set_facing(D.DOWN)
	m.step(CombatIntent.create(D.LEFT, true), DT)
	assert_eq(m.attack_direction, D.LEFT, "attack goes where the player presses")


func test_dodge_gives_iframes_and_moves() -> void:
	var m: PlayerCombatModel = _model()
	m.step(CombatIntent.create(D.RIGHT, false, true), DT)
	assert_eq(m.get_state_name(), "dodge", "dodging")
	assert_true(m.is_invulnerable(), "i-frames during the dodge")
	var hits: int = 0
	var travelled: Vector2 = Vector2(160.0 * DT, 0.0)
	for i: int in 14:
		if m.receive_hit(DamageInfo.create(10, null, "test")):
			hits += 1
		travelled += m.step(_idle(), DT) * DT
	assert_eq(hits, 0, "no damage during the dodge")
	assert_eq(m.health.hp, 100, "hp untouched")
	assert_true(travelled.is_equal_approx(Vector2(40, 0)), "dodge travels 40 px, got %s" % travelled)
	m.step(_idle(), DT)
	assert_false(m.is_invulnerable(), "i-frames end with the dodge")
	assert_true(m.receive_hit(DamageInfo.create(10)), "vulnerable again")


func test_dodge_uses_facing_without_move_input_and_has_cooldown() -> void:
	var m: PlayerCombatModel = _model()
	m.movement.set_facing(D.UP)
	var starts: Array[int] = [0]
	m.dodge_started.connect(func(_d: Direction4.Dir) -> void: starts[0] += 1)
	m.step(CombatIntent.create(D.NONE, false, true), DT)
	assert_eq(m.dodge.direction, D.UP, "dodge in the facing direction")
	for i: int in 30:
		m.step(CombatIntent.create(D.NONE, false, true), DT)
	assert_eq(starts[0], 1, "no second dodge within 0.8 s")


func test_hurt_iframes_knockback_and_flash() -> void:
	var m: PlayerCombatModel = _model()
	assert_true(m.receive_hit(DamageInfo.create(8, null, "test", Vector2.RIGHT, 0.0)), "first hit lands")
	assert_eq(m.health.hp, 92, "hp 92")
	assert_true(m.is_invulnerable(), "hurt i-frames")
	assert_true(m.flash_left > 0.0, "white flash")
	assert_false(m.receive_hit(DamageInfo.create(8)), "second hit rejected")
	var pushed: Vector2 = _run(m, _idle(), 9)
	assert_true(pushed.is_equal_approx(Vector2(4, 0)), "4 px knockback away from the attacker, got %s" % pushed)
	_run(m, _idle(), 15)
	assert_false(m.is_invulnerable(), "i-frames over after 0.4 s")
	assert_true(m.receive_hit(DamageInfo.create(8)), "hit lands again")


func test_zero_hp_dies_and_respawn_restores() -> void:
	var m: PlayerCombatModel = _model()
	var died: Array[int] = [0]
	m.died.connect(func() -> void: died[0] += 1)
	m.receive_hit(DamageInfo.create(150))
	assert_true(m.is_dead(), "dead at 0 hp")
	assert_eq(died[0], 1, "died once")
	assert_eq(m.get_state_name(), "dead", "dead state")
	assert_eq(_run(m, CombatIntent.create(D.RIGHT, true, true), 10), Vector2.ZERO, "no action while dead")
	m.respawn()
	assert_false(m.is_dead(), "alive after respawn")
	assert_eq(m.health.hp, 100, "full hp")
	assert_false(m.is_invulnerable(), "no leftover i-frames")
	assert_true(_run(m, CombatIntent.create(D.RIGHT), 5).x > 0.0, "moves after respawn")
