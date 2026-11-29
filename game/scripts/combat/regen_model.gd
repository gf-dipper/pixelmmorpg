class_name RegenModel
extends RefCounted
## Healing rules (GDD D-021). Pure logic (A-006): no Node, the owner calls step(health, delta, engaged)
## every physics tick and notify_combat() on every landed hit taken and every attack started.
##
## 1. Out-of-combat regeneration: the player is "in combat" while (a) a hit landed on them or they
##    started an attack within the last `out_of_combat_delay` seconds, (b) a living creature is
##    engaging them (EnemyBrain state in ENGAGING_STATES) or (c) an active, living boss is present.
##    (b) and (c) arrive as the `engaged` flag of step() (the Player gathers them, duck-typed); every
##    engaged tick restarts the timer. After `out_of_combat_delay` seconds out of combat the player
##    regains `regen_per_second` hp/s up to the maximum.
##    Fractional hp is accumulated; only whole hp are applied (Health stays integer).
## 2. Everflame (respawn_shrine): a living player whose feet are within `shrine_radius` px of the
##    shrine's pivot is healed to full at once (the village is a safe zone, no combat rule applies).
## Values come from game/data/player.json "heal".

const DEFAULT_DELAY: float = 6.0
const DEFAULT_REGEN: float = 2.0
const DEFAULT_SHRINE_RADIUS: float = 97.0
## EnemyBrain states in which a living creature is fighting the player (it only ever targets the
## "player" group): chasing, telegraphing, attacking/charging, recovering, stunned after a charge.
## Not engaging: idle, patrol, return (leash: it gave up), dead.
const ENGAGING_STATES: PackedStringArray = ["chase", "windup", "attack", "recovery", "stunned"]
## Float residue tolerance (sums of 1/60 s steps): 6.0 s = exactly 360 ticks, 1 hp = exactly 30 ticks.
const EPSILON: float = 0.000001

var out_of_combat_delay: float = DEFAULT_DELAY
var regen_per_second: float = DEFAULT_REGEN
var shrine_radius: float = DEFAULT_SHRINE_RADIUS
## true: the shrine heals to full ("shrine_heal": "full"); false: by shrine_heal_amount hp.
var shrine_heal_full: bool = true
var shrine_heal_amount: int = 0

## Seconds since the last hit taken / attack started (regeneration starts at out_of_combat_delay).
var calm_time: float = 0.0
## Fractional hp gathered while regenerating (always in [0, 1)).
var accumulator: float = 0.0


static func from_config(heal: Dictionary) -> RegenModel:
	var model: RegenModel = RegenModel.new()
	model.out_of_combat_delay = maxf(float(heal.get("out_of_combat_delay", DEFAULT_DELAY)), 0.0)
	model.regen_per_second = maxf(float(heal.get("regen_per_second", DEFAULT_REGEN)), 0.0)
	model.shrine_radius = maxf(float(heal.get("shrine_radius", DEFAULT_SHRINE_RADIUS)), 0.0)
	var raw: Variant = heal.get("shrine_heal", "full")
	if typeof(raw) == TYPE_INT or typeof(raw) == TYPE_FLOAT:
		model.shrine_heal_full = false
		model.shrine_heal_amount = maxi(int(raw), 0)
	else:
		model.shrine_heal_full = true
	return model


## A hit landed on the player or the player started an attack: restart the out-of-combat timer.
func notify_combat() -> void:
	calm_time = 0.0
	accumulator = 0.0


## True once the delay has passed since the last combat action.
func is_out_of_combat() -> bool:
	return calm_time + EPSILON >= out_of_combat_delay


## True when a creature in EnemyBrain state `state_name` is engaging the player.
static func is_engaging_state(state_name: String) -> bool:
	return ENGAGING_STATES.has(state_name)


## One tick. `engaged`: a creature is engaging the player or an active boss is alive (keeps the
## player in combat, the timer restarts). Returns the whole hp healed in this tick (0 most ticks).
func step(health: Health, delta: float, engaged: bool = false) -> int:
	if health == null or health.is_dead():
		accumulator = 0.0
		return 0
	if engaged:
		notify_combat()
		return 0
	if not is_out_of_combat():
		calm_time += delta
		# The regeneration starts on the tick after the delay has fully elapsed.
		return 0
	if health.hp >= health.max_hp or regen_per_second <= 0.0:
		accumulator = 0.0
		return 0
	accumulator += regen_per_second * delta
	var whole: int = floori(accumulator + EPSILON)
	if whole <= 0:
		return 0
	accumulator = maxf(accumulator - float(whole), 0.0)
	var before: int = health.hp
	health.heal(whole)
	if health.hp >= health.max_hp:
		accumulator = 0.0
	return health.hp - before


## True when `feet` is within shrine_radius px of any shrine pivot.
func is_near_shrine(feet: Vector2, shrine_pivots: Array[Vector2]) -> bool:
	for pivot: Vector2 in shrine_pivots:
		if feet.distance_squared_to(pivot) <= shrine_radius * shrine_radius + EPSILON:
			return true
	return false


## Everflame: heals a living, wounded player standing near a shrine. Returns the hp healed (0 if none).
func try_shrine_heal(health: Health, feet: Vector2, shrine_pivots: Array[Vector2]) -> int:
	if health == null or health.is_dead() or health.hp >= health.max_hp:
		return 0
	if not is_near_shrine(feet, shrine_pivots):
		return 0
	var amount: int = health.max_hp - health.hp if shrine_heal_full else shrine_heal_amount
	if amount <= 0:
		return 0
	var before: int = health.hp
	health.heal(amount)
	accumulator = 0.0
	return health.hp - before


## Respawn: timers cleared (full hp comes from Health.reset()).
func reset() -> void:
	calm_time = 0.0
	accumulator = 0.0
