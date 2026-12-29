class_name RaceView extends Control
## A race from the stalls to the result card. The sim decides everything; this node shows it and forwards input.
signal finished(summary: Dictionary)
var race: Dictionary; var sim: RaceSim; var world: RaceWorld; var me: RaceSim.Runner; var focus: RaceSim.Runner; var nodes := {}; var vp: SubViewport; var post: ShaderMaterial
var state := "gate"; var clock := 0.0; var hud: Control; var w := {}; var order_box: Control; var slow := 1.0; var acc := 0.0; var shake := 0.0; var said := {}; var said_t := 0.0; var auto := false; var last_place := 0; var photo := false; var gauge := 0.0; var last_cam := 0.0; var skip := false; var crowd_t := 0.0
var jockey := false
func setup(r: Dictionary, let_jockey := false) -> RaceView: race = r; jockey = let_jockey; return self
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); theme = UI.theme(); sim = RaceSim.new().setup(Races.entries(race).map(func(e): e.player = e.player and not jockey; return e), race.distance, int(race.seed), race.surface); var c := Db.course(race.course)
	var box := TextureRect.new(); box.set_anchors_and_offsets_preset(PRESET_FULL_RECT); vp = SubViewport.new(); vp.size = Vector2i(640, 360); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST; add_child(vp); box.texture = vp.get_texture(); box.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; box.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR; box.mouse_filter = MOUSE_FILTER_IGNORE
	post = ShaderMaterial.new(); post.shader = load("res://game/shaders/post.gdshader"); box.material = post; add_child(box); if c.sky == "night": post.set_shader_parameter("bloom", .9)
	world = RaceWorld.new().setup(c, race.distance); world.rain = c.sky == "day" and int(race.seed) % 7 == 0; vp.add_child(world)
	for x in sim.runners:
		if x.is_player: me = x
		var n := RaceHorse.new().setup(x.horse); n.phase = randf(); n.z_index = 0; world.actors.add_child(n); nodes[x] = n; n.hoof.connect(_hoof.bind(x))
	focus = me if me else sim.runners[0]
	for x in sim.runners: if x.hid == int(race.entry): focus = x
	for b in Game.bets: if int(b.race) == int(race.id): for x in sim.runners: if x.hid == int(b.horse) and me == null: focus = x
	world.gates(sim); world.cam = 0.0; _hud(); _place(0); Audio.play_music("", false); Audio.ambience({"crowd": .55 if c.stand else .25, "wind": .15, "rain": .5 if world.rain else 0.0}); say("The horses are loading for the %s." % race.name)

