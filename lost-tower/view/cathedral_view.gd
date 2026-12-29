extends RefCounted
## Draws the Blood Cathedral (sim/cathedral.gd): the red light of the windows, stripes that burn, censers, chalices, wards,
## the rose wheel, organ pipes, bell ropes, banners, and what the Choir does. The pictures come from art/blender/cathedral_things.py.

const Cathedral := preload("res://sim/cathedral.gd")
const Levels := preload("res://sim/level_data.gd")
const Sound := preload("res://view/sound.gd")
const CELL := Vector2(208, 208)
const FOOT := Vector2(104, 176)
const THINGS := "cathedral_things"
const RED := Color("ff3b30")
const DEEP := Color("8c1220")
const EMBER := Color("ffab52")
const PALE := Color("ffe9c4")
const SMOKE := Color("8d8590")
const IRON := Color(0.33, 0.32, 0.38)
const DIM := Color(0.17, 0.16, 0.2)
const LIT := Color(1.5, 1.44, 1.46)
const BRASS := Color(0.78, 0.74, 0.8)
const PANES := [Color("ff3b30"), Color("d0203a"), Color("ff7a3c"), Color("a31a4a"), Color("ffbf6a")]
const LAMPS := 7
const HIGH := 236.0 # so far over the floor the window sits

var main
var sheet: Texture2D
var behind: Node2D
var front: Node2D
var lamps := []
var voices := [] # rings of sound: x, y, age, how long, how wide, colour
var told := {}

func build(p_main) -> void:
	main = p_main
	lamps = []
	voices = []
	told = {}
	sheet = main.sheet(THINGS)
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
	if here():
		for i in LAMPS:
			lamps.append(main._light(RED, 0.0, 190.0))

func here() -> bool:
	return main.world.cathedral.on

func _far(x: float, room := 440.0) -> bool:
	return absf(x - main.cam_x - 320.0) > room

func _cell(move: String, i := 0.0) -> Rect2:
	var n: int = main.bosses.one(THINGS, move, i)
	return Rect2(Vector2(n % 8, n / 8) * CELL, CELL)

func _put(on: CanvasItem, move: String, i: float, x: float, y: float, c := LIT, facing := 1, size := 1.0) -> void:
	on.draw_set_transform(Vector2(roundf(x), roundf(y)), 0.0, Vector2(facing * size, size))
	on.draw_texture_rect_region(sheet, Rect2(-FOOT, CELL), _cell(move, i), c)
	on.draw_set_transform(Vector2.ZERO)

## Turned around a point that lies mid pixels over the foot of the drawing.
func _turned(on: CanvasItem, move: String, i: float, at: Vector2, angle: float, mid: float, c := LIT, size := 1.0, half := 32.0) -> void:
	on.draw_set_transform(at.round(), angle, Vector2(size, size))
	on.draw_texture_rect_region(sheet, Rect2(-half, -half, half * 2.0, half * 2.0), Rect2(_cell(move, i).position + FOOT + Vector2(-half, -mid - half), Vector2(half, half) * 2.0), c)
	on.draw_set_transform(Vector2.ZERO)

## A part of a drawing: from (x, y) seen from its foot, so big.
func _piece(on: CanvasItem, move: String, i: float, part: Rect2, to: Vector2, c := LIT) -> void:
	if part.size.y > 0.0:
		on.draw_texture_rect_region(sheet, Rect2(to.round(), part.size), Rect2(_cell(move, i).position + FOOT + part.position, part.size), c)

func _chain(on: CanvasItem, a: Vector2, b: Vector2, thick := 1.0) -> void:
	on.draw_line(a, b, DIM, 2.0 * thick)
	var n := int(a.distance_to(b) / (7.0 * thick))
	for i in n:
		var p := a.lerp(b, i / float(maxi(1, n))).round()
		on.draw_rect(Rect2(p.x - thick, p.y, 3.0 * thick, 4.0 * thick), Color(0.44, 0.43, 0.49) if i % 2 == 0 else Color(0.25, 0.24, 0.3))

## How strong the light of the windows is: a little, more with each note, and then it burns.
func _glow() -> float:
	var c = main.world.cathedral
	if not c.hymn and c.sung < 0:
		return 0.06
	if c.at >= Cathedral.CHORD:
		return clampf(1.0 - (c.at - Cathedral.CHORD - Cathedral.RINGS) / 24.0, 0.06, 1.0)
	var k := 0.06
	for i in 3:
		var since: int = c.at - Cathedral.NOTES[i]
		if since >= 0:
			k = 0.11 + 0.08 * i + 0.16 * exp(-since / 12.0)
	return k

