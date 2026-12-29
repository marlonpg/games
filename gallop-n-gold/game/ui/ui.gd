class_name UI
## Small widget kit. Everything on screen is built from these, so states stay consistent.
const CREAM := Color("f6e8cc"); const DIM := Color("b09cb8"); const GOLD := Color("f4c840"); const GOOD := Color("8cd070"); const BAD := Color("f07c64"); const BLUE := Color("8cb8f0"); const INK := Color("241026")
static var _theme: Theme; static var F: Font; static var H: Font; static var T: Font
static func fs(n: int) -> int: return roundi(n * 1.16 * float(Settings.data.text_scale))
static func box(n: String, m := 12, pad := 14, padv := -1) -> StyleBoxTexture:
	var s := StyleBoxTexture.new(); s.texture = Art.ui(n); s.set_texture_margin_all(m); var v := pad if padv < 0 else padv; s.content_margin_left = pad; s.content_margin_right = pad; s.content_margin_top = v; s.content_margin_bottom = v; return s
static func theme() -> Theme:
	if _theme: return _theme
	F = load("res://assets/fonts/Jersey15.ttf"); H = F; var fv := FontVariation.new(); fv.base_font = load("res://assets/fonts/PixelifySans.ttf"); fv.variation_opentype = {"wght": 700}; T = fv
	var t := Theme.new(); t.default_font = F; t.default_font_size = 26; t.set_color("font_color", "Label", CREAM)
	t.set_stylebox("panel", "PanelContainer", box("panel", 24, 30, 26)); t.set_stylebox("panel", "TooltipPanel", box("card_sel", 9, 14, 10)); t.set_color("font_color", "TooltipLabel", CREAM); t.set_font_size("font_size", "TooltipLabel", 24)
	for k in ["VScrollBar", "HScrollBar"]:
		t.set_stylebox("scroll", k, box("well", 6, 5)); t.set_stylebox("grabber", k, box("btn", 9, 6)); t.set_stylebox("grabber_highlight", k, box("btn_h", 9, 6)); t.set_stylebox("grabber_pressed", k, box("btn_p", 9, 6))
	t.set_stylebox("slider", "HSlider", box("bar_bg", 6, 6, 8)); t.set_stylebox("grabber_area", "HSlider", box("gold", 9, 4, 6)); t.set_stylebox("grabber_area_highlight", "HSlider", box("gold_h", 9, 4, 6)); t.set_icon("grabber", "HSlider", Art.ui("cursor")); t.set_icon("grabber_highlight", "HSlider", Art.ui("cursor"))
	t.set_stylebox("normal", "LineEdit", box("well", 9, 14, 8)); t.set_stylebox("focus", "LineEdit", box("card_sel", 9, 14, 8)); t.set_color("font_color", "LineEdit", CREAM)
	_theme = t; return t

static func label(s: String, size := 26, col := CREAM, head := false, wrap := false) -> Label:
	var l := Label.new(); l.text = s; l.add_theme_font_size_override("font_size", fs(size)); l.add_theme_color_override("font_color", col); l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	if head: theme(); l.add_theme_font_override("font", H); l.add_theme_color_override("font_shadow_color", Color("140c18")); l.add_theme_constant_override("shadow_offset_y", 4); l.add_theme_constant_override("shadow_offset_x", 0)
	if wrap: l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l
