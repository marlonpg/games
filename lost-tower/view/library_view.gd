extends RefCounted
## Draws the Black Library (sim/library.gd): lamps, ink, loose shelves, lines that burn, seals, bells, books that slide
## out of the wall, pages that carry you, and how loud you are. The pictures come from art/blender/library_things.py.

const Library := preload("res://sim/library.gd")
const Levels := preload("res://sim/level_data.gd")
const Terrain := preload("res://sim/terrain.gd")
const Sound := preload("res://view/sound.gd")
const Settings := preload("res://view/settings.gd")
const CELL := Vector2(272, 176)
const FOOT := Vector2(136, 160)
const THINGS := "library_things"
const FLAME := Color("ffc36a")
const WAX := Color("d8452f")
const INK := Color("0b0814")
const VIOLET := Color("6a55b0")
const PAPER := Color("d9cda9")
const DUST := Color("7a7078")
const WOOD := Color(1.5, 1.44, 1.46)
const FIRE := preload("res://assets/sprites/flames.png")
const LAMPS := 7

var main
var sheet: Texture2D
var wall: Node2D
var behind: Node2D
var front: Node2D
var lamps := []
var pages := []    # x, y, up, side, turn, frame, the wind it belongs to
var rings := []    # how far a noise goes: x, y, age, how loud
var told := false  # that he should stand still

func build(p_main) -> void:
	main = p_main
	lamps = []
	pages = []
	rings = []
	told = false
	sheet = main.sheet(THINGS)
	if is_instance_valid(behind): # the old floor may draw once more before it is gone
		wall.draw.disconnect(_draw_wall)
		behind.draw.disconnect(_draw_behind)
		front.draw.disconnect(_draw_front)
	wall = Node2D.new()
	wall.draw.connect(_draw_wall)
	main.stage.add_child(wall)
	behind = Node2D.new()
	behind.z_index = 1
	behind.draw.connect(_draw_behind)
	main.stage.add_child(behind)
	front = Node2D.new()
	front.z_index = 2
	front.draw.connect(_draw_front)
	main.stage.add_child(front)
	if here():
		for i in LAMPS:
			lamps.append(main._light(FLAME, 0.0, 190.0))

func here() -> bool:
	return main.world.level.get("library", false) or main.world.library.on

func _far(x: float, room := 440.0) -> bool:
	return absf(x - main.cam_x - 320.0) > room

func _cell(move: String, i := 0.0) -> Rect2:
	var n: int = main.bosses.one(THINGS, move, i)
	return Rect2(Vector2(n % 8, n / 8) * CELL, CELL)

func _put(on: CanvasItem, move: String, i: float, x: float, y: float, c := WOOD, wide := 1.0, tall := 1.0, facing := 1) -> void:
	on.draw_set_transform(Vector2(roundf(x), roundf(y)), 0.0, Vector2(facing, 1.0))
	on.draw_texture_rect_region(sheet, Rect2(-FOOT.x * wide, -FOOT.y * tall, CELL.x * wide, CELL.y * tall), _cell(move, i), c)
	on.draw_set_transform(Vector2.ZERO)

## Something small, turned. mid: how high over the foot its middle is in the drawing.
func _turned(on: CanvasItem, move: String, i: float, at: Vector2, angle: float, mid: float, size := 1.0, c := WOOD) -> void:
	on.draw_set_transform(at.round(), angle, Vector2(size, size))
	var from := _cell(move, i)
	on.draw_texture_rect_region(sheet, Rect2(-34, -20, 68, 40), Rect2(from.position + FOOT + Vector2(-34, -mid - 20), Vector2(68, 40)), c)
	on.draw_set_transform(Vector2.ZERO)

func _roof(x: float, y: float) -> float:
	for w: Dictionary in main.world.level.get("wings", []):
		for r: Rect2 in w.rooms:
			if x >= r.position.x and x < r.end.x and y - 6.0 >= r.position.y and y - 6.0 < r.end.y + 8.0:
				return r.position.y
	return 32.0