func step() -> void:
	behind.queue_redraw()
	front.queue_redraw()
	for v: Array in voices:
		v[2] += 1
	voices = voices.filter(func(v): return v[2] < v[3])
	if not here():
		return
	var w = main.world
	var c = w.cathedral
	while lamps.size() < LAMPS: # an Elite sings on another floor
		lamps.append(main._light(RED, 0.0, 190.0))
	var hot := [] # x, y, how strong, how wide, colour
	var k := _glow()
	for r: Dictionary in c.roses:
		var x: float = r.x + r.w * 0.5
		if not _far(x, 620.0):
			hot.append([x, r.y - 60.0, 0.5 + 3.6 * k, 120.0 + r.w, RED])
			if c.at >= Cathedral.CHORD and c.at < Cathedral.CHORD + Cathedral.RINGS:
				for i in 3:
					main.particles.append([r.x + randf() * r.w, r.y - 2.0, randf_range(-0.3, 0.3), randf_range(-3.0, -0.8), PANES[randi() % 5], randi_range(14, 34), 0.02])
	for q: Dictionary in c.censers:
		if _far(q.x, 560.0):
			continue
		var at := Cathedral.bob(q)
		hot.append([at.x, at.y, (2.6 if q.great else 1.5) if q.hot > 0 else (1.4 if q.great else 0.8), 210.0 if q.great else 140.0, EMBER])
		if main.time % (3 if q.hot > 0 else 9) == 0:
			main.particles.append([at.x + randf_range(-5, 5), at.y - 6.0, randf_range(-0.15, 0.15), randf_range(-0.7, -0.2), SMOKE if randf() < 0.7 else EMBER, randi_range(26, 60), 0.0])
	for q: Dictionary in c.chalices:
		if not q.used and not _far(q.x):
			hot.append([q.x, q.y - 40.0, 0.9 + 0.2 * sin(main.time * 0.07 + q.x), 90.0, RED])
	for q: Dictionary in c.verses:
		if q.t > 0 and not _far(q.x + q.w * 0.5, 520.0):
			hot.append([q.x + q.w * 0.5, q.y - 30.0, 3.0 if q.t >= q.warn else 0.4, 160.0, RED])
	for x: float in w.level.get("decor", {}).get("candles", []):
		if not _far(x):
			hot.append([x, Levels.GROUND - 22.0, 0.8 + 0.08 * sin(main.time * 0.21 + x), 90.0, EMBER])
	for e in w.enemies:
		if not e.alive() or _far(e.x, 520.0):
			continue
		if e.species == "choir":
			hot.append([e.x, e.y - 70.0, 1.6 + 0.2 * sin(main.time * 0.06), 230.0, PALE if e.phase == 4 else Color("ff8a5a")])
		elif e.species == "seraph" and e.state == "beam":
			hot.append([e.x, e.y + 20.0, 3.2 if e.t >= e.BURNS else 1.0, 200.0, PALE])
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
		l.energy = lerpf(l.energy, q[2], 0.3)
	if c.blood > 0 and main.time % 4 == 0: # it steams out of him
		var p = w.player
		main.particles.append([p.x + randf_range(-8, 8), p.y - randf_range(6, 40), randf_range(-0.1, 0.1), randf_range(-0.8, -0.3), RED if c.blood > 180 or main.time / 8 % 2 == 0 else SMOKE, randi_range(16, 34), 0.0])

## What a song does to the ones who hear it.
func tone(e, s: Sprite2D) -> void:
	if not here() or e.flash > 3 or not e.alive():
		return
	if main.world.cathedral.warded(main.world, e):
		s.modulate = s.modulate.lerp(Color(2.6, 1.7, 1.2), 0.35 + 0.1 * sin(main.time * 0.15))
	elif e.species == "penitent" and e.mad:
		s.modulate = s.modulate.lerp(Color(2.6, 0.9, 0.8), 0.35)
	elif e.species == "choir" and e.state == "breath": # nothing is left in her
		s.modulate = s.modulate.lerp(Color(0.8, 0.8, 0.95), 0.5)

# --- behind the people --------------------------------------------------------------

func _draw_behind() -> void:
	if not here():
		return
	var w = main.world
	for m: Dictionary in w.terrain.movers:
		if m.kind == "spoke" and m.has("hub") and not _far(m.cx, 460.0 + m.r):
			_wheel(m)
	for m: Dictionary in w.terrain.movers:
		if _far(m.x + m.w * 0.5):
			continue
		if m.kind == "spoke":
			_put(behind, "ledge", 0, m.x + m.w * 0.5, m.y + 40.0)
		elif m.get("look", "") == "pipe":
			_pipe(m)
	for l: Dictionary in w.terrain.ladders:
		if _far(l.x):
			continue
		if l.has("heave"):
			_rope(l)
		elif l.has("cloth"):
			_banner(l)
	_censers(behind, true) # it is so big that it would hide the fight
	for q: Dictionary in w.cathedral.chalices:
		if not _far(q.x):
			_put(behind, "chalice", 1.0 if q.used else 0.0, q.x, q.y + 1.0, LIT if not q.used else Color(1.1, 1.06, 1.1))