static func big(s: String, size := 72, col := CREAM) -> Label: var l := label(s, size, col, true); l.add_theme_color_override("font_outline_color", Color("1c1028")); l.add_theme_constant_override("outline_size", size / 5); l.add_theme_constant_override("shadow_offset_y", size / 12); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; return l
static func button(s: String, cb := Callable(), kind := "btn", size := 26, ic := "") -> Button:
	var b := Button.new(); b.text = s; b.focus_mode = Control.FOCUS_ALL; b.add_theme_font_size_override("font_size", fs(size)); theme(); b.add_theme_font_override("font", H)
	for st in [["normal", kind], ["hover", kind + "_h"], ["pressed", kind + "_p"], ["disabled", "btn_d"]]: b.add_theme_stylebox_override(st[0], box(st[1], 9, 20, 10))
	var fo := box("card_sel", 9, 20, 10); fo.draw_center = false; b.add_theme_stylebox_override("focus", fo)
	var fc := INK if kind == "gold" else CREAM
	for c in ["font_color", "font_hover_color", "font_focus_color"]: b.add_theme_color_override(c, fc)
	b.add_theme_color_override("font_pressed_color", CREAM); b.add_theme_color_override("font_disabled_color", Color("7c6e88"))
	if ic != "": b.icon = Art.icon(ic); b.add_theme_constant_override("icon_max_width", int(size * 1.9)); b.add_theme_constant_override("h_separation", 10)
	b.mouse_entered.connect(func(): if not b.disabled: Audio.sfx("hover", -8))
	b.pressed.connect(func(): Audio.sfx("click"))
	if cb.is_valid(): b.pressed.connect(cb)
	return b
static func icon(n: String, sz := 64, tip := "") -> TextureRect: var t := TextureRect.new(); t.texture = Art.icon(n); t.custom_minimum_size = Vector2(sz, sz); t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; t.tooltip_text = tip; t.mouse_filter = Control.MOUSE_FILTER_PASS; return t
static func row(kids := [], sep := 12) -> Container: var h := HBoxContainer.new(); h.add_theme_constant_override("separation", sep); return _fill(h, kids)
static func col(kids := [], sep := 10) -> Container: var v := VBoxContainer.new(); v.add_theme_constant_override("separation", sep); return _fill(v, kids)
static func grid(n: int, kids := [], sep := 12) -> Container: var g := GridContainer.new(); g.columns = n; g.add_theme_constant_override("h_separation", sep); g.add_theme_constant_override("v_separation", sep); return _fill(g, kids)
static func _fill(c: Container, kids: Array) -> Container:
	for k in kids: c.add_child(k)
	return c
static func grow(c: Control, v := false) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	if v: c.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return c
static func gap(h := 1) -> Control: var c := Control.new(); c.size_flags_horizontal = Control.SIZE_EXPAND_FILL; c.custom_minimum_size.y = h; return c
static func card(kid: Control, style := "card", pad := 16) -> PanelContainer: var p := PanelContainer.new(); p.add_theme_stylebox_override("panel", box(style, 24 if style == "panel" else 9, pad, pad - 4)); p.add_child(kid); return p
static func click_card(kid: Control, cb: Callable, sel := false) -> PanelContainer:
	var p := card(kid, "card_sel" if sel else "card"); p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND; p.focus_mode = Control.FOCUS_ALL
	pass_mouse(kid)
	var set := func(on: bool): if not sel: p.add_theme_stylebox_override("panel", box("card_hover" if on else "card", 9, 16, 12))
	p.mouse_entered.connect(func(): set.call(true); Audio.sfx("hover", -10)); p.mouse_exited.connect(func(): set.call(false)); p.focus_entered.connect(func(): set.call(true)); p.focus_exited.connect(func(): set.call(false))
	p.gui_input.connect(func(e: InputEvent): if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT or e.is_action_pressed("ui_accept"): Audio.sfx("click"); cb.call())
	return p
static func pass_mouse(c: Node) -> void:
	if c is Control and not c is BaseButton: c.mouse_filter = Control.MOUSE_FILTER_PASS if c.tooltip_text != "" else Control.MOUSE_FILTER_IGNORE
	for k in c.get_children(): pass_mouse(k)
