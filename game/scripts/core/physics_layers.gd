class_name PhysicsLayers
extends RefCounted
## 2D physics layer convention (docs/ARCHITECTURE.md "Collision layerek").
## Layer numbers are 1-based like in the editor; the *_BIT constants are the bitmask values.
## Keep in sync with [layer_names] in project.godot (guarded by test_physics_layers.gd).

const WORLD: int = 1
const PLAYER: int = 2
const ENEMY: int = 3
const PLAYER_ATTACK: int = 4
const ENEMY_ATTACK: int = 5
const INTERACTABLE: int = 6
const TRIGGER: int = 7

const NAMES: Dictionary = {
	WORLD: "world",
	PLAYER: "player",
	ENEMY: "enemy",
	PLAYER_ATTACK: "player_attack",
	ENEMY_ATTACK: "enemy_attack",
	INTERACTABLE: "interactable",
	TRIGGER: "trigger",
}


static func bit(layer: int) -> int:
	return 1 << (layer - 1)


static func mask(layers: Array[int]) -> int:
	var result: int = 0
	for layer: int in layers:
		result |= bit(layer)
	return result