func _hud() -> void:
	hud = Control.new(); hud.set_anchors_and_offsets_preset(PRESET_FULL_RECT); hud.mouse_filter = MOUSE_FILTER_IGNORE; add_child(hud)
	var tl := UI.card(UI.col([], 2), "hud", 24); tl.position = Vector2(28, 24); hud.add_child(tl); var v: Container = tl.get_child(0); w.place = UI.label("-", 76, UI.CREAM, true); w.of = UI.label("", 30, UI.DIM); w.time = UI.label("0.0", 30, UI.CREAM)
	v.add_child(UI.row([w.place, UI.col([w.of, w.time], 0)], 18))
	var top := UI.card(UI.col([], 4), "hud", 18); top.position = Vector2(620, 24); top.custom_minimum_size = Vector2(680, 0); hud.add_child(top); w.left = UI.label("", 26, UI.CREAM, true); w.sect = UI.label("", 22, UI.GOLD); w.prog = Progress.new(); w.prog.view = self; w.prog.custom_minimum_size = Vector2(640, 30); top.get_child(0).add_child(UI.row([w.left, UI.gap(), w.sect])); top.get_child(0).add_child(w.prog)
	var mm := Minimap.new(); mm.sim = sim; mm.focus = focus; mm.size = Vector2(500, 330); mm.position = Vector2(1920 - 528, 24); hud.add_child(mm)
	order_box = UI.card(UI.col([], 2), "hud", 14); order_box.position = Vector2(28, 168); order_box.custom_minimum_size = Vector2(430, 0); hud.add_child(order_box); w.rows = []
	for i in sim.runners.size(): var n := UI.label(str(i + 1), 22, UI.DIM, true); n.custom_minimum_size.x = 28; var s := UI.swatch(Art.silks_of(sim.runners[i].horse), 26); var a := UI.grow(UI.label("", 22)); var g := UI.label("", 20, UI.DIM); var q := UI.row([n, s, a, g], 10); order_box.get_child(0).add_child(q); w.rows.append([n, s, a, g])
	w.say = UI.big("", 38); w.say.position = Vector2(460, 158); w.say.size = Vector2(900, 60); hud.add_child(w.say); w.big = UI.big("", 150, UI.GOLD); w.big.position = Vector2(360, 330); w.big.size = Vector2(1200, 180); hud.add_child(w.big)
	if me:
		var pan := UI.card(UI.col([], 4), "panel", 26); pan.position = Vector2(270, 946); pan.custom_minimum_size = Vector2(1380, 0); hud.add_child(pan); w.pan = pan; var pc: Container = pan.get_child(0)
		w.stam = UI.bar(100, 100, UI.GOOD, 330, 30); w.stam.size_flags_vertical = SIZE_SHRINK_CENTER; w.stx = UI.label("Stamina", 24, UI.CREAM, true); w.stx.custom_minimum_size.x = 160; w.note = UI.label("", 24, UI.GOLD); w.note.custom_minimum_size.x = 150
		w.pace = []; var pr := UI.row([], 6)
		for i in 3: var b := UI.card(UI.label(["Hold", "Steady", "Push"][i], 26, UI.CREAM, true), "tab", 18); b.custom_minimum_size = Vector2(106, 0); b.get_child(0).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; pr.add_child(b); w.pace.append(b)
		w.gauge = Gauge.new(); w.gauge.view = self; w.gauge.custom_minimum_size = Vector2(300, 52); pc.add_child(UI.row([w.stx, w.stam, w.note, pr, UI.grow(w.gauge)], 14))
		w.keys = UI.label("%s / %s  change pace      %s / %s  change lane      %s  burst when the marker is in the gold" % [Settings.key_name("pace_down"), Settings.key_name("pace_up"), Settings.key_name("lane_out"), Settings.key_name("lane_in"), Settings.key_name("burst")], 20, UI.DIM); w.keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; pc.add_child(w.keys)
	else: var q := UI.button("Skip to result", func(): skip = true, "btn", 24); q.position = Vector2(860, 980); hud.add_child(q)

func _hoof(k: int, r: RaceSim.Runner) -> void:
	var n: RaceHorse = nodes[r]; var dirt: bool = race.surface == "dirt"
	if n.position.x > -40 and n.position.x < 680: world.clods(n.position.x + [-22, -14, 18, 26][k % 4], n.position.y - 1, clampf(r.v / 16.0, .2, 1.1), dirt)
	var d := absf(r.s - focus.s) + absf(r.lane - focus.lane) * 1.5
	if r == focus or d < 9 and randf() < .45: Audio.sfx("hoof_%s%d" % ["dirt" if dirt else "turf", randi() % 4], (-4.0 if r == focus else -12.0) - d * .5, .92 + .06 * k, .07)

func say(s: String, col := UI.CREAM) -> void: w.say.text = s; w.say.add_theme_color_override("font_color", col); said_t = 3.4; w.say.modulate.a = 1
func once(k: String, s: String, col := UI.CREAM) -> void: if not said.has(k): said[k] = true; say(s, col)
func big(s: String, col := UI.GOLD, dur := 1.0) -> void: w.big.text = s; w.big.add_theme_color_override("font_color", col); w.big.modulate.a = 1; w.big.scale = Vector2(1.35, 1.35); w.big.pivot_offset = w.big.size / 2; var t := create_tween(); t.tween_property(w.big, "scale", Vector2.ONE, .22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT); t.tween_interval(dur * .6); t.tween_property(w.big, "modulate:a", 0.0, .3)

