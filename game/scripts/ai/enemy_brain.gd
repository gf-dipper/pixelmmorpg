class_name EnemyBrain
extends RefCounted
## Pure AI of a regular creature (sporeling, crypt_sporeling) – A-006, QA 7.1.
## step(delta, self_pos, target_pos, has_target, line_clear) -> velocity. No Node: the Enemy node
## feeds the perception and applies the velocity; tests drive it with a fixed delta.
##
## State machine:
##   IDLE <-> PATROL (around the spawn, seeded RNG) -> CHASE (target inside aggro_range)
##   CHASE -> WINDUP (telegraph, facing locked) -> ATTACK (hitbox live) -> RECOVERY -> CHASE
##   charge: WINDUP -> ATTACK (straight dash, stops on walls) -> STUNNED (punish window) -> CHASE
##   CHASE -> RETURN (leash: the target or the creature is beyond leash_range from the spawn) -> IDLE
##   any -> DEAD (kill())
## attack_cooldown: pause from the END of an attack (recovery) to the earliest next windup.

signal state_changed(state: State, previous: State)
## Windup (telegraph) begins with this attack entry from creatures.json.
signal attack_started(attack: Dictionary)
signal attack_activated(attack: Dictionary)
signal attack_deactivated(attack: Dictionary)

enum State { IDLE, PATROL, CHASE, WINDUP, ATTACK, RECOVERY, STUNNED, RETURN, DEAD }

const STATE_NAMES: PackedStringArray = [
	"idle", "patrol", "chase", "windup", "attack", "recovery", "stunned", "return", "dead"]
const PATTERN_MELEE: String = "melee_arc"
const PATTERN_CHARGE: String = "charge"
## A charge needs the target roughly on a straight line (perpendicular offset in px).
const CHARGE_ALIGN_TOLERANCE: float = 12.0
const ARRIVE_DISTANCE: float = 3.0
const IDLE_TIME_MIN: float = 0.8
const IDLE_TIME_MAX: float = 2.0
const PATROL_TIMEOUT: float = 4.0

var creature_id: String = ""
var move_speed: float = 50.0
var patrol_speed: float = 30.0
var patrol_radius: float = 64.0
var attack_cooldown: float = 1.5
var aggro_range: float = 128.0
var leash_range: float = 288.0
var attack_range: float = 32.0
var telegraph_time: float = 0.5
var attacks: Array[Dictionary] = []

var spawn_position: Vector2 = Vector2.ZERO
var rng: RandomNumberGenerator = RandomNumberGenerator.new()

var state: State = State.IDLE
var state_time: float = 0.0
var facing: Direction4.Dir = Direction4.Dir.DOWN
var cooldown_left: float = 0.0
var current_attack: Dictionary = {}
var timeline: AttackTimeline = AttackTimeline.new()
var patrol_target: Vector2 = Vector2.ZERO
var idle_left: float = 0.0
var charge_travelled: float = 0.0

var _blocked: bool = false


func _init() -> void:
	timeline.activated.connect(_on_timeline_activated)
	timeline.deactivated.connect(_on_timeline_deactivated)
	timeline.phase_changed.connect(_on_timeline_phase_changed)


## `creature`: one entry of game/data/world/creatures.json. `rng_seed` fixes the patrol RNG.
func configure(creature: Dictionary, spawn: Vector2 = Vector2.ZERO, rng_seed: int = 0) -> void:
	creature_id = str(creature.get("id", ""))
	move_speed = float(creature.get("move_speed", move_speed))
	patrol_speed = float(creature.get("patrol_speed", patrol_speed))
	patrol_radius = float(creature.get("patrol_radius", patrol_radius))
	attack_cooldown = float(creature.get("attack_cooldown", attack_cooldown))
	aggro_range = float(creature.get("aggro_range", aggro_range))
	leash_range = float(creature.get("leash_range", leash_range))
	attack_range = float(creature.get("attack_range", attack_range))
	telegraph_time = float(creature.get("telegraph_time", telegraph_time))
	attacks.clear()
	var raw: Variant = creature.get("attacks", [])
	if typeof(raw) == TYPE_ARRAY:
		for entry: Variant in raw:
			if typeof(entry) == TYPE_DICTIONARY:
				attacks.append(entry)
	spawn_position = spawn
	rng.seed = rng_seed
	idle_left = rng.randf_range(IDLE_TIME_MIN, IDLE_TIME_MAX)


func set_spawn(spawn: Vector2) -> void:
	spawn_position = spawn


