extends "res://tests/framework/test_case.gd"
## Pure combat building blocks (no scene): AttackTimeline, Health, DodgeModel, DamageInfo, CombatGeometry.
## Fixed delta, no randomness.

const DT: float = 1.0 / 60.0
const D := Direction4.Dir


func _ticks_until(timeline: AttackTimeline, phase: AttackTimeline.Phase, limit: int = 600) -> int:
	for i: int in limit:
		if timeline.phase == phase:
			return i
		timeline.step(DT)
	return -1


func test_timeline_phase_order_and_exact_lengths() -> void:
	var t: AttackTimeline = AttackTimeline.create(0.1, 0.12, 0.08, 0.35)
	var phases: Array[int] = []
	t.phase_changed.connect(func(p: AttackTimeline.Phase) -> void: phases.append(p))
	assert_true(t.start(), "starts when idle")
	assert_eq(t.phase, AttackTimeline.Phase.WINDUP, "windup first")
	assert_eq(_ticks_until(t, AttackTimeline.Phase.ACTIVE), 6, "0.1 s windup = 6 ticks")
	assert_eq(_ticks_until(t, AttackTimeline.Phase.RECOVERY), 8, "0.12 s active ends on tick ceil(13.2) = 14")
	assert_eq(_ticks_until(t, AttackTimeline.Phase.COOLDOWN), 4, "recovery ends exactly at 0.30 s = tick 18 (leftover carried)")
	assert_eq(_ticks_until(t, AttackTimeline.Phase.IDLE), 3, "remaining 0.05 s cooldown = 3 ticks")
	assert_eq(phases, [AttackTimeline.Phase.WINDUP, AttackTimeline.Phase.ACTIVE, AttackTimeline.Phase.RECOVERY,
		AttackTimeline.Phase.COOLDOWN, AttackTimeline.Phase.IDLE] as Array[int], "phase order")


func test_timeline_cannot_restart_until_cooldown_over() -> void:
	var t: AttackTimeline = AttackTimeline.create(0.1, 0.1, 0.1, 0.5)
	t.start()
	var ticks: int = 0
	while not t.can_start() and ticks < 100:
		assert_false(t.start(), "no restart while busy/cooling down (tick %d)" % ticks)
		t.step(DT)
		ticks += 1
	assert_eq(ticks, 30, "start-to-start cooldown 0.5 s = 30 ticks")
	assert_true(t.start(), "restart allowed after the cooldown")


func test_timeline_cooldown_remaining_counts_down() -> void:
	var t: AttackTimeline = AttackTimeline.create(0.1, 0.1, 0.1, 0.5)
	assert_eq(t.cooldown_remaining(), 0.0, "idle: 0")
	t.start()
	assert_true(absf(t.cooldown_remaining() - 0.5) < 0.0001, "full cooldown right after start")
	for i: int in 12:
		t.step(DT)
	assert_true(absf(t.cooldown_remaining() - 0.3) < 0.0001, "0.3 s left after 0.2 s, got %s" % t.cooldown_remaining())


func test_timeline_signals_activate_once() -> void:
	var t: AttackTimeline = AttackTimeline.create(0.05, 0.05, 0.05, 0.0)
	var on: Array[int] = [0, 0]
	t.activated.connect(func() -> void: on[0] += 1)
	t.deactivated.connect(func() -> void: on[1] += 1)
	t.start()
	for i: int in 30:
		t.step(DT)
	assert_eq(on, [1, 1], "activated and deactivated exactly once")
	assert_true(t.can_start(), "idle again")


func test_health_damage_invulnerability_and_death() -> void:
	var h: Health = Health.new(30)
	var died: Array[int] = [0]
	h.died.connect(func() -> void: died[0] += 1)
	assert_true(h.apply_damage(DamageInfo.create(10)), "hit lands")
	assert_eq(h.hp, 20, "hp reduced")
	h.grant_invulnerability(0.2)
	assert_false(h.apply_damage(DamageInfo.create(10)), "rejected while invulnerable")
	assert_eq(h.hp, 20, "hp unchanged")
	for i: int in 12:
		h.step(DT)
	assert_false(h.is_invulnerable(), "invulnerability expired after 0.2 s")
	assert_true(h.apply_damage(DamageInfo.create(50)), "overkill lands")
	assert_eq(h.hp, 0, "hp clamped to 0")
	assert_true(h.is_dead(), "dead")
	assert_false(h.apply_damage(DamageInfo.create(1)), "no damage when dead")
	assert_eq(died[0], 1, "died emitted once")
	h.reset()
	assert_eq(h.hp, 30, "reset to full")
	assert_false(h.is_dead(), "alive after reset")


func test_dodge_moves_speed_times_duration_and_has_cooldown() -> void:
	var dodge: DodgeModel = DodgeModel.from_config({"duration": 0.25, "speed": 160, "cooldown": 0.8})
	assert_true(dodge.start(D.LEFT), "dodge starts")
	var travelled: Vector2 = Vector2.ZERO
	var ticks: int = 0
	while dodge.is_dodging() and ticks < 100:
		travelled += dodge.step(DT) * DT
		ticks += 1
	assert_eq(ticks, 15, "0.25 s = 15 ticks")
	assert_true(travelled.is_equal_approx(Vector2(-40, 0)), "40 px to the left, got %s" % travelled)
	assert_false(dodge.start(D.LEFT), "on cooldown")
	for i: int in 33:
		dodge.step(DT)
	assert_true(dodge.can_start(), "ready after 0.8 s start-to-start")


func test_damage_info_normalises_direction() -> void:
	var info: DamageInfo = DamageInfo.create(-5, null, "x", Vector2(3, 4), -2.0)
	assert_eq(info.amount, 0, "negative amount clamped")
	assert_true(info.direction.is_equal_approx(Vector2(0.6, 0.8)), "unit direction")
	assert_eq(info.knockback, 0.0, "negative knockback clamped")


func test_geometry_rotation_and_front_placement() -> void:
	assert_eq(CombatGeometry.rotated_size(Vector2(32, 24), D.DOWN), Vector2(32, 24), "down keeps size")
	assert_eq(CombatGeometry.rotated_size(Vector2(32, 24), D.LEFT), Vector2(24, 32), "left swaps")
	var c: Vector2 = CombatGeometry.front_rect_center(Vector2(0, -10), D.RIGHT, 10.0, Vector2(32, 24))
	assert_eq(c, Vector2(22, -10), "rect starts at the front edge")
	assert_eq(CombatGeometry.direction_towards(Vector2.ZERO, Vector2(5, -9)), D.UP, "dominant axis")
	assert_eq(CombatGeometry.direction_towards(Vector2.ZERO, Vector2(-9, 5)), D.LEFT, "dominant axis x")
