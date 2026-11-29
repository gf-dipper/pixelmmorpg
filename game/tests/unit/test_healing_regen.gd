extends "res://tests/framework/test_case.gd"
## D-021 out-of-combat regeneration (RegenModel + PlayerCombatModel, no scene): starts only after the
## delay, a hit taken or an attack started resets it, never above max, no regen while dead, no regen
## during a boss fight (continuous attacks / hits), whole-hp accumulator, deterministic.

const DT: float = 1.0 / 60.0
const D := Direction4.Dir


func _config() -> Dictionary:
	return JsonData.load_dict("res://data/player.json")


func _model() -> PlayerCombatModel:
	return PlayerCombatModel.from_config(_config())


func _idle() -> CombatIntent:
	return CombatIntent.create()


func _run(model: PlayerCombatModel, intent: CombatIntent, ticks: int) -> void:
	for i: int in ticks:
		model.step(intent, DT)


## Damages the model and waits out the hurt stagger + i-frames (still inside the regen delay).
func _hit(model: PlayerCombatModel, amount: int) -> void:
	assert_true(model.receive_hit(DamageInfo.create(amount)), "hit of %d landed" % amount)


func test_values_come_from_player_json() -> void:
	var heal: Dictionary = _config().get("heal", {})
	assert_eq(float(heal.get("out_of_combat_delay", -1.0)), 6.0, "player.json heal.out_of_combat_delay")
	assert_eq(float(heal.get("regen_per_second", -1.0)), 2.0, "player.json heal.regen_per_second")
	assert_eq(int(heal.get("shrine_radius", -1)), 97, "player.json heal.shrine_radius")
	assert_eq(str(heal.get("shrine_heal", "")), "full", "player.json heal.shrine_heal")
	var m: PlayerCombatModel = _model()
	assert_eq(m.regen.out_of_combat_delay, 6.0, "delay loaded")
	assert_eq(m.regen.regen_per_second, 2.0, "regen loaded")
	assert_eq(m.regen.shrine_radius, 97.0, "radius loaded")
	assert_true(m.regen.shrine_heal_full, "full heal")


func test_from_config_defaults_and_numeric_shrine_heal() -> void:
	var defaults: RegenModel = RegenModel.from_config({})
	assert_eq(defaults.out_of_combat_delay, 6.0, "default delay")
	assert_eq(defaults.regen_per_second, 2.0, "default regen")
	assert_true(defaults.shrine_heal_full, "default full heal")
	var partial: RegenModel = RegenModel.from_config({"shrine_heal": 25})
	assert_false(partial.shrine_heal_full, "numeric shrine heal")
	assert_eq(partial.shrine_heal_amount, 25, "25 hp")


func test_regen_starts_only_after_the_delay() -> void:
	var m: PlayerCombatModel = _model()
	_hit(m, 30)
	assert_eq(m.health.hp, 70, "70/100 after the hit")
	# 6.0 s = 360 ticks of calm; then 2 hp/s = 1 hp every 30 ticks.
	_run(m, _idle(), 360)
	assert_eq(m.health.hp, 70, "no regen during the 6 s delay")
	assert_true(m.regen.is_out_of_combat(), "out of combat after 6 s")
	_run(m, _idle(), 29)
	assert_eq(m.health.hp, 70, "still 70 just before the first whole hp")
	_run(m, _idle(), 1)
	assert_eq(m.health.hp, 71, "first hp after 6.5 s")
	_run(m, _idle(), 60)
	assert_eq(m.health.hp, 73, "2 hp per second")


func test_regen_signal_and_health_changed_only_on_whole_hp() -> void:
	var m: PlayerCombatModel = _model()
	_hit(m, 10)
	var healed: Array[int] = []
	var sources: Array[String] = []
	var changes: Array[int] = []
	m.healed.connect(func(amount: int, source: String) -> void:
		healed.append(amount)
		sources.append(source))
	m.health_changed.connect(func(current: int, _maximum: int) -> void: changes.append(current))
	_run(m, _idle(), 360 + 90)
	assert_eq(healed, [1, 1, 1] as Array[int], "three 1-hp regen ticks in 1.5 s")
	assert_eq(sources, ["regen", "regen", "regen"] as Array[String], "source = regen")
	assert_eq(changes, [91, 92, 93] as Array[int], "health_changed once per whole hp (HUD bar)")


