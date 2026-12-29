extends RefCounted
## Draws the game's own pixel fonts. The pictures are made by tools/make_fonts.py.

const SMALL := 1
const HEAD := 2
const BIG := 3
const BOLD := 4
const HUGE := 5
const NAMES := {SMALL: "text", HEAD: "head", BIG: "banner", BOLD: "bold", HUGE: "title"}

static var _table: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/fonts/fonts.json"))
static var _fonts := {}

static func _font(size: int) -> Dictionary:
	if not _fonts.has(size):
		var f: Dictionary = _table[NAMES[size]]
		f.tex = load("res://assets/fonts/%s.png" % NAMES[size])
		_fonts[size] = f
	return _fonts[size]

static func height(size := SMALL) -> int:
	return int(_font(size).h)

static func width(text: String, size := SMALL) -> int:
	var f := _font(size)
	var n := 0
	for c in text:
		n += int(f.w[clampi(c.unicode_at(0) - 32, 0, 94)]) + int(f.gap)
	return n

## align: 0 left, 1 center, 2 right.
static func draw(ci: CanvasItem, x: float, y: float, text: String, color := Color.WHITE, size := SMALL, align := 0) -> void:
	var f := _font(size)
	x = floorf(x - width(text, size) * 0.5 * align)
	y = floorf(y)
	var shade := 1.0 if size in [SMALL, BOLD] else (2.0 if size != HUGE else 3.0)
	for pass_color: Array in [[Color(0, 0, 0, 0.85 * color.a), shade], [color, 0.0]]:
		var cx := x
		for c in text:
			var i := clampi(c.unicode_at(0) - 32, 0, 94)
			var w := int(f.w[i])
			ci.draw_texture_rect_region(f.tex, Rect2(cx + pass_color[1], y + pass_color[1], w, f.h), Rect2(f.x[i], 0, w, f.h), pass_color[0])
			cx += w + int(f.gap)

## Cuts a text into lines that are not wider than w.
static func wrap(text: String, w: float, size := SMALL) -> Array:
	var lines := []
	var line := ""
	for word in text.split(" "):
		var next := word if line == "" else line + " " + word
		if width(next, size) > w and line != "":
			lines.append(line)
			line = word
		else:
			line = next
	lines.append(line)
	return lines
