extends "res://tests/framework/test_case.gd"
## Input map and collision layer convention (docs/ARCHITECTURE.md 8-9.).

const EXPECTED_KEYS: Dictionary = {
	&"move_up": [KEY_W, KEY_UP],
	&"move_down": [KEY_S, KEY_DOWN],
	&"move_left": [KEY_A, KEY_LEFT],
	&"move_right": [KEY_D, KEY_RIGHT],
	&"attack": [KEY_J],
	&"dodge": [KEY_K, KEY_SHIFT],
	&"interact": [KEY_E],
}


func test_actions_exist_with_keys() -> void:
	for action: StringName in EXPECTED_KEYS.keys():
		assert_true(InputMap.has_action(action), "action %s exists" % action)
		if not InputMap.has_action(action):
			continue
		var keys: Array[int] = []
		for event: InputEvent in InputMap.action_get_events(action):
			if event is InputEventKey:
				keys.append(int((event as InputEventKey).physical_keycode))
		for key: int in EXPECTED_KEYS[action]:
			assert_true(keys.has(key), "%s bound to %s" % [action, OS.get_keycode_string(key)])


func test_attack_on_left_mouse() -> void:
	var found: bool = false
	for event: InputEvent in InputMap.action_get_events(&"attack"):
		if event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			found = true
	assert_true(found, "attack bound to left mouse button")


func test_no_key_bound_to_two_gameplay_actions() -> void:
	var seen: Dictionary = {}
	for action: StringName in EXPECTED_KEYS.keys():
		for event: InputEvent in InputMap.action_get_events(action):
			if event is InputEventKey:
				var code: int = int((event as InputEventKey).physical_keycode)
				assert_false(seen.has(code), "key %s used by %s and %s" % [code, seen.get(code, ""), action])
				seen[code] = action


func test_layer_names_match_convention() -> void:
	for layer: int in PhysicsLayers.NAMES.keys():
		var setting: String = "layer_names/2d_physics/layer_%d" % layer
		assert_eq(ProjectSettings.get_setting(setting, ""), PhysicsLayers.NAMES[layer], setting)


func test_layer_bits() -> void:
	assert_eq(PhysicsLayers.bit(PhysicsLayers.WORLD), 1, "world bit")
	assert_eq(PhysicsLayers.bit(PhysicsLayers.PLAYER_ATTACK), 8, "player_attack bit")
	assert_eq(PhysicsLayers.mask([PhysicsLayers.WORLD, PhysicsLayers.ENEMY] as Array[int]), 5, "mask")