## The rose wheel: iron rings, a spoke for every ledge, a face in the middle.
func _wheel(m: Dictionary) -> void:
	var hub := Vector2(m.cx, m.cy)
	var turn: float = TAU * (main.world.ticks + m.offset) / m.turn
	var r: float = m.r
	for q: Array in [[r, 7.0, DIM], [r + 1.0, 2.0, IRON.lightened(0.2)], [r - 3.0, 1.0, Color(0.09, 0.08, 0.11)], [r * 0.62, 5.0, DIM], [r * 0.62 + 1.0, 1.0, IRON.lightened(0.1)]]:
		behind.draw_arc(hub, q[0], 0.0, TAU, 72, q[2], q[1])
	for k in m.hub:
		var a: float = turn + TAU * k / m.hub
		var way := Vector2(cos(a), sin(a))
		var side := Vector2(-way.y, way.x)
		behind.draw_line(hub + way * 20.0, hub + way * r, DIM, 6.0)
		behind.draw_line(hub + way * 20.0 - side, hub + way * r - side, IRON, 2.0)
		var b: float = a + PI / m.hub # between two spokes: a leaf of the rose, with some of its old glass
		var mid := hub + Vector2(cos(b), sin(b)) * r * 0.62
		behind.draw_arc(mid, r * 0.2, 0.0, TAU, 20, IRON.darkened(0.2), 3.0)
		if k % 3 != 1:
			_glass(mid, r * 0.2 - 2.0, b, k)
	_turned(behind, "hub", 0, hub, turn, 40.0)

## Old glass in lead: every piece has its own colour, some are blind, some are gone.
func _glass(mid: Vector2, r: float, turn: float, n: int) -> void:
	for i in 8:
		var a: float = turn + TAU * i / 8.0
		var b: float = a + TAU / 8.0
		for ring in 2:
			var h: int = (n * 37 + i * 11 + ring * 53) * 7919 % 97
			if h % 9 == 0:
				continue
			var from: float = r * (0.32 if ring == 0 else 0.68)
			var to: float = r * (0.68 if ring == 0 else 1.0)
			var tone: Color = PANES[h % 5].darkened(0.7 + 0.014 * (h % 13))
			var up := tone.lightened(0.1) # the upper edge catches the light
			var points := PackedVector2Array([mid + Vector2(cos(a), sin(a)) * from, mid + Vector2(cos(a), sin(a)) * to, mid + Vector2(cos(b), sin(b)) * to, mid + Vector2(cos(b), sin(b)) * from])
			var tones := PackedColorArray()
			for p in points:
				tones.append(up if p.y < mid.y - r * 0.2 else tone.darkened(0.25))
			behind.draw_polygon(points, tones)
	for i in 8:
		var way := Vector2(cos(turn + TAU * i / 8.0), sin(turn + TAU * i / 8.0))
		behind.draw_line(mid + way * r * 0.3, mid + way * r, DIM, 1.0)
	for q: float in [0.32, 0.68]:
		behind.draw_arc(mid, r * q, 0.0, TAU, 16, DIM, 1.0)
	behind.draw_circle(mid, r * 0.3, PANES[n % 5].darkened(0.6))

func _pipe(m: Dictionary) -> void:
	var x: float = m.x + m.w * 0.5
	var y: float = m.y + 30.0
	while y < m.foot:
		_piece(behind, "pbody", 0, Rect2(-24, -64, 48, minf(64.0, m.foot - y)), Vector2(x - 24.0, y), BRASS)
		y += 64.0
	_piece(behind, "ptop", 0, Rect2(-26, -4, 52, minf(35.0, m.foot - m.y + 4.0)), Vector2(x - 26.0, m.y - 4.0), BRASS)
	if m.dy < -0.2 and main.time % 3 == 0: # it breathes out, and carries him
		main.particles.append([x + randf_range(-14, 14), m.y - 2.0, randf_range(-0.1, 0.1), randf_range(-1.6, -0.6), SMOKE, randi_range(14, 30), 0.0])

