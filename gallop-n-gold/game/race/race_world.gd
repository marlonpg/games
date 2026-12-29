class_name RaceWorld extends Node2D
## 640x360 race scenery. Every layer has a pixels-per-metre factor, so parallax and the finish line agree.
const PPM := 37.0; const CX := 236.0; const LANE_H := 11.0; const LANE0_Y := 304.0; const TOP_Y := 208.0
const SKY := {"day": ["3c78c8", "84bce8", "e8f0dc", "fff4d0", .16, .30, 0.0, Color(1, 1, 1), Color(1, 1, 1)], "dusk": ["48508c", "d88c78", "f8d08c", "ffd890", .74, .42, 0.0, Color(1.0, .90, .82), Color(.92, .74, .76)],
	"sunset": ["503c84", "e87868", "fcc470", "ffe0a0", .70, .44, .1, Color(1.03, .90, .80), Color(.95, .70, .68)], "night": ["0c1030", "24306c", "4c5498", "d8e4ff", .2, .16, .9, Color(.72, .76, 1.0), Color(.30, .34, .58)]}
var cam := 0.0; var distance := 1000.0; var course := {}; var sky := "day"; var sky_rect: ColorRect; var layers: Array = []; var track: Node2D; var front: Node2D; var fx: Node2D; var actors: Node2D; var bits: Array = []; var t := 0.0; var tint: CanvasModulate; var gate_open := 0.0; var clouds: Array = []; var bend := 0.0; var flash := 0.0; var rain := false; var confetti: Array = []; var mark := Vector2(-99, 0)
class Layer extends Node2D:
	var w: RaceWorld; var f: Callable
	func _draw() -> void: f.call(self)
func _mk(f: Callable, col := Color.WHITE) -> Layer: var l := Layer.new(); l.w = self; l.f = f; l.modulate = col; add_child(l); layers.append(l); return l
func setup(c: Dictionary, dist: float) -> RaceWorld:
	course = c; distance = dist; sky = c.sky; var s: Array = SKY[sky]; var near: Color = s[7]; var far: Color = s[8]
	sky_rect = ColorRect.new(); sky_rect.size = Vector2(640, 360); var m := ShaderMaterial.new(); m.shader = load("res://game/shaders/sky.gdshader"); sky_rect.material = m; add_child(sky_rect)
	for p in [["top", 0], ["mid", 1], ["low", 2], ["sun_col", 3]]: m.set_shader_parameter(p[0], Color(s[p[1]]))
	m.set_shader_parameter("sun", Vector2(s[4], s[5])); m.set_shader_parameter("stars", s[6]); m.set_shader_parameter("horizon", .56)
	for i in 6: clouds.append([randf() * 900, randf_range(12, 88), i % 5, randf_range(1.5, 4)])
	_mk(_clouds, far.lerp(Color.WHITE, .35 if sky != "night" else 0.0))
	_mk(func(l): _tile(l, "bg_mount_far", 58, .9), far.lerp(Color(s[1]), .25)); _mk(func(l): _tile(l, "bg_mount_mid", 98, 1.9), far.lerp(Color(s[1]), .12)); _mk(func(l): _tile(l, "bg_hills", 128, 4.0), far); _mk(func(l): _tile(l, "bg_fields", 152, 7.0), far)
	_mk(func(l): _tile(l, "bg_trees_far", 108, 13.0), far.lerp(near, .4)); _mk(_mid, near); track = _mk(_track, near)
	actors = Node2D.new(); actors.y_sort_enabled = true; actors.modulate = near.lerp(Color.WHITE, .35); add_child(actors); fx = _mk(_fx, near.lerp(Color.WHITE, .3)); front = _mk(_front, near); _mk(_light); return self
func sx(m: float, ppm := PPM) -> float: return roundf((m - cam) * ppm + CX)
static func lane_y(l: float) -> float: return LANE0_Y - l * LANE_H
func _tile(l: Node2D, n: String, y: float, ppm: float) -> void:
	var tx := Art.sprite(n); var w := tx.get_width(); var x := -fposmod(roundf(cam * ppm), w)
	while x < 640: l.draw_texture(tx, Vector2(x, y)); x += w
func _clouds(l: Node2D) -> void:
	for c in clouds: var x := fposmod(c[0] - cam * .4 + t * c[3], 860.0) - 200; l.draw_texture(Art.sprite("bg_cloud%d" % c[2]), Vector2(roundf(x), c[1]))
func _spr(l: Node2D, n: String, x: float, y: float, col := Color.WHITE) -> void:
	var s: Dictionary = Db.sprites[n]; if x < -300 or x > 940: return
	l.draw_texture(Art.sprite(n), Vector2(roundf(x - s.ox), roundf(y - s.oy)), col)
