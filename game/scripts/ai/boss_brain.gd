class_name BossBrain
extends RefCounted
## Pure AI of the Spore Mother boss (creatures.json "spore_mother", WORLD.md 4.3) – A-006.
##
##   DORMANT --activate()--> IDLE (faces the player, drifts slowly towards them, waits attack_cooldown)
##   IDLE -> WINDUP (telegraph) -> ATTACK (hitbox live / projectiles released) -> RECOVERY -> IDLE
##   any -> DEAD
## Pattern choice (choose_attack): the first attack whose use_when_distance [min, max] contains the
## distance (inclusive, data order: slam 0..96 first, so exactly 96 px = slam); outside every window the
## attack with the nearest window. attack_cooldown is the pause between two attacks (recovery end ->
## next windup). For the "projectile" pattern the boss is ACTIVE for a single instant (the release);
## "active_time" is the projectile lifetime (2.4 s = 288 px / 120 px/s).

signal state_changed(state: State, previous: State)
signal attack_started(attack: Dictionary)
signal attack_activated(attack: Dictionary)
signal attack_deactivated(attack: Dictionary)

enum State { DORMANT, IDLE, WINDUP, ATTACK, RECOVERY, DEAD }

const STATE_NAMES: PackedStringArray = ["dormant", "idle", "windup", "attack", "recovery", "dead"]
const PATTERN_SLAM: String = "slam_aoe"
const PATTERN_PROJECTILE: String = "projectile"
## The boss stops drifting when this close to the player (px).
const DRIFT_STOP_DISTANCE: float = 40.0

var creature_id: String = ""
var move_speed: float = 35.0
var attack_cooldown: float = 2.0
var aggro_range: float = 320.0
var attack_range: float = 96.0
var telegraph_time: float = 0.9
## The boss does not drift farther than this from its spawn ("does not leave the arena").
var arena_radius: float = 160.0
var attacks: Array[Dictionary] = []

var spawn_position: Vector2 = Vector2.ZERO
var state: State = State.DORMANT
var state_time: float = 0.0
var facing: Direction4.Dir = Direction4.Dir.DOWN
var cooldown_left: float = 0.0
var current_attack: Dictionary = {}
var timeline: AttackTimeline = AttackTimeline.new()
## Where the player was when the current attack was released (volley aim).
var aim_position: Vector2 = Vector2.ZERO


func _init() -> void:
	# Bound methods, not lambdas (a lambda capturing `self` would leak the brain).
	timeline.activated.connect(_on_timeline_activated)
	timeline.deactivated.connect(_on_timeline_deactivated)
	timeline.phase_changed.connect(_on_phase_changed)


func _on_timeline_activated() -> void:
	attack_activated.emit(current_attack)


func _on_timeline_deactivated() -> void:
	attack_deactivated.emit(current_attack)


func configure(creature: Dictionary, spawn: Vector2 = Vector2.ZERO) -> void:
	creature_id = str(creature.get("id", ""))
	move_speed = float(creature.get("move_speed", move_speed))
	attack_cooldown = float(creature.get("attack_cooldown", attack_cooldown))
	aggro_range = float(creature.get("aggro_range", aggro_range))
	attack_range = float(creature.get("attack_range", attack_range))
	telegraph_time = float(creature.get("telegraph_time", telegraph_time))
	arena_radius = aggro_range * 0.5
	attacks.clear()
	var raw: Variant = creature.get("attacks", [])
	if typeof(raw) == TYPE_ARRAY:
		for entry: Variant in raw:
			if typeof(entry) == TYPE_DICTIONARY:
				attacks.append(entry)
	spawn_position = spawn


func activate() -> void:
	if state == State.DORMANT:
		# A short breath before the first attack, so the player can read the arena.
		cooldown_left = minf(attack_cooldown, 1.0)
		_enter(State.IDLE)


func is_active() -> bool:
	return state != State.DORMANT and state != State.DEAD