func step() -> void:
	wall.queue_redraw()
	behind.queue_redraw()
	front.queue_redraw()
	if not here():
		return
	var w = main.world
	var lib = w.library
	while lamps.size() < LAMPS: # an Elite brought his ink to another floor
		lamps.append(main._light(FLAME, 0.0, 190.0))
	if lib.loud > 0.3 and (rings.is_empty() or rings[-1][2] > 7) and _listeners(w):
		rings.append([w.player.x, w.player.y, 0, lib.loud])
	for r: Array in rings:
		r[2] += 1
	rings = rings.filter(func(r): return r[2] < 26)
	var hot := [] # x, y, how strong, how wide, colour
	for l: Dictionary in lib.lamps:
		if l.lit > 0 and not _far(l.x, 620.0):
			var low: float = clampf(l.lit / 240.0, 0.25, 1.0) # it says when it will go out
			var wild: float = 0.05 if low == 1.0 else 0.3
			hot.append([l.x, l.y - 46.0, 3.6 * low * (1.0 + wild * sin(main.time * 0.5 + l.x)), 260.0, FLAME])
			if main.time % 5 == 0 and randf() < 0.6:
				main.particles.append([l.x + randf_range(-3, 3), l.y - 54.0, randf_range(-0.1, 0.1), randf_range(-0.7, -0.3), FLAME, randi_range(20, 46), 0.0])
	for q: Dictionary in lib.lines:
		var x: float = q.x + q.w * 0.5
		if q.t > 0 and not _far(x, 600.0):
			hot.append([x, q.y - 14.0, 0.5 + 0.8 * q.t / Library.FLARE if q.t < Library.FLARE else 3.2 * clampf((Library.OUT - q.t) / 20.0, 0.0, 1.0), 170.0, WAX])
			if q.t >= Library.FLARE and q.t < Library.FLARE + 12:
				for i in 4:
					main.particles.append([q.x + randf() * q.w, q.y - 4.0, randf_range(-0.4, 0.4), randf_range(-2.6, -0.8), [WAX, FLAME][i % 2], randi_range(14, 36), 0.03])
	for q: Dictionary in lib.seals:
		if q.look == "" and q.t > 0:
			hot.append([q.x, q.y - 20.0, 1.2, 110.0, WAX])
	for c: float in w.level.get("decor", {}).get("candles", []):
		if not _far(c):
			hot.append([c, Levels.GROUND - 18.0, 0.8 + 0.08 * sin(main.time * 0.21 + c), 90.0, FLAME])
	for e in w.enemies:
		if e.species == "archivist" and e.phase == 4 and e.alive() and e.state == "gaze" and e.t >= e.OPENS:
			hot.append([e.x, e.y - 100.0, 2.4, 420.0, Color("b7a0ff")])
	hot.sort_custom(func(a, b): return absf(a[0] - main.cam_x - 320.0) < absf(b[0] - main.cam_x - 320.0))
	for i in lamps.size():
		var l: PointLight2D = lamps[i]
		if i >= hot.size():
			l.energy = lerpf(l.energy, 0.0, 0.3)
			continue
		var q: Array = hot[i]
		var place := Vector2(q[0], q[1])
		if l.position.distance_to(place) > 60.0: # it does not fly through the room
			l.energy = 0.0
		l.position = place
		l.color = q[4]
		l.texture_scale = q[3] / 128.0
		l.energy = lerpf(l.energy, q[2], 0.25)
	_whirl(w)
	for q: Dictionary in lib.cases:
		if q.shake > 20.0 and not _far(q.x) and randf() < q.shake / 160.0:
			main.particles.append([q.x + randf_range(-24, 24), q.y - randf_range(30, 118), 0.0, randf_range(0.2, 0.7), DUST, randi_range(20, 50), 0.02])

func _listeners(w) -> bool:
	return w.library.cases.any(func(q): return q.t < 0 and absf(q.x - w.player.x) < 260.0) or w.enemies.any(func(e): return e.alive() and (e.species == "lector" and e.state == "reads" and absf(e.x - w.player.x) < 300.0 or e.species == "archivist" and e.phase < 4))

