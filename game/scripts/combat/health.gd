class_name Health
extends RefCounted
## Hit points + invulnerability timer. Pure logic (A-006): the owner calls step(delta) every tick.
## Used by the player, enemies and the boss.

## Emitted for every accepted hit (after hp was reduced).
signal damaged(info: DamageInfo, current: int)
## Emitted whenever current or maximum changes (damage, heal, reset).
signal health_changed(current: int, maximum: int)
## Emitted once when hp reaches 0.
signal died()

var max_hp: int = 1
var hp: int = 1
## Remaining invulnerability in seconds (hurt i-frames, dodge i-frames).
var invulnerable_time: float = 0.0
## Permanent invulnerability switch (cutscenes, dormant boss, tests).
var invulnerable: bool = false


func _init(maximum: int = 1) -> void:
	max_hp = maxi(maximum, 1)
	hp = max_hp


func step(delta: float) -> void:
	if invulnerable_time > 0.0:
		invulnerable_time -= delta
		# Snap float residue (0.4 s = exactly 24 ticks of 1/60 s).
		if invulnerable_time <= AttackTimeline.EPSILON:
			invulnerable_time = 0.0


func is_dead() -> bool:
	return hp <= 0


func is_invulnerable() -> bool:
	return invulnerable or invulnerable_time > 0.0


## Extends the invulnerability to at least `seconds` from now (never shortens it).
func grant_invulnerability(seconds: float) -> void:
	invulnerable_time = maxf(invulnerable_time, seconds)


## Applies a hit. Returns false (and changes nothing) when dead, invulnerable or amount <= 0.
func apply_damage(info: DamageInfo) -> bool:
	if info == null or is_dead() or is_invulnerable() or info.amount <= 0:
		return false
	hp = maxi(hp - info.amount, 0)
	damaged.emit(info, hp)
	health_changed.emit(hp, max_hp)
	if hp == 0:
		died.emit()
	return true


func heal(amount: int) -> void:
	if is_dead() or amount <= 0:
		return
	hp = mini(hp + amount, max_hp)
	health_changed.emit(hp, max_hp)


## Full hp, no invulnerability (respawn).
func reset(new_max: int = -1) -> void:
	if new_max > 0:
		max_hp = new_max
	hp = max_hp
	invulnerable_time = 0.0
	health_changed.emit(hp, max_hp)


func ratio() -> float:
	return float(hp) / float(max_hp)