func _unhandled_input(e: InputEvent) -> void:
	if me == null or e.is_echo(): return
	if state == "gate" and e.is_action_pressed("burst"): return
	if state != "run" or me.finish >= 0: return
	for a in [["pace_up", "pace_up"], ["pace_down", "pace_down"], ["lane_in", "in"], ["lane_out", "out"]]: if e.is_action_pressed(a[0]): if sim.command(me, a[1]): Audio.sfx("hover", -4)
	if e.is_action_pressed("burst"):
		if sim.time < .45 and not said.has("jump"): said["jump"] = true; me.react = sim.time; me.v += 2.4; Audio.sfx("good"); big("Great start!", UI.GOOD, .7); return
		var p := power()
		if sim.command(me, "burst", p):
			Audio.sfx("whoosh", 2, 1.1 + p * .3); shake = .5
			if p > .8: big("Perfect!", UI.GOLD, .6); Audio.sfx("star", -3)
		else: Audio.sfx("bad", -10)
func power() -> float: return 1.0 if absf(gauge - .5) < .11 else (.4 if absf(gauge - .5) < .24 else 0.0)

func _process(dt: float) -> void:
	clock += dt; said_t -= dt; if said_t < 0: w.say.modulate.a = move_toward(w.say.modulate.a, 0, dt * 2)
	var d := dt * slow; gauge = .5 + .5 * sin(clock * 4.4 - PI / 2)
	match state:
		"gate":
			var n := int(clock); if clock > 1.2 and n != int(clock - dt) and n >= 2 and n <= 4: big(str(5 - n)); Audio.sfx("count")
			if me and n == 2: once("tip", "Press %s as the gates open for a flying start." % Settings.key_name("burst"))
			if clock >= 5.0 or skip or auto and clock > .3: state = "run"; sim.start(); world.gate_open = 1; Audio.sfx("bell"); Audio.sfx("gate", 3); big("GO!", UI.GOOD, .8); say("And they're off!"); Audio.play_music("race"); shake = .6
		"run", "done":
			acc += d
			while acc >= RaceSim.DT and not sim.done: sim.tick(); acc -= RaceSim.DT
			if sim.done: for r in sim.runners: r.v = move_toward(r.v, 5.0, d * 2.2); r.s += r.v * d
			_story()
			if skip: while not sim.done: sim.tick(.05)
			var done_t: float = sim.order[0].finish if me == null else me.finish
			if state == "run" and (sim.done or done_t >= 0 and sim.time > done_t + 5.0): while not sim.done: sim.tick(.05)
			if state == "run" and sim.done: state = "done"; get_tree().create_timer(.6 if skip else 1.4).timeout.connect(_finish)
	for r in sim.runners: var n: RaceHorse = nodes[r]; n.set_speed(r.v if state != "gate" else 0.0, d, sim.bend_at(r.s) > 0)
	_place(d); _update_hud(dt)

func _place(d: float) -> void:
	var tgt := focus.s + (1.2 if focus.finish < 0 else -1.0) + clampf((focus.v - 14) * .15, -1, 1); if state == "gate": tgt = 1.6 + maxf(0, 2.2 - clock) * 4.0
	world.cam = lerpf(world.cam, tgt, 1 - exp(-d * 7.0)) if d > 0 else tgt; if state == "run" and absf(world.cam - tgt) > 6: world.cam = tgt
	var px: float = (world.cam - last_cam) * RaceWorld.PPM; last_cam = world.cam
	for r in sim.runners: var n: RaceHorse = nodes[r]; n.position = Vector2(world.sx(r.s) - 34, RaceWorld.lane_y(r.lane)); n.visible = n.position.x > -110 and n.position.x < 760
	world.mark = nodes[focus].position if focus else Vector2(-99, 0); world.step(d, px); shake = maxf(0, shake - d * 1.6); vp.canvas_transform.origin = Vector2(randf_range(-1, 1), randf_range(-1, 1)).round() * ceilf(shake * 2) if shake > 0 and not Settings.data.reduced_motion else Vector2.ZERO
	post.set_shader_parameter("streak", lerpf(float(post.get_shader_parameter("streak") if post.get_shader_parameter("streak") != null else 0.0), 0.0 if Settings.data.reduced_motion else (1.6 if focus.burst > 0 else clampf((focus.v - 15) * .12, 0, .4)), .12))