static func bar(v: float, mx := 100.0, col := GOOD, w := 200, hgt := 22, mark := -1.0) -> Control: var b := Bar.new(); b.value = v; b.maxv = mx; b.color = col; b.mark = mark; b.custom_minimum_size = Vector2(w, hgt); return b
static func heat(v: float) -> Color: return BAD if v < 35 else (GOLD if v < 62 else GOOD)
static func scroll(kid: Control) -> ScrollContainer: var s := ScrollContainer.new(); s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.size_flags_vertical = Control.SIZE_EXPAND_FILL; s.size_flags_horizontal = Control.SIZE_EXPAND_FILL; kid.size_flags_horizontal = Control.SIZE_EXPAND_FILL; var m := MarginContainer.new(); m.add_theme_constant_override("margin_right", 14); m.size_flags_horizontal = Control.SIZE_EXPAND_FILL; m.size_flags_vertical = Control.SIZE_EXPAND_FILL; m.add_child(kid); s.add_child(m); return s
static func clear(n: Node) -> void: for c in n.get_children(): n.remove_child(c); c.queue_free()
static func swatch(silks: Dictionary, sz := 40) -> Control: var s := Silk.new(); s.silks = silks; s.custom_minimum_size = Vector2(sz, sz); return s
static func pop(c: Control) -> void:   ## entrance used by every panel
	if Settings.data.reduced_motion: return
	c.pivot_offset = c.size / 2; c.scale = Vector2(.94, .94); c.modulate.a = 0; var t := c.create_tween().set_parallel(); t.tween_property(c, "scale", Vector2.ONE, .18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_property(c, "modulate:a", 1.0, .12)
static func ordinal(n: int) -> String: return str(n) + ("th" if n % 100 in [11, 12, 13] else ["th", "st", "nd", "rd", "th", "th", "th", "th", "th", "th"][n % 10])

class Bar extends Control:
	var value := 0.0:
		set(v):
			value = v; queue_redraw()
	var color := Color.GREEN:
		set(v):
			color = v; queue_redraw()
	var maxv := 100.0
	var mark := -1.0; var shown := -1.0
	func _ready() -> void: mouse_filter = MOUSE_FILTER_PASS
	func _draw() -> void:
		draw_style_box(UI.box("bar_bg", 6, 0), Rect2(Vector2.ZERO, size)); var w := (size.x - 6) * clampf(value / maxv, 0, 1); w = floorf(w / 3) * 3
		if mark >= 0: draw_rect(Rect2(3, 3, (size.x - 6) * clampf(mark / maxv, 0, 1), size.y - 6), Color(color, .28))
		if w > 0: draw_texture_rect(Art.ui("bar_fill"), Rect2(3, 3, w, size.y - 6), false, color)
class Silk extends Control:
	var silks := {}
	func _ready() -> void: mouse_filter = MOUSE_FILTER_PASS
	func _draw() -> void:   ## jersey emblem on a 12 px grid
		var u := size.x / 12.0; var a := Color(silks.a); var b := Color(silks.b); var d: String = silks.design
		for y in 12: for x in 12:
			var body := x >= 3 and x < 9 and y >= 2; var arm := (x < 3 or x >= 9) and y >= 2 and y < 7 and (x + y > 3 and (11 - x) + y > 3); if not body and not arm: continue
			var fx := (x - 3) / 6.0; var fy := (y - 2) / 10.0; var s := false
			match d:
				"hoops": s = int(fy * 5) % 2 == 1
				"stripes": s = x % 2 == 0
				"sash": s = absf(fx - fy) < .2
				"star": s = absf(x - 5.5) + absf(y - 6.5) < 3
				"checks": s = (x / 2 + y / 2) % 2 == 0
				"halves": s = x >= 6
				"chevrons": s = int(y + absf(x - 5.5)) % 4 < 2
				"spots": s = x % 3 == 1 and y % 3 == 1
				"quarters": s = (x >= 6) != (y >= 7)
			var c := (b if s else a) if body else (b if d not in ["plain", "hoops"] else a)
			draw_rect(Rect2(x * u, y * u, u + .5, u + .5), c.darkened(.22) if x in [0, 11, 8] or y == 11 else c)
		draw_rect(Rect2(4 * u, 0, 4 * u, 2 * u), Color(silks.cap))
