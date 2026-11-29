class_name Hud
extends CanvasLayer
## Combat HUD (M1_INTERFACES 4.): player HP bar top-left, boss HP bar bottom-centre (only while a boss
## is bound and alive), floating damage numbers. Everything is drawn in code at the 640x360 internal
## resolution on whole pixels (HudPixelFont, no antialiased font).
##
## API (called by GameFlow / dev rooms):
##   bind_player(player)  – any node with health_changed(current, maximum), get_health(), get_max_health()
##   bind_boss(boss)      – same contract (+ optional get_display_name(), died); null hides the bar
##   show_damage_number(world_position, amount, on_player) – also reached via the "hud" group
##     (CombatFx.show_damage_number), so entities never need a HUD reference.
##   show_heal_number(world_position, amount) – green "+N" (D-021, Everflame; CombatFx.show_heal_number)

const GROUP: StringName = &"hud"
const HudBar := preload("res://scripts/ui/hud_bar.gd")
const DamageNumber := preload("res://scripts/ui/hud_damage_number.gd")
const MARGIN: int = 8
const BOSS_BAR_SIZE: Vector2i = Vector2i(240, 6)
const MAX_DAMAGE_NUMBERS: int = 24
const HEAL_COLOR: Color = CombatFx.COLOR_GREEN_LIGHT

var player: Node = null
var boss: Node = null

var player_bar: Control = null
var boss_bar: Control = null
var damage_numbers: Node2D = null


func _init() -> void:
	layer = 10
	# Built here (not in _ready) so bind_player()/bind_boss() also work before the HUD enters the tree.
	player_bar = HudBar.new()
	player_bar.name = "PlayerBar"
	player_bar.position = Vector2(MARGIN, MARGIN)
	player_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(player_bar)

	boss_bar = HudBar.new()
	boss_bar.name = "BossBar"
	boss_bar.set("label_above", true)
	boss_bar.set("show_numbers", false)
	boss_bar.set("bar_size", BOSS_BAR_SIZE)
	boss_bar.set("fill_color", CombatFx.COLOR_VIOLET)
	boss_bar.set("fill_shade_color", CombatFx.COLOR_VIOLET_DARK)
	boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_bar.visible = false
	add_child(boss_bar)

	damage_numbers = Node2D.new()
	damage_numbers.name = "DamageNumbers"
	add_child(damage_numbers)
	player_bar.visible = false


func _ready() -> void:
	add_to_group(GROUP)
	_layout()
	get_viewport().size_changed.connect(_layout)


## Binds the player HP bar (null unbinds and hides it).
func bind_player(target: Node) -> void:
	if is_instance_valid(player):
		_disconnect(player, _on_player_health_changed)
	player = target
	if player == null:
		player_bar.visible = false
		return
	player.connect(&"health_changed", _on_player_health_changed)
	player_bar.visible = true
	_on_player_health_changed(int(player.call(&"get_health")), int(player.call(&"get_max_health")))


## Binds the boss HP bar; it is shown until the boss dies, leaves the scene tree (its location is
## unloaded: death, exit, portal) or bind_boss(null) is called. Safe if the previous boss was freed
## (BUG-0001): the old boss is only touched after is_instance_valid().
func bind_boss(target: Node) -> void:
	_unbind_boss()
	if target == null or not is_instance_valid(target):
		boss_bar.visible = false
		return
	boss = target
	boss.connect(&"health_changed", _on_boss_health_changed)
	if boss.has_signal(&"died"):
		boss.connect(&"died", _on_boss_died)
	boss.tree_exiting.connect(_on_boss_gone)
	var title: String = str(boss.call(&"get_display_name")) if boss.has_method(&"get_display_name") else ""
	boss_bar.call(&"set_label", title)
	_on_boss_health_changed(int(boss.call(&"get_health")), int(boss.call(&"get_max_health")))
	var dead: bool = boss.has_method(&"is_dead") and bool(boss.call(&"is_dead"))
	boss_bar.visible = not dead
	_layout()


func is_boss_bar_visible() -> bool:
	return boss_bar != null and boss_bar.visible


func get_player_bar_values() -> Vector2i:
	return Vector2i(player_bar.get("current"), player_bar.get("maximum"))


func get_boss_bar_values() -> Vector2i:
	return Vector2i(boss_bar.get("current"), boss_bar.get("maximum"))


## Floating number at a world position (converted with the current camera). on_player = red.
func show_damage_number(world_position: Vector2, amount: int, on_player: bool) -> void:
	_spawn_number(world_position, amount, CombatFx.COLOR_RED_LIGHT if on_player else CombatFx.COLOR_GOLD_LIGHT, "")


## Floating green "+N" heal number at a world position (Everflame full heal, D-021).
func show_heal_number(world_position: Vector2, amount: int) -> void:
	_spawn_number(world_position, amount, HEAL_COLOR, "+")


func _spawn_number(world_position: Vector2, amount: int, color: Color, prefix: String) -> void:
	if damage_numbers == null:
		return
	if damage_numbers.get_child_count() >= MAX_DAMAGE_NUMBERS:
		damage_numbers.get_child(0).queue_free()
	var screen: Vector2 = world_position
	if is_inside_tree():
		screen = get_viewport().get_canvas_transform() * world_position
	var number: Node2D = DamageNumber.new()
	number.call(&"setup", screen, amount, color, prefix)
	damage_numbers.add_child(number)


func active_damage_numbers() -> Array[Node]:
	var out: Array[Node] = []
	for child: Node in damage_numbers.get_children():
		if not child.is_queued_for_deletion():
			out.append(child)
	return out


func _layout() -> void:
	if boss_bar == null:
		return
	var view: Vector2 = Vector2(640, 360)
	if is_inside_tree():
		view = get_viewport().get_visible_rect().size
	var size: Vector2i = boss_bar.call(&"total_size")
	boss_bar.position = Vector2(roundi((view.x - BOSS_BAR_SIZE.x) / 2.0), roundi(view.y - MARGIN - size.y))


func _on_player_health_changed(current: int, maximum: int) -> void:
	player_bar.call(&"set_values", current, maximum)


func _on_boss_health_changed(current: int, maximum: int) -> void:
	boss_bar.call(&"set_values", current, maximum)


func _on_boss_died(_creature_id: String) -> void:
	boss_bar.visible = false


## The bound boss leaves the tree (its location is unloaded, or it is freed after dying): hide and forget it.
func _on_boss_gone() -> void:
	_unbind_boss()
	boss_bar.visible = false


## Disconnects the bound boss (if it still exists) and clears the reference.
func _unbind_boss() -> void:
	if is_instance_valid(boss):
		_disconnect(boss, _on_boss_health_changed)
		if boss.has_signal(&"died") and boss.is_connected(&"died", _on_boss_died):
			boss.disconnect(&"died", _on_boss_died)
		if boss.tree_exiting.is_connected(_on_boss_gone):
			boss.tree_exiting.disconnect(_on_boss_gone)
	boss = null


## `target` must be a live instance (callers check is_instance_valid first: a freed object cannot be
## passed to a typed parameter).
func _disconnect(target: Node, callable: Callable) -> void:
	if target.is_connected(&"health_changed", callable):
		target.disconnect(&"health_changed", callable)
