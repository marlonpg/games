class_name RanchWorld extends Node2D
## The isometric ranch: ground, sorted buildings, fences, forest, actors, lights and weather. Tile (x, y) -> x down-right, y down-left.
var ground: ColorRect; var gm: ShaderMaterial; var decals: Node2D; var sorted: Node2D; var sky: Node2D; var tint: CanvasModulate; var actors: Array[Actor] = []; var sig := 0; var asig := 0; var t := 0.0; var wheels: Array = []; var glows: Array = []; var lights: Array = []; var smoke: Array = []; var parts: Array = []; var statics: Array = []; var solid := {}; var cam := Vector2.ZERO; var view := Vector2(960, 540); var night := 0.0; var rain := 0.0; var pops: Array = []
var ghost := {}; var hover: Variant = null; var over: Node2D; var player: Actor; var bugs: Array = []; var birds: Array = []; var bird_t := 6.0; var under: Node2D
static func iso(p: Vector2) -> Vector2: return Vector2((p.x - p.y) * 32, (p.x + p.y) * 16)
static func uniso(p: Vector2) -> Vector2: return Vector2(p.x / 64 + p.y / 32, p.y / 32 - p.x / 64)
class Over extends Node2D:
	var f: Callable
	func _draw() -> void: f.call(self)
func _over(f: Callable) -> Over: var o := Over.new(); o.f = f; add_child(o); return o
func _ready() -> void:
	tint = CanvasModulate.new(); add_child(tint)
	ground = ColorRect.new(); var o := Vector2(-2700, -700); ground.position = o; ground.size = Vector2(5400, 2900); gm = ShaderMaterial.new(); gm.shader = load("res://game/shaders/ground.gdshader"); gm.set_shader_parameter("origin", o); ground.material = gm; ground.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(ground)
	under = _over(_draw_under); decals = Node2D.new(); decals.modulate = Color(1, 1, 1, .40); add_child(decals); sorted = Node2D.new(); sorted.y_sort_enabled = true; add_child(sorted); over = _over(_draw_over); over.material = _unshaded(); _forest()
	for i in 26: bugs.append([Vector2(randf_range(4, 40), randf_range(4, 40)), randf() * TAU, randi() % 4])
	sync()
static func _unshaded(add := false) -> CanvasItemMaterial: var m := CanvasItemMaterial.new(); m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED; m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD if add else CanvasItemMaterial.BLEND_MODE_MIX; return m

# ------------------------------------------------------------------ static scenery
func sprite(n: String, at: Vector2, store: Node = null, fp := Vector2.ZERO, a := 1.0, tag: Variant = null) -> void:
	var s: Dictionary = Db.sprites[n]; var p := iso(at); var o := Vector2(-float(s.ox), -float(s.oy)); var tx := Art.sprite(n)
	if "shadow" in s.layers: var sh := Sprite2D.new(); sh.texture = Art.sprite(n, "shadow"); sh.centered = false; sh.position = p + o; decals.add_child(sh); _own(sh, store)
	if fp == Vector2.ZERO: _slice(tx, p, Rect2(Vector2.ZERO, tx.get_size()), o, 0.0, a, store)
	else:   # wide things are cut into columns, each sorted by its own front edge, so walkers pass in front and behind correctly
		var hw := (fp.x + fp.y) * 16.0; var W := int(tx.get_width()); var x := 0
		while x < W:
			var cx := clampf(x + 8 + o.x, -fp.y * 32 - (fp.x - fp.y) * 16, fp.x * 32 - (fp.x - fp.y) * 16); var split := (fp.y - fp.x) * -16.0 * -1.0; split = (fp.x - fp.y) * 16.0
			var bottom := (fp.x + fp.y) * 8.0; var fy := bottom - absf(cx - split) * .5; _slice(tx, p, Rect2(x, 0, mini(16, W - x), tx.get_height()), o + Vector2(x, 0), fy - 2, a, store); x += 16
		if hw < 0: return
	if "emission" in s.layers: var g := Sprite2D.new(); g.texture = Art.sprite(n, "emission"); g.centered = false; g.position = p + Vector2(0, (fp.x + fp.y) * 8 + 1); g.offset = o - Vector2(0, (fp.x + fp.y) * 8 + 1); g.material = _unshaded(true); sorted.add_child(g); glows.append(g); _own(g, store)
	if tag != null: statics.append({"tag": tag, "p": p + o, "tx": tx, "y": p.y})