func test_hit_resets_the_timer() -> void:
	var m: PlayerCombatModel = _model()
	_hit(m, 30)
	_run(m, _idle(), 300) # 5 s calm
	_hit(m, 10)
	assert_eq(m.regen.calm_time, 0.0, "hit resets the calm timer")
	_run(m, _idle(), 359)
	assert_eq(m.health.hp, 60, "no regen 6 s after the second hit")
	_run(m, _idle(), 1 + 30)
	assert_eq(m.health.hp, 61, "regen resumes after the full delay")


func test_attack_resets_the_timer_and_accumulator() -> void:
	var m: PlayerCombatModel = _model()
	_hit(m, 30)
	_run(m, _idle(), 360 + 45) # regen running, 1 hp healed + half an hp accumulated
	assert_eq(m.health.hp, 71, "regen running")
	assert_true(m.regen.accumulator > 0.4, "half an hp accumulated")
	m.step(CombatIntent.create(D.NONE, true), DT)
	assert_eq(m.get_state_name(), "attack", "attack started")
	assert_eq(m.regen.calm_time, 0.0, "attack resets the calm timer")
	assert_eq(m.regen.accumulator, 0.0, "attack drops the fractional hp")
	_run(m, _idle(), 359)
	assert_eq(m.health.hp, 71, "no regen for 6 s after the attack")
	_run(m, _idle(), 31)
	assert_eq(m.health.hp, 72, "regen after the delay")


func test_rejected_attack_or_hit_does_not_reset() -> void:
	var m: PlayerCombatModel = _model()
	_hit(m, 30)
	_run(m, _idle(), 360)
	# I-frames are long gone; a permanent invulnerability makes the next hit miss.
	m.health.invulnerable = true
	assert_false(m.receive_hit(DamageInfo.create(10)), "hit rejected")
	m.health.invulnerable = false
	assert_true(m.regen.is_out_of_combat(), "a rejected hit does not count as combat")
	# Dodging is not an attack: it does not reset the timer either.
	m.step(CombatIntent.create(D.LEFT, false, true), DT)
	assert_eq(m.get_state_name(), "dodge", "dodging")
	assert_true(m.regen.is_out_of_combat(), "dodge does not reset the timer")


func test_never_above_max() -> void:
	var m: PlayerCombatModel = _model()
	_hit(m, 3)
	_run(m, _idle(), 360 + 30 * 20)
	assert_eq(m.health.hp, 100, "capped at max_hp")
	assert_eq(m.regen.accumulator, 0.0, "no hp banked at full health")
	var r: RegenModel = RegenModel.from_config({"out_of_combat_delay": 0.0, "regen_per_second": 1000.0})
	var h: Health = Health.new(100)
	h.apply_damage(DamageInfo.create(5))
	assert_eq(r.step(h, DT), 5, "a big regen tick only heals up to the max")
	assert_eq(h.hp, 100, "100/100")


func test_dead_player_does_not_regenerate() -> void:
	var m: PlayerCombatModel = _model()
	_hit(m, 200)
	assert_true(m.is_dead(), "dead")
	var healed: Array[int] = []
	m.healed.connect(func(amount: int, _source: String) -> void: healed.append(amount))
	_run(m, _idle(), 60 * 20)
	assert_eq(m.health.hp, 0, "still 0 hp after 20 s")
	assert_true(m.is_dead(), "still dead")
	assert_eq(healed.size(), 0, "no heal signal")
	m.respawn()
	assert_eq(m.health.hp, 100, "respawn = full hp (D-014)")
	assert_eq(m.regen.calm_time, 0.0, "respawn clears the timer")