func _story() -> void:
	var lead: RaceSim.Runner = sim.order[0]; var left := sim.distance - lead.s
	while not sim.events.is_empty():
		var e: Array = sim.events.pop_front(); var r: RaceSim.Runner = e[2]
		if e[1] == "spook": if r == focus: big("Spooked!", UI.BAD, .6); Audio.sfx("whinny", -4)
		if e[1] == "tired" and r == focus: say("%s is tiring!" % r.name, UI.BAD); Audio.sfx("snort", -2)
		if e[1] == "finish" and r.place == 1: slow = .28 if not Settings.data.reduced_motion else 1.0; world.flash = .5; Audio.sfx("shutter", 4); Audio.sfx("cheer", 2); world.cheer(); say("%s takes the %s!" % [r.name, race.name], UI.GOLD); get_tree().create_timer(1.1).timeout.connect(func(): slow = 1.0)
		if e[1] == "finish" and r == me: big(UI.ordinal(r.place) + "!", UI.GOLD if r.place <= 3 else UI.CREAM, 2.0)
	if sim.time > 5: once("lead", "%s goes to the front." % lead.name)
	if left < sim.distance * .55: once("half", "Past halfway. %s leads %s." % [lead.name, sim.order[1].name])
	if left < 400 and sim.distance > 700: once("400", "Four hundred to go!")
	if left < 180 and left > 0: once("200", "Into the final furlong! %s" % ("It is close!" if sim.order[0].s - sim.order[1].s < 3 else "%s has a clear lead." % lead.name), UI.GOLD)
	if me and me.place != last_place:
		if last_place > 0 and me.place < last_place and sim.time > 4 and said_t < 1.5: say("%s moves up to %s!" % [me.name, UI.ordinal(me.place)], UI.GOOD)
		last_place = me.place
	crowd_t -= RaceSim.DT; if crowd_t < 0: crowd_t = 1; var k := clampf(1 - left / 420.0, 0, 1); var st := .55 if int(Db.course(race.course).stand) else .3; Audio.ambience({"crowd": st, "crowd_roar": k * (st + .4), "wind": .3, "rain": .5 if world.rain else 0.0})

func _update_hud(_dt: float) -> void:
	w.place.text = UI.ordinal(focus.place) if focus.place > 0 and sim.time > .5 else "-"; w.place.add_theme_color_override("font_color", UI.GOLD if focus.place == 1 else UI.CREAM); w.of.text = "of %d" % sim.runners.size(); w.time.text = "%.1f s" % (focus.finish if focus.finish >= 0 else sim.time)
	var left := maxf(0, sim.distance - focus.s); w.left.text = "%d m to go" % int(left) if left > 0 else "Finished"; w.sect.text = "Bend: agility counts, outside lanes run further" if sim.bend_at(focus.s) > 0 else ("Home straight" if left < Db.race.straight else "Straight"); w.prog.queue_redraw()
	for i in sim.order.size():
		var r: RaceSim.Runner = sim.order[i]; var q: Array = w.rows[i]; q[1].silks = Art.silks_of(r.horse); q[1].queue_redraw(); q[2].text = r.name; q[2].add_theme_color_override("font_color", UI.GOLD if r == focus else UI.CREAM)
		q[3].text = "%.2f" % r.finish if r.finish >= 0 else ("Lead" if i == 0 else "+%.0f m" % (sim.order[0].s - r.s))
	if me == null: return
	w.stam.value = me.st * 100; w.stam.color = UI.heat(me.st * 130); w.stx.text = "Stamina %d%%" % roundi(me.st * 100)
	w.note.text = "Exhausted!" if me.tired else ("Bursting!" if me.burst > 0 else ("Boxed in" if me.blocked else ("Slipstream" if me.draft else ("Recovering" if me.pace == 0 else ""))))
	w.note.add_theme_color_override("font_color", UI.BAD if me.tired or me.blocked else (UI.GOOD if me.draft or me.pace == 0 else UI.GOLD))
	for i in 3: w.pace[i].add_theme_stylebox_override("panel", UI.box("tab_on" if me.pace == i else "tab", 9, 22, 8))
	w.gauge.queue_redraw()

