extends GamePanel
var dam := 0; var sire := 0; var stud := -1; var cache := {}
func _init() -> void: title = "Breeding"; ic = "breeding"
func build() -> void:
	if not Ranch.has("breeding"): body.add_child(UI.label("Build a Breeding Barn (%s) to raise your own foals. Traits from both parents pass on, with a pull toward the average, so great lines take generations." % Db.money(Db.buildings.breeding.cost), 26, UI.DIM, false, true)); body.add_child(UI.row([UI.button("Open the build menu", func(): shell.open("build"), "gold")]))
	var mares := UI.col([], 6); var studs := UI.col([], 6); var M: Horse; var S: Horse
	for h: Horse in Game.horses:
		if h.sex == "mare" and h.is_adult(Game.day):
			if dam == 0: dam = h.id
			mares.add_child(_card(h, h.id == dam, func(): dam = h.id; refresh(), "Due in %d days" % (int(h.pregnant.due) - Game.day) if not h.pregnant.is_empty() else ("Ready in %d days" % (h.breed_ready - Game.day) if h.breed_ready > Game.day else "Ready")))
			if h.id == dam: M = h
		if h.sex == "stallion" and h.is_adult(Game.day):
			if sire == 0 and stud < 0: sire = h.id
			studs.add_child(_card(h, h.id == sire and stud < 0, func(): sire = h.id; stud = -1; refresh(), "Yours"))
			if h.id == sire and stud < 0: S = h
	for i in Game.studs.size():
		var h := Horse.from_dict(Game.studs[i]); if sire == 0 and stud < 0: stud = 0
		studs.add_child(_card(h, stud == i, func(): stud = i; refresh(), "Stud fee %s" % Db.money(Db.econ.stud_fee))); if stud == i: S = h
	if mares.get_child_count() == 0: mares.add_child(UI.label("You have no adult mares.", 23, UI.DIM))
	var a := UI.col([UI.label("Mare", 28, UI.GOLD, true), UI.scroll(mares)], 6); var c := UI.col([UI.label("Stallion", 28, UI.GOLD, true), UI.scroll(studs)], 6); var mid := UI.col([], 10); mid.custom_minimum_size.x = 640
	for x in [a, mid, c]: UI.grow(x, true)
	var r := UI.row([a, mid, c], 18); UI.grow(r, true); body.add_child(r); if M == null or S == null: mid.add_child(UI.label("Choose a mare and a stallion.", 26, UI.DIM)); return
	mid.add_child(UI.row([UI.grow(Portrait.make(M, Vector2(300, 230))), UI.grow(Portrait.make(S, Vector2(300, 230)))], 12)); mid.add_child(UI.label("What to expect", 26, UI.CREAM, true)); var p := _preview(S, M)
	for k in Db.ATTRS: var n := UI.label(Db.ATTR_NAME[k], 22); n.custom_minimum_size.x = 160; var b := Span.new(); b.lo = p.lo[k]; b.hi = p.hi[k]; b.custom_minimum_size = Vector2(300, 20); b.size_flags_vertical = SIZE_SHRINK_CENTER; mid.add_child(UI.row([n, UI.grow(b), UI.label("%d-%d" % [p.lo[k], p.hi[k]], 22, UI.CREAM, true)], 10))
	mid.add_child(UI.label("Range of adult ceilings in four foals out of five.", 19, UI.DIM)); mid.add_child(UI.label("Likely coats: " + p.coats, 22, UI.BLUE, false, true)); var e := Breeding.why_not(S, M, stud < 0); mid.add_child(UI.gap(4))
	if e != "": mid.add_child(UI.label(e, 23, UI.BAD, false, true))
	var go := UI.button("Breed for %s" % Db.money(Breeding.cost(stud < 0)), func(): if act(Breeding.breed(S, M, stud < 0), "%s is in foal. Due in %d days." % [M.name, Db.econ.gestation_days], "foal"): shell.pop(M.id, "star"), "gold", 28, "breeding"); go.disabled = e != ""; mid.add_child(go)
func _card(h: Horse, on: bool, cb: Callable, note: String) -> Control: return UI.click_card(UI.row([Portrait.make(h, Vector2(76, 76), true), UI.grow(UI.col([UI.label(h.name, 23, UI.CREAM, true), UI.label("%s %s" % [h.coat_text(Game.day), Db.breeds[h.breed].name], 19, UI.DIM, false, true), UI.label("Rating %d.  %s" % [roundi(h.overall()), note], 19, UI.GOLD)], 0))], 10), cb, on)
func _preview(s: Horse, d: Horse) -> Dictionary:   ## sampled with its own generator, so looking never changes the real outcome
	var key := "%s|%s" % [s.name, d.name]; if cache.has(key): return cache[key]
	var r := RandomNumberGenerator.new(); r.seed = hash(key); var v := {}; var c := {}; var o := {"lo": {}, "hi": {}}
	for i in 160:
		var f := Breeding.make_foal(s, d, r, 0); var n := Genetics.describe(f.genes, 100); c[n] = c.get(n, 0) + 1
		for k in Db.ATTRS:
			if not v.has(k): v[k] = []
			v[k].append(f.potential[k])
	for k in Db.ATTRS: v[k].sort(); o.lo[k] = roundi(v[k][16]); o.hi[k] = roundi(v[k][143])
	var ks := c.keys(); ks.sort_custom(func(a, b): return c[a] > c[b]); o.coats = ", ".join(ks.slice(0, 4).map(func(k): return "%s %d%%" % [k, roundi(c[k] / 1.6)])); cache[key] = o; return o
class Span extends Control:
	var lo := 0.0; var hi := 0.0
	func _draw() -> void: draw_style_box(UI.box("bar_bg", 6, 0), Rect2(Vector2.ZERO, size)); var w := size.x - 6; draw_texture_rect(Art.ui("bar_fill"), Rect2(3 + w * lo / 100, 3, w * (hi - lo) / 100, size.y - 6), false, UI.GOOD)
