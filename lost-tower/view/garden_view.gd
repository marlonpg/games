extends RefCounted
## Draws the Plague Gardens (sim/garden.gd): puffballs and their dust, caps that throw you, vines, hedges, beds, roots, and
## the flowers and walls of the Gardener. The pictures come from art/blender/garden_things.py.

const Garden := preload("res://sim/garden.gd")
const Levels := preload("res://sim/level_data.gd")
const Sound := preload("res://view/sound.gd")
const DUST_ART := preload("res://assets/sprites/dust.png")
const CELL := Vector2(128, 96)
const FOOT := Vector2(64, 84)
const DUST := Color("d3ac5c")
const EARTH := Color("4a382a")
const STRAW := Color("bfa35c")
const ROSE := Color("a3262a")
const LEAF := Color("3f4a34")
const HEART := Color(1.0, 0.42, 0.2)
const LAMP := Color(1.0, 0.72, 0.36)

var main
var sheet: Texture2D
var behind: Node2D     # vines, caps, beds: he stands before them
var front: Node2D      # hedges, roots, dust: he stands in them
var heart: PointLight2D # what the boss carries
var bits := []         # heads that burst: x, how long

func build(p_main) -> void:
	main = p_main
	bits = []
	heart = null
	sheet = main.sheet("garden_things")
	if is_instance_valid(behind): # the old floor may draw once more before it is gone
		behind.draw.disconnect(_draw_behind)
		front.draw.disconnect(_draw_front)
	behind = Node2D.new()
	behind.z_index = 1
	behind.draw.connect(_draw_behind)
	main.stage.add_child(behind)
	front = Node2D.new()
	front.z_index = 2
	front.draw.connect(_draw_front)
	main.stage.add_child(front)
	if main.world.level.get("elite", "") == "gardener":
		heart = main._light(LAMP, 0.0, 190.0)

func _far(x: float) -> bool:
	return absf(x - main.cam_x - 320.0) > 420.0

func _cell(move: String, i := 0.0) -> Rect2:
	var n: int = main.bosses.one("garden_things", move, i)
	return Rect2(Vector2(n % 8, n / 8) * CELL, CELL)

## One of the things, with its foot here. deep: how much of it is shown under the ground.
func _put(on: CanvasItem, move: String, i: float, x: float, y: float, c := Color.WHITE, wide := 1.0, tall := 1.0, deep := 12.0) -> void:
	var from := _cell(move, i)
	from.size.y = FOOT.y + deep
	on.draw_texture_rect_region(sheet, Rect2(roundf(x) - FOOT.x * absf(wide), roundf(y) - FOOT.y * tall, CELL.x * wide, from.size.y * tall), from, c)

func step() -> void:
	behind.queue_redraw()
	front.queue_redraw()
	var w = main.world
	var p = w.player
	for c: Dictionary in w.garden.clouds:
		if not _far(c.x) and randf() < 0.35:
			var a := randf() * TAU
			main.particles.append([c.x + cos(a) * c.r * randf(), c.y - randf() * c.r * 0.7, randf_range(-0.15, 0.15), randf_range(-0.25, 0.05), DUST, randi_range(30, 70), 0.0])
	for r: Dictionary in w.garden.roots:
		if r.t >= 0 and r.t < Garden.WARN and randf() < 0.5:
			main.particles.append([r.x + randf_range(-14, 14), r.y - 2.0, randf_range(-0.3, 0.3), randf_range(-1.3, -0.4), EARTH, randi_range(14, 26), 0.08])
	for m: Dictionary in w.terrain.movers:
		if m.kind == "cap" and m.t >= 0 and m.t < 6 and randf() < 0.8:
			main.particles.append([m.x + randf() * m.w, m.y + 6.0, randf_range(-0.5, 0.5), randf_range(-1.0, -0.2), Color("a98bb0"), randi_range(18, 36), 0.03])
	if p.sick > 0 and main.time % 5 == 0:
		main.particles.append([p.x + randf_range(-7, 7), p.y - randf_range(20, 46), 0.0, randf_range(-0.6, -0.2), DUST, randi_range(18, 34), 0.0])
	if heart != null:
		_shine()

