extends RefCounted
## Draws height and depth (sim/terrain.gd): the pictures of the wings, ladders, lifts, slabs, glass, mirrors, wind,
## chimneys and fonts, and the stairs down at the start of every floor.

const Terrain := preload("res://sim/terrain.gd")
const Levels := preload("res://sim/level_data.gd")
const Player := preload("res://sim/player_sim.gd")
const Sound := preload("res://view/sound.gd")
const ROCK := Color("050407")
const STAIRS := 34.0        # where the way down is
const GATE := preload("res://assets/sprites/gate.png")
const SLABS := preload("res://assets/sprites/slabs.png")
const FLAME := Color("f7a83c")
const ICE := Color("a0c1cb")
const SNOW := Color("cdd5da")
const LOOKS := {"cage": [0, 92.0], "hoist": [1, 64.0], "lamp": [2, 72.0]}

var main
var things: Node2D          # behind the hero, touched by the light
var bright: Node2D          # glass and gates, seen in the dark
var lamps := []             # one for every chimney
var shines := []            # [light, what it belongs to, colour power]
var streaks := []           # snow in the wind
var blowing := false
var diver: PointLight2D      # the little light that goes down with him
var look := 0.0             # up or down, while the key is held
var held := 0
var zone := 1
var flames: Texture2D

func build(p_main) -> void:
	main = p_main
	ends = {}
	lamps = []
	shines = []
	streaks = []
	look = 0.0
	held = 0
	flames = load("res://assets/sprites/flames.png")
	for n in [things, bright]:
		if is_instance_valid(n):
			n.draw.disconnect(_draw_things if n == things else _draw_bright)
	things = null
	bright = null
	var l: Dictionary = main.world.level
	if l.id == 0:
		return
	zone = clampi((l.id - 1) / 10 + 1, 1, 10)
	things = Node2D.new()
	things.z_index = 1
	things.draw.connect(_draw_things)
	bright = Node2D.new()
	bright.z_index = 1
	bright.material = main.glow
	bright.draw.connect(_draw_bright)

## The walls of the wings, behind everything. Called before the ground is there.
func walls(level: Dictionary) -> void:
	for i in level.get("wings", []).size():
		var q: Dictionary = level.wings[i]
		var wall: Sprite2D = main._picture(main.lit("floor%d_wing%d_wall" % [level.id, i + 1]))
		wall.position = Vector2(floorf(q.x + 0.5), floorf(q.top))
		wall.modulate = Color(0.72, 0.71, 0.78) if level.id < 51 else Color(0.98, 0.94, 1.0)

func grounds(level: Dictionary) -> void:
	if not level.has("wings"):
		return
	var dark := Node2D.new() # nobody has ever been in there
	dark.z_index = 1
	dark.draw.connect(func():
		var x := 0.0
		for q: Dictionary in level.wings:
			for r: Rect2 in [Rect2(x, -1600, q.x - x, 1600), Rect2(x, 360, q.x - x, 1600), Rect2(q.x, -1600, q.w, 1600 + q.top), Rect2(q.x, q.bottom, q.w, 1600)]:
				dark.draw_rect(r, ROCK)
			x = q.x + q.w
		dark.draw_rect(Rect2(x, -1600, level.width - x, 1600), ROCK)
		dark.draw_rect(Rect2(x, 360, level.width - x, 1600), ROCK)
		for r: Rect2 in level.rocks:
			dark.draw_rect(r, ROCK))
	main.stage.add_child(dark)
	for i in level.wings.size():
		var q: Dictionary = level.wings[i]
		var ground: Sprite2D = main._picture(main.lit("floor%d_wing%d_ground" % [level.id, i + 1]))
		ground.position = Vector2(floorf(q.x + 0.5), floorf(q.top))
		ground.modulate = Color(1.15, 1.13, 1.12)
		ground.z_index = 1