func step(delta: float, self_pos: Vector2, target_pos: Vector2, has_target: bool) -> Vector2:
	if state == State.DORMANT or state == State.DEAD:
		return Vector2.ZERO
	state_time += delta
	match state:
		State.IDLE:
			if has_target:
				var dir: Direction4.Dir = CombatGeometry.direction_towards(self_pos, target_pos)
				if dir != Direction4.Dir.NONE:
					facing = dir
			cooldown_left = maxf(cooldown_left - delta, 0.0)
			if has_target and cooldown_left <= 0.0:
				var attack: Dictionary = choose_attack(self_pos.distance_to(target_pos))
				if not attack.is_empty():
					_start_attack(attack, target_pos)
					return Vector2.ZERO
			return _drift(self_pos, target_pos, has_target)
		State.WINDUP:
			if has_target:
				aim_position = target_pos # the volley aims where the player is at release time
			timeline.step(delta)
		State.ATTACK, State.RECOVERY:
			timeline.step(delta)
	return Vector2.ZERO


func kill() -> void:
	if state == State.DEAD:
		return
	timeline.cancel()
	current_attack = {}
	_enter(State.DEAD)


## The attack for this distance (see the class doc). {} only if the boss has no attacks.
func choose_attack(distance: float) -> Dictionary:
	var best: Dictionary = {}
	var best_gap: float = INF
	for attack: Dictionary in attacks:
		var window: Vector2 = use_window(attack)
		if distance >= window.x and distance <= window.y:
			return attack
		var gap: float = minf(absf(distance - window.x), absf(distance - window.y))
		if gap < best_gap:
			best_gap = gap
			best = attack
	return best


## The "pattern" of choose_attack(distance), e.g. "slam_aoe" / "projectile".
func choose_pattern(distance: float) -> String:
	return str(choose_attack(distance).get("pattern", ""))


static func use_window(attack: Dictionary) -> Vector2:
	var raw: Variant = attack.get("use_when_distance", null)
	if typeof(raw) == TYPE_ARRAY and (raw as Array).size() >= 2:
		return Vector2(float(raw[0]), float(raw[1]))
	return Vector2(0.0, INF)


func find_pattern(pattern: String) -> Dictionary:
	for attack: Dictionary in attacks:
		if str(attack.get("pattern", "")) == pattern:
			return attack
	return {}


func current_pattern() -> String:
	return str(current_attack.get("pattern", ""))


func get_state_name() -> String:
	return STATE_NAMES[state]


## 0..1 progress of the current windup (telegraph ring fill).
func windup_progress() -> float:
	return timeline.phase_progress() if state == State.WINDUP else 0.0


func _start_attack(attack: Dictionary, target_pos: Vector2) -> void:
	current_attack = attack
	aim_position = target_pos
	var windup: float = float(attack.get("windup", telegraph_time))
	var active: float = float(attack.get("active_time", 0.2))
	if str(attack.get("pattern", "")) == PATTERN_PROJECTILE:
		active = 0.0 # single release; active_time is the projectile lifetime
	timeline.configure(windup, active, float(attack.get("recovery", 1.0)), 0.0)
	_enter(State.WINDUP)
	attack_started.emit(attack)
	timeline.start()


func _drift(self_pos: Vector2, target_pos: Vector2, has_target: bool) -> Vector2:
	if not has_target:
		return Vector2.ZERO
	var to_target: Vector2 = target_pos - self_pos
	if to_target.length() <= DRIFT_STOP_DISTANCE:
		return Vector2.ZERO
	var velocity: Vector2 = to_target.normalized() * move_speed
	var next_pos: Vector2 = self_pos + velocity * 0.1
	if next_pos.distance_to(spawn_position) > arena_radius and next_pos.distance_to(spawn_position) > self_pos.distance_to(spawn_position):
		return Vector2.ZERO
	return velocity


func _on_phase_changed(phase: AttackTimeline.Phase) -> void:
	if state == State.DEAD:
		return
	match phase:
		AttackTimeline.Phase.ACTIVE:
			_enter(State.ATTACK)
		AttackTimeline.Phase.RECOVERY:
			_enter(State.RECOVERY)
		AttackTimeline.Phase.COOLDOWN, AttackTimeline.Phase.IDLE:
			if state == State.WINDUP or state == State.ATTACK or state == State.RECOVERY:
				current_attack = {}
				cooldown_left = attack_cooldown
				_enter(State.IDLE)


func _enter(next: State) -> void:
	if next == state:
		state_time = 0.0
		return
	var previous: State = state
	state = next
	state_time = 0.0
	state_changed.emit(state, previous)
