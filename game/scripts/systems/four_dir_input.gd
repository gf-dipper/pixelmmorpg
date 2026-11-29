class_name FourDirInput
extends RefCounted
## Turns the set of held direction keys into ONE active direction (classic 2D RPG, no diagonals).
##
## Rule (CD requirement): the most recently pressed direction that is still held wins.
## Releasing it falls back to the previously pressed, still held direction.
## Pure logic: feed it with press()/release() or with the held states once per tick via sync().

## Held directions in press order, the last one is the newest.
var _held: Array[int] = []


func press(dir: int) -> void:
	if not Direction4.is_valid(dir):
		return
	_held.erase(dir)
	_held.append(dir)


func release(dir: int) -> void:
	_held.erase(dir)


func clear() -> void:
	_held.clear()


func is_held(dir: int) -> bool:
	return _held.has(dir)


## Polling interface: pass the current held state of each direction (e.g. from Input.is_action_pressed).
## Newly held directions are treated as pressed now (several in one tick: in Direction4 order),
## released ones are removed. Robust against missed key events (focus loss, etc.).
func sync(down: bool, left: bool, right: bool, up: bool) -> void:
	var states: Array[bool] = [down, left, right, up]
	for dir: int in Direction4.ALL:
		var held_now: bool = states[dir]
		if held_now and not _held.has(dir):
			_held.append(dir)
		elif not held_now and _held.has(dir):
			_held.erase(dir)


## The direction that should drive movement now, or Direction4.Dir.NONE.
func get_active() -> Direction4.Dir:
	if _held.is_empty():
		return Direction4.Dir.NONE
	return _held[_held.size() - 1] as Direction4.Dir