## Pages in the air. They show where it carries him, and which way.
func _whirl(w) -> void:
	for q: Dictionary in w.terrain.winds:
		if not q.has("lift") or _far(q.x + q.w * 0.5, 380.0 + q.w * 0.5):
			continue
		var top: float = maxf(q.top, main.cam_y - 30.0)
		var low: float = minf(q.bottom, main.cam_y + 390.0)
		if low <= top:
			continue
		var on: bool = q.period == 0 or (w.ticks + q.offset) % q.period < q.on
		var up: float = q.lift / 60.0 if on else 0.9
		var mine: int = pages.filter(func(p): return is_same(p[6], q)).size()
		if mine < q.w * (low - top) / 1900.0:
			for i in 2:
				pages.append([q.x + randf() * q.w, randf_range(top, low) if mine < 12 else (low if up < 0.0 else top), 0.0, randf() * TAU, randf() * TAU, randi() % 4, q, randf_range(0.7, 1.25)])
		for p: Array in pages:
			if is_same(p[6], q):
				p[2] = lerpf(p[2], up * p[7], 0.06)
	for p: Array in pages:
		p[1] += p[2]
		p[3] += 0.045
		p[0] += sin(p[3]) * 0.7
		p[4] += 0.05 * p[7]
	pages = pages.filter(func(p): return p[0] > p[6].x and p[0] < p[6].x + p[6].w and p[1] > maxf(p[6].top, main.cam_y - 60.0) and p[1] < minf(p[6].bottom, main.cam_y + 420.0))

## Ink that dries is grey, and who is not there is not seen.
func tone(e, s: Sprite2D) -> void:
	if not here() or e.flash > 3 or not e.alive():
		return
	if e.species in ["inkling", "snuffer"] and main.world.library.in_light(e.x, e.y):
		s.modulate = s.modulate.lerp(Color(2.5, 2.2, 1.9), 0.4)
	if e.species == "snuffer":
		if e.state == "fade":
			s.modulate.a = clampf(1.0 - (e.t - 8) / float(e.FADE - 8), 0.0, 1.0)
		elif e.state == "windup" and e.act == "behind":
			s.modulate.a = clampf(0.25 + e.t / 9.0, 0.0, 1.0)
	elif e.species == "archivist" and e.phase == 4 and main.world.library.in_light(e.x, e.y):
		s.modulate = s.modulate.lerp(Color(2.4, 2.0, 1.7), 0.3)

func _draw_wall() -> void:
	if not here():
		return
	var decor: Dictionary = main.world.level.get("decor", {})
	for x: float in decor.get("desks", []):
		if not _far(x):
			_put(wall, "desk", 0, x, Levels.GROUND + 1.0)
	for x: float in decor.get("piles", []):
		if not _far(x):
			_put(wall, "pile", int(x) / 10 % 3, x, Levels.GROUND + 1.0)
	for x: float in decor.get("lectern", []):
		if not _far(x):
			_put(wall, "lectern", 0, x + 40.0, Levels.GROUND + 1.0)
	for l: Dictionary in main.world.terrain.ladders: # the rail that a ladder rolls on
		if l.has("far"):
			var a: float = minf(l.x0, l.x0 + l.far) - 18.0
			var b: float = maxf(l.x0, l.x0 + l.far) + 18.0
			if b > main.cam_x and a < main.cam_x + 640.0:
				wall.draw_rect(Rect2(a, main.heights.top_of(l) - 1.0, b - a, 3), Color(0.36, 0.28, 0.17))
				wall.draw_rect(Rect2(a, main.heights.top_of(l) - 1.0, b - a, 1), Color(0.72, 0.56, 0.32))

func _draw_behind() -> void:
	if not here():
		return
	var w = main.world
	for m: Dictionary in w.terrain.movers:
		if m.kind == "book" and not _far(m.x0 + m.w * 0.5):
			_book(m)
		elif m.kind == "wave" and not _far(m.x + m.w * 0.5):
			_wave(m)
	for q: Dictionary in w.library.cases:
		if not _far(q.x, 520.0):
			_case(q)
	for l: Dictionary in w.library.lamps:
		if not _far(l.x):
			_put(behind, "lamp", 1.0 if l.lit > 0 else 0.0, l.x, l.y + 1.0, Color(1.7, 1.6, 1.5) if l.lit > 0 else Color(1.35, 1.32, 1.42))
	for b: Dictionary in w.library.bells:
		if not _far(b.x):
			var swings: bool = b.t > Library.RING - 110
			var roof := _roof(b.x, b.y)
			behind.draw_line(Vector2(b.x, roof), Vector2(b.x, b.y - 30.0), Color(0.34, 0.33, 0.38), 2.0)
			var ready: Color = WOOD if b.t == 0 or swings else Color(0.8, 0.78, 0.84)
			_put(behind, "bell", 1.0 + main.time / 9 % 2 if swings else 0.0, b.x, b.y + 71.0, ready)