func _slice(tx: Texture2D, p: Vector2, r: Rect2, o: Vector2, sy: float, a: float, store: Node) -> void:
	var s := Sprite2D.new(); s.texture = tx; s.region_enabled = true; s.region_rect = r; s.centered = false; s.position = p + Vector2(0, sy); s.offset = o - Vector2(0, sy); s.modulate.a = a; sorted.add_child(s); _own(s, store)
func _own(n: Node, store: Node) -> void: if store == null: n.add_to_group("built")
func _forest() -> void:
	var r := RandomNumberGenerator.new(); r.seed = 11; var keep := Node.new(); add_child(keep); var pick := ["oak0", "oak1", "oak2", "pine0", "pine1", "pine2", "birch0", "birch1", "maple0", "maple1", "pine0", "oak1"]
	for iy in 50:
		for ix in 50:
			var p := Vector2(-16 + ix * 1.5 + r.randf_range(-.6, .6), -16 + iy * 1.5 + r.randf_range(-.6, .6)); var inside := p.x > 3.6 and p.x < 40.4 and p.y > 3.6 and p.y < 40.4
			if inside or absf(p.x - 19.5) < 2.4 or Rect2(42, 7, 19, 28).has_point(p) or Rect2(-17, 5, 19, 30).has_point(p): continue
			var edge := minf(minf(absf(p.x - 3.6), absf(p.x - 40.4)), minf(absf(p.y - 3.6), absf(p.y - 40.4)))
			if r.randf() < (.30 if edge < 2 else .10): sprite(["bush0", "bush1", "bush2", "rock0", "rock1"][r.randi() % 5], p, keep)
			else: sprite(pick[int(n2(p * .18) * 11.9)] if r.randf() < .7 else pick[r.randi() % 12], p, keep)
	for i in 150:   # meadow dressing; skipped wherever something is built
		var p := Vector2(r.randf_range(4, 40), r.randf_range(4, 40)); dress.append([p, ["grass0", "grass1", "grass2", "grass3", "grass0", "grass1", "flowers1", "flowers3", "rock1", "flowers0"][r.randi() % 10]])
	for i in 26: var a := i / 26.0 * TAU; dress.append([Vector2(12.5, 30.5) + Vector2(cos(a) * 4.6, sin(a) * 3.6), ["grass2", "grass3", "grass1", "rock0", "flowers2"][r.randi() % 5]])
var dress: Array = []
static func n2(p: Vector2) -> float: return .5 + .25 * (sin(p.x * 2.1 + p.y) + sin(p.y * 2.7 - p.x * 1.3))
func rebuild() -> void:
	for n in get_tree().get_nodes_in_group("built"): n.free()
	statics.clear(); wheels.clear(); glows = glows.filter(func(g): return is_instance_valid(g)); smoke.clear(); solid.clear()
	for l in lights: l.free()
	lights.clear(); var im := Image.create(76, 76, false, Image.FORMAT_RGBA8)
	for y in 76: im.set_pixel(35, y, Color(1, 0, 0))   # the drive carries on past the gate
	for p in Game.paths: im.set_pixel(int(p[0]) + 16, int(p[1]) + 16, Color(1, 0, 0))
	for b in Game.buildings:
		var r := Ranch.rect(b); var d: Dictionary = Db.buildings[b.type]; var c := Vector2(r.position) + Vector2(r.size) / 2.0; var ok := Ranch.is_ready(b); var a := 1.0 if ok else .55
		if d.cat != "decor": for y in range(r.position.y - 1, r.end.y + 1): for x in range(r.position.x - 1, r.end.x + 1): var q := im.get_pixel(x + 16, y + 16); q.g = .55 if b.type == "paddock" else (1.0 if r.has_point(Vector2i(x, y)) else .7); im.set_pixel(x + 16, y + 16, q)
		if b.type == "paddock": _paddock(r, b)
		else:
			var n: String = b.type if Db.sprites.has(b.type) else "%s_r%d" % [b.type, int(b.rot) % 2]; sprite(n, c, null, Vector2(r.size) if r.size.x > 1 and b.type not in ["windmill", "water_tower", "pen"] else Vector2.ZERO, a, b)
			if b.type == "windmill": var w := Sprite2D.new(); w.centered = false; w.position = iso(c) + Vector2(0, 3); w.set_meta("p", Vector2(-10, -139)); sorted.add_child(w); w.add_to_group("built"); wheels.append(w)
			if b.type == "farmhouse" and ok: smoke.append(iso(c) + Vector2(-16, -164))
			if not ok: for i in 3: sprite(["crate", "barrel", "logs_r0"][i], Vector2(r.position) + Vector2(i * .9, r.size.y + .3))
		if ok: _light(b, c, r)
		if b.type != "lamp": for y in range(r.position.y, r.end.y): for x in range(r.position.x, r.end.x): solid[Vector2i(x, y)] = true
	for d in dress: if not solid.has(Vector2i(d[0])) and not _path(Vector2i(d[0])) and (Vector2(12.5, 30.5) - d[0]).length() > 4.0: sprite(d[1], d[0])
	for i in range(5, 39): for y in [4.6, 39.6]: if absi(i - 19) > 1: sprite("fence_r0", Vector2(i + .5, y))
	for i in range(5, 39): for x in [4.8, 39.6]: sprite("fence_r1", Vector2(x, i + .5))
	sprite("sign_r0", Vector2(21.4, 39.9)); gm.set_shader_parameter("mask", ImageTexture.create_from_image(im))
