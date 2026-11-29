extends CanvasLayer
## Simple dialogue box (M1): speaker name, the current line, a "[E]" hint and the line counter.
## Whole-pixel layout on the 640x360 internal canvas, palette colours, non-antialiased font.
## Display only: the progression lives in DialogueState, GameFlow drives both.

const BASE_SIZE: Vector2i = Vector2i(640, 360)
const MARGIN: int = 16
const BOX_HEIGHT: int = 84
const NAME_FONT_SIZE: int = 11
const TEXT_FONT_SIZE: int = 11
const HINT_FONT_SIZE: int = 9

var _panel: Panel = null
var _name_label: Label = null
var _text_label: Label = null
var _hint_label: Label = null


func _init() -> void:
	layer = 20
	name = "DialogueBox"
	_panel = Panel.new()
	_panel.name = "Panel"
	_panel.position = Vector2(MARGIN, BASE_SIZE.y - MARGIN - BOX_HEIGHT)
	_panel.size = Vector2(BASE_SIZE.x - 2 * MARGIN, BOX_HEIGHT)
	_panel.add_theme_stylebox_override("panel", PixelUi.panel_style())
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	_name_label = PixelUi.make_label("", NAME_FONT_SIZE, PixelUi.COLOR_NAME)
	_name_label.name = "Speaker"
	_name_label.position = Vector2(8, 4)
	_name_label.size = Vector2(_panel.size.x - 16, 14)
	_panel.add_child(_name_label)

	_text_label = PixelUi.make_label("", TEXT_FONT_SIZE, PixelUi.COLOR_TEXT)
	_text_label.name = "Text"
	_text_label.position = Vector2(8, 20)
	_text_label.size = Vector2(_panel.size.x - 16, BOX_HEIGHT - 36)
	_text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text_label.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	_panel.add_child(_text_label)

	_hint_label = PixelUi.make_label("", HINT_FONT_SIZE, PixelUi.COLOR_HINT)
	_hint_label.name = "Hint"
	_hint_label.position = Vector2(8, BOX_HEIGHT - 16)
	_hint_label.size = Vector2(_panel.size.x - 16, 12)
	_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_panel.add_child(_hint_label)
	visible = false


func show_line(speaker: String, text: String, index: int, total: int) -> void:
	_name_label.text = speaker
	_text_label.text = text
	var action: String = "tovább" if index < total - 1 else "bezárás"
	_hint_label.text = "[E] %s   %d/%d" % [action, index + 1, total]
	visible = true


func hide_box() -> void:
	visible = false


func get_text() -> String:
	return _text_label.text


func get_speaker() -> String:
	return _name_label.text