func _rope(l: Dictionary) -> void:
	var top: float = main.heights.top_of(l)
	var y: float = l.bottom + l.sway - 16.0
	_piece(behind, "knot", 0, Rect2(-8, -28, 16, 38), Vector2(l.x - 8.0, y - 10.0))
	while y > top:
		var h := minf(64.0, y - top)
		_piece(behind, "rope", 0, Rect2(-6, -h, 12, h), Vector2(l.x - 6.0, y - h))
		y -= h
	if l.top - top > 50.0: # what it rings
		_put(behind, "bell", (1.0 if l.sway > l.heave * 0.35 else (2.0 if l.sway < -l.heave * 0.35 else 0.0)), l.x, top + 88.0)

## Red cloth. It tears over his hands and comes down with him.
func _banner(l: Dictionary) -> void:
	var top: float = main.heights.top_of(l)
	var low: float = l.bottom + 10.0
	var torn: float = l.torn if l.torn > l.top + 4.0 else top
	var y := top
	while y < low - 17.0:
		var from: float = -134.0 + (y - top) if y - top < 74.0 else -60.0 + fposmod(y - top - 74.0, 40.0)
		var h := minf(74.0 - (y - top) if y - top < 74.0 else 40.0 - fposmod(y - top - 74.0, 40.0), low - 17.0 - y)
		if y < torn:
			h = minf(h, torn - y)
		h = maxf(h, 1.0)
		var sway: float = roundf(1.6 * sin(main.time * 0.04 + y * 0.03) * minf(1.0, (y - top) / 60.0))
		if y < torn and y - top >= 6.0: # a strip stays up there
			_piece(behind, "banner", 0, Rect2(-28, from, 13 + int(y) % 3, h), Vector2(l.x - 28.0 + sway, y), Color(1.2, 1.12, 1.15))
		else:
			_piece(behind, "banner", 0, Rect2(-30, from, 60, h), Vector2(l.x - 30.0 + sway, y))
		y += h
	_piece(behind, "banner", 0, Rect2(-30, -27, 60, 17), Vector2(l.x - 30.0 + roundf(1.6 * sin(main.time * 0.04 + y * 0.03)), y))
	if l.t > 0 and main.time % 3 == 0:
		main.particles.append([l.x + randf_range(-14, 14), l.torn, randf_range(-0.5, 0.5), randf_range(-0.4, 0.6), DEEP, randi_range(14, 30), 0.04])

# --- before the people --------------------------------------------------------------

func _draw_front() -> void:
	if here():
		_censers(front, false)

func _censers(on: CanvasItem, great: bool) -> void:
	for q: Dictionary in main.world.cathedral.censers:
		if q.great != great:
			continue
		var at := Cathedral.bob(q)
		if _far(at.x):
			continue
		var hook := Vector2(q.x, q.y)
		var up: float = 60.0 if q.great else 30.0 # from the pot to the end of the drawn chain
		_chain(on, hook, hook.lerp(at, 1.0 - (up - 4.0) / q.long), 1.6 if q.great else 1.0)
		_turned(on, "great" if q.great else "censer", 1.0 if q.hot > 0 else 0.0, at, -q.a, 40.0 if q.great else 30.0, Color(1.7, 1.6, 1.55) if q.hot > 0 else LIT, 1.0, 66.0 if q.great else 36.0)

# --- on top of everything, in light -------------------------------------------------

func _shaft(c: Node2D, x: float, w: float, y: float, high: float, tone: Color, a: float) -> void:
	c.draw_polygon(PackedVector2Array([Vector2(x + w * 0.2, y - high), Vector2(x + w * 0.8, y - high), Vector2(x + w, y), Vector2(x, y)]), PackedColorArray([Color(tone, a * 0.2), Color(tone, a * 0.2), Color(tone, a), Color(tone, a)]))