## Ladders and everything else that stands before the wall.
func place(level: Dictionary) -> void:
	if things == null:
		return
	main.stage.add_child(things)
	main.stage.add_child(bright)
	for f: Dictionary in main.world.terrain.flues:
		lamps.append([main._light(Color(1.0, 0.5, 0.2), 0.0, 230.0), f])
	for p: Dictionary in main.world.terrain.portals:
		var s: PointLight2D = main._light(Color(0.6, 0.8, 1.0), 0.8, 110.0)
		s.position = Vector2(p.x, p.y - 46.0)
	for f: Dictionary in main.world.terrain.fonts:
		var s: PointLight2D = main._light(Color(0.45, 0.85, 0.9), 0.7, 90.0)
		s.position = Vector2(f.x, f.y - 26.0)
		shines.append([s, f])
	for m: Dictionary in main.world.terrain.movers:
		if m.get("look", "") == "lamp" or m.kind == "pane":
			var s: PointLight2D = main._light(Color(1.0, 0.72, 0.4) if m.kind == "lift" else Color(0.6, 0.85, 1.0), 0.9, 130.0 if m.kind == "lift" else 80.0)
			shines.append([s, m])
	diver = main._light(Color(0.55, 0.85, 0.88), 0.0, 260.0)
	if level.id > 0:
		var s: PointLight2D = main._light(Color(0.55, 0.62, 0.85), 0.55, 90.0)
		s.position = Vector2(STAIRS, Levels.GROUND - 44.0)

func inside(x: float, room := 0.0) -> bool:
	return main.world.level.get("wings", []).any(func(q): return x > q.x - room and x < q.x + q.w + room)

## How high the camera wants to be: still on the old floors, with him in the wings.
func height(p) -> float:
	if not main.world.level.has("wings") or not inside(p.x, 20.0):
		return 0.0
	var y: float = p.y
	if not p.sunk and p.state != "climb" and p.peak != INF: # it does not hop with every jump
		var stone: float = p.firm.y if p.ride == null else p.ride.y
		if stone != INF and absf(stone - y) < 72.0:
			y = stone
	return y - 230.0 if y < 230.0 else maxf(0.0, y - 304.0)

func step() -> void:
	if things == null:
		return
	things.queue_redraw()
	bright.queue_redraw()
	var w = main.world
	var p = w.player
	# hold up or down to see what is there
	var way := 0.0
	if not main.ui.busy() and p.state == "move" and p.grounded and absf(p.vx) < 5.0 and w.level.has("wings") and inside(p.x, 60.0) and not main.autopilot.is_valid():
		way = Input.get_axis("up", "down")
	held = held + 1 if way != 0.0 else 0
	look = lerpf(look, way * 110.0 if held > 24 else 0.0, 0.08)
	for q: Array in lamps:
		var f: Dictionary = q[1]
		var at: int = w.terrain.draught(f, w.ticks)
		var strong := 0.0
		if at >= 0:
			strong = 0.9 * at / Terrain.GLOW if at < Terrain.GLOW else 3.4
			var x: float = f.x + randf() * f.w
			var y: float = clampf(p.y + randf_range(-150, 190), f.top, f.bottom)
			main.particles.append([x, y, randf_range(-0.2, 0.2), randf_range(-3.2, -1.2) if at >= Terrain.GLOW else randf_range(-1.5, -0.6), FLAME if randf() < 0.6 else Color("6b6270"), randi_range(16, 40), 0.0])
		q[0].energy = lerpf(q[0].energy, strong * (1.0 + 0.1 * sin(main.time * 0.6)), 0.25)
		q[0].position = Vector2(f.x + f.w * 0.5, clampf(p.y - 30.0, f.top, f.bottom - 10.0))
	for q: Array in shines:
		var m: Dictionary = q[1]
		if m.has("used"):
			q[0].energy = 0.0 if m.used else 0.7 + 0.12 * sin(main.time * 0.05)
			if not m.used and main.time % 9 == 0 and absf(m.x - p.x) < 400.0:
				main.particles.append([m.x + randf_range(-18, 18), m.y - 22.0, 0.0, randf_range(-0.4, -0.15), Color("b2dcd6"), randi_range(20, 50), 0.0])
		else:
			q[0].position = Vector2(m.x + m.w * 0.5, m.y - 6.0)
			q[0].energy = 0.9 if m.solid else 0.0
	diver.position = Vector2(p.x, p.y - 26.0)
	diver.energy = lerpf(diver.energy, 0.95 if p.sunk else 0.0, 0.06)
	_wind(w, p)
	if p.sunk and main.time % (26 if p.air > 0.35 else 11) == 0: # bubbles tell where he is
		main.particles.append([p.x + p.facing * 8.0, p.y - 34.0, randf_range(-0.05, 0.05), randf_range(-0.8, -0.5), Color("b9d6cc"), randi_range(30, 60), 0.0])

