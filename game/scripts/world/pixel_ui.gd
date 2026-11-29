class_name PixelUi
extends RefCounted
## Helpers for pixel-perfect UI on the 640x360 internal canvas: whole-pixel boxes from palette
## colours and a non-antialiased copy of the default font (crisp at small sizes).

const COLOR_PANEL: Color = Color("1c1826")
const COLOR_BORDER: Color = Color("cfcbdc")
const COLOR_BORDER_DARK: Color = Color("4a4560")
const COLOR_TEXT: Color = Color("f4f1f8")
const COLOR_NAME: Color = Color("e6c25a")
const COLOR_HINT: Color = Color("9d99b0")

static var _font: Font = null


## Default font without antialiasing / subpixel positioning (cached).
static func pixel_font() -> Font:
	if _font != null:
		return _font
	var base: Font = ThemeDB.fallback_font
	if base is FontFile:
		var copy: FontFile = (base as FontFile).duplicate() as FontFile
		copy.antialiasing = TextServer.FONT_ANTIALIASING_NONE
		copy.subpixel_positioning = TextServer.SUBPIXEL_POSITIONING_DISABLED
		copy.hinting = TextServer.HINTING_NORMAL
		_font = copy
	else:
		_font = base
	return _font


## Flat panel style: 1 px light border, 1 px dark inner border, opaque palette fill.
static func panel_style() -> StyleBoxFlat:
	var style: StyleBoxFlat = StyleBoxFlat.new()
	style.bg_color = COLOR_PANEL
	style.border_color = COLOR_BORDER
	style.set_border_width_all(1)
	style.set_corner_radius_all(0)
	style.anti_aliasing = false
	style.set_content_margin_all(6)
	style.shadow_size = 0
	return style


static func make_label(text: String, font_size: int, color: Color) -> Label:
	var label: Label = Label.new()
	label.text = text
	label.add_theme_font_override("font", pixel_font())
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