func _shine() -> void:
	var strong := 0.0
	for e in main.world.enemies:
		if e.species != "gardener" or not main.sprites.has(e.id):
			continue
		var s: Sprite2D = main.sprites[e.id]
		heart.position = s.position + main.bosses.lamp(e, s.frame)
		heart.color = HEART if e.phase == 4 else LAMP
		if e.alive():
			strong = {1: 1.0, 2: 1.2, 3: 1.6, 4: 2.4}[e.phase]
			if e.state == "sleep": strong = 0.7
			if e.state == "open": strong = 3.2
			if e.state == "fallen": strong = 0.0
			if e.state == "rooted": strong = 2.2 + 0.8 * sin(main.time * 0.12)
	heart.energy = lerpf(heart.energy, strong * (1.0 + 0.1 * sin(main.time * 0.11)), 0.1)

## Pictures that repeat every 48 pixels, over a place of any width and height. The top is cut, never the foot.
func _curtain(on: CanvasItem, move: String, l: Dictionary, c: Color) -> void:
	var from := _cell(move)
	var n := maxi(1, roundi(l.w / 76.0))
	var part: float = l.w / n
	for i in n:
		var x: float = l.x - l.w * 0.5 + part * i
		var y: float = l.bottom - 2.0
		for k in int((part + 8.0) / 5.0): # the ends are not cut with a ruler
			var long := 3.0 + posmod(k * 37 + int(l.x) + i * 5, 16)
			on.draw_texture_rect_region(sheet, Rect2(x - 4.0 + k * 5.0, y - 18.0, 5, long), Rect2(from.position.x + 23.0 + k * 5.0 * 82.0 / (part + 8.0), from.position.y + 54.0, 5.0 * 82.0 / (part + 8.0), long), c)
		var high: float = main.heights.top_of(l) - 4.0
		var top: float = maxf(high, main.cam_y - 60.0)
		while y > top:
			var h := minf(48.0, y - high)
			var cut := 18.0 if y == l.bottom - 2.0 else 0.0
			if y < main.cam_y + 420.0:
				on.draw_texture_rect_region(sheet, Rect2(x - 4.0, y - h, part + 8.0, h - cut), Rect2(from.position.x + 64.0 - 41.0, from.position.y + 72.0 - h, 82, h - cut), c)
			y -= h
			if h < 48.0:
				break