func _path(p: Vector2i) -> bool:
	if p.x == 19: return true
	for q in Game.paths: if int(q[0]) == p.x and int(q[1]) == p.y: return true
	return false
func _paddock(r: Rect2i, b: Dictionary) -> void:
	for i in r.size.x: for y in [r.position.y, r.end.y]: sprite("gate_r0" if i == r.size.x / 2 and y == r.end.y else "fence_r0", Vector2(r.position.x + i + .5, y))
	for i in r.size.y: for x in [r.position.x, r.end.x]: sprite("fence_r1", Vector2(x, r.position.y + i + .5))
	sprite("post", Vector2(r.end.x, r.position.y)); sprite("post", Vector2(r.end)); sprite("trough_r0", Vector2(r.position) + Vector2(1.6, .8)); sprite("feeder_r1", Vector2(r.position) + Vector2(r.size.x - .9, 1.9)); statics.append({"tag": b, "rect": r, "y": -9e9})
func _light(b: Dictionary, c: Vector2, r: Rect2i) -> void:
	var lamp: bool = b.type == "lamp"
	if not lamp and Db.buildings[b.type].cat == "decor" or b.type in ["paddock", "pen"] or lights.size() >= 15: return
	var l := PointLight2D.new(); l.texture = Art.ui("light"); l.color = Color(1.0, .74, .42); l.texture_scale = 2.6 if lamp else 3.2; l.position = iso(c) + (Vector2(0, -6) if lamp else iso(Vector2(r.size) * .5) + Vector2(-r.size.x * 8, -8)); l.set_meta("e", 1.0 if lamp else .7); add_child(l); lights.append(l)

# ------------------------------------------------------------------ actors
func clear_line(a: Vector2, b: Vector2) -> bool:
	var n := int(a.distance_to(b) * 3) + 1
	for i in range(1, n + 1): var p := a.lerp(b, i / float(n)); if solid.has(Vector2i(p)) or solid.has(Vector2i(p + Vector2(.3, .3))) or Rect2(5.4, 5.4, 33.6, 33.6).has_point(p) == false or ((p - Vector2(12.5, 30.5)) / Vector2(4.8, 3.8)).length() < 1: return false
	return true
func free_near(c: Vector2, rad: float) -> Vector2:
	for i in 60: var p := c + Vector2(randf_range(-rad, rad), randf_range(-rad, rad)); if clear_line(p, p + Vector2(.05, 0)): return p
	return Vector2(19.5, 19.5)
