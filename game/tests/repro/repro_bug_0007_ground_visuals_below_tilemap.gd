extends SceneTree
## QA repro (TASK-M1-Q6) for BUG-0007: the engine-drawn ground-level visuals of the entities
## (boss slam ring, creature telegraph / charge dust line, ground shadows) have z_index = -1, but the
## Location's Ground TileMapLayer is at z 0, so they are drawn BELOW the floor tiles and are invisible
## in every real location (they only show in the dev rooms, whose floor is at z -10).
## Runs the real GameFlow in the sanctum with the same timing as the 06_boss_arena screenshot steps
## ("wait:20,move_up:100,wait:40"): at frame 160 the boss is in the slam windup with the ring at ~92 %.
##   godot --headless --path game -s res://tests/repro/repro_bug_0007_ground_visuals_below_tilemap.gd
## Exit 1 = REPRODUCED, 0 = FIXED.

const D := Direction4.Dir


func _initialize() -> void:
	_run.call_deferred()


## Effective z of a CanvasItem: the sum of the relative z_index values up the tree.
static func _effective_z(item: Node) -> int:
	var z: int = 0
	var node: Node = item
	while node != null:
		if node is CanvasItem:
			var ci: CanvasItem = node as CanvasItem
			z += ci.z_index
			if not ci.z_as_relative:
				break
		node = node.get_parent()
	return z


func _run() -> void:
	var flow: GameFlow = GameFlow.new()
	flow.configure(DevArgs.parse(PackedStringArray(["--start-location=mycelium_sanctum"])))
	root.add_child(flow)
	var player: Player = flow.player
	player.input_enabled = false
	var loc: Location = flow.current_location
	var boss: Node2D = loc.boss as Node2D
	var ring: CanvasItem = boss.get_node("Visual/SlamTelegraph") as CanvasItem
	for tick: int in 160:
		player.external_intent = D.UP if tick >= 20 and tick < 120 else D.NONE
		await physics_frame
	print("frame 160: boss state=%s, slam ring visible=%s, progress=%.2f (radius %.0f px)" % [
		boss.call("get_state_name"), ring.visible, float(ring.get("progress")), float(ring.get("radius"))])
	var ground: CanvasItem = loc.get_node("Ground") as CanvasItem
	print("Ground TileMapLayer effective z=%d, World TileMapLayer z=%d" % [_effective_z(ground), _effective_z(loc.get_node("World"))])
	var enemy: Node = (load("res://scenes/entities/enemy.tscn") as PackedScene).instantiate()
	loc.entities.add_child(enemy)
	var probes: Dictionary = {
		"boss Visual/SlamTelegraph": ring,
		"boss Visual/Shadow": boss.get_node("Visual/Shadow"),
		"player Visual/Shadow": player.get_node("Visual/Shadow"),
		"enemy Visual/Shadow": enemy.get_node("Visual/Shadow"),
		"enemy Visual/Telegraph": enemy.get_node("Visual/Telegraph"),
	}
	var problems: int = 0
	for name: String in probes.keys():
		var z: int = _effective_z(probes[name] as Node)
		var hidden: bool = z < _effective_z(ground)
		print("  %-28s z=%d -> %s" % [name, z, "BELOW the Ground layer (not visible)" if hidden else "above the ground"])
		problems += 1 if hidden else 0
	if problems > 0:
		print("BUG-0007 REPRODUCED (%d ground-level visuals below the Ground layer)" % problems)
	else:
		print("BUG-0007 FIXED")
	quit(1 if problems > 0 else 0)