func _draw_behind() -> void:
	var w = main.world
	for l: Dictionary in w.terrain.ladders:
		if not l.has("w") or absf(l.x - main.cam_x - 320.0) > 380.0 + l.w * 0.5:
			continue
		var t: int = l.get("t", 0)
		if t < 0:
			if t > -40: # new ones grow
				_curtain(behind, "dry", l, Color(0.62, 0.66, 0.74, 1.0 + t / 40.0))
			else: # only their ends are left
				behind.draw_texture_rect_region(sheet, Rect2(l.x - l.w * 0.5, main.heights.top_of(l) - 4.0, l.w, 14), Rect2(_cell("dry").position + Vector2(26, 12), Vector2(76, 14)), Color(0.6, 0.64, 0.72))
			continue
		if l.get("dry", false):
			var shake := sin(main.time * 1.9) * clampf((t - 40) / 30.0, 0.0, 2.0)
			var q := l.duplicate()
			q.x += roundf(shake)
			_curtain(behind, "dry", q, Color(0.68, 0.72, 0.82))
		else:
			_curtain(behind, "vine", l, Color(1.3, 1.3, 1.36))
	for m: Dictionary in w.terrain.movers:
		if m.kind != "cap" or _far(m.x + m.w * 0.5):
			continue
		var big: bool = m.get("big", false)
		var c := Vector2(m.x + m.w * 0.5, m.y)
		var i := 0.0
		if m.t >= 0:
			i = 1.0 if m.t < 4 else (2.0 if m.t < 10 else (3.0 if m.t < 16 else 4.0))
		var ground: float = c.y + (420.0 if m.get("tall", false) else (18.0 if big else 14.0))
		var y: float = c.y + 6.0
		while y < minf(ground, main.cam_y + 400.0) and m.get("tall", false):
			var from := _cell("stalk")
			behind.draw_texture_rect_region(sheet, Rect2(roundf(c.x) - 16.0, roundf(y), 32, 96), Rect2(from.position + Vector2(48, 0), Vector2(32, 96)), Color(1.2, 1.15, 1.2))
			y += 96.0
		_put(behind, "bigcap" if big else "cap", i, c.x, c.y + (17.0 if big else 15.0), Color(1.6, 1.5, 1.6))
	for q: Dictionary in w.garden.pods:
		if q.wait > 40 or _far(q.x):
			continue
		if q.wait > 0:
			_put(behind, "pod", 0, q.x, q.y, Color(1.5, 1.45, 1.4), 1.0 - q.wait / 50.0, 1.0 - q.wait / 50.0)
			continue
		var small := minf(1.0, 0.3 + q.age / 30.0)
		var i := 0.0 if q.swell < 0 else 1.0 + 4.9 * float(q.swell) / Garden.SWELL
		var breath := 1.0 + 0.025 * sin(main.time * 0.05 + q.x)
		_put(behind, "pod", i, q.x + (sin(main.time * 2.0) if q.swell > 12 else 0.0), q.y + 1.0, Color(1.5, 1.45, 1.4) if q.swell < 0 or main.time / 4 % 2 == 0 else Color(2.4, 2.1, 1.5), small, small * breath)
	for b: Dictionary in w.garden.beds:
		_put(behind, "bed", 0.0 if b.t < 40 else (1.0 if b.t < 95 else (2.0 if b.t < 150 else 3.0)), b.x + (sin(main.time * 1.4) if b.t > 170 else 0.0), b.y + 1.0, Color(1.5, 1.45, 1.45) if b.t < 160 or main.time / 5 % 2 == 0 else Color(2.2, 1.5, 1.4))
	for e in w.enemies:
		if e.species != "gardener":
			continue
		for f: Dictionary in e.flowers:
			var up := clampf(f.t / 20.0, 0.1, 1.0)
			_put(behind, "flower", 0.0 if f.t < 20 else 1.0 + f.t / 14 % 2, f.x + (sin(main.time * 2.0) * 2.0 if f.still > 0 else 0.0), e.y + 1.0, Color(1.7, 1.55, 1.55) if f.still < 5 else Color(3.0, 2.8, 2.8), up, up)
			_vein(f.x, e)

## What the flower drinks for him runs over the floor.
func _vein(x: float, e) -> void:
	var n := int(absf(x - e.x) / 16.0)
	for i in n:
		var at := lerpf(x, e.x, i / float(maxi(1, n)))
		var beat := maxf(0.0, sin(main.time * 0.14 - i * 0.7))
		behind.draw_rect(Rect2(at - 5.0, e.y - 2.0 + sin(at * 0.4), 11, 2), Color(0.45 + 0.8 * beat, 0.12, 0.1, 0.9))