## It comes out of the wall between the others. What is still inside is not drawn.
func _book(m: Dictionary) -> void:
	var a: float = clampf(m.x, m.x0, m.x0 + m.w)
	var b: float = clampf(m.x + m.w, m.x0, m.x0 + m.w)
	if b - a < 2.0:
		return
	var from := _cell("step")
	var k: float = 74.0 / m.w # the drawing is 74 wide
	var left: float = from.position.x + 98.0 + (a - m.x) * k
	var late: bool = m.solid and m.on - m.t < 60 # it goes back soon
	behind.draw_texture_rect_region(sheet, Rect2(roundf(a), roundf(m.y) - 4.0 + (sin(main.time * 1.6) if late else 0.0), roundf(b - a), 26), Rect2(left, from.position.y + FOOT.y - 4.0, (b - a) * k, 20), WOOD if m.solid else Color(0.9, 0.86, 0.9))

func _wave(m: Dictionary) -> void:
	var left: int = m.on - m.t
	var i := 0.0
	if m.solid:
		i = m.t / 5.0 if left > 40 else (1.0 if main.time / 6 % 2 == 0 else 2.0)
	var y: float = m.y + sin(main.time * 0.05 + m.x) * (0.0 if m.solid else 2.0)
	if not m.solid and m.period - m.t < 46: # it wakes up
		y += sin(main.time * 1.5)
	_put(behind, "wave", i, m.x + m.w * 0.5, y + (3.0 if i >= 2.0 else 14.0), WOOD if m.solid else Color(0.85, 0.8, 1.0), m.w / 74.0 if i >= 1.0 else 1.0)

func _case(q: Dictionary) -> void:
	var i := 0.0
	var x: float = q.x
	if q.t < 0:
		if q.shake > 25.0:
			x += sin(main.time * 1.9) * q.shake / 60.0
			i = 1.0 if q.shake > 72.0 and main.time / 5 % 2 == 0 else 0.0
	elif q.t < Library.LEAN:
		i = 5.0 * pow(q.t / float(Library.LEAN), 1.6)
	elif q.t < Library.LEAN + Library.LIES:
		i = 5.0
	else: # somebody wants it to stand
		i = 5.0 * (1.0 - (q.t - Library.LEAN - Library.LIES) / float(Library.UP))
	_put(behind, "case", i, x, q.y + 1.0, WOOD, 1.0, 1.0, q.dir)

func _draw_front() -> void:
	if not here():
		return
	for q: Dictionary in main.world.library.inks:
		if not _far(q.x + q.w * 0.5, 340.0 + q.w * 0.5):
			_ink(q)
	for q: Dictionary in main.world.library.seals: # what falls stands before the wall
		if q.t < Library.FOLLOWS or _far(q.x):
			continue
		if q.look == "":
			if q.t < Library.FALLS:
				var k: float = maxf(0.0, (q.t - Library.FALLS + 13) / 13.0)
				if k > 0.0:
					_put(front, "seal", 0, q.x, q.y - 230.0 * (1.0 - k * k), Color(1.8, 1.7, 1.7))
			else:
				_put(front, "seal", 1, q.x, q.y + 1.0, Color(1.8, 1.7, 1.7, clampf((Library.FALLS + 26 - q.t) / 8.0, 0.0, 1.0)))
		elif q.t >= Library.FALLS - 6:
			var at: int = q.t - Library.FALLS
			_put(front, "arm", 0.0 if at < -3 else (1.0 if at < 0 else (2.0 if at < 14 else 3.0)), q.x, q.y + 1.0 + maxf(0.0, at - 16) * 3.0, Color(1.8, 1.7, 1.9))

