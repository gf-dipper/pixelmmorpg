class_name HudPixelFont
extends RefCounted
## Tiny code-drawn 3x5 bitmap font for the HUD (digits, A-Z, a few symbols). Every pixel is a
## whole-pixel rect at an integer scale, so the text is crisp at the 640x360 internal resolution
## (no font antialiasing, no font asset). Hungarian accents map to the base letter (Ó -> O).

const GLYPH_W: int = 3
const GLYPH_H: int = 5
const SPACING: int = 1

const GLYPHS: Dictionary = {
	"0": ["###", "#.#", "#.#", "#.#", "###"],
	"1": [".#.", "##.", ".#.", ".#.", "###"],
	"2": ["##.", "..#", ".#.", "#..", "###"],
	"3": ["##.", "..#", ".#.", "..#", "##."],
	"4": ["#.#", "#.#", "###", "..#", "..#"],
	"5": ["###", "#..", "##.", "..#", "##."],
	"6": [".##", "#..", "###", "#.#", "###"],
	"7": ["###", "..#", ".#.", ".#.", ".#."],
	"8": ["###", "#.#", "###", "#.#", "###"],
	"9": ["###", "#.#", "###", "..#", "##."],
	"A": [".#.", "#.#", "###", "#.#", "#.#"],
	"B": ["##.", "#.#", "##.", "#.#", "##."],
	"C": [".##", "#..", "#..", "#..", ".##"],
	"D": ["##.", "#.#", "#.#", "#.#", "##."],
	"E": ["###", "#..", "##.", "#..", "###"],
	"F": ["###", "#..", "##.", "#..", "#.."],
	"G": [".##", "#..", "#.#", "#.#", ".##"],
	"H": ["#.#", "#.#", "###", "#.#", "#.#"],
	"I": ["###", ".#.", ".#.", ".#.", "###"],
	"J": ["..#", "..#", "..#", "#.#", ".#."],
	"K": ["#.#", "#.#", "##.", "#.#", "#.#"],
	"L": ["#..", "#..", "#..", "#..", "###"],
	"M": ["#.#", "###", "###", "#.#", "#.#"],
	"N": ["##.", "#.#", "#.#", "#.#", "#.#"],
	"O": [".#.", "#.#", "#.#", "#.#", ".#."],
	"P": ["##.", "#.#", "##.", "#..", "#.."],
	"Q": [".#.", "#.#", "#.#", "##.", ".##"],
	"R": ["##.", "#.#", "##.", "#.#", "#.#"],
	"S": [".##", "#..", ".#.", "..#", "##."],
	"T": ["###", ".#.", ".#.", ".#.", ".#."],
	"U": ["#.#", "#.#", "#.#", "#.#", "###"],
	"V": ["#.#", "#.#", "#.#", "#.#", ".#."],
	"W": ["#.#", "#.#", "###", "###", "#.#"],
	"X": ["#.#", "#.#", ".#.", "#.#", "#.#"],
	"Y": ["#.#", "#.#", ".#.", ".#.", ".#."],
	"Z": ["###", "..#", ".#.", "#..", "###"],
	"/": ["..#", "..#", ".#.", "#..", "#.."],
	"-": ["...", "...", "###", "...", "..."],
	"+": ["...", ".#.", "###", ".#.", "..."],
	"!": [".#.", ".#.", ".#.", "...", ".#."],
	".": ["...", "...", "...", "...", ".#."],
	":": ["...", ".#.", "...", ".#.", "..."],
	" ": ["...", "...", "...", "...", "..."],
}
const ACCENTS: Dictionary = {
	"Á": "A", "É": "E", "Í": "I", "Ó": "O", "Ö": "O", "Ő": "O", "Ú": "U", "Ü": "U", "Ű": "U",
}


## Upper-cases and maps accents / unknown characters to drawable glyphs.
static func normalize(text: String) -> String:
	var out: String = ""
	for ch: String in text.to_upper():
		var c: String = ACCENTS.get(ch, ch)
		out += c if GLYPHS.has(c) else " "
	return out


## Width in px of `text` at `scale` (without outline).
static func text_width(text: String, scale: int = 1) -> int:
	var n: int = normalize(text).length()
	if n == 0:
		return 0
	return (n * (GLYPH_W + SPACING) - SPACING) * scale


static func text_height(scale: int = 1) -> int:
	return GLYPH_H * scale


## Draws `text` with its top-left corner at `pos` (rounded to whole pixels). With `outline` a 1 px
## (times scale) dark border is drawn first.
static func draw_text(canvas: CanvasItem, pos: Vector2, text: String, color: Color, scale: int = 1,
		outline: bool = false, outline_color: Color = Color("0d0b14")) -> void:
	var origin: Vector2i = Vector2i(roundi(pos.x), roundi(pos.y))
	var s: int = maxi(scale, 1)
	var normalized: String = normalize(text)
	if outline:
		for offset: Vector2i in [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, -1), Vector2i(0, 1)]:
			_draw_glyphs(canvas, origin + offset * s, normalized, outline_color, s)
	_draw_glyphs(canvas, origin, normalized, color, s)


static func _draw_glyphs(canvas: CanvasItem, origin: Vector2i, text: String, color: Color, s: int) -> void:
	var x: int = origin.x
	for ch: String in text:
		var rows: Array = GLYPHS.get(ch, GLYPHS[" "])
		for row: int in GLYPH_H:
			var line: String = rows[row]
			for col: int in GLYPH_W:
				if line[col] == "#":
					canvas.draw_rect(Rect2(x + col * s, origin.y + row * s, s, s), color, true)
		x += (GLYPH_W + SPACING) * s