func _draw_front() -> void:
	var w = main.world
	for q: Dictionary in w.garden.hedges:
		if _far(q.x):
			continue
		var up := clampf(q.age / 24.0, 0.05, 1.0)
		if q.left >= 0 and q.left < 30:
			up *= q.left / 30.0
		var i := clampi(3 - int(q.hp), 0, 2)
		_put(front, "hedge", i, q.x + (sin(main.time * 2.3) * 1.6 if q.still > 2 else 0.0), q.y + 2.0, Color(1.7, 1.62, 1.62) if q.still < 7 else Color(2.6, 2.4, 2.4), 1.0, q.tall / 42.0 * up)
	for r: Dictionary in w.garden.roots:
		if r.t < 0 or _far(r.x):
			continue
		var k: int = r.t - Garden.WARN
		var i := 0.0 if k < 0 else (1.0 if k < 2 else (2.0 if k < 6 else (3.0 if k < 12 else (4.0 if k < 17 else 5.0))))
		_put(front, "root", i, r.x + (sin(main.time * 2.0) if k < 0 else 0.0), r.y + 1.0, Color(1.6, 1.5, 1.45), 1.0 if int(r.x) % 2 == 0 else -1.0, 1.0, 2.0)
	for e in w.enemies:
		if e.species == "gardener" and not e.walls.is_empty():
			_walls(e)
	for b: Array in bits:
		b[1] += 1
		_put(front, "fruit", 2, b[0], Levels.GROUND + 1.0, Color(1.3, 1.2, 1.2, clampf((240 - b[1]) / 60.0, 0.0, 1.0)))
	bits = bits.filter(func(b): return b[1] < 240)
	for c: Dictionary in w.garden.clouds:
		if not _far(c.x):
			_dust(c)

func _walls(e) -> void:
	var from := _cell("wall")
	for side: float in [1.0, -1.0]:
		var x: float = e.walls[0] if side > 0.0 else e.walls[1]
		for i in 6: # behind them the garden grows into the dark
			var at: float = x - side * (26.0 * i - 34.0)
			var much := Color(0.03, 0.025, 0.035, [0.3, 0.3, 0.34, 0.4, 0.5, 0.0][i])
			front.draw_rect(Rect2(-60, -60, at + 60.0, Levels.GROUND + 62.0) if side > 0.0 else Rect2(at, -60, main.world.level.width - at + 60.0, Levels.GROUND + 62.0), much)
		front.draw_set_transform(Vector2(roundf(x - side * 60.0), 0), 0.0, Vector2(-side, 1.0))
		for i in 8:
			front.draw_texture_rect_region(sheet, Rect2(-86, Levels.GROUND + 2.0 - 48.0 * (i + 1), 96, 48), Rect2(from.position + Vector2(0, 36), Vector2(96, 48)), Color(0.5, 0.45, 0.5))
		front.draw_set_transform(Vector2(roundf(x + sin(main.time * 0.03) * 1.5), 0), 0.0, Vector2(side, 1.0))
		var y: float = Levels.GROUND + 2.0
		while y > -50.0:
			front.draw_texture_rect_region(sheet, Rect2(-86, y - 48.0, 96, 48), Rect2(from.position + Vector2(0, 36), Vector2(96, 48)), Color(1.5, 1.4, 1.42))
			y -= 48.0
	front.draw_set_transform(Vector2.ZERO)

## A bank of dust. Its edge is where it begins to rot you.
func _dust(c: Dictionary) -> void:
	var wide: float = c.r * minf(1.0, 0.45 + c.age / 30.0)
	var a := clampf(c.left / 50.0, 0.0, 1.0) * clampf(c.age / 10.0, 0.3, 1.0)
	for i in 3: # three layers that do not move together
		var f: int = posmod(int(main.time / (9.0 + i * 3.0)) * (1 if i != 1 else -1) + i * 4 + int(c.x), 12)
		var big: float = wide / 74.0 * (1.12 - i * 0.14)
		var x: float = c.x + sin(main.time * 0.011 * (i + 1) + i * 2.0) * wide * 0.09
		var way := -1.0 if (i + int(c.x)) % 2 == 0 else 1.0
		front.draw_texture_rect_region(DUST_ART, Rect2(roundf(x) - 80.0 * big, c.y + 6.0 - 92.0 * big, 160.0 * big * way, 104.0 * big), Rect2(f % 6 * 160, f / 6 * 104, 160, 104), Color(0.86, 0.72, 0.56, [0.42, 0.34, 0.3][i] * a))