## Black, and it shines like oil. Near a lamp it goes back to the middle.
func _ink(q: Dictionary) -> void:
	var wide: float = q.w * (1.0 - 0.75 * q.dry) * (1.0 if q.life < 0 else clampf(q.life / 60.0, 0.1, 1.0))
	var x: float = q.x + (q.w - wide) * 0.5
	var a: float = 1.0 - 0.75 * q.dry
	for i in int(wide / 2.0):
		var px: float = roundf(x + i * 2.0)
		var e: float = minf(i * 2.0, wide - i * 2.0)
		var high: float = minf(3.0, 1.0 + e * 0.3) + (1.0 if sin(px * 0.21 + main.time * 0.035) > 0.55 else 0.0)
		front.draw_rect(Rect2(px, q.y - high + 1.0, 2, high + 3.0), Color(INK, a))
		if sin(px * 0.13 - main.time * 0.028) + 0.5 * sin(px * 0.41) > 0.72:
			front.draw_rect(Rect2(px, q.y - high + 1.0, 2, 1), Color(0.5, 0.42, 0.82, a))

## Letters: every one is a few strokes, and no two are the same.
func _glyph(c: CanvasItem, x: float, y: float, n: int, col: Color) -> void:
	var h := n * 7919 % 613
	c.draw_rect(Rect2(x, y - 6, 1, 6), col)
	if h % 2 == 0: c.draw_rect(Rect2(x, y - 6, 4, 1), col)
	if h % 3 == 0: c.draw_rect(Rect2(x + 3, y - 5, 1, 5), col)
	if h % 5 < 3: c.draw_rect(Rect2(x, y - 3, 3, 1), col)
	if h % 7 < 3: c.draw_rect(Rect2(x + 1, y - 1, 4, 1), col)

## On top of everything.
func draw(c: Node2D) -> void:
	c.draw_set_transform(Vector2.ZERO)
	if not here():
		return
	var w = main.world
	var lib = w.library
	for p: Array in pages:
		var on: bool = p[2] < 0.0
		_turned(c, "page", p[5], Vector2(p[0], p[1]), sin(p[4]) * 1.1, 60.0, 0.75 * p[7], Color(0.95, 0.92, 0.86, 0.85) if on else Color(0.62, 0.6, 0.62, 0.7))
	for q: Dictionary in lib.lines:
		if q.t > 0 and not _far(q.x + q.w * 0.5, 340.0 + q.w * 0.5):
			_line(c, q)
	for q: Dictionary in lib.seals:
		if q.t > 0 and not _far(q.x):
			_seal(c, q)
	for q: Dictionary in lib.cases: # where it will lie
		if q.t >= 0 and q.t < Library.LEAN and not _far(q.x):
			var a: float = q.x if q.dir > 0 else q.x - Library.LONG
			c.draw_rect(Rect2(a, q.y - 1.0, Library.LONG, 3), Color(0.95, 0.3, 0.18, 0.4 + 0.5 * q.t / Library.LEAN))
	for r: Array in rings: # so far they hear it
		var k: float = r[2] / 26.0
		c.draw_set_transform(Vector2(r[0], r[1]), 0.0, Vector2(1.0, 0.16))
		c.draw_arc(Vector2.ZERO, 16.0 + 150.0 * r[3] * k, 0.0, TAU, 48, Color(0.86, 0.84, 0.95, 0.4 * (1.0 - k)), 4.0)
	c.draw_set_transform(Vector2.ZERO)
	for e in w.enemies:
		if not e.alive() or _far(e.x, 500.0):
			continue
		if e.species == "lector" and e.state == "reads" and e.noise > 0.05: # how much he has heard
			for i in 3:
				c.draw_rect(Rect2(roundf(e.x) - 8.0 + i * 6.0, roundf(e.y - e.h) - 16.0, 4, 4), Color("0b090d"))
				if e.noise > i * 0.33:
					c.draw_rect(Rect2(roundf(e.x) - 7.0 + i * 6.0, roundf(e.y - e.h) - 15.0, 2, 2), WAX if e.noise > 0.66 else FLAME)
		if e.species == "archivist":
			_boss(c, w, e)