func _wind(w, p) -> void:
	var now := 0.0
	for q: Dictionary in w.terrain.winds:
		if q.has("lift"): # pages: view/library_view.gd
			continue
		var near: bool = p.x > q.x - 200.0 and p.x < q.x + q.w + 200.0 and p.y > q.top - 100.0 and p.y < q.bottom + 100.0
		var k: float = w.terrain.gale(q, w.ticks)
		var soon: bool = q.period > 0 and (w.ticks + q.offset) % q.period > q.period - 50
		if near and (k > 0.0 or soon):
			now = maxf(now, k)
			for i in 3 if k > 0.0 else 1: # the first flakes warn him
				streaks.append([main.cam_x + (randf() * 760.0 - 60.0), main.cam_y + randf() * 360.0, q.push * (0.05 + 0.05 * randf()) * (0.35 if k == 0.0 else 1.0), randf_range(-0.3, 0.8), randi_range(20, 46), q])
	if now > 0.0 and not blowing:
		Sound.play("wind_gust")
	blowing = now > 0.0
	for s: Array in streaks:
		s[0] += s[2] * 1.4
		s[1] += s[3]
		s[4] -= 1
	streaks = streaks.filter(func(s): return s[4] > 0 and s[0] > s[5].x and s[0] < s[5].x + s[5].w and s[1] > s[5].top and s[1] < s[5].bottom)

## How high a ladder or a vine is drawn: over the edge it leads to, so that he has something in his hands until he stands up there.
const OVER := 60.0
var ends := {}

func top_of(l: Dictionary) -> float:
	var key := Vector2(l.get("x0", l.x), l.top)
	if not ends.has(key):
		var a: float = minf(key.x, key.x + l.get("far", 0.0)) - 6.0
		var b: float = maxf(key.x, key.x + l.get("far", 0.0)) + 6.0
		var y: float = l.top - OVER
		for s: Rect2 in main.world.level.solids + main.world.level.get("rocks", []):
			if s.end.x > a and s.position.x < b and s.end.y > y and s.end.y <= l.top - 6.0:
				y = s.end.y
		ends[key] = y
	return ends[key]

func _far(x: float) -> bool:
	return absf(x - main.cam_x - 320.0) > 460.0

func _draw_things() -> void:
	var w = main.world
	var t = w.terrain
	things.draw_texture_rect_region(main.sheet("stairsdown"), Rect2(STAIRS - 36.0, Levels.GROUND - 100.0, 72, 104), Rect2((zone - 1) * 72, 0, 72, 104))
	for l: Dictionary in t.ladders:
		if _far(l.x) or l.has("w") or l.has("heave") or l.has("cloth"): # vines: view/garden_view.gd, ropes and banners: view/cathedral_view.gd
			continue
		var y: float = l.bottom
		var top := top_of(l)
		while y > top:
			var h := minf(24.0, y - top)
			things.draw_texture_rect_region(main.sheet("ladder"), Rect2(l.x - 12.0, y - h, 24, h), Rect2((zone - 2) * 24, 24.0 - h, 24, h), Color(1.5, 1.48, 1.5))
			y -= h
	for f: Dictionary in t.fonts:
		if not _far(f.x):
			things.draw_texture_rect_region(main.sheet("font"), Rect2(f.x - 28.0, f.y - 66.0, 56, 72), Rect2((zone - 1) * 56, 72 if f.used else 0, 56, 72))
	for m: Dictionary in t.movers:
		if _far(m.x + m.w * 0.5) or m.kind in ["pane", "cap", "chain", "book", "wave", "spoke", "lantern"] or m.get("look", "") == "pipe":
			continue
		if m.kind == "lift":
			if m.look == "ladle": # view/forge_view.gd
				_chain(Vector2(m.x0 + m.far * 0.5 + m.w * 0.5, m.y0 - 330.0), Vector2(m.x + m.w * 0.5, m.y - 104.0).round())
				continue
			var a: Array = LOOKS[m.look]
			var c := Vector2(m.x + m.w * 0.5, m.y).round()
			var up: float = c.y - 92.0
			var top: float = m.y0 + minf(m.high, 0.0) - 170.0
			if m.far != 0.0: # it hangs from a point high above, and swings
				var hook := Vector2(m.x0 + m.far * 0.5 + m.w * 0.5, m.y0 - 330.0)
				_chain(hook, Vector2(c.x, up + 2.0))
			else:
				_chain(Vector2(c.x, maxf(top, main.cam_y - 20.0)), Vector2(c.x, up + 2.0))
			things.draw_texture_rect_region(main.sheet("lifts"), Rect2(c.x - 56.0, c.y - 92.0, 112, 120), Rect2(a[0] * 112, 0, 112, 120), Color(1.25, 1.22, 1.22))
		elif m.kind == "road" and not m.solid: # only its edge: something was there
			things.draw_rect(Rect2(m.x + 3.0, m.y + 1.0, m.w - 6.0, 1.0), Color(0.55, 0.62, 0.62, 0.35))
		elif m.solid:
			var tired: bool = m.t >= 0
			var x: float = m.x + (sin(main.time * 1.7) * 1.2 if tired else 0.0)
			if m.kind == "road":
				tired = m.on < 24 and m.on / 4 % 2 == 0
			_both_ends(things, main.sheet("slabs"), x, m.y + (1.0 if tired else 0.0), m.w, (zone * 2 - 2 + int(tired) if zone >= 8 else (6 if tired else 0) + zone - 2))