func draw(c: Node2D) -> void:
	c.draw_set_transform(Vector2.ZERO)
	for v: Array in voices:
		var k: float = v[2] / float(v[3])
		c.draw_arc(Vector2(v[0], v[1]), 8.0 + v[4] * k, 0.0, TAU, 40, Color(v[5], 0.5 * (1.0 - k)), 2.0)
	if not here():
		return
	var w = main.world
	var cat = w.cathedral
	var k := _glow()
	for r: Dictionary in cat.roses:
		if not _far(r.x + r.w * 0.5, 340.0 + r.w * 0.5):
			_rose(c, r, k)
	for q: Dictionary in cat.verses:
		if q.t > 0 and not _far(q.x + q.w * 0.5, 340.0 + q.w * 0.5):
			_verse(c, q)
	var singers: Array = w.enemies.filter(func(e): return e.species == "votary" and e.alive() and e.state == "sing" and e.t > 20)
	for e in w.enemies:
		if not e.alive() or _far(e.x, 500.0):
			continue
		if not singers.is_empty() and cat.warded(w, e): # a thread of song, from the singer to this one
			var head := Vector2(roundf(e.x), roundf(e.y - e.h - 9.0))
			c.draw_set_transform(head, 0.0, Vector2(1.0, 0.36))
			c.draw_arc(Vector2.ZERO, 11.0, 0.0, TAU, 24, Color(1.0, 0.5, 0.28, 0.85), 3.0)
			c.draw_set_transform(Vector2.ZERO)
			for s in singers:
				if absf(s.x - e.x) < Cathedral.WARD:
					var from := Vector2(s.x, s.y - s.h - 4.0)
					for i in 9:
						var t := fposmod(i / 9.0 + main.time * 0.008, 1.0)
						var p := from.lerp(head, t) + Vector2(0, -24.0 * sin(t * PI) + 2.0 * sin(t * 20.0 + main.time * 0.2))
						c.draw_rect(Rect2(p.round(), Vector2(2, 2)), Color(1.0, 0.55, 0.3, 0.75 * sin(t * PI) + 0.15))
		match e.species:
			"votary":
				if e.state == "sing" and main.time % 34 == 0:
					voices.append([e.x + e.facing * 6.0, e.y - e.h * 0.85, 0, 44, 60.0, EMBER])
			"seraph":
				if e.state == "beam":
					_beam(c, e)
			"templar":
				if e.state == "oath": # he prays. Who strikes him now is answered
					var a: float = 0.55 + 0.35 * sin(main.time * 0.3)
					var at := Vector2(roundf(e.x), roundf(e.y - e.h) - 18.0)
					c.draw_rect(Rect2(at + Vector2(-1, -9), Vector2(3, 17)), Color(RED, a))
					c.draw_rect(Rect2(at + Vector2(-5, -5), Vector2(11, 3)), Color(RED, a))
			"bishop":
				if e.state == "drinks" and e.t < e.DRINKS:
					for i in 5:
						var t := fposmod(i / 5.0 + main.time * 0.03, 1.0)
						c.draw_circle(Vector2(e.x + e.facing * (26.0 - 18.0 * t), e.y - e.h * 0.35 - e.h * 0.5 * t), 1.5, Color(RED, 0.8))
			"choir":
				_choir(c, w, e)

func _rose(c: Node2D, r: Dictionary, k: float) -> void:
	var burns: bool = main.world.cathedral.at >= Cathedral.CHORD and k > 0.9
	_shaft(c, r.x, r.w, r.y, HIGH, RED, 0.34 * k)
	if burns:
		_shaft(c, r.x + 6.0, r.w - 12.0, r.y, HIGH, EMBER, 0.2)
	var n := int(r.w / 13.0)
	var s: float = r.w / n
	for i in n: # the window lies on the floor, in pieces of colour
		var h := (i * 7919 + int(r.x)) % 5
		var tall := 3.0 + (i * 31 + int(r.x)) % 3
		c.draw_rect(Rect2(roundf(r.x + i * s) + 1.0, r.y, roundf(s) - 2.0, tall), Color(PANES[h] if not burns else PALE, clampf(0.16 + k * 0.9, 0.0, 1.0)))
	var edge := clampf((k - 0.1) * 3.0, 0.0, 1.0) # where it will burn
	for x: float in [r.x, r.x + r.w - 1.0]:
		c.draw_rect(Rect2(roundf(x), r.y - 14.0, 1, 14), Color(1.0, 0.45, 0.3, 0.75 * edge))

func _verse(c: Node2D, q: Dictionary) -> void:
	var k: float = clampf(q.t / float(q.warn), 0.0, 1.0)
	var out: float = clampf((q.warn + 24 - q.t) / 14.0, 0.0, 1.0)
	if q.t < q.warn:
		_shaft(c, q.x, q.w, q.y, 190.0, RED, 0.03 + 0.12 * k)
		c.draw_rect(Rect2(q.x, q.y, q.w, 3), Color(RED, 0.25 + 0.6 * k))
		c.draw_rect(Rect2(q.x + q.w * 0.5 * (1.0 - k), q.y, q.w * k, 3), Color(EMBER, 0.6))
	else:
		_shaft(c, q.x, q.w, q.y, 210.0, RED, 0.36 * out)
		_shaft(c, q.x + q.w * 0.12, q.w * 0.76, q.y, 210.0, EMBER, 0.26 * out)
		c.draw_rect(Rect2(q.x, q.y - 1.0, q.w, 4), Color(PALE, out))

