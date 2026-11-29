class_name DialogueState
extends RefCounted
## Pure dialogue progression: a speaker and a list of lines played one after the other
## (M1: no choices, no quests). The UI (dialogue_box.gd) only displays this state.

signal line_changed(speaker: String, text: String, index: int, total: int)
signal finished()

var speaker: String = ""
var lines: PackedStringArray = PackedStringArray()
var index: int = -1


func is_open() -> bool:
	return index >= 0 and index < lines.size()


func start(speaker_name: String, dialogue_lines: PackedStringArray) -> bool:
	speaker = speaker_name
	lines = dialogue_lines
	index = 0 if not lines.is_empty() else -1
	if is_open():
		line_changed.emit(speaker, lines[index], index, lines.size())
	return is_open()


func current_line() -> String:
	return lines[index] if is_open() else ""


## Moves to the next line. Returns true while the dialogue is still open.
func advance() -> bool:
	if not is_open():
		return false
	index += 1
	if is_open():
		line_changed.emit(speaker, lines[index], index, lines.size())
		return true
	index = -1
	finished.emit()
	return false


func close() -> void:
	if is_open():
		index = -1
		finished.emit()