func _chain(a: Vector2, b: Vector2) -> void:
	things.draw_line(a, b, Color(0.32, 0.33, 0.37), 2.0)
	var n := int(a.distance_to(b) / 8.0)
	for i in n:
		var p := a.lerp(b, i / float(maxi(1, n))).round()
		things.draw_rect(Rect2(p.x - 1.0, p.y, 3, 4), Color(0.42, 0.43, 0.48) if i % 2 == 0 else Color(0.24, 0.25, 0.3))

## A picture of 96 pixels, made as long as it has to be: its two ends are kept.
func _both_ends(on: Node2D, tex, x: float, y: float, w: float, i: int, c := Color.WHITE) -> void:
	var half := ceilf(w * 0.5)
	var from := Vector2(i % 5 * 96, i / 5 * 24)
	on.draw_texture_rect_region(tex, Rect2(roundf(x), roundf(y) - 4.0, half, 24), Rect2(from.x, from.y, half, 24), c)
	on.draw_texture_rect_region(tex, Rect2(roundf(x) + half, roundf(y) - 4.0, floorf(w) - half, 24), Rect2(from.x + 96.0 - (floorf(w) - half), from.y, floorf(w) - half, 24), c)

func _draw_bright() -> void:
	var t = main.world.terrain
	for p: Dictionary in t.portals:
		if not _far(p.x):
			bright.draw_texture_rect_region(main.sheet("bookgate").diffuse_texture if zone == 8 else GATE, Rect2(p.x - 36.0, p.y - 100.0, 72, 104), Rect2(int(main.time / 9.0) % 6 * 72, 0, 72, 104), Color(0.62, 0.62, 0.68))
	for m: Dictionary in t.movers:
		if m.kind != "pane" or _far(m.x):
			continue
		var left: int = m.on - m.t
		if m.solid:
			var fades: bool = left < Terrain.PALE and left / 5 % 2 == 0
			_both_ends(bright, SLABS, m.x, m.y, m.w, 13 if fades else 12, Color(0.9, 0.95, 1.0, 0.95))
		elif m.period - m.t < 46: # it comes back: a thin line of light first
			var k: float = 1.0 - (m.period - m.t) / 46.0
			bright.draw_rect(Rect2(m.x + m.w * 0.5 * (1.0 - k), m.y, m.w * k, 1.0), Color(ICE, 0.3 + 0.5 * k))