func _mid(l: Node2D) -> void:   # infield: lawn, near trees, grandstand along the home straight, tote board
	var v := Art.sprite("bg_verge"); var x := -fposmod(roundf(cam * 26), 512.0)
	while x < 640: l.draw_texture_rect_region(v, Rect2(x, 190, 512, 24), Rect2(0, 20, 512, 24)); x += 512
	var home := func(m: float) -> bool: return fposmod(m - distance + 190, float(Db.race.loop)) < 270.0
	var w := 960.0; var tx := Art.sprite("bg_trees_near"); var st := int(course.stand) == 1; x = -fposmod(roundf(cam * 20), w)
	while x < 640:
		for i in 4: var wx: float = cam + (x + i * 240 + 120 - CX) / 20.0; if not (st and home.call(wx)): l.draw_texture_rect_region(tx, Rect2(x + i * 240, 46, 240, 150), Rect2(i * 240, 0, 240, 150))
		x += w
	if st:   # bays are 8 m wide at 22 px/m
		var i0 := int(floorf((cam - CX / 22.0) / 8.0)) - 1
		for i in range(i0, i0 + 7): if home.call(i * 8.0): l.draw_texture(Art.sprite("c_stand%d" % (int(t * 5 + i) % 4)), Vector2(roundf((i * 8.0 - cam) * 22 + CX), 2))
		_spr(l, "c_tote", (distance + 40 - cam) * 24 + CX, 200)
	else: _spr(l, "c_tote", (distance + 14 - cam) * 24 + CX, 200)
	for k in range(-1, 4): _spr(l, "c_hedge", fposmod(roundf(-cam * 30), 128.0) + k * 128 + 200 - 200, 207)
	for i in 4: _flag(l, (distance - 14 + i * 9 - cam) * 30 + CX, 206, i)
func _flag(l: Node2D, x: float, y: float, i: int) -> void:
	if x < -60 or x > 700: return
	_spr(l, "c_flagpole", x, y); var c := Color(Db.colors[[0, 7, 2, 4][i]])
	for k in 22: var o := sin(t * 5 + k * .42 + i) * (k * .12); l.draw_rect(Rect2(roundf(x) + 1 + k, roundf(y - 188 + o), 1, 13), c.darkened(.18 if cos(t * 5 + k * .42 + i) > 0 else 0.0))
func _track(l: Node2D) -> void:
	var s := Art.sprite("bg_" + ("dirt" if course.surface == "dirt" else "turf")); var x := -fposmod(roundf(cam * PPM), 512.0)
	while x < 640: l.draw_texture_rect_region(s, Rect2(x, TOP_Y, 512, 116), Rect2(0, 6, 512, 116)); x += 512
	l.draw_rect(Rect2(0, TOP_Y, 640, 1), Color(0, 0, 0, .25)); l.draw_rect(Rect2(0, TOP_Y + 1, 640, 2), Color(1, 1, 1, .16))
	# far rail
	_rail(l, TOP_Y + 3, 1.0, .82)
	var f := sx(distance)   # chequered finish line across the track
	if f > -20 and f < 660: for r in 13: for c in 2: l.draw_rect(Rect2(f + c * 5 + (12 - r) * 1.0 - 6, TOP_Y + 4 + r * 8.4, 5, 8.4), Color.WHITE if (r + c) % 2 == 0 else Color("1c1830"))
	for m in range(200, int(distance), 200): var px := sx(distance - m); if px > -40 and px < 680: _spr(l, "c_post", px, TOP_Y + 4); _num(l, str(m), Vector2(px, TOP_Y - 103))
	_spr(l, "c_finish", f + 8, TOP_Y + 3)
func _num(l: Node2D, s: String, p: Vector2) -> void: UI.theme(); l.draw_string(UI.H, p + Vector2(-20, 4), s, HORIZONTAL_ALIGNMENT_CENTER, 40, 11, Color("281838"))
func _rail(l: Node2D, y: float, sc: float, a := 1.0) -> void:
	var tx := Art.sprite("c_rail"); var x := -fposmod(roundf(cam * PPM * sc), 89.0)
	while x < 660: l.draw_texture(tx, Vector2(x, y - 48), Color(a, a, a)); x += 89
func gates(sim: RaceSim) -> void:   # stalls stand at 0 m, one per runner
	for r in sim.runners:
		var g := Node2D.new(); g.name = "gate%d" % r.gate; var n := Sprite2D.new(); var s: Dictionary = Db.sprites["c_gate"]; n.texture = Art.sprite("c_gate"); n.centered = false; n.offset = Vector2(-s.ox, -s.oy); g.add_child(n)
		var d := Sprite2D.new(); var q: Dictionary = Db.sprites["c_gatedoor"]; d.texture = Art.sprite("c_gatedoor"); d.centered = false; d.offset = Vector2(-q.ox, -q.oy); d.position = Vector2(58, 0); d.name = "door"; g.add_child(d)
		if r.gate % 2 == 1: var stripe := ColorRect.new(); stripe.color = Color("f0ece0"); stripe.position = Vector2(-s.ox + 2, -s.oy + 1); stripe.size = Vector2(110, 12); g.add_child(stripe)
		g.position.y = lane_y(r.gate) + 2; g.set_meta("m", -.1); actors.add_child(g)