func add_actor(s: String, at: Vector2, k: String, zone: Rect2, h: Horse = null) -> Actor: var a := Actor.new().setup(self, s, at, k, h); a.zone = zone; sorted.add_child(a); actors.append(a); return a
func _spots(type: String) -> Array: return Game.buildings.filter(func(b): return b.type.begins_with(type) and Ranch.is_ready(b))
func populate() -> void:
	var was := {}; for a in actors: if a.horse: was[a.horse.id] = a.tile
	for a in actors: a.free()
	actors.clear(); var pads := _spots("paddock"); var pens := _spots("pen"); var st := _spots("stable"); var pi := 0; var used := {}
	var yard := Rect2(16, 16, 14, 6); if not st.is_empty(): var sr := Ranch.rect(st[0]); yard = Rect2(sr.position.x - 2, sr.end.y + .3, sr.size.x + 4, 3.6)
	for h: Horse in Game.horses:
		var s := "foal_ranch" if h.stage(Game.day) == "Foal" else h.breed + "_ranch"; var a: Actor
		if h.turnout and not pads.is_empty():
			var b: Dictionary = pads[(pi / 4) % pads.size()]; pi += 1; var z := Rect2(Ranch.rect(b)).grow(-1.1); var at: Vector2 = was.get(h.id, z.position + Vector2(randf(), randf()) * z.size); if not z.has_point(at): at = z.get_center()
			a = add_actor(s, at, "horse", z, h); a.penned = true; used[h.id] = a
			if h.dam > 0 and used.has(h.dam): a.follow = used[h.dam]
		elif not pens.is_empty() and h.plan != "rest" and h.stage(Game.day) != "Foal" and h.injury.is_empty() and not used.has("pen"):
			a = add_actor(s, Vector2.ZERO, "horse", Rect2(Ranch.rect(pens[0])), h); used["pen"] = true; a.set_meta("pen", true)
		else:
			var at: Vector2 = was.get(h.id, free_near(yard.get_center(), 2.4)); if solid.has(Vector2i(at)): at = free_near(yard.get_center(), 3)
			a = add_actor(s, at, "horse", yard, h); a.home = true; used[h.id] = a
			if h.dam > 0 and used.has(h.dam): a.follow = used[h.dam]
	player = add_actor("player", free_near(Vector2(19.5, 18.5), 1.5), "person", Rect2(12, 12, 18, 14)); var dog := add_actor("dog", player.tile, "dog", player.zone); dog.follow = player
	for p in Game.staff: add_actor(p.role if Db.sheets.has(p.role) else "hand", free_near(yard.get_center(), 4), "person", yard.grow(3))
	for i in 5: add_actor("rooster" if i == 0 else "hen", free_near(Vector2(17, 20.5), 1.8), "hen", Rect2(14.5, 19.2, 4, 3.4))
func actor_of(id: int) -> Actor:
	for a in actors: if a.horse and a.horse.id == id: return a
	return null
func sync() -> void:   ## cheap when nothing changed; called on every Game.changed
	var s := hash([Game.buildings, Game.paths.size(), Game.day]); var k := [s, Game.staff.size()]
	for h: Horse in Game.horses: k.append_array([h.id, h.turnout, h.plan == "rest", h.stage(Game.day), h.injury.is_empty()])
	if s != sig: sig = s; rebuild()
	if hash(k) != asig: asig = hash(k); populate()

# ------------------------------------------------------------------ frame
const TINT := [[0, "4c5aa8"], [4.5, "5560a8"], [5.8, "a48cc0"], [7, "ffdcc0"], [9, "fff8ee"], [15.5, "fffaf0"], [17.5, "ffd8a4"], [19, "f0b0a4"], [20.3, "9488c4"], [21.5, "4c5aa8"], [24, "4c5aa8"]]
static func tint_at(h: float) -> Color:
	for i in TINT.size() - 1: if h <= TINT[i + 1][0]: return Color(TINT[i][1]).lerp(Color(TINT[i + 1][1]), (h - TINT[i][0]) / (TINT[i + 1][0] - TINT[i][0]))
	return Color.WHITE
