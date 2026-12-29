extends GamePanel
var rider: Jockey; var s := {}
func _init() -> void: title = "Stable silks"; ic = "silks"
class Jockey extends Control:
	var h: Horse; var t := 0.0; var mat: ShaderMaterial; var inner: Control
	func _ready() -> void: clip_contents = true; inner = Control.new(); inner.set_anchors_and_offsets_preset(PRESET_FULL_RECT); inner.draw.connect(_h); add_child(inner); recolor()
	func recolor() -> void: inner.material = Art.horse_material(h)
	func _process(d: float) -> void: t += d; inner.queue_redraw(); queue_redraw()
	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO, size), Color("7cb4e4")); draw_rect(Rect2(0, size.y * .5, size.x, size.y), Color("3c8048")); draw_rect(Rect2(0, size.y * .66, size.x, size.y), Color("58a450")); var tx := Art.sprite("bg_trees_near"); for i in 3: draw_texture_rect_region(tx, Rect2(-fposmod(t * 260, 480.0) + i * 480, size.y * .62 - 300, 480, 300), Rect2(0, 0, 240, 150))
		var x := -fposmod(t * 900, 240.0)
		while x < size.x: draw_rect(Rect2(x, size.y * .60, 240, 9), Color("f4f4f0")); draw_rect(Rect2(x, size.y * .60, 9, 66), Color("c8c8d4")); draw_rect(Rect2(x, size.y * .9, 120, 60), Color("4c9848")); x += 240
	func _h() -> void:
		var r := Art.region(h.breed + "_race", "gallop_l", t * 2.1); var z := 5.0
		for l in ["body", "tack", "rider"]: inner.draw_texture_rect_region(Art.sheet(h.breed + "_race", l), Rect2((size.x - 160 * z) / 2, size.y - 112 * z + 10, 160 * z, 112 * z), r)
func build() -> void:
	s = Game.silks; var h: Horse = Game.horses[0] if not Game.horses.is_empty() else Horse.generate(Game.rng, 30)
	for x in Game.horses: if x.is_adult(Game.day): h = x; break
	rider = Jockey.new(); rider.h = h; rider.custom_minimum_size = Vector2(800, 0); UI.grow(rider, true); var v := UI.col([UI.label("These are the colours you race in, on the track and on the course map.", 23, UI.DIM, false, true), UI.label("Pattern", 26, UI.GOLD, true)], 10); var g := UI.grid(5, [], 8); v.custom_minimum_size.x = 700
	for d in Db.silks: var q := s.duplicate(); q.design = d; g.add_child(UI.click_card(UI.col([UI.swatch(q, 84), UI.label(d.capitalize(), 20)], 2), func(): s.design = d; Game.changed.emit(), s.design == d))
	v.add_child(g)
	for c in [["a", "Main colour"], ["b", "Second colour"], ["cap", "Cap"]]:
		v.add_child(UI.label(c[1], 24, UI.GOLD, true)); var r := UI.grid(18, [], 4)
		for k in Db.colors:
			var b := Button.new(); b.custom_minimum_size = Vector2(35, 35); for st in ["normal", "hover", "pressed", "focus"]: var f := StyleBoxFlat.new(); f.bg_color = Color(k); f.set_border_width_all(4 if s[c[0]] == k or st != "normal" else 0); f.border_color = Color.WHITE if s[c[0]] == k or st == "focus" else UI.GOLD; b.add_theme_stylebox_override(st, f)
			b.pressed.connect(func(): s[c[0]] = k; Audio.sfx("click"); Game.changed.emit()); r.add_child(b)
		v.add_child(r)
	var row := UI.row([rider, v], 24); UI.grow(row, true); body.add_child(row)