func _line(c: Node2D, q: Dictionary) -> void:
	var n := int(q.w / 8.0)
	var k: float = clampf(q.t / float(Library.WRITES), 0.0, 1.0)
	var heat: float = clampf((q.t - Library.WRITES) / float(Library.FLARE - Library.WRITES), 0.0, 1.0)
	var out: float = clampf((Library.OUT - q.t) / 20.0, 0.0, 1.0)
	if q.t < Library.FLARE:
		c.draw_rect(Rect2(q.x, q.y, q.w, 2), Color(0.8, 0.2, 0.16, 0.15 + 0.6 * heat))
		for i in int(n * k):
			_glyph(c, q.x + 2.0 + i * 8.0, q.y - 1.0, i + int(q.x), VIOLET.lerp(Color(1.0, 0.5, 0.25), heat))
		return
	c.draw_rect(Rect2(q.x, q.y, q.w, 2), Color(1.0, 0.5, 0.2, 0.7 * out))
	var grown: float = clampf((q.t - Library.FLARE + 3) / 5.0, 0.0, 1.0) * out
	for i in int(q.w / 9.0): # every letter is a flame
		var size: float = (0.42 + 0.22 * absf(sin(i * 2.3 + q.x))) * grown
		if size > 0.05:
			c.draw_texture_rect_region(FIRE, Rect2(q.x + 4.5 + i * 9.0 - 16.0 * size, q.y - 52.0 * size, 32.0 * size, 56.0 * size), Rect2((int(main.time / 4.0) + i * 3) % 8 * 32, 0, 32, 56))

func _seal(c: Node2D, q: Dictionary) -> void:
	if q.t >= Library.FALLS + 4:
		return
	var stays: bool = q.t >= Library.FOLLOWS
	var tone: Color = WAX if q.look == "" else VIOLET.lightened(0.25)
	var red := Color(1.0, 0.3, 0.18) if stays else tone
	var k := minf(1.0, q.t / 14.0)
	c.draw_set_transform(Vector2(roundf(q.x), roundf(q.y) + 1.0), 0.0, Vector2(1.0, 0.16))
	c.draw_circle(Vector2.ZERO, 25.0 * k, Color(red, 0.2 + (0.25 if stays else 0.0)))
	c.draw_arc(Vector2.ZERO, 25.0 * k, 0.0, TAU, 36, Color(red, 0.9 if stays else 0.55), 6.0)
	c.draw_arc(Vector2.ZERO, 16.0 * k, main.time * 0.05, main.time * 0.05 + 4.6, 24, Color(red, 0.6), 4.0)
	c.draw_set_transform(Vector2.ZERO)
	if not stays: # his name, over him
		for i in 5:
			_glyph(c, roundf(q.x) - 19.0 + i * 8.0, roundf(q.y) - 62.0 + sin(main.time * 0.1 + i), i * 3 + 11, Color(tone, 0.85 * k))

func _boss(c: Node2D, w, e) -> void:
	if e.phase < 4: # where he thinks you are
		if e.knows and not e.state in ["sleep", "wake", "ring", "open", "hurt", "held"]:
			c.draw_set_transform(Vector2(roundf(e.there), e.y + 1.0), 0.0, Vector2(1.0, 0.16))
			c.draw_arc(Vector2.ZERO, 13.0 + main.time % 24 * 0.5, 0.0, TAU, 28, Color(0.86, 0.84, 0.95, 0.55 * (1.0 - main.time % 24 / 24.0)), 4.0)
			c.draw_set_transform(Vector2.ZERO)
		return
	if e.state == "gaze" and e.t > e.OPENS - 26 and e.t < e.OPENS + e.LOOKS:
		var looks: bool = e.t >= e.OPENS
		var from := Vector2(e.x + e.facing * 6.0, e.y - 100.0)
		var side: int = e.facing
		var a: float = 0.05 + 0.02 * sin(main.time * 0.3) if looks else 0.02
		for i in 3: # what it sees
			var up: float = 60.0 + 34.0 * i
			c.draw_colored_polygon(PackedVector2Array([from, Vector2(e.x + side * 700.0, e.y - up - 60.0), Vector2(e.x + side * 700.0, e.y + 2.0), Vector2(e.x + side * (40.0 + 20.0 * i), e.y + 2.0)]), Color(0.72, 0.62, 1.0, a))
		var p = w.player
		var at := Vector2(roundf(p.x) - 14.0, roundf(p.y) - 70.0)
		if e.seen > 0: # how much it has seen of him
			c.draw_rect(Rect2(at, Vector2(28, 5)), Color("0b090d"))
			c.draw_rect(Rect2(at + Vector2(1, 1), Vector2(ceilf(26.0 * minf(1.0, e.seen / 7.0)), 3)), WAX)
	if e.state == "erupt" and e.t < e.RISES:
		var k: float = e.t / float(e.RISES)
		c.draw_set_transform(Vector2(e.x, e.y + 1.0), 0.0, Vector2(1.0, 0.13))
		c.draw_circle(Vector2.ZERO, e.BLAST * k, Color(0.12, 0.04, 0.2, 0.6))
		c.draw_arc(Vector2.ZERO, e.BLAST, 0.0, TAU, 44, Color(0.98, 0.3, 0.2, 0.35 + 0.6 * k), 6.0)
		c.draw_set_transform(Vector2.ZERO)

