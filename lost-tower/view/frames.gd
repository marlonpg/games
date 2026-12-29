extends RefCounted
## Frames, bars and key caps that every screen shares. The pictures come from art/scripts/hud.lua.

const Text := preload("res://view/pixel_text.gd")
const HUD := preload("res://assets/sprites/hud.png")
const ICONS := preload("res://assets/sprites/hud_icons.png")
const LINE := preload("res://assets/sprites/hud_line.png")
const ICON := ["sword", "axe", "shovel", "dagger", "spear", "greatsword", "buckler", "kite", "coffin", "tower", "flask", "empty", "mace", "halberd", "cleaver", "spit", "round", "pot", "branch", "candle", "crosier", "marrow", "beacon", "mirror", "hammer", "saber", "rapier", "shard", "pavise", "glass", "thorn", "sickle", "scythe", "hedge", "brand", "maul", "crucible", "door", "quill", "tome", "inkwell", "book", "nail", "cross", "censer", "rose", "regent", "spade", "gravelamp", "headstone", "headsman", "stake", "furnace", "lance", "splitter"]
enum {RING, SLOT, SLOT_GOLD, COINS, GRAVE, HEAVY, SKULL, POINTER}
const GOLD := Color("eeb76e")
## Each frame: how much of the picture stays unstretched on the left, top, right and bottom.
const FRAMES := {"panel": [34, 34, 34, 34], "pane": [12, 12, 12, 12], "pane_open": [12, 12, 12, 12], "small": [8, 8, 8, 8], "key": [4, 4, 4, 5], "bar": [5, 0, 13, 0], "thin": [5, 0, 13, 0]}

static var _styles := {}
static var _band: GradientTexture2D
static var _keys := RegEx.create_from_string("\\[([A-Za-z]+)\\]")

static func draw(ci: CanvasItem, name: String, r: Rect2, tint := Color.WHITE) -> void:
	if not _styles.has(name):
		var s := StyleBoxTexture.new()
		s.texture = load("res://assets/sprites/hud_%s.png" % name)
		for i in 4:
			s.set_texture_margin([SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM][i], FRAMES[name][i])
		_styles[name] = s
	_styles[name].modulate_color = tint
	ci.draw_style_box(_styles[name], r)

static func piece(ci: CanvasItem, i: int, x: float, y: float, tint := Color.WHITE) -> void:
	ci.draw_texture_rect_region(HUD, Rect2(floorf(x), floorf(y), 64, 64), Rect2(i * 64, 0, 64, 64), tint)

static func icon(ci: CanvasItem, name: String, x: float, y: float, tint := Color.WHITE) -> void:
	ci.draw_texture_rect_region(ICONS, Rect2(floorf(x), floorf(y), 34, 36), Rect2(ICON.find(name) * 34, 0, 34, 36), tint)

## The gold line under a title.
static func line(ci: CanvasItem, x: float, y: float, alpha := 1.0) -> void:
	ci.draw_texture(LINE, Vector2(floorf(x) - 48, y), Color(1, 1, 1, alpha))

## A strip of colour that fades out on both sides.
static func band(ci: CanvasItem, r: Rect2, color: Color, one_side := false) -> void:
	if _band == null:
		var g := Gradient.new()
		g.offsets = [0.0, 0.3, 0.7, 1.0]
		g.colors = [Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)]
		_band = GradientTexture2D.new()
		_band.gradient = g
		_band.width = 256
		_band.height = 1
	ci.draw_texture_rect_region(_band, r, Rect2(128, 0, 128, 1) if one_side else Rect2(0, 0, 256, 1), color)

## A bar with an iron frame. trail is the part you just lost. The colour runs from light at the top to dark.
static func bar(ci: CanvasItem, x: float, y: float, w: float, thin: bool, k: float, trail: float, color: Color) -> void:
	var h := 5.0 if thin else 8.0
	ci.draw_rect(Rect2(x + 4, y + 3, w, h), Color("0e0b10"))
	if trail > k:
		ci.draw_rect(Rect2(x + 4, y + 3, ceilf(w * clampf(trail, 0.0, 1.0)), h), Color("d9a441"))
	var f := ceilf(w * clampf(k, 0.0, 1.0))
	if f > 0.0:
		for i in int(h):
			var t := i / (h - 1.0)
			ci.draw_rect(Rect2(x + 4, y + 3 + i, f, 1), color.lightened(0.35) if i == 1 else color.lerp(color.darkened(0.62), t * t + (0.25 if i == 0 else 0.0)))
		ci.draw_rect(Rect2(x + 3 + f, y + 3, 1, h), color.lightened(0.5))
	draw(ci, "thin" if thin else "bar", Rect2(x, y, w + 17, 11 if thin else 14))

## A key cap. Returns how wide it is.
static func key(ci: CanvasItem, x: float, y: float, label: String, alpha := 1.0) -> float:
	var w := maxf(14, Text.width(label) + 9)
	draw(ci, "key", Rect2(x, y, w, 15), Color(1, 1, 1, alpha))
	Text.draw(ci, x + floorf(w * 0.5) + 1, y + 2, label, Color(GOLD, alpha), Text.SMALL, 1)
	return w

## A text with keys in it, like "Drink [R]".
static func rich(ci: CanvasItem, x: float, y: float, text: String, color := Color.WHITE, align := 0) -> void:
	x = floorf(x - rich_width(text) * 0.5 * align)
	for part: Array in _parts(text):
		if part[1]:
			x += key(ci, x, y - 2, part[0], color.a) + 2
		else:
			Text.draw(ci, x, y, part[0], color)
			x += Text.width(part[0])

static func rich_width(text: String) -> float:
	var w := 0.0
	for part: Array in _parts(text):
		w += maxf(14, Text.width(part[0]) + 9) + 2 if part[1] else float(Text.width(part[0]))
	return w

static func _parts(text: String) -> Array:
	var l := []
	var from := 0
	for m in _keys.search_all(text):
		if m.get_start() > from:
			l.append([text.substr(from, m.get_start() - from), false])
		l.append([m.get_string(1), true])
		from = m.get_end()
	if from < text.length():
		l.append([text.substr(from), false])
	return l