func clods(x: float, y: float, power: float, dirt: bool) -> void:
	if bits.size() > 260: return
	for i in (3 if dirt else 2): bits.append([x + randf_range(-3, 3), y, randf_range(-70, -10) * power, randf_range(-95, -30) * power, randf_range(.25, .6), y, Color(["8a5c3c", "bc8c5a", "6c4028"][randi() % 3]) if dirt or randf() < .4 else Color(["2f7440", "58a450"][randi() % 2]), randi_range(1, 2), 0])
	if dirt: bits.append([x - 4, y - 2, randf_range(-30, -8), randf_range(-12, -4), .7, y + 99, Color(.85, .68, .48, .30), randi_range(5, 9), 1])
func cheer(n := 130) -> void: for i in n: confetti.append([randf() * 640, randf_range(-160, 0), randf_range(-14, 14), randf_range(30, 74), Color(Db.colors[randi() % 12]), randf() * TAU])
func _fx(l: Node2D) -> void:
	var a := Vector2(roundf(mark.x) + 4, roundf(mark.y) - 98 + roundf(sin(t * 5) * 1.6))   # pointer over the horse being followed
	l.draw_colored_polygon([a + Vector2(-6, -7), a + Vector2(6, -7), a + Vector2(0, 2)], Color("281838")); l.draw_colored_polygon([a + Vector2(-4, -6), a + Vector2(4, -6), a], Color("f4c840"))
	for b in bits:
		var c: Color = b[6]
		if b[8] == 1: c.a *= clampf(b[4] / .7, 0, 1); l.draw_circle(Vector2(roundf(b[0]), roundf(b[1])), b[7] * (1.5 - b[4]), c, true, -1, false)
		else: l.draw_rect(Rect2(roundf(b[0]), roundf(b[1]), b[7], b[7]), c)
	for c in confetti: l.draw_rect(Rect2(roundf(c[0] + sin(c[5] + t * 3) * 6), roundf(c[1]), 2 + int(sin(c[5] + t * 9) > 0), 2), c[4])
func _front(l: Node2D) -> void:
	_rail(l, LANE0_Y + 27, 1.0)
	var v := Art.sprite("bg_verge"); var x := -fposmod(roundf(cam * PPM * 1.12), 512.0)
	while x < 640: l.draw_texture_rect_region(v, Rect2(x, 330, 512, 40), Rect2(0, 60, 512, 40), Color(.82, .86, .86)); x += 512
	for i in 9: var p := fposmod(i * 151.0 - cam * PPM * 1.22, 1359.0) - 100; _spr(l, ["flowers0", "grass1", "bush1", "grass0", "flowers3", "grass2", "flowers1", "bush0", "grass3"][i], p, 350 + (i % 3) * 5)
func _light(l: Node2D) -> void:
	if sky == "night": for i in 5: var x := fposmod(i * 230.0 - cam * 30, 1150.0) - 200; var g := Art.ui("light"); l.draw_texture_rect(g, Rect2(x - 130, 120, 380, 250), false, Color(1, .93, .72, .13)); l.draw_texture_rect(g, Rect2(x + 10, 14, 90, 60), false, Color(1, .96, .8, .75)); l.draw_rect(Rect2(x + 48, 40, 14, 5), Color(1, 1, .94))
	if rain: for i in 90: var a := fposmod(i * 73.7 - t * 260 - cam * 9, 700.0); var b := fposmod(i * 41.3 + t * 620, 380.0); l.draw_line(Vector2(a, b), Vector2(a - 3, b + 9), Color(.8, .88, 1, .30), 1)
	if flash > 0: l.draw_rect(Rect2(0, 0, 640, 360), Color(1, 1, 1, flash))
func step(dt: float, dv: float) -> void:   # dv: how far the camera moved in px this frame
	t += dt; flash = maxf(0, flash - dt * 2.2)
	for b in bits: b[0] += b[2] * dt - dv; b[1] += b[3] * dt; b[4] -= dt; if b[8] == 0: b[3] += 330 * dt; if b[1] > b[5]: b[1] = b[5]; b[2] = 0
	bits = bits.filter(func(b): return b[4] > 0)
	for c in confetti: c[0] += c[2] * dt; c[1] += c[3] * dt
	confetti = confetti.filter(func(c): return c[1] < 370)
	for l in layers: l.queue_redraw()
	for g in actors.get_children(): if g.has_meta("m"): g.position.x = sx(g.get_meta("m")) - 6; g.visible = g.position.x > -120; g.get_node("door").visible = gate_open <= 0
