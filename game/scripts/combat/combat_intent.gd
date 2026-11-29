class_name CombatIntent
extends RefCounted
## One tick of player intent (A-006: input is only intent, the simulation decides).
## Filled from the keyboard, a network packet, an AI or a test.

## Direction4.Dir, NONE = stand still.
var move: int = Direction4.Dir.NONE
## Wants to attack this tick (held = repeat at the attack cooldown).
var attack: bool = false
## Wants to dodge this tick (edge: pressed this tick).
var dodge: bool = false


static func create(move_dir: int = Direction4.Dir.NONE, wants_attack: bool = false, wants_dodge: bool = false) -> CombatIntent:
	var intent: CombatIntent = CombatIntent.new()
	intent.move = move_dir
	intent.attack = wants_attack
	intent.dodge = wants_dodge
	return intent