func _beam(c: Node2D, e) -> void:
	var low: float = e.ground
	var half: float = 15.0 if e.role != "elite" else 25.0
	var from: float = e.y - e.h * 0.5
	if e.t < e.BURNS:
		var stays: bool = e.t > e.AIMS
		var a: float = 0.55 if stays else 0.25 + 0.15 * sin(main.time * 0.5)
		c.draw_rect(Rect2(roundf(e.x) - (1.0 if stays else 0.0), from, 3.0 if stays else 1.0, low - from), Color(RED if stays else PALE, a))
		c.draw_rect(Rect2(e.x - half, low, half * 2.0, 2), Color(RED, 0.9 if stays else 0.35))
	elif e.t < e.BURNS + e.LONG + 8:
		var out: float = clampf((e.BURNS + e.LONG + 8 - e.t) / 8.0, 0.0, 1.0)
		c.draw_rect(Rect2(e.x - half, from, half * 2.0, low - from), Color(RED, 0.4 * out))
		c.draw_rect(Rect2(e.x - half * 0.6, from, half * 1.2, low - from), Color(PALE, 0.65 * out))
		main.particles.append([e.x + randf_range(-half, half), low - 2.0, randf_range(-1.0, 1.0), randf_range(-2.2, -0.6), EMBER, randi_range(12, 28), 0.05])

## Hands out of the floor, one after the other.
func _hands(c: Node2D, x: float, y: float, dir: int, reach: float, t: float, tone: Color) -> void:
	for i in int(reach / 19.0):
		var age: float = t - i * 0.8
		if age >= 0.0 and age < 26.0:
			var n := 0.0 if age < 3.0 else (1.0 if age < 15.0 else 2.0)
			_put(c, "hand", n, x + dir * (24.0 + i * 19.0), y + 1.0 + maxf(0.0, age - 18.0), tone, dir if i % 2 == 0 else -dir, 1.0 + 0.15 * (i % 3))

func _choir(c: Node2D, w, e) -> void:
	for q: Dictionary in e.canon: # the second voice stands where the first one stood
		var name := "choir_again" if q.act == "glide" else "choir"
		var a: Dictionary = e.blow(q.act)
		var since: int = q.t - e.CANON
		var f: int = main.bosses.part(name, q.act + "_up", q.t / float(e.CANON)) if since < 0 else main.bosses.one(name, q.act, since / 2.6)
		var seen: float = 0.12 + 0.4 * q.t / e.CANON if since < 0 else 0.7 * (1.0 - since / 24.0)
		main.bosses._ghost(c, name, f, Vector2(q.x, q.y), q.dir, Color(1.7, 0.75, 0.6, seen))
		if since < 0 and since > -22: # so far it reaches
			var long: float = a.reach if q.act != "glide" else 200.0
			c.draw_rect(Rect2(minf(q.x, q.x + q.dir * long), q.y - 1.0, long, 3), Color(RED, 0.7 * (since + 22) / 22.0))
		if q.act == "hands" and since >= 0:
			_hands(c, q.x + q.dir * 20.0, q.y, q.dir, 190.0, since, Color(2.2, 1.0, 0.9, 0.75))
	c.draw_set_transform(Vector2.ZERO)
	if e.act == "hands" and e.state in ["strike", "recover"]:
		_hands(c, e.x + e.facing * 20.0, e.y, e.facing, 190.0, e.t if e.state == "strike" else e.t + 9, LIT)
	elif e.act == "hands" and e.state == "windup":
		c.draw_rect(Rect2(minf(e.x, e.x + e.facing * 210.0), e.y, 210.0, 2), Color(RED, 0.6 * e.t / float(e.windup)))
	if e.state == "note" and e.t <= e.HOLDS: # run to her
		var k: float = e.t / float(e.HOLDS)
		for side in [-1, 1]: # the light closes in from both sides
			var from: float = e.x + side * e.CLOSE
			for i in 6:
				var x: float = from + side * i * 90.0
				c.draw_rect(Rect2(minf(x, x + side * 90.0), 32.0, 90.0, e.y - 32.0), Color(RED, (0.03 + 0.2 * k * k) * (1.0 if i > 0 else 0.7)))
			c.draw_rect(Rect2(roundf(from), e.y - 150.0, 1, 150), Color(PALE, 0.3 + 0.5 * k))
			for i in 4: # arrows of light on the floor
				var x: float = e.x + side * (e.CLOSE + 340.0 - fposmod(main.time * 3.0 + i * 85.0, 340.0))
				c.draw_rect(Rect2(x, e.y, 14, 2), Color(PALE, 0.7))
		c.draw_set_transform(Vector2(e.x, e.y + 1.0), 0.0, Vector2(1.0, 0.12))
		c.draw_circle(Vector2.ZERO, e.CLOSE, Color(PALE, 0.16 + 0.1 * k))
		c.draw_arc(Vector2.ZERO, e.CLOSE, 0.0, TAU, 44, Color(PALE, 0.9), 6.0)
		c.draw_set_transform(Vector2.ZERO)
		if main.time % 12 == 0:
			voices.append([e.x, e.y - 74.0, 0, 40, 320.0, PALE])