## Windup length of an attack: its own "windup", else the creature's telegraph_time.
func windup_of(attack: Dictionary) -> float:
	return float(attack.get("windup", telegraph_time))


func has_charge() -> bool:
	return not find_pattern(PATTERN_CHARGE).is_empty()


## True when the owner should ray-cast for a charge this tick (saves queries otherwise).
func wants_line_check(self_pos: Vector2, target_pos: Vector2) -> bool:
	var charge: Dictionary = find_pattern(PATTERN_CHARGE)
	if charge.is_empty() or state != State.CHASE:
		return false
	return in_use_range(charge, self_pos.distance_to(target_pos))


## One AI tick. Returns the desired velocity (px/s).
func step(delta: float, self_pos: Vector2, target_pos: Vector2, has_target: bool, line_clear: bool = true) -> Vector2:
	if state == State.DEAD:
		return Vector2.ZERO
	state_time += delta
	if cooldown_left > 0.0 and not is_attacking():
		cooldown_left = maxf(cooldown_left - delta, 0.0)
	match state:
		State.IDLE:
			if _should_aggro(self_pos, target_pos, has_target):
				_enter(State.CHASE)
				return _chase(self_pos, target_pos, line_clear)
			idle_left -= delta
			if idle_left <= 0.0:
				_pick_patrol_target()
				_enter(State.PATROL)
			return Vector2.ZERO
		State.PATROL:
			if _should_aggro(self_pos, target_pos, has_target):
				_enter(State.CHASE)
				return _chase(self_pos, target_pos, line_clear)
			var arrived: bool = self_pos.distance_to(patrol_target) <= maxf(ARRIVE_DISTANCE, patrol_speed * delta)
			if arrived or state_time >= PATROL_TIMEOUT:
				idle_left = rng.randf_range(IDLE_TIME_MIN, IDLE_TIME_MAX)
				_enter(State.IDLE)
				return Vector2.ZERO
			return _move_towards(self_pos, patrol_target, patrol_speed)
		State.CHASE:
			if not has_target or _leash_broken(self_pos, target_pos):
				_enter(State.RETURN)
				return _move_towards(self_pos, spawn_position, move_speed)
			return _chase(self_pos, target_pos, line_clear)
		State.WINDUP, State.RECOVERY, State.STUNNED:
			timeline.step(delta)
			return Vector2.ZERO
		State.ATTACK:
			timeline.step(delta)
			if state == State.ATTACK and current_pattern() == PATTERN_CHARGE:
				return _charge_step(delta)
			return Vector2.ZERO
		State.RETURN:
			if self_pos.distance_to(spawn_position) <= maxf(ARRIVE_DISTANCE, move_speed * delta):
				idle_left = rng.randf_range(IDLE_TIME_MIN, IDLE_TIME_MAX)
				_enter(State.IDLE)
				return Vector2.ZERO
			return _move_towards(self_pos, spawn_position, move_speed)
	return Vector2.ZERO


## The owner reports that the body was stopped by an obstacle (ends a charge early).
func notify_blocked() -> void:
	_blocked = true


func kill() -> void:
	if state == State.DEAD:
		return
	timeline.cancel()
	current_attack = {}
	_enter(State.DEAD)


func get_state_name() -> String:
	return STATE_NAMES[state]


func is_hitbox_active() -> bool:
	return state == State.ATTACK and timeline.is_active()


func is_attacking() -> bool:
	return state == State.WINDUP or state == State.ATTACK or state == State.RECOVERY or state == State.STUNNED


func current_pattern() -> String:
	return str(current_attack.get("pattern", ""))


## Picks the attack for this distance, or {} if none fits. Melee inside attack_range wins,
## the charge needs its use_when_distance window, an aligned target and a clear line.
func choose_attack(distance: float, aligned: bool, line_clear: bool) -> Dictionary:
	var melee: Dictionary = find_pattern(PATTERN_MELEE)
	if not melee.is_empty() and distance <= attack_range:
		return melee
	var charge: Dictionary = find_pattern(PATTERN_CHARGE)
	if not charge.is_empty() and aligned and line_clear and in_use_range(charge, distance):
		return charge
	return {}


func find_pattern(pattern: String) -> Dictionary:
	for attack: Dictionary in attacks:
		if str(attack.get("pattern", "")) == pattern:
			return attack
	return {}