static func raining(day: int, h: float) -> bool: return day > 2 and hash(day * 7919) % 6 == 0 and h > 9 + hash(day) % 5 and h < 19
func _process(dt: float) -> void:
	t += dt; var h := Game.time; var still: bool = Settings.data.reduced_motion; night = 1.0 - smoothstep(5.2, 7.0, h) if h < 12 else smoothstep(18.2, 20.4, h); var c := tint_at(h); rain = move_toward(rain, 1.0 if raining(Game.day, h) else 0.0, dt * .4); tint.color = c.lerp(c * Color(.72, .78, .90), rain)
	gm.set_shader_parameter("season", float((Game.day % int(Db.econ.year_days)) / 7)); gm.set_shader_parameter("wet", rain * .7); gm.set_shader_parameter("still", 1.0 if still else 0.0); decals.modulate.a = lerpf(.42, .22, maxf(night, rain))
	for g in glows: g.modulate = Color(1, 1, 1, night * (.92 + .08 * sin(t * 3 + g.position.x)))
	for l in lights: l.energy = night * l.get_meta("e"); l.enabled = night > .02
	for w in wheels: w.texture = Art.sprite("wheel_%d" % (int(t * (0 if still else 9)) % 8)); w.offset = w.get_meta("p") - Vector2(23, 30)
	for a in actors:
		a.visible = not (a.home and night > .6 and a.kind == "horse") and not (a.kind == "hen" and night > .5)
		if a.has_meta("pen"): a.ring = h > 7 and h < 13; if not a.ring: a.penned = true; a.zone = a.zone if a.get_meta("z", false) else a.zone.grow(-1.6); a.set_meta("z", true)
		if a.visible: a.step(dt)
	if not smoke.is_empty() and randf() < dt * 5 and parts.size() < 90: parts.append([smoke[0], Vector2(randf_range(3, 8), randf_range(-13, -8)), 3.2, 3.2, 0])
	for p in parts: p[0] += p[1] * dt; p[2] -= dt
	parts = parts.filter(func(p): return p[2] > 0)
	for p in pops: p[1] += dt
	pops = pops.filter(func(p): return p[1] < 1.5)
	bird_t -= dt
	if bird_t < 0 and night < .3: bird_t = randf_range(14, 30); var y := randf_range(-150, 150); for i in randi_range(3, 6): birds.append(Vector2(cam.x - view.x * .7 - i * 15, cam.y + y + absi(i - 2) * 9))
	for i in birds.size(): birds[i] += Vector2(52, -7) * dt
	birds = birds.filter(func(b): return b.x < cam.x + view.x)
	over.queue_redraw(); under.queue_redraw()
func pop(id: int, ic: String) -> void: var a := actor_of(id); if a: a.hop = .7; for i in 3: pops.append([a.head() + Vector2((i - 1) * 11, 0), -i * .12, ic])
func _diamond(l: Node2D, r: Rect2, col: Color, line: Color) -> void: var q := PackedVector2Array([iso(r.position), iso(Vector2(r.end.x, r.position.y)), iso(r.end), iso(Vector2(r.position.x, r.end.y))]); l.draw_colored_polygon(q, col); q.append(q[0]); l.draw_polyline(q, line, 2)
func _draw_under(l: Node2D) -> void:
	if not ghost.is_empty():
		for i in range(5, 40): l.draw_line(iso(Vector2(i, 5)), iso(Vector2(i, 39)), Color(1, 1, 1, .13)); l.draw_line(iso(Vector2(5, i)), iso(Vector2(39, i)), Color(1, 1, 1, .13))
	elif hover is Dictionary: _diamond(l, Rect2(Ranch.rect(hover)).grow(.15), Color(1, .95, .6, .16), Color(1, .88, .4, .9))
	elif hover is Actor and is_instance_valid(hover): l.draw_set_transform(hover.position, 0, Vector2(1, .5)); l.draw_arc(Vector2.ZERO, 27, 0, TAU, 32, Color(1, .88, .4), 3); l.draw_set_transform(Vector2.ZERO)