## On top of everything.
func draw(c: Node2D) -> void:
	if things == null:
		return
	var w = main.world
	c.draw_set_transform(Vector2.ZERO)
	for f: Dictionary in w.terrain.flues:
		var at: int = w.terrain.draught(f, w.ticks)
		if at < 0 or _far(f.x):
			continue
		if at < Terrain.GLOW: # it glows from below
			var k: float = at / float(Terrain.GLOW)
			var low := minf(f.bottom, main.cam_y + 360.0)
			for i in 6:
				c.draw_rect(Rect2(f.x, low - 26.0 * (i + 1), f.w, 26), Color(1.0, 0.3, 0.08, 0.26 * k * (1.0 - i / 6.0)))
			for x: float in [f.x, f.x + f.w - 1.0]: # as wide as the fire will be
				c.draw_rect(Rect2(x, maxf(f.top, main.cam_y), 1, low - maxf(f.top, main.cam_y)), Color(1.0, 0.35, 0.12, 0.5 * k))
			continue
		var k := minf(1.0, minf((at - Terrain.GLOW + 2) / 8.0, (Terrain.GLOW + Terrain.BLAZE - at) / 10.0))
		var y := minf(f.bottom, main.cam_y + 420.0)
		c.draw_rect(Rect2(f.x + 5.0, maxf(f.top, main.cam_y - 30.0), f.w - 10.0, y - maxf(f.top, main.cam_y - 30.0)), Color(0.75, 0.2, 0.05, 0.75 * k))
		var up: float = fmod(main.time * 5.0, 23.0) # all of it rushes up
		var row := 0
		y += 23.0
		while y - up > maxf(f.top + 34.0, main.cam_y - 30.0): # rows that lie over each other, never two in line
			for i in int(f.w / 14.0) + 1:
				var n: int = row + int(main.time * 5.0 / 23.0) # a tongue keeps its shape while it goes up
				var s: float = (1.05 + 0.4 * sin(i * 2.3 + n * 1.7)) * k
				var tongue := Vector2(f.x + clampf(i * 14.0 + sin(n * 2.9 + i) * 7.0, 8.0, f.w - 8.0), y - up + sin(i * 4.1 + n) * 11.0)
				c.draw_texture_rect_region(flames, Rect2(tongue.x - 16.0 * s, tongue.y - 52.0 * s, 32.0 * s, 56.0 * s), Rect2((int(main.time / 3.0) + i * 3 + n * 5) % 8 * 32, 0, 32, 56), Color(1, 1, 1, 0.8))
			y -= 23.0
			row += 1
	for s: Array in streaks:
		c.draw_line(Vector2(s[0], s[1]), Vector2(s[0] - s[2] * 2.2, s[1] - s[3] * 1.5), Color(SNOW, minf(0.55, s[4] / 40.0)), 1.0)
	var p = w.player
	if p.air < 1.0 and p.state != "dead": # his breath
		var at := Vector2(roundf(p.x) - 20.0, roundf(p.y) - 66.0)
		c.draw_rect(Rect2(at, Vector2(40, 5)), Color("0b090d"))
		c.draw_rect(Rect2(at + Vector2(1, 1), Vector2(ceilf(38.0 * p.air), 3)), Color("8fc6d4") if p.air > 0.3 or main.time / 6 % 2 == 0 else Color("e0533c"))

## Returns true when it was one of its own.
func event(e: Dictionary) -> bool:
	match e.type:
		"rung":
			Sound.at("rung", e.x, e.y, -5.0)
		"crash":
			if e.who == null:
				Sound.at("crash_land", e.x, e.y)
				main.rumble(1.0, 0.4)
				main.shake = maxf(main.shake, 8.0)
				main.numbers.append([e.x, e.y - 50.0, str(int(e.value)), main.UI.RED, 60])
			else:
				Sound.at("slam", e.x, e.y, -4.0)
			main._burst(e.x, e.y, 24, Color("6b6270"), 130)
		"lost":
			Sound.play("falls_away")
		"cracks":
			Sound.at("slab_cracks", e.x, e.y)
			main._burst(e.x, e.y + 8.0, 8, Color("6b6270"), 40)
		"crumble":
			Sound.at("collapse", e.x, e.y)
			main._burst(e.x, e.y + 6.0, 26, Color("6b6270"), 90)
		"pane_fades":
			if absf(e.x - main.world.player.x) < 420.0:
				Sound.at("pane_fades", e.x, e.y, -4.0)
				main._burst(e.x, e.y, 14, ICE, 60)
		"passage_in", "passage_out":
			Sound.at(e.type, e.x, e.y)
			main._burst(e.x, e.y, 30, Color("d3e7ea"), 150)
			main.flare = 1.4
			if e.type == "passage_out":
				main.jump_camera()
		"font":
			Sound.at("font", e.x, e.y)
			main.service.flasks = main.world.player.flasks
			main._burst(e.x, e.y, 26, Color("6cb0b4"), 90)
			main.ui.toast("The water still helps. Health and flasks are back.", main.UI.GOLD)
		"gasp":
			Sound.at("gasp", e.x, e.y)
		"no_air":
			Sound.at("choke", e.x, e.y)
			main.shake = maxf(main.shake, 3.0)
		"water_wakes":
			if absf(e.x - main.world.player.x) < 500.0:
				Sound.at("water_wakes", e.x, main.world.player.y, 0.0)
				main.rings.append([e.x, 0, 3.0])
		"flue_glows", "flue_burns":
			if absf(e.x - main.world.player.x) < 460.0:
				Sound.at(e.type, e.x, e.y)
		"screech", "caw", "flap", "eel_gurgle":
			Sound.at(e.type, e.x, e.y, -8.0 if e.type == "flap" else -2.0, randf_range(0.92, 1.08))
		_:
			return false
	return true
