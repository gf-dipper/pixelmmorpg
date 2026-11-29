class_name AttackTimeline
extends RefCounted
## Phase machine of one attack: IDLE -> WINDUP -> ACTIVE -> RECOVERY -> COOLDOWN -> IDLE.
## Pure logic, advanced with step(delta); leftover time carries over into the next phase, so the
## timing is exact for any fixed tick length (A-006, QA 7.1).
##
## `cooldown` is the minimum time between two attack STARTS (start-to-start). The COOLDOWN phase
## therefore lasts max(0, cooldown - windup - active - recovery).

signal phase_changed(phase: Phase)
## The hitbox should be live from now on.
signal activated()
## The hitbox should be switched off.
signal deactivated()

enum Phase { IDLE, WINDUP, ACTIVE, RECOVERY, COOLDOWN }

const PHASE_NAMES: PackedStringArray = ["idle", "windup", "active", "recovery", "cooldown"]
## Absorbs float error so 30 ticks of 1/60 s end a 0.5 s phase exactly on the 30th tick.
const EPSILON: float = 0.000001

var windup: float = 0.1
var active_time: float = 0.1
var recovery: float = 0.1
var cooldown: float = 0.0

var phase: Phase = Phase.IDLE
## Time left in the current phase.
var phase_remaining: float = 0.0
## Time spent in the current phase.
var phase_elapsed: float = 0.0


static func create(windup_s: float, active_s: float, recovery_s: float, cooldown_s: float) -> AttackTimeline:
	var timeline: AttackTimeline = AttackTimeline.new()
	timeline.configure(windup_s, active_s, recovery_s, cooldown_s)
	return timeline


func configure(windup_s: float, active_s: float, recovery_s: float, cooldown_s: float) -> void:
	windup = maxf(windup_s, 0.0)
	active_time = maxf(active_s, 0.0)
	recovery = maxf(recovery_s, 0.0)
	cooldown = maxf(cooldown_s, 0.0)


func can_start() -> bool:
	return phase == Phase.IDLE


## Starts the attack (WINDUP). Returns false if not idle (busy or on cooldown).
func start() -> bool:
	if not can_start():
		return false
	_enter(Phase.WINDUP)
	# Zero-length phases are skipped immediately (still emitting their signals in order).
	_advance()
	return true


func step(delta: float) -> void:
	if phase == Phase.IDLE:
		return
	phase_elapsed += delta
	phase_remaining -= delta
	_advance()


## Aborts the attack (death, stun). Keeps the cooldown if `keep_cooldown`.
func cancel(keep_cooldown: bool = false) -> void:
	if phase == Phase.ACTIVE:
		deactivated.emit()
	if keep_cooldown and phase != Phase.IDLE:
		var left: float = cooldown_remaining()
		phase = Phase.COOLDOWN
		phase_elapsed = 0.0
		phase_remaining = left
		phase_changed.emit(phase)
		_advance()
		return
	if phase != Phase.IDLE:
		_enter(Phase.IDLE)


## Ends a live ACTIVE phase now and goes to RECOVERY (a charge that hit a wall).
func skip_to_recovery() -> void:
	if phase == Phase.ACTIVE:
		_enter(Phase.RECOVERY)
		_advance()


func is_active() -> bool:
	return phase == Phase.ACTIVE


## WINDUP, ACTIVE or RECOVERY: the attacker is committed (movement locked).
func is_busy() -> bool:
	return phase == Phase.WINDUP or phase == Phase.ACTIVE or phase == Phase.RECOVERY


## Seconds until start() is allowed again (0 when idle).
func cooldown_remaining() -> float:
	match phase:
		Phase.WINDUP:
			return phase_remaining + active_time + recovery + _cooldown_phase_length()
		Phase.ACTIVE:
			return phase_remaining + recovery + _cooldown_phase_length()
		Phase.RECOVERY:
			return phase_remaining + _cooldown_phase_length()
		Phase.COOLDOWN:
			return maxf(phase_remaining, 0.0)
	return 0.0


func phase_name() -> String:
	return PHASE_NAMES[phase]


## 0..1 progress of the current phase (telegraph fill, animation sync).
func phase_progress() -> float:
	var length: float = _phase_length(phase)
	if length <= 0.0:
		return 1.0
	return clampf(phase_elapsed / length, 0.0, 1.0)


func _cooldown_phase_length() -> float:
	return maxf(cooldown - windup - active_time - recovery, 0.0)


func _phase_length(p: Phase) -> float:
	match p:
		Phase.WINDUP:
			return windup
		Phase.ACTIVE:
			return active_time
		Phase.RECOVERY:
			return recovery
		Phase.COOLDOWN:
			return _cooldown_phase_length()
	return 0.0


func _advance() -> void:
	while phase != Phase.IDLE and phase_remaining <= EPSILON:
		var leftover: float = -phase_remaining if phase_remaining < 0.0 else 0.0
		var next: Phase = Phase.IDLE
		match phase:
			Phase.WINDUP:
				next = Phase.ACTIVE
			Phase.ACTIVE:
				next = Phase.RECOVERY
			Phase.RECOVERY:
				next = Phase.COOLDOWN
		_enter(next)
		if phase != Phase.IDLE:
			phase_remaining -= leftover
			phase_elapsed = leftover


func _enter(next: Phase) -> void:
	var was_active: bool = phase == Phase.ACTIVE
	phase = next
	phase_elapsed = 0.0
	phase_remaining = _phase_length(next)
	if was_active and next != Phase.ACTIVE:
		deactivated.emit()
	phase_changed.emit(phase)
	if next == Phase.ACTIVE:
		activated.emit()