func _draw_over(l: Node2D) -> void:
	for p in parts: var k: float = p[2] / p[3]; l.draw_circle(p[0].round(), 2 + (1 - k) * 6, Color(.93, .92, .95, k * .4 * (1 - night * .5)))
	if night > .4:
		for b in bugs: var q := iso(b[0]) + Vector2(sin(t * .7 + b[1]) * 26, cos(t * .9 + b[1] * 2) * 12 - 10); var a := maxf(0, sin(t * 2.2 + b[1] * 5)) * night; l.draw_circle(q.round(), 3, Color(1, .95, .4, a * .25)); l.draw_rect(Rect2(q.round(), Vector2(1, 1)), Color(1, 1, .7, a))
	elif rain < .3 and Game.day % 28 < 21: for i in 12: var b: Array = bugs[i]; var q := (iso(b[0]) + Vector2(sin(t * .5 + b[1]) * 40, cos(t * .8 + b[1] * 2) * 18 - 12)).round(); var f := 2 if sin(t * 14 + b[1]) > 0 else 1; var bc: Color = [Color("fcf0c8"), Color("f4a83c"), Color("8cb8f0"), Color("e87ca0")][b[2]]; l.draw_rect(Rect2(q - Vector2(f, 1), Vector2(f, 2)), bc); l.draw_rect(Rect2(q + Vector2(1, -1), Vector2(f, 2)), bc)
	for b in birds: var f := sin(t * 11 + b.x * .1) * 2.4; l.draw_polyline([b + Vector2(-5, -f), b, b + Vector2(5, -f)], Color("2c2444"), 2)
	for a in actors:   # needs shown as small bubbles
		if not a.horse or not a.visible or a.hop > 0: continue
		var ic := "bandage" if not a.horse.injury.is_empty() else ("hay" if a.horse.cond.fed < 35 else ("moon" if a.horse.cond.energy < 25 else ("brush" if a.horse.cond.clean < 25 else "")))
		if ic != "": var q := (a.head() + Vector2(0, -14 + sin(t * 3 + a.position.x) * 2)).round(); l.draw_circle(q, 12, Color("281838")); l.draw_circle(q, 11, Color("fbf4e4")); l.draw_texture_rect(Art.icon(ic), Rect2(q - Vector2(9, 9), Vector2(18, 18)), false)
	for p in pops: if p[1] > 0: l.draw_texture_rect(Art.icon(p[2]), Rect2((p[0] + Vector2(-9, -20 - p[1] * 22)).round(), Vector2(18, 18)), false, Color(1, 1, 1, clampf(2.4 - p[1] * 1.7, 0, 1)))
	if not ghost.is_empty():
		var r := Rect2(Vector2(ghost.x, ghost.y), Vector2(Ranch.size_of(ghost.type, ghost.rot))); var ok: bool = ghost.err == ""; _diamond(l, r, Color(.4, 1, .5, .25) if ok else Color(1, .3, .3, .3), Color("8cf080") if ok else Color("ff6c5c")); var n: String = ghost.type if Db.sprites.has(ghost.type) else "%s_r%d" % [ghost.type, ghost.rot % 2]
		if Db.sprites.has(n): var s: Dictionary = Db.sprites[n]; l.draw_texture(Art.sprite(n), iso(r.get_center()) - Vector2(s.ox, s.oy), Color(1, 1, 1, .8) if ok else Color(1, .6, .6, .7))
	if rain > .05:
		var o := cam - view / 2
		for i in 150: var a := fposmod(hash(i) % 4001 - t * 190 - o.x, view.x); var b := fposmod(hash(i + 999) % 3001 + t * 560 - o.y, view.y); l.draw_line(o + Vector2(a, b), o + Vector2(a - 3, b + 9), Color(.8, .88, 1, .34 * rain))
		for i in 40: var k := fposmod(t * 2.5 + i * .37, 1.0); var s := i * 1000 + int(t * 2.5 + i * .37); var q := o + Vector2(hash(s) % int(view.x), hash(s * 3) % int(view.y)); l.draw_arc(q, k * 4, PI, TAU, 6, Color(.85, .92, 1, (1 - k) * .5 * rain))
	elif Game.day % 28 >= 21: var o := cam - view / 2; for i in 90: var a := fposmod(hash(i) % 4001 + sin(t + i) * 9 - t * 9 - o.x, view.x); var b := fposmod(hash(i + 999) % 3001 + t * (18 + i % 5 * 6) - o.y, view.y); l.draw_rect(Rect2((o + Vector2(a, b)).round(), Vector2(1 + i % 2, 1 + i % 2)), Color(1, 1, 1, .8))
func pick(p: Vector2) -> Variant:   ## world position -> Actor (horse), building Dictionary, or null
	var best: Actor = null
	for a in actors: if a.horse and a.visible and Rect2(a.position - Vector2(30, 50), Vector2(60, 54)).has_point(p) and (best == null or a.position.y > best.position.y): best = a
	if best: return best
	var hit: Variant = null; var y := -INF
	for s in statics:
		var on := false
		if s.has("rect"): on = Rect2(s.rect).has_point(uniso(p))
		else: var q: Vector2 = p - s.p; if Rect2(Vector2.ZERO, s.tx.get_size()).has_point(q): on = _img(s.tx).get_pixelv(Vector2i(q)).a > .3
		if on and s.y > y or on and hit == null: hit = s.tag; y = s.y
	return hit
var imgs := {}
func _img(tx: Texture2D) -> Image:
	if not imgs.has(tx): imgs[tx] = tx.get_image()
	return imgs[tx]