func _finish() -> void:
	if state == "over": return
	state = "over"; Audio.ambience({"crowd": .5}); var info := {}; if int(race.entry) != 0: info = {"why": sim.explain(focus), "me": focus.hid}
	var s := Races.settle(race, sim.result()); s["info"] = info; s["margin"] = sim.order[1].finish - sim.order[0].finish; Audio.play_music("win" if s.place == 1 or s.place == 0 and s.bet.get("won", false) else ("paddock" if s.place in [0, 2, 3] else "lose"), s.place in [0, 2, 3] and not s.bet.get("won", false)); finished.emit(s)

class Progress extends Control:
	var view: RaceView
	func _draw() -> void:
		var s := view.sim; draw_style_box(UI.box("bar_bg", 6, 0), Rect2(0, 8, size.x, 16)); var x := func(m: float) -> float: return 6 + (size.x - 12) * clampf(m / s.distance, 0, 1)
		for m in range(0, int(s.distance), 10): if s.bend_at(m) > 0: draw_rect(Rect2(x.call(m), 13, (size.x - 12) * 10 / s.distance + 1, 6), Color(.95, .66, .3, .5))
		for i in range(s.order.size() - 1, -1, -1): var r: RaceSim.Runner = s.order[i]; var me := r == view.focus; var c := Color(Art.silks_of(r.horse).a); draw_rect(Rect2(x.call(r.s) - (6 if me else 4), 2 if me else 7, 12 if me else 8, 28 if me else 18), Color.WHITE if me else Color("140c18")); draw_rect(Rect2(x.call(r.s) - (4 if me else 3), 4 if me else 8, 8 if me else 6, 24 if me else 16), c)
class Gauge extends Control:
	var view: RaceView
	func _draw() -> void:
		var r := view.me; var c: float = view.sim.C.burst_cool_base - view.sim.C.burst_cool_per * r.rec; draw_style_box(UI.box("bar_bg", 6, 0), Rect2(0, 8, size.x, 36)); var W := size.x - 12
		if r.burst > 0: draw_texture_rect(Art.ui("bar_fill"), Rect2(6, 14, W * r.burst / view.sim.C.burst_time, 24), false, UI.GOLD); _t("BURST!", UI.INK)
		elif r.cool > 0: draw_texture_rect(Art.ui("bar_fill"), Rect2(6, 14, W * (1 - r.cool / c), 24), false, Color("6c5a86")); _t("Catching breath %.0f" % ceilf(r.cool), UI.CREAM)
		else:
			draw_rect(Rect2(6 + W * .26, 14, W * .48, 24), Color("7c4418")); draw_rect(Rect2(6 + W * .39, 14, W * .22, 24), UI.GOLD); _t("BURST", UI.INK); var x := 6 + W * view.gauge; draw_rect(Rect2(x - 5, 2, 10, 48), Color("140c18")); draw_rect(Rect2(x - 3, 4, 6, 44), Color.WHITE)
	func _t(s: String, c: Color) -> void: draw_string(UI.H, Vector2(0, 35), s, HORIZONTAL_ALIGNMENT_CENTER, size.x, 24, c)