## On top of everything.
func draw(c: Node2D) -> void:
	c.draw_set_transform(Vector2.ZERO)
	var p = main.world.player
	for q: Dictionary in main.world.garden.pods: # the cracks glow before it bursts
		if q.swell > 14 and q.wait == 0 and not _far(q.x):
			c.draw_arc(Vector2(q.x, q.y - 8.0), 14.0 + q.swell * 0.25, 0.0, TAU, 24, Color(1.0, 0.75, 0.25, 0.25 + 0.5 * q.swell / Garden.SWELL), 1.0)
	if (p.rot > 0.5 or p.sick > 0) and p.state != "dead": # how much of it is in him
		var at := Vector2(roundf(p.x) - 20.0, roundf(p.y) - 66.0 - (8.0 if p.air < 1.0 else 0.0))
		c.draw_rect(Rect2(at, Vector2(40, 5)), Color("0b090d"))
		c.draw_rect(Rect2(at + Vector2(1, 1), Vector2(ceilf(38.0 * p.rot / 100.0), 3)), Color("a3262a") if p.sick > 0 and main.time / 8 % 2 == 0 else (Color("e8c65a") if p.rot > 70.0 and main.time / 6 % 2 == 0 else Color("b58a35")))

func shot(c: Node2D, s: Dictionary) -> bool:
	if s.kind == "seed":
		c.draw_set_transform(Vector2(s.x, s.y), main.time * 0.2)
		c.draw_texture_rect_region(sheet, Rect2(-12, -12, 24, 24), Rect2(_cell("seed").position + Vector2(52, 32), Vector2(24, 24)), Color(0.95, 0.88, 0.8))
		return true
	if s.kind == "dust":
		c.draw_set_transform(Vector2(s.x, s.y))
		c.draw_texture_rect_region(DUST_ART, Rect2(-26, -30, 52, 34), Rect2(main.time / 5 % 6 * 160, 0, 160, 104), Color(0.8, 0.7, 0.5, 0.7))
		return true
	if s.get("look", "") == "fruit":
		var near := clampf(1.0 - s.wait / 60.0, 0.0, 1.0)
		main.bosses._mark(c, s.x, 20.0, near, true)
		c.draw_set_transform(Vector2(s.x + (sin(main.time * 1.3) * 1.5 if s.wait > 0 else 0.0), s.y + 2.0))
		c.draw_texture_rect_region(sheet, Rect2(-FOOT, CELL), _cell("fruit", 0 if s.wait > 0 else 1), Color(0.9, 0.84, 0.8))
		return true
	if s.get("look", "") == "scythe":
		for i in 3: # it leaves a shine behind
			c.draw_set_transform(Vector2(s.x - s.vx * 0.016 * i, s.y), (main.time - i * 2) * 0.42 * s.way, Vector2(s.way, 1.0))
			c.draw_texture_rect_region(sheet, Rect2(-46, -34, 92, 68), Rect2(_cell("scythe").position + Vector2(18, 16), Vector2(92, 68)), Color(0.95, 0.93, 0.95, [1.0, 0.28, 0.12][i]))
		return true
	return false

