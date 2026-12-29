class_name Kit
## Shared look: pixel nine-slices, font and small widget builders.

const INK := Color("33202c")
const CREAM := Color("fffbee")
const DIM := Color(0.08, 0.05, 0.1, 0.62)

static func font() -> Font:
	return load("res://assets/fonts/Jersey15-Regular.ttf")

static func tex(name: String) -> Texture2D:
	return load("res://assets/art/ui/%s.png" % name)

static func box(name: String, margin := 15, pad := 24, bottom_extra := 0) -> StyleBoxTexture:
	var s := StyleBoxTexture.new()
	s.texture = tex(name)
	s.set_texture_margin_all(margin)
	s.texture_margin_bottom = margin + bottom_extra
	s.set_content_margin_all(pad)
	s.content_margin_bottom = pad + bottom_extra
	return s

static func label(text: String, size := 44, color := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", font())
	l.add_theme_font_size_override("font_size", int(size * 1.3))
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

static func button(text: String, on_press: Callable, style := "btn_green", icon := "", size := 50) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(140, 140)
	b.focus_mode = Control.FOCUS_NONE
	if icon != "":
		b.icon = tex(icon)
		b.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT if text != "" else HORIZONTAL_ALIGNMENT_CENTER
	b.add_theme_constant_override("h_separation", 24)
	b.add_theme_font_override("font", font())
	b.add_theme_font_size_override("font_size", int(size * 1.3))
	var dark := style in ["btn_cream"]
	for k in ["font_color", "font_hover_color", "font_pressed_color"]:
		b.add_theme_color_override(k, INK if dark else CREAM)
	if not dark:
		b.add_theme_color_override("font_outline_color", INK)
		b.add_theme_constant_override("outline_size", 10)
	var normal := box(style, 12, 28 if text != "" else 20, 9)
	var pressed: StyleBoxTexture = normal.duplicate()
	pressed.modulate_color = Color(0.85, 0.82, 0.85)
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", normal)
	b.add_theme_stylebox_override("pressed", pressed)
	b.add_theme_stylebox_override("disabled", box("btn_off", 12, 28 if text != "" else 20, 9))
	b.pressed.connect(func(): Audio.play("tap"); on_press.call())
	return b

static func panel(style := "panel_paper", pad := 48) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", box(style, 15, pad))
	return p

static func vbox(gap := 28) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	return v

static func hbox(gap := 24) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", gap)
	return h

static func full(c: Control) -> Control:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return c

## Notch / rounded-corner insets, converted to viewport units: (top, bottom).
static func safe_insets(node: Node) -> Vector2:
	if not OS.has_feature("mobile"):
		return Vector2.ZERO
	var win := Vector2(DisplayServer.window_get_size())
	var safe := DisplayServer.get_display_safe_area()
	var k := node.get_viewport().get_visible_rect().size.y / maxf(1.0, win.y)
	return Vector2(maxf(0, safe.position.y), maxf(0, win.y - safe.end.y)) * k