## What flies here. Returns true if it knew the shot.
func shot(c: CanvasItem, s: Dictionary) -> bool:
	match s.kind:
		"page":
			_turned(c, "page", main.time / 4 % 4, Vector2(s.x, s.y), atan2(s.vy, s.vx) + sin(main.time * 0.4) * 0.5, 60.0, 1.0, Color(1.2, 1.12, 1.0))
			if main.time % 4 == 0:
				main.particles.append([s.x, s.y, 0.0, 0.2, PAPER, 14, 0.0])
		"word":
			c.draw_set_transform(Vector2.ZERO)
			c.draw_circle(Vector2(s.x, s.y), 13.0, Color(VIOLET, 0.16))
			_turned(c, "word", main.time / 7 % 2, Vector2(s.x, s.y), sin(main.time * 0.2) * 0.12, 60.0, 1.0, Color(2.6, 2.2, 3.0))
			if main.time % 2 == 0:
				main.particles.append([s.x - signf(s.vx) * 8.0, s.y + randf_range(-5, 5), 0.0, randf_range(0.0, 0.5), VIOLET, randi_range(10, 24), 0.0])
		"needle":
			c.draw_set_transform(Vector2.ZERO)
			var by = s.get("by")
			if by != null:
				var hand := Vector2(by.x + by.facing * 14.0, by.y - by.h * 0.5)
				var points := PackedVector2Array()
				for i in 13:
					var t := i / 12.0
					points.append(hand.lerp(Vector2(s.x, s.y), t) + Vector2(0, sin(t * PI) * 7.0 + sin(t * 14.0 + main.time) * 1.2))
				c.draw_polyline(points, WAX.darkened(0.1), 1.0)
			_turned(c, "needle", 0, Vector2(s.x, s.y), 0.0 if s.vx > 0.0 else PI, 12.0, 1.0, Color(2.0, 2.0, 2.1))
		_:
			return false
	return true

func _near(e: Dictionary, room := 460.0) -> bool:
	return absf(e.x - main.world.player.x) < room and absf(e.y - main.world.player.y) < 330.0

func _ink_burst(x: float, y: float, n: int, fast: float) -> void:
	main._burst(x, y, n, Color("1c1632"), fast)
	main._burst(x, y, n / 3, VIOLET, fast)