## Returns true when it was one of its own.
func event(e: Dictionary) -> bool:
	match e.type:
		"puff":
			Sound.at("puff", e.x, e.y)
			main._burst(e.x, e.y, 22, DUST, 120)
		"dust_burns":
			Sound.at("dust_burns", e.x, e.y)
			main._burst(e.x, e.y, 46, Color("f7a83c"), 260)
			main._burst(e.x, e.y, 20, Color("fdd467"), 150)
			main.flare = 2.6
			main.rumble(0.8, 0.3)
			main.shake = maxf(main.shake, 8.0)
		"swells":
			Sound.at("swells", e.x, e.y, -2.0, randf_range(0.94, 1.08))
		"hedge_cut", "hedge_falls":
			Sound.at(e.type, e.x, e.y)
			main._burst(e.x, e.y, 10 if e.type == "hedge_cut" else 28, EARTH, 110)
			main._burst(e.x, e.y, 5, LEAF, 90)
		"bed_dies":
			Sound.at("hedge_falls", e.x, e.y, 0.0, 1.25)
			main._burst(e.x, e.y, 20, EARTH, 120)
			main._burst(e.x, e.y, 8, ROSE, 90)
		"blooms":
			Sound.at("blooms", e.x, e.y)
			main._burst(e.x, e.y, 22, ROSE, 110)
		"root_cracks":
			Sound.at("root_cracks", e.x, e.y, -5.0, randf_range(0.9, 1.1))
			main._burst(e.x, e.y, 4, EARTH, 60)
		"root_out":
			Sound.at("root_out", e.x, e.y, -2.0, randf_range(0.9, 1.1))
			main._burst(e.x, e.y + 16.0, 12, EARTH, 150)
			main.shake = maxf(main.shake, 2.0)
		"pricked":
			Sound.at("pricked", e.x, e.y)
			main._burst(e.x, e.y, 12, ROSE, 100)
			main.rumble(0.4, 0.15)
		"coughs":
			Sound.at("coughs", e.x, e.y)
			main._burst(e.x, e.y, 6, DUST, 40)
		"rotten":
			Sound.at("rotten", e.x, e.y)
			main._burst(e.x, e.y, 26, DUST, 90)
			main.shake = maxf(main.shake, 4.0)
			main.ui.toast("The dust is in your lungs. A flask or a font washes it out", main.UI.RED)
		"cap":
			Sound.at("cap", e.x, e.y, 0.0, randf_range(0.95, 1.05))
		"vine_creaks":
			Sound.at("vine_creaks", e.x, e.y)
			main._burst(e.x, e.y, 6, STRAW, 40)
		"vine_tears":
			Sound.at("vine_tears", e.x, e.y)
			for i in 34:
				main.particles.append([e.x + randf_range(-0.5, 0.5) * e.value, e.y + randf_range(-60, 70), randf_range(-0.6, 0.6), randf_range(-0.5, 0.8), STRAW, randi_range(24, 50), 0.12])
			main.shake = maxf(main.shake, 4.0)
		"seed_lands":
			Sound.at("seed_lands", e.x, e.y, -4.0)
			main._burst(e.x, e.y, 5, EARTH, 60)
		"shed":
			main._burst(e.x, e.y, 12, DUST, 50)
		"moth", "seeds", "snip", "straw", "briar", "root_step", "branch":
			Sound.at(e.type, e.x, e.y, -3.0, randf_range(0.93, 1.07))
			if e.type == "straw":
				main._burst(e.x, e.y, 6, STRAW, 60)
		"creak", "can", "thorns_go", "roots_down", "bursts_open", "sown", "walls_grow":
			Sound.at(e.type, e.x, e.y)
			if e.type in ["bursts_open", "roots_down", "thorns_go"]:
				main._burst(e.x, e.y, 26, EARTH, 170)
				main.shake = maxf(main.shake, 6.0)
			if e.type == "roots_down":
				main.ui.toast("He drinks from the earth. Cut one of the flowers", main.UI.GOLD)
			if e.type == "walls_grow":
				main.rumble(1.0, 0.8)
				main.shake = 9.0
		"root_drinks":
			Sound.at("root_drinks", e.x, e.y, -4.0)
			main.numbers.append([e.x, e.y, "+%d" % int(e.value), Color("a3262a"), 50])
		"flower_cut":
			Sound.at("flower_cut", e.x, e.y)
			main._burst(e.x, e.y, 34, ROSE, 150)
			main.shake = maxf(main.shake, 3.0)
		"ham_lands":
			if e.value != 1.0:
				return false
			Sound.at("fruit_lands", e.x, e.y)
			main._burst(e.x, e.y - 4.0, 18, Color("b3a27f"), 130)
			bits.append([e.x, 0])
			main.shake = maxf(main.shake, 3.0)
		_:
			return false
	return true