## What flies here. Returns true if it knew the shot.
func shot(c: CanvasItem, s: Dictionary) -> bool:
	match s.kind:
		"note":
			c.draw_set_transform(Vector2.ZERO)
			c.draw_circle(Vector2(s.x, s.y), 12.0, Color(EMBER, 0.14))
			_turned(c, "note", main.time / 5 % 3, Vector2(s.x, s.y), atan2(s.vy, s.vx), 40.0, Color(1.7, 1.4, 1.1), 1.0, 20.0)
			if main.time % 3 == 0:
				main.particles.append([s.x, s.y + randf_range(-5, 5), 0.0, randf_range(-0.2, 0.2), EMBER, randi_range(8, 20), 0.0])
		"lance":
			_turned(c, "lance", main.time / 5 % 2, Vector2(s.x, s.y), 0.0 if s.vx > 0.0 else PI, 40.0, Color(2.0, 1.5, 1.5), 1.0, 50.0)
			c.draw_set_transform(Vector2.ZERO)
			c.draw_rect(Rect2(s.x - 22.0, s.y + 9.0, 44, 2), Color(DEEP, 0.7))
			if main.time % 2 == 0:
				main.particles.append([s.x - signf(s.vx) * 20.0, s.y + randf_range(-3, 3), 0.0, randf_range(0.0, 0.6), RED, randi_range(12, 26), 0.06])
		"wave":
			if s.get("look", "") != "voice":
				return false
			for i in 3: # a ring of sound that runs over the floor
				c.draw_set_transform(Vector2(s.x - signf(s.vx) * i * 7.0, s.y + 6.0), 0.0, Vector2(0.45, 1.0))
				c.draw_arc(Vector2.ZERO, 26.0 - i * 5.0, PI, TAU, 20, Color(PALE if i == 0 else EMBER, 0.95 - 0.28 * i), 3.0)
			c.draw_set_transform(Vector2.ZERO)
		_:
			return false
	return true

func _near(e: Dictionary, room := 460.0) -> bool:
	return absf(e.x - main.world.player.x) < room and absf(e.y - main.world.player.y) < 330.0

func _tell(key: String, words: String, tone: Color) -> void:
	if not told.has(key):
		told[key] = true
		main.ui.toast(words, tone)