## Returns true when it was one of its own.
func event(e: Dictionary) -> bool:
	match e.type:
		"lamp_lit":
			if _near(e, 700.0):
				Sound.at("lamp_lit", e.x, e.y, 0.0, randf_range(0.95, 1.05))
				main._burst(e.x, e.y, 12, FLAME, 80)
		"lamp_out":
			if _near(e):
				Sound.at("lamp_out", e.x, e.y)
				main._burst(e.x, e.y, 10, DUST, 40)
		"case_trembles", "case_leans":
			if _near(e):
				Sound.at(e.type, e.x, e.y)
		"case_falls":
			if _near(e, 640.0):
				var near := clampf(1.0 - absf(e.x - main.world.player.x) / 600.0, 0.15, 1.0)
				Sound.at("case_falls", e.x, e.y, 0.0, randf_range(0.94, 1.04))
				for i in 4:
					main._burst(e.x + (i - 1.5) * 32.0, e.y - 6.0, 10, [DUST, PAPER][i % 2], 150)
				main.shake = maxf(main.shake, 9.0 * near)
				main.rumble(0.8 * near, 0.3)
		"writes", "book_out", "book_opens", "bubbles":
			if _near(e):
				Sound.at(e.type, e.x, e.y, 0.0, randf_range(0.93, 1.07))
		"line_burns":
			if _near(e):
				Sound.at("line_burns", e.x, e.y)
				main.shake = maxf(main.shake, 2.5)
		"seal", "seal_stops":
			Sound.at(e.type, e.x, e.y, 0.0, 1.0 if e.get("value", 0.0) == 0.0 else 0.7)
		"seal_falls":
			var arm: bool = e.get("value", 0.0) > 0.0
			Sound.at("ink_arm" if arm else "seal_falls", e.x, e.y)
			if arm:
				_ink_burst(e.x, e.y, 26, 170)
			else:
				main._burst(e.x, e.y - 3.0, 26, WAX, 170)
			main.shake = maxf(main.shake, 5.0)
		"handbell":
			Sound.at("handbell", e.x, e.y)
			main._burst(e.x, e.y, 12, FLAME, 90)
			rings.append([e.x, Levels.GROUND, 0, 1.8])
		"ink_spills":
			Sound.at("ink_spills", e.x, e.y, -3.0, randf_range(0.9, 1.1))
			_ink_burst(e.x, e.y - 4.0, 12, 70)
		"inkling", "scribe", "folio", "lector", "word", "binder", "thread", "needle", "snuffer", "archivist", "listens", "eyes_voice":
			Sound.at(e.type, e.x, e.y, 0.0, randf_range(0.94, 1.06))
		"pages":
			Sound.at("pages", e.x, e.y)
			main._burst(e.x, e.y, 10, PAPER, 110)
		"lector_wakes":
			Sound.at("lector_wakes", e.x, e.y)
			main._burst(e.x, e.y, 14, DUST, 70)
			main.numbers.append([e.x, e.y - 24.0, "!", main.UI.RED, 50, 2])
		"snuffs_out", "comes_back":
			Sound.at(e.type, e.x, e.y)
			for i in 30:
				main.particles.append([e.x + randf_range(-14, 14), e.y + randf_range(-30, 40), randf_range(-0.4, 0.4), randf_range(-0.9, 0.1), Color("17131f") if i % 3 else VIOLET, randi_range(20, 50), 0.0])
		"stamped":
			Sound.at("stamped", e.x, e.y)
			main._burst(e.x, e.y - 3.0, 24, WAX, 190)
			main.shake = maxf(main.shake, 8.0)
			main.rumble(0.8, 0.25)
		"eye_opens":
			Sound.at("eye_opens", e.x, e.y)
			if not told:
				told = true
				main.ui.toast("It sees whatever moves. Stand still!", main.UI.RED)
		"eye_looks":
			Sound.at("eye_looks", e.x, e.y)
			main.flare = 1.4
		"eye_burns":
			Sound.at("eye_burns", e.x, e.y)
			main._burst(e.x, e.y, 26, Color("b7a0ff"), 170)
			main.shake = maxf(main.shake, 6.0)
		"sinks":
			Sound.at("sinks", e.x, e.y)
			_ink_burst(e.x, e.y - 10.0, 40, 120)
		"erupts":
			Sound.at("erupts", e.x, e.y)
			_ink_burst(e.x - 30.0, e.y, 40, 260)
			_ink_burst(e.x + 30.0, e.y, 40, 260)
			main.shake = 12.0
			main.rumble(1.0, 0.45)
		"dries":
			Sound.at("dries", e.x, e.y)
			main._burst(e.x, e.y, 40, FLAME, 180)
			main.numbers.append([e.x, e.y - 70.0, str(int(e.value)), main.UI.GOLD, 70])
			main.flare = 1.8
			main.ui.toast("The light dries it", main.UI.GOLD)
		"ink_arm":
			Sound.at("ink_arm", e.x, e.y)
			_ink_burst(e.x, e.y, 18, 150)
		_:
			return false
	return true