static func in_use_range(attack: Dictionary, distance: float) -> bool:
	var raw: Variant = attack.get("use_when_distance", null)
	if typeof(raw) != TYPE_ARRAY or (raw as Array).size() < 2:
		return true
	return distance >= float(raw[0]) and distance <= float(raw[1])


func _chase(self_pos: Vector2, target_pos: Vector2, line_clear: bool) -> Vector2:
	var to_target: Vector2 = target_pos - self_pos
	var distance: float = to_target.length()
	var dir: Direction4.Dir = CombatGeometry.direction_towards(self_pos, target_pos)
	if dir != Direction4.Dir.NONE:
		facing = dir
	var aligned: bool = minf(absf(to_target.x), absf(to_target.y)) <= CHARGE_ALIGN_TOLERANCE
	if cooldown_left <= 0.0:
		var attack: Dictionary = choose_attack(distance, aligned, line_clear)
		if not attack.is_empty():
			_start_attack(attack)
			return Vector2.ZERO
	if distance <= attack_range:
		return Vector2.ZERO # in reach, waiting for the cooldown
	var charge: Dictionary = find_pattern(PATTERN_CHARGE)
	if not charge.is_empty() and not aligned and in_use_range(charge, distance):
		# Line up on the minor axis so the straight charge becomes possible.
		var side: Vector2 = Vector2(to_target.x, 0.0) if absf(to_target.x) < absf(to_target.y) else Vector2(0.0, to_target.y)
		return side.normalized() * move_speed
	return to_target.normalized() * move_speed


func _start_attack(attack: Dictionary) -> void:
	current_attack = attack
	charge_travelled = 0.0
	_blocked = false
	var active: float = float(attack.get("active_time", 0.15))
	timeline.configure(windup_of(attack), active, float(attack.get("recovery", 0.5)), 0.0)
	_enter(State.WINDUP)
	attack_started.emit(attack)
	timeline.start()


func _charge_step(delta: float) -> Vector2:
	var max_distance: float = float(current_attack.get("charge_distance", 128.0))
	var speed: float = float(current_attack.get("charge_speed", 240.0))
	if _blocked or charge_travelled >= max_distance - AttackTimeline.EPSILON or delta <= 0.0:
		timeline.skip_to_recovery()
		return Vector2.ZERO
	var step_len: float = minf(speed * delta, max_distance - charge_travelled)
	charge_travelled += step_len
	return Vector2(Direction4.to_vector(facing)) * (step_len / delta)


func _on_timeline_phase_changed(phase: AttackTimeline.Phase) -> void:
	if state == State.DEAD:
		return
	match phase:
		AttackTimeline.Phase.ACTIVE:
			_enter(State.ATTACK)
		AttackTimeline.Phase.RECOVERY:
			_enter(State.STUNNED if current_pattern() == PATTERN_CHARGE else State.RECOVERY)
		AttackTimeline.Phase.COOLDOWN, AttackTimeline.Phase.IDLE:
			if is_attacking():
				cooldown_left = attack_cooldown
				current_attack = {}
				_enter(State.CHASE)


func _on_timeline_activated() -> void:
	attack_activated.emit(current_attack)


func _on_timeline_deactivated() -> void:
	attack_deactivated.emit(current_attack)


func _should_aggro(self_pos: Vector2, target_pos: Vector2, has_target: bool) -> bool:
	return has_target and self_pos.distance_to(target_pos) <= aggro_range \
		and spawn_position.distance_to(target_pos) <= leash_range


func _leash_broken(self_pos: Vector2, target_pos: Vector2) -> bool:
	return spawn_position.distance_to(target_pos) > leash_range or spawn_position.distance_to(self_pos) > leash_range


func _pick_patrol_target() -> void:
	var angle: float = rng.randf_range(0.0, TAU)
	var radius: float = rng.randf_range(patrol_radius * 0.3, patrol_radius)
	patrol_target = spawn_position + Vector2.RIGHT.rotated(angle) * radius


func _move_towards(self_pos: Vector2, target: Vector2, speed: float) -> Vector2:
	var to_target: Vector2 = target - self_pos
	if to_target == Vector2.ZERO:
		return Vector2.ZERO
	var dir: Direction4.Dir = CombatGeometry.direction_towards(self_pos, target)
	if dir != Direction4.Dir.NONE:
		facing = dir
	return to_target.normalized() * speed


func _enter(next: State) -> void:
	if next == state:
		state_time = 0.0
		return
	var previous: State = state
	state = next
	state_time = 0.0
	state_changed.emit(state, previous)