func test_no_regen_during_a_boss_fight() -> void:
	# The Spore Mother hits every few seconds while the player keeps attacking: never 6 s of calm.
	var boss: Dictionary = CreatureDb.find("spore_mother")
	var boss_damage: int = int(boss.get("damage", 10)) if not boss.is_empty() else 10
	var m: PlayerCombatModel = _model()
	m.health.reset(1000) # survive the whole simulated fight
	var healed: Array[int] = []
	m.healed.connect(func(amount: int, _source: String) -> void: healed.append(amount))
	var attack: CombatIntent = CombatIntent.create(D.NONE, true)
	var hp_before: int = m.health.hp
	for tick: int in 60 * 90: # 90 s
		if tick % 240 == 120: # a landed boss hit every 4 s
			m.receive_hit(DamageInfo.create(boss_damage))
		m.step(attack, DT)
		assert_true(m.health.hp <= hp_before, "hp never rises during the fight (tick %d)" % tick)
		hp_before = m.health.hp
		if not healed.is_empty():
			break
	assert_eq(healed.size(), 0, "no regen during 90 s of fighting")


func test_boss_fight_dodging_but_attacking_has_no_regen() -> void:
	# No hit for 30 s (all dodged) but the player keeps swinging: attacking alone keeps them in combat.
	var m: PlayerCombatModel = _model()
	_hit(m, 40)
	var attack: CombatIntent = CombatIntent.create(D.NONE, true)
	_run(m, attack, 60 * 30)
	assert_eq(m.health.hp, 60, "no regen while attacking")


func test_regen_is_deterministic() -> void:
	var a: Array[int] = _trace()
	var b: Array[int] = _trace()
	assert_eq(a, b, "same input sequence -> same hp trace")
	assert_eq(a[a.size() - 1], _trace()[a.size() - 1], "same final hp")
	# 1200-tick scripted run: hit before tick 0 (-30), attack on tick 120, then calm. The delay ends on
	# tick 480, ticks 481..1199 accumulate (719 ticks / 30 per hp) -> 23 hp -> 93.
	assert_eq(a[a.size() - 1], 93, "final hp of the scripted run")


func _trace() -> Array[int]:
	var m: PlayerCombatModel = _model()
	var out: Array[int] = []
	m.receive_hit(DamageInfo.create(30))
	for tick: int in 60 * 20:
		var attack: bool = tick == 120
		m.step(CombatIntent.create(D.NONE, attack), DT)
		out.append(m.health.hp)
	return out


# --- "in combat" also while creatures engage the player (D-021 (b), (c)) ------------------------

func test_engaged_flag_blocks_regen_while_only_dodging() -> void:
	# Boss fight where the player only dodges (no hit taken, no attack started): the active boss keeps
	# the player in combat (engaged), so there is no regen however long it lasts.
	var m: PlayerCombatModel = _model()
	_hit(m, 40)
	var dodge_left: CombatIntent = CombatIntent.create(D.LEFT, false, true)
	var dodge_right: CombatIntent = CombatIntent.create(D.RIGHT, false, true)
	for tick: int in 60 * 30:
		m.engaged = true
		var intent: CombatIntent = _idle()
		if tick % 60 == 0:
			intent = dodge_left if (tick / 60) % 2 == 0 else dodge_right
		m.step(intent, DT)
		assert_eq(m.regen.calm_time, 0.0, "engaged: timer stays at 0 (tick %d)" % tick)
	assert_eq(m.health.hp, 60, "no regen during 30 s of dodging an active boss")
	# The boss dies (engaged false): regen after the normal delay.
	m.engaged = false
	_run(m, _idle(), 360 + 29)
	assert_eq(m.health.hp, 60, "nothing in the first 6.5 s - 1 tick")
	_run(m, _idle(), 1)
	assert_eq(m.health.hp, 61, "first hp 6.5 s after the fight ended")


func test_engaging_states() -> void:
	for state: String in ["chase", "windup", "attack", "recovery", "stunned"]:
		assert_true(RegenModel.is_engaging_state(state), "%s engages" % state)
	for state: String in ["idle", "patrol", "return", "dead", ""]:
		assert_false(RegenModel.is_engaging_state(state), "%s does not engage" % state)