## Returns true when it was one of its own.
func event(e: Dictionary) -> bool:
	match e.type:
		"hymn_note":
			if main.world.cathedral.roses.any(func(r): return absf(r.x + r.w * 0.5 - e.x) < 700.0):
				Sound.play("hymn_note", -2.0, [1.0, 1.122, 1.335][int(e.value)])
		"hymn_chord":
			if main.world.cathedral.roses.any(func(r): return absf(r.x + r.w * 0.5 - e.x) < 700.0):
				Sound.play("hymn_chord")
				main.shake = maxf(main.shake, 3.0)
		"light_burns":
			Sound.at("light_burns", e.x, e.y, -2.0, randf_range(0.93, 1.07))
			main._burst(e.x, e.y, 16, RED, 120)
		"verse":
			if _near(e, 200.0):
				Sound.at("verse", e.x, e.y)
		"verse_burns":
			if _near(e, 200.0):
				Sound.at("light_burns", e.x, e.y, 0.0, 0.8)
				main.shake = maxf(main.shake, 3.5)
		"chalice":
			Sound.at("chalice", e.x, e.y)
			main._burst(e.x, e.y, 26, RED, 110)
			main.flare = 1.4
			main.ui.toast("Blood: you strike harder, and so do they", main.UI.RED)
		"censer_hit":
			Sound.at("censer_hit", e.x, e.y, 0.0, randf_range(0.95, 1.05))
			main._burst(e.x, e.y, 18, EMBER, 160)
			main.shake = maxf(main.shake, 3.0)
			main.rumble(0.4, 0.15)
		"censer_turns":
			if _near(e, 340.0):
				Sound.at("censer_turns", e.x, e.y, -6.0, randf_range(0.93, 1.07))
		"censer_strikes":
			Sound.at("censer_hit", e.x, e.y, 0.0, 0.75)
			main._burst(e.x, e.y, 20, EMBER, 190)
			main.shake = maxf(main.shake, 6.0)
			main.rumble(0.6, 0.2)
		"warded":
			Sound.at("warded", e.x, e.y, 0.0, randf_range(0.95, 1.05))
			main._burst(e.x, e.y, 10, EMBER, 90)
			_tell("ward", "A song guards it. Silence the singer.", main.UI.GOLD)
		"goes_mad":
			Sound.at("goes_mad", e.x, e.y)
			main._burst(e.x, e.y - 20.0, 20, RED, 120)
			main.numbers.append([e.x, e.y - 54.0, "!", main.UI.RED, 50, 2])
		"penitent", "thurifer", "censer_round", "seraph", "seraph_aims", "voice", "templar", "bishop", "lance", "first":
			Sound.at(e.type, e.x, e.y, 0.0, randf_range(0.94, 1.06))
		"choir":
			Sound.at("choir_calls", e.x, e.y, 0.0, randf_range(0.96, 1.04))
		"votary":
			Sound.at("votary", e.x, e.y, 0.0, randf_range(0.96, 1.04))
			voices.append([e.x, e.y, 0, 40, 70.0, EMBER])
		"seraph_burns":
			Sound.at("seraph_burns", e.x, e.y)
			main._burst(e.x, e.y - 3.0, 24, PALE, 170)
			main.shake = maxf(main.shake, 4.0)
		"votary_screams":
			Sound.at("votary_screams", e.x, e.y)
			for i in 3:
				voices.append([e.x, e.y, -i * 7, 34, 110.0, PALE])
			main.shake = maxf(main.shake, 3.0)
		"oath":
			Sound.at("oath", e.x, e.y)
			_tell("oath", "He prays. Do not strike him now.", main.UI.GOLD)
		"oath_struck":
			Sound.at("oath_struck", e.x, e.y)
			main._burst(e.x, e.y, 26, PALE, 180)
			main.shake = maxf(main.shake, 5.0)
		"bishop_drinks":
			Sound.at("bishop_drinks", e.x, e.y)
			_tell("cup", "He drinks. Strike the cup out of his hand!", main.UI.RED)
		"blood_heals":
			Sound.at("blood_heals", e.x, e.y)
			main._burst(e.x, e.y, 26, RED, 60)
		"cup_falls":
			Sound.at("cup_falls", e.x, e.y)
			main._burst(e.x, e.y, 30, RED, 170)
		"choir_screams":
			Sound.at("choir_screams", e.x, e.y)
			main.shake = maxf(main.shake, 4.0)
			for i in 3:
				voices.append([e.x, e.y, -i * 9, 44, 190.0, PALE])
		"ring_goes":
			Sound.at("ring_goes", e.x, e.y)
			main.shake = maxf(main.shake, 3.0)
			_tell("ring", "Jump over her voice, or roll through it", main.UI.GOLD)
		"canon":
			Sound.at("canon", e.x, e.y, 0.0, randf_range(0.95, 1.05))
			main.shake = maxf(main.shake, 3.0)
		"hands_run":
			Sound.at("hands_run", e.x, e.y)
			for i in 6:
				main._burst(e.x + (i - 2.5) * 34.0, e.y - 3.0, 6, DEEP, 120)
			main.shake = maxf(main.shake, 5.0)
		"first_note":
			Sound.at("first_note", e.x, e.y)
			_tell("note", "Come close to her. It is quiet there.", main.UI.GOLD)
		"note_burns":
			Sound.at("note_burns", e.x, e.y)
			main.flare = 1.8
			main.shake = 11.0
			main.rumble(0.9, 0.4)
		"censed":
			Sound.at("censer_hit", e.x, e.y, 2.0, 0.6)
			main._burst(e.x, e.y, 46, EMBER, 240)
			main.numbers.append([e.x, e.y - 70.0, str(int(e.value)), main.UI.GOLD, 70])
			main.shake = 12.0
			main.rumble(1.0, 0.4)
			main.ui.toast("The great censer breaks them open", main.UI.GOLD)
		"note_ends", "lance_ends":
			main._burst(e.x, e.y, 8, EMBER if e.type == "note_ends" else RED, 70)
			if e.type == "lance_ends" and _near(e):
				Sound.at("cup_falls", e.x, e.y, -8.0, 1.3)
		"rope_bell":
			if _near(e, 420.0):
				Sound.at("rope_bell", e.x, e.y, -5.0, randf_range(0.97, 1.03))
		"cloth_tears":
			Sound.at("cloth_tears", e.x, e.y)
			main._burst(e.x, e.y, 14, DEEP, 80)
		_:
			return false
	return true