func test_regen_starts_6_s_after_the_enemy_leashes() -> void:
	# Pure EnemyBrain (sporeling from creatures.json) chases the player, then the player runs beyond
	# the leash range: the creature returns (gives up) and 6 s later the regeneration starts.
	var creature: Dictionary = CreatureDb.find("sporeling")
	assert_false(creature.is_empty(), "sporeling exists")
	var brain: EnemyBrain = EnemyBrain.new()
	brain.configure(creature, Vector2.ZERO, 1)
	var enemy_pos: Vector2 = Vector2.ZERO
	var m: PlayerCombatModel = _model()
	_hit(m, 30)
	var near: Vector2 = Vector2(brain.aggro_range * 0.75, 0)
	var far: Vector2 = Vector2(brain.leash_range + 200.0, 0)
	var last_engaged: int = -1
	var first_heal: int = -1
	var saw_return: bool = false
	for tick: int in 60 * 20:
		var target: Vector2 = near if tick < 60 else far # 1 s in aggro range, then out of the leash
		enemy_pos += brain.step(DT, enemy_pos, target, true) * DT
		var state: String = brain.get_state_name()
		saw_return = saw_return or state == "return"
		m.engaged = RegenModel.is_engaging_state(state)
		if m.engaged:
			last_engaged = tick
		var before: int = m.health.hp
		m.step(_idle(), DT)
		if m.health.hp > before and first_heal < 0:
			first_heal = tick
	assert_true(last_engaged >= 59, "the creature engaged while the player was near (last tick %d)" % last_engaged)
	assert_true(saw_return, "the creature leashed (return)")
	assert_eq(first_heal - last_engaged, 390, "first hp 6.5 s (360 + 30 ticks) after the creature gave up")


func test_player_node_engaged_by_active_boss_and_chasing_enemy() -> void:
	var tree: SceneTree = Engine.get_main_loop() as SceneTree
	var player: Player = (load("res://scenes/entities/player.tscn") as PackedScene).instantiate() as Player
	player.input_enabled = false
	tree.root.add_child(player)
	var boss: BossSporeMother = (load("res://scenes/entities/boss_spore_mother.tscn") as PackedScene).instantiate() as BossSporeMother
	boss.position = Vector2(2000, 2000)
	tree.root.add_child(boss)
	boss.set_physics_process(false) # frozen: it never attacks, the player only dodges
	var enemy: Enemy = (load("res://scenes/entities/enemy.tscn") as PackedScene).instantiate() as Enemy
	enemy.configure(CreatureDb.find("sporeling"))
	enemy.position = Vector2(-2000, -2000)
	tree.root.add_child(enemy)
	enemy.set_physics_process(false)

	assert_false(player.is_engaged_by_creatures(), "dormant boss + idle enemy: not in combat")
	player.apply_damage(DamageInfo.create(30))
	boss.activate()
	assert_true(player.is_engaged_by_creatures(), "active, living boss: in combat")
	for tick: int in 60 * 10:
		player.external_dodge = tick % 60 == 0
		player.simulate_intent(player.read_combat_intent(), DT)
	assert_eq(player.get_health(), 70, "dodging an active boss for 10 s: no regen")
	boss.apply_damage(DamageInfo.create(1000000))
	assert_true(boss.is_dead(), "boss dead")
	assert_false(player.is_engaged_by_creatures(), "dead boss: out of combat")
	enemy.brain.state = EnemyBrain.State.CHASE
	assert_true(player.is_engaged_by_creatures(), "chasing enemy: in combat")
	enemy.brain.state = EnemyBrain.State.RETURN
	assert_false(player.is_engaged_by_creatures(), "returning (leashed) enemy: out of combat")
	for i: int in 390:
		player.simulate_intent(CombatIntent.create(), DT)
	assert_eq(player.get_health(), 71, "regen 6.5 s after the last engaged tick")

	for node: Node in [player, boss, enemy]:
		if is_instance_valid(node):
			tree.root.remove_child(node)
			node.free()
