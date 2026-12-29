extends RefCounted
## Draws the Ember Forge (sim/forge.gd): ladles that pour, hammers, belts, the endless chain, iron that rises, and what
## the Smith and his people throw and drag. The pictures come from art/blender/forge_things.py.

const Forge := preload("res://sim/forge.gd")
const Levels := preload("res://sim/level_data.gd")
const Sound := preload("res://view/sound.gd")
const FLAMES := preload("res://assets/sprites/flames.png")
const CELL := Vector2(128, 112)
const FOOT := Vector2(64, 100)
const HOT := Color("f7a83c")
const RED := Color("db661c")
const PALE := Color("ffd27a")
const SOOT := Color("2a2222")
const STEAM := Color("a9b0b4")
const IRON := Color(1.5, 1.46, 1.5)
const LAMPS := 7 # hot things are many, lights are not

var main
var sheet: Texture2D
var wall: Node2D     # things that stand at the wall, behind everybody
var behind: Node2D
var front: Node2D
var lamps := []
var pools := []     # [what is shown, x, w, how its height is known]
var steam := 0
var turn := 0.0     # of the wheels
var links := {}     # how far each endless chain has come

func build(p_main) -> void:
	main = p_main
	lamps = []
	pools = []
	links = {}
	sheet = main.sheet("forge_things")
	if is_instance_valid(behind): # the old floor may draw once more before it is gone
		wall.draw.disconnect(_draw_wall)
		behind.draw.disconnect(_draw_behind)
		front.draw.disconnect(_draw_front)
	var level: Dictionary = main.world.level
	for p: Dictionary in level.get("pits", []):
		if p.get("iron", false):
			_pool(p.x, p.w, p.y, 230.0)
	for q: Dictionary in main.world.forge.lavas:
		_pool(q.x, q.w, q.y, 40.0, q)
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
			lamps.append(main._light(HOT, 0.0, 170.0))

func here() -> bool:
	return main.world.level.get("forge", false) or main.world.forge.on

func _pool(x: float, w: float, y: float, deep: float, q := {}) -> void:
	var r := ColorRect.new()
	r.material = ShaderMaterial.new()
	r.material.shader = preload("res://view/molten.gdshader")
	r.material.set_shader_parameter("corner", Vector2(x, y))
	r.z_index = 1 if q.is_empty() else 3
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.position = Vector2(x, y - 4.0)
	r.size = Vector2(w, deep)
	main.stage.add_child(r)
	pools.append([r, x, w, y, q])

func _far(x: float, room := 420.0) -> bool:
	return absf(x - main.cam_x - 320.0) > room

func _cell(move: String, i := 0.0) -> Rect2:
	var n: int = main.bosses.loop("forge_things", move, i)
	return Rect2(Vector2(n % 8, n / 8) * CELL, CELL)

func _put(on: CanvasItem, move: String, i: float, x: float, y: float, c := IRON, wide := 1.0, tall := 1.0) -> void:
	on.draw_texture_rect_region(sheet, Rect2(roundf(x) - FOOT.x * absf(wide), roundf(y) - FOOT.y * tall, CELL.x * wide, CELL.y * tall), _cell(move, i), c)

## The roof over this place: a room of a wing, or the roof of the floor.
func _roof(x: float, y: float) -> float:
	for w: Dictionary in main.world.level.get("wings", []):
		for r: Rect2 in w.rooms:
			if x >= r.position.x and x < r.end.x and y - 6.0 >= r.position.y and y - 6.0 < r.end.y + 8.0:
				return r.position.y
	return 32.0

## Links from one point to another. sag: how far it hangs through.
func _links(on: CanvasItem, a: Vector2, b: Vector2, sag := 0.0, size := 0.5, c := Color(1.5, 1.35, 1.2), floor := 1e6) -> void:
	var n := maxi(1, int((a.distance_to(b) + sag) / (13.0 * size)))
	var was := a
	for i in range(1, n + 1):
		var t := i / float(n)
		var p := a.lerp(b, t) + Vector2(0, sin(t * PI) * sag)
		p.y = minf(p.y, floor)
		on.draw_set_transform(((was + p) * 0.5).round(), (p - was).angle() - PI * 0.5, Vector2(size, size))
		var from := _cell("link", i)
		on.draw_texture_rect_region(sheet, Rect2(-12, -13, 24, 26), Rect2(from.position + FOOT - Vector2(12, 13), Vector2(24, 26)), c)
		was = p
	on.draw_set_transform(Vector2.ZERO)

func step() -> void:
	wall.queue_redraw()
	behind.queue_redraw()
	front.queue_redraw()
	turn += 0.05
	if not here():
		return
	var w = main.world
	var hot := [] # x, y, how strong, how wide
	var now: int = w.ticks
	for q: Dictionary in w.forge.pours:
		var at: int = w.forge.flow(q, now)
		var x: float = q.x + q.w * 0.5
		if at < 0 or _far(x):
			continue
		if at < Forge.DRIP:
			hot.append([x, q.y - 100.0, 0.5 + at / float(Forge.DRIP), 110.0])
			if at % 7 == 0:
				main.particles.append([x + randf_range(-0.3, 0.3) * q.w, maxf(_roof(x, q.y) + 60.0, q.y - 150.0), 0.0, 0.6, HOT, 44, 0.09])
		elif at < Forge.DRIP + Forge.FALL:
			hot.append([x, q.y - 40.0, 3.4, 220.0])
			for i in 3:
				main.particles.append([q.x + randf() * q.w, q.y - 4.0, randf_range(-2.0, 2.0), randf_range(-2.6, -0.6), [HOT, PALE, RED][i], randi_range(14, 34), 0.12])
		else:
			var k: float = 1.0 - (at - Forge.DRIP - Forge.FALL) / float(Forge.HOT)
			hot.append([x, q.y - 10.0, 0.4 + 1.8 * k, 120.0])
			if randf() < 0.3 * k:
				main.particles.append([q.x + randf() * q.w, q.y - 2.0, 0.0, randf_range(-0.8, -0.2), RED, randi_range(16, 40), 0.0])
	for q: Array in pools:
		var y: float = q[3] if q[4].is_empty() else q[4].y
		q[0].visible = not _far(q[1] + q[2] * 0.5, 360.0 + q[2] * 0.5) and (q[4].is_empty() or q[4].t >= 0)
		if not q[4].is_empty():
			q[0].position.y = y - 4.0
			q[0].size.y = maxf(4.0, q[4].low + 4.0 - y)
		if not q[0].visible:
			continue
		q[0].material.set_shader_parameter("size", q[0].size)
		q[0].material.set_shader_parameter("now", float(main.time))
		var x := clampf(main.cam_x + 320.0, q[1], q[1] + q[2])
		for d in [-150.0, 150.0] if q[2] > 260.0 else [0.0]:
			hot.append([clampf(x + d, q[1] + 20.0, q[1] + q[2] - 20.0), y - 16.0, 2.0, 230.0])
		if randf() < 0.4:
			main.particles.append([q[1] + randf() * q[2], y - 3.0, randf_range(-0.3, 0.3), randf_range(-1.7, -0.5), HOT if randf() < 0.5 else RED, randi_range(24, 60), 0.01])
	for q: Array in w.level.get("decor", {}).get("hearths", []):
		if not _far(q[0]):
			hot.append([q[0], Levels.GROUND - 40.0, 1.7 + 0.25 * sin(main.time * 0.13 + q[0]), 150.0])
			if randf() < 0.12:
				main.particles.append([q[0] + randf_range(-18, 18), Levels.GROUND - 28.0, randf_range(-0.1, 0.1), randf_range(-0.9, -0.3), HOT, randi_range(26, 60), 0.0])
	for e in w.enemies:
		if _far(e.x):
			continue
		var on: float = _heat_of(e)
		if e.species == "chained" and e.phase < 4 and e.alive():
			on = maxf(on, 0.32) # his skin is full of embers
		if on > 0.0:
			hot.append([e.x, e.y - e.h * 0.6, (1.3 if e.role != "boss" else 2.6) * on, 100.0 if e.role != "boss" else 210.0])
			if e.alive() and randf() < 0.3 * on:
				main.particles.append([e.x + randf_range(-0.5, 0.5) * e.w, e.y - randf() * e.h, randf_range(-0.2, 0.2), randf_range(-1.0, -0.3), HOT, randi_range(14, 34), 0.0])
	hot.sort_custom(func(a, b): return absf(a[0] - main.cam_x - 320.0) < absf(b[0] - main.cam_x - 320.0))
	for i in lamps.size():
		var l: PointLight2D = lamps[i]
		if i >= hot.size():
			l.energy = lerpf(l.energy, 0.0, 0.3)
			continue
		var q: Array = hot[i]
		var place := Vector2(q[0], q[1])
		if l.position.distance_to(place) > 90.0: # it does not fly through the room
			l.energy = 0.0
		l.position = place
		l.texture_scale = q[3] / 128.0
		l.energy = lerpf(l.energy, q[2] * (1.0 + 0.08 * sin(main.time * 0.17 + i * 2.0)), 0.25)

## 0: cold and black. 1: it glows.
func _heat_of(e) -> float:
	if e.species in ["clinker", "ashwing"]:
		return 0.55 if e.alive() else 0.55 * clampf(1.0 - e.t / 60.0, 0.0, 1.0)
	if e.species == "bellows":
		return clampf(e.t / 60.0, 0.0, 1.0) if e.state == "breathe" and e.alive() else 0.0
	if e.species == "chained" and e.phase == 4:
		if e.state in ["fallen", "dead"]:
			return clampf(1.0 - e.t / 90.0, 0.0, 1.0)
		return 0.5 + e.heat * 0.006 + (0.8 if e.state == "burst" else 0.0)
	return clampf(e.glow / 40.0, 0.0, 1.0) if e.has_method("hot") else 0.0

## Glowing iron is orange, and it is seen from far away.
func tone(e, s: Sprite2D) -> void:
	if e.flash > 3 or not e.has_method("hot"):
		return
	var k: float = clampf(e.glow / 40.0, 0.0, 1.0)
	if e.species == "chained" and e.phase == 4:
		k = maxf(0.0, (e.heat - 34.0) / 90.0)
		if e.state == "burst":
			k = 0.7 + e.t / 40.0 + (0.5 if main.time / 3 % 2 == 0 else 0.0) if e.t < e.SWELL else 0.0
	if k > 0.0 and e.alive():
		var beat := 1.0 + 0.12 * sin(main.time * 0.19 + e.id)
		s.modulate = s.modulate.lerp(Color(3.0, 1.45, 0.72) * beat, minf(1.0, 0.72 * k)) if k <= 1.0 else Color(3.0, 1.45, 0.72).lerp(Color(5.0, 4.0, 2.8), minf(1.0, k - 1.0))

func _draw_wall() -> void:
	if not here():
		return
	var w = main.world
	var decor: Dictionary = w.level.get("decor", {})
	for q: Array in decor.get("gears", []):
		if not _far(q[0]):
			var big := 1.5 if q[1] == 1 else 1.15
			_put(wall, "gear", floorf(turn * (2.0 if q[1] == 1 else -2.6)), q[0], (190.0 if q[1] == 1 else 214.0) + 44.0 * (big - 1.0), Color(0.72, 0.72, 0.8), big, big)
			if q[1] == 1:
				_put(wall, "gear", floorf(-turn * 3.6 + 3.0), q[0] + 78.0, 214.0, Color(0.6, 0.6, 0.68), 0.8, 0.8)
	for q: Array in decor.get("hearths", []):
		if not _far(q[0]):
			_put(wall, "hearth", 0, q[0], Levels.GROUND + 1.0, Color(1.35, 1.25, 1.2), q[1] / 62.0, 1.05)
			_fire(q[0], Levels.GROUND - 26.0, q[1] * 0.42, 0.6)
	for x: float in decor.get("racks", []):
		if not _far(x):
			_put(wall, "rack", 0, x, Levels.GROUND + 1.0, Color(1.2, 1.15, 1.2))
	for x: float in decor.get("anvils", []):
		if not _far(x):
			_put(wall, "ruin", 0, x, Levels.GROUND + 1.0)
	for x: float in decor.get("coal", []):
		if not _far(x):
			_put(wall, "coal", int(x) % 3, x, Levels.GROUND + 2.0, Color(1.7, 1.55, 1.5))
	for x: float in decor.get("ladles", []):
		if not _far(x):
			_put(wall, "ladle", 0, x + sin(main.time * 0.014 + x) * 2.0, 140.0, Color(1.1, 1.08, 1.12))
	for x: float in decor.get("armors", []): # most of them are empty
		if not _far(x):
			_armor("hollow", x, Levels.GROUND, 1 if int(x) % 20 < 10 else -1, Color(1.6, 1.56, 1.62))
	for x: float in decor.get("masterpiece", []):
		if not w.enemies.any(func(e): return e.species == "chained" and (e.phase == 4 or not e.alive())):
			_armor("hollow_elite", x, Levels.GROUND - 22.0, -1, Color(1.5, 1.44, 1.5))

func _draw_behind() -> void:
	if not here():
		return
	var w = main.world
	_belts(w)
	_chains(w)
	for m: Dictionary in w.terrain.movers:
		if _far(m.x + m.w * 0.5):
			continue
		if m.kind == "chain":
			_put(behind, "plate", 0, m.x + m.w * 0.5, m.y, IRON if m.solid else Color(0.7, 0.68, 0.72), m.w / 64.0, 1.0)
		elif m.get("look", "") == "ladle":
			_put(behind, "basket", 0, m.x + m.w * 0.5, m.y, IRON, m.w / 66.0, 1.0)
	for q: Dictionary in w.forge.hammers:
		if not _far(q.x):
			_hammer(q, w)
	for q: Dictionary in w.forge.pours:
		if not _far(q.x + q.w * 0.5):
			_ladle(q, w)
	for e in w.enemies:
		if e.species == "chained" and e.phase < 4:
			_anvil(e)

func _armor(who: String, x: float, y: float, facing: int, c: Color) -> void:
	var a: Dictionary = main.bosses.Anims.OF[who]
	var tex = main.sheet(who)
	var size := Vector2(tex.get_width() / a.cols, tex.get_height() / a.rows)
	var n: int = a.stand[0]
	wall.draw_set_transform(Vector2(roundf(x), y), 0.0, Vector2(facing, 1.0))
	wall.draw_texture_rect_region(tex, Rect2(-a.foot, size), Rect2(Vector2(n % int(a.cols), n / int(a.cols)) * size, size), c)
	wall.draw_set_transform(Vector2.ZERO)

func _fire(x: float, y: float, wide: float, size: float) -> void:
	for i in 3:
		var s := size * (0.8 + 0.25 * sin(main.time * 0.09 + i * 2.0))
		wall.draw_texture_rect_region(FLAMES, Rect2(x + (i - 1) * wide * 0.6 - 16.0 * s, y - 50.0 * s, 32.0 * s, 56.0 * s), Rect2((int(main.time / 5.0) + i * 3) % 8 * 32, 0, 32, 56), Color(1.3, 1.1, 1.0, 0.9))

func _belts(w) -> void:
	for q: Dictionary in w.forge.belts:
		if _far(q.x + q.w * 0.5, 340.0 + q.w * 0.5):
			continue
		behind.draw_rect(Rect2(q.x, q.y, q.w, 17), Color(0.14, 0.13, 0.16))
		var x: float = q.x + 12.0
		while x < q.x + q.w - 6.0:
			_put(behind, "roller", floorf(main.time * q.speed / 300.0), x, q.y + 19.0, Color(1.2, 1.15, 1.2))
			x += 20.0
		behind.draw_rect(Rect2(q.x - 3.0, q.y, q.w + 6.0, 5), Color(0.44, 0.4, 0.42))
		behind.draw_rect(Rect2(q.x - 3.0, q.y, q.w + 6.0, 1), Color(0.86, 0.78, 0.74))
		behind.draw_rect(Rect2(q.x - 3.0, q.y + 5.0, q.w + 6.0, 1), Color(0.1, 0.09, 0.11))
		var shift := fposmod(w.ticks * q.speed / 60.0, 18.0)
		x = q.x + shift
		while x < q.x + q.w - 2.0: # its ribs show where it goes
			behind.draw_rect(Rect2(roundf(x), q.y, 3, 5), Color(0.16, 0.13, 0.15))
			var tip: float = signf(q.speed)
			behind.draw_rect(Rect2(roundf(x) + tip * 3.0, q.y + 2.0, 3, 1), Color(0.95, 0.62, 0.3))
			x += 18.0

## The endless chains of a lift: wheels above and below, and links that go up on one side and down on the other.
func _chains(w) -> void:
	var done := []
	for m: Dictionary in w.terrain.movers:
		if m.kind != "chain" or m.x0 in done:
			continue
		done.append(m.x0)
		var c: float = m.x0 + (m.w + m.far) * 0.5
		if _far(c):
			continue
		var top: float = m.y0 - m.high
		for y in [top, m.y0 + 6.0]:
			_put(behind, "gear", floorf(-w.ticks * m.speed / 4.4), c, y + 44.0, Color(0.9, 0.88, 0.95), 1.0, 1.0)
		var way := fposmod(w.ticks * m.speed, 26.0)
		for side in 2:
			var x: float = m.x0 + m.w * 0.5 + (m.far if side == 1 else 0.0)
			var y: float = m.y0 + 14.0 - (way if side == 0 else -way) - (0.0 if side == 0 else 26.0)
			var i := 0
			while y > maxf(top - 6.0, main.cam_y - 30.0):
				if y < main.cam_y + 390.0:
					var from := _cell("link", i)
					behind.draw_texture_rect_region(sheet, Rect2(x - 12.0, roundf(y) - 13.0, 24, 26), Rect2(from.position + FOOT - Vector2(12, 13), Vector2(24, 26)), Color(1.15, 1.05, 1.0))
				y -= 13.0
				i += 1

func _hammer(q: Dictionary, w) -> void:
	var at: int = w.forge.beat(q, w.ticks)
	var up: float = w.forge.height(q, w.ticks)
	var big: float = q.w / (66.0 if q.w < 70.0 else 74.0)
	var shake := sin(main.time * 2.2) * 1.6 if at > 0 and at < Forge.SHAKE else 0.0
	var roof := _roof(q.x, q.y)
	var y: float = q.y - up
	var top: float = y - 50.0
	while top > roof - 90.0:
		var from := _cell("rod")
		var h := minf(96.0, top - roof + 20.0)
		if h <= 0.0:
			break
		behind.draw_texture_rect_region(sheet, Rect2(roundf(q.x + shake * 0.5) - 16.0, top - h, 32, h), Rect2(from.position + Vector2(48, FOOT.y - h), Vector2(32, h)), Color(1.1, 1.06, 1.1))
		top -= 96.0
	behind.draw_set_transform(Vector2(q.x, q.y + 1.0), 0.0, Vector2(1.0, 0.1)) # its shadow
	behind.draw_circle(Vector2.ZERO, q.w * 0.5, Color(0, 0, 0, 0.55 * (1.0 - 0.6 * up / q.high)))
	behind.draw_set_transform(Vector2.ZERO)
	_put(behind, "hammer" if q.w < 70.0 else "press", 0, q.x + shake, y, IRON, big, 1.0)
	if q.pull >= 0.0: # strike it, and the hammer falls
		var pulled: bool = q.t >= 0
		var sway: float = 1.0 + (main.time / 5) % 2 if pulled and q.t < 40 else 0.0
		var low: float = q.y - 10.0 - (16.0 if pulled else 0.0)
		_links(behind, Vector2(q.pull, roof), Vector2(q.pull, low - 90.0), 0.0, 0.6)
		_put(behind, "pull", sway, q.pull, low, Color(0.75, 0.72, 0.76) if pulled else Color(1.9, 1.7, 1.5))

func _ladle(q: Dictionary, w) -> void:
	var at: int = w.forge.flow(q, w.ticks)
	var x: float = q.x + q.w * 0.5
	var roof := _roof(x, q.y)
	var y: float = maxf(roof + 66.0, q.y - 176.0)
	if q.period == 0: # it comes down out of the smoke
		y -= 90.0 * (1.0 - smoothstep(0.0, 1.0, clampf((q.t + 20.0) / 30.0, 0.0, 1.0))) + 90.0 * smoothstep(0.0, 1.0, (q.t - Forge.DRIP - Forge.FALL - 10.0) / 60.0)
	var i := 0.0
	if at >= 0:
		i = 1.0 if at < Forge.DRIP - 12 else (2.0 if at < Forge.DRIP else (3.0 if at < Forge.DRIP + Forge.FALL else (4.0 if at < Forge.DRIP + Forge.FALL + 16 else 0.0)))
	var shake := sin(main.time * 1.7) if at >= 0 and at < Forge.DRIP else 0.0
	_links(behind, Vector2(x - 14.0, minf(roof, y - 100.0)), Vector2(x - 14.0, y - 98.0), 0.0, 0.7)
	_put(behind, "ladle", i, x - 14.0 + shake, y, IRON)

func _anvil(e) -> void:
	if e.anvil.x == 0.0:
		return
	var at := Vector2(e.anvil.x, e.y)
	var back := Vector2(e.x - e.facing * 16.0, e.y - (62.0 if e.alive() else 8.0))
	var turned := 1.0
	if e.state == "whirl" and e.t >= e.PULL and e.t < e.PULL + e.TURN * 2:
		var a: float = (e.t - e.PULL) / float(e.TURN) * TAU
		at = Vector2(e.x + cos(a) * 128.0 * e.facing, e.y - 24.0 + sin(a) * 7.0)
		var c := floorf(a / TAU * 8.0) / 8.0 * TAU # the end of the chain in the drawing
		back = Vector2(e.x + e.facing * (6.0 + 88.0 * cos(c)), e.y - 22.0 - 5.0 * sin(c))
	elif e.state == "whirl" and e.t < e.PULL:
		var k := smoothstep(0.0, 1.0, e.t / (e.PULL - 7.0)) # he pulls it behind him, and it comes round
		at = at.lerp(Vector2(e.x - e.facing * 118.0, e.y - 4.0 - 20.0 * k), k).lerp(Vector2(e.x + e.facing * 118.0, e.y - 20.0), clampf((e.t - e.PULL + 7) / 7.0, 0.0, 1.0))
	var long := back.distance_to(at)
	_links(behind, back, at + Vector2(0, -16), clampf(120.0 - long * 0.5, 0.0, 50.0) if e.state != "whirl" else 0.0, 0.5, Color(1.7, 1.5, 1.3), e.y - 2.0)
	_put(behind, "anvil", 0, at.x, at.y + 1.0, Color(1.7, 1.62, 1.62) if absf(e.anvil.vx) < 20.0 or main.time / 3 % 2 == 0 else Color(2.6, 1.8, 1.4), turned)

func _draw_front() -> void:
	if not here():
		return
	var w = main.world
	for e in w.enemies:
		if e.species == "thrall" and not e.ball.is_empty() and not _far(e.x, 700.0):
			var hand := Vector2(e.x + e.facing * 14.0, e.y - 30.0 * (1.4 if e.role == "elite" else 1.0))
			var b := Vector2(e.ball.x, e.ball.y - 9.0)
			_links(front, hand, b, clampf(60.0 - absf(e.ball.vx) * 0.2, 0.0, 26.0), 0.42, Color(1.5, 1.35, 1.2), e.y - 2.0)
			_put(front, "ball", floorf(e.ball.x / 7.0), e.ball.x, e.ball.y + 1.0, Color(1.7, 1.6, 1.6), 1.0 if e.ball.vx >= 0.0 else -1.0)
	for q: Dictionary in w.forge.pours:
		if not _far(q.x + q.w * 0.5):
			_stream(q, w)

## What falls, and what lies there and is still hot.
func _stream(q: Dictionary, w) -> void:
	var at: int = w.forge.flow(q, w.ticks)
	if at < Forge.DRIP:
		return
	var k: int = at - Forge.DRIP
	var x: float = q.x + q.w * 0.5
	var top: float = maxf(_roof(x, q.y) + 34.0, q.y - 208.0)
	if k < Forge.FALL + 6:
		var from: float = top if k < Forge.FALL - 4 else lerpf(top, q.y, (k - Forge.FALL + 4) / 10.0)
		var to: float = lerpf(top, q.y, minf(1.0, (k + 1) / 5.0))
		var wide: float = q.w * 0.46 * minf(1.0, 0.35 + k / 8.0)
		var y := from
		while y < to:
			var n := sin(y * 0.09 - main.time * 0.9) * 2.0 + sin(y * 0.23 + main.time * 0.5)
			var half := wide * (0.5 + 0.1 * sin(y * 0.05 - main.time * 0.6)) * (0.7 + 0.3 * (y - top) / maxf(1.0, q.y - top))
			front.draw_rect(Rect2(roundf(x - half + n), y, roundf(half * 2.0), 3), Color(0.86, 0.36, 0.1))
			front.draw_rect(Rect2(roundf(x - half * 0.66 + n), y, roundf(half * 1.32), 3), Color(0.97, 0.62, 0.22))
			front.draw_rect(Rect2(roundf(x - half * 0.3 + n), y, roundf(half * 0.6), 3), Color(1.0, 0.9, 0.62))
			y += 3.0
	if k > 3:
		var left := clampf(1.0 - (k - Forge.FALL) / float(Forge.HOT), 0.0, 1.0)
		var wide: float = q.w * clampf(k / 16.0, 0.3, 1.0)
		for i in int(wide / 2.0): # each pixel cools on its own
			var px: float = x - wide * 0.5 + i * 2.0
			var own := left + 0.22 * sin(px * 0.8) + 0.12 * sin(px * 0.31 + main.time * 0.05)
			var c := Color(1.0, 0.86, 0.5) if own > 0.95 else (HOT if own > 0.7 else (RED if own > 0.4 else (Color(0.5, 0.14, 0.05) if own > 0.14 else Color(0.12, 0.09, 0.1))))
			var high := 2.0 + (1.0 if sin(px * 0.6 + q.x) > 0.2 else 0.0)
			front.draw_rect(Rect2(px, q.y - high + 1.0, 2, high + 2.0), c)

## On top of everything.
func draw(c: Node2D) -> void:
	c.draw_set_transform(Vector2.ZERO)
	if not here():
		return
	var w = main.world
	for q: Dictionary in w.forge.pours: # get out of here
		var at: int = w.forge.flow(q, w.ticks)
		if at >= 0 and at < Forge.DRIP and not _far(q.x + q.w * 0.5):
			_mark(c, q.x + q.w * 0.5, q.y, q.w * 0.5 + 3.0, at / float(Forge.DRIP), at > 14)
	for q: Dictionary in w.forge.hammers:
		var at: int = w.forge.beat(q, w.ticks)
		if at > 0 and at < Forge.SHAKE + Forge.DROP and not _far(q.x):
			_mark(c, q.x, q.y, q.w * 0.5 + 3.0, at / float(Forge.SHAKE), true)
	for q: Array in pools: # the air over it
		if q[0].visible:
			var y: float = q[3] if q[4].is_empty() else q[4].y
			var a: float = maxf(q[1], main.cam_x - 10.0)
			var b: float = minf(q[1] + q[2], main.cam_x + 650.0)
			for i in 7:
				c.draw_rect(Rect2(a, y - 11.0 * (i + 1), b - a, 11), Color(1.0, 0.36, 0.1, 0.17 * (1.0 - i / 7.0)))
	for e in w.enemies:
		if e.species == "chained" and e.alive():
			if e.state == "burst" and e.t < e.SWELL: # so far it reaches
				var k: float = e.t / float(e.SWELL)
				_mark(c, e.x, e.y, e.WIDE, k, true)
				c.draw_arc(Vector2(e.x, e.y - 60.0), e.WIDE * (1.0 - k) + 12.0, 0.0, TAU, 60, Color(1.0, 0.62, 0.25, 0.15 + 0.5 * k), 2.0)
			if e.state == "spit" and e.t > 20 and e.t < e.SPIT:
				for i in 5:
					_mark(c, e.x + e.facing * (66.0 + 44.0 * i), e.y, 24.0, e.t / float(e.SPIT), true)
			if e.phase == 4 and not e.lying() and e.state != "burst": # how near it is
				var at := Vector2(roundf(e.x) - 24.0, roundf(e.y) - e.h - 30.0)
				c.draw_rect(Rect2(at, Vector2(48, 5)), Color("0b090d"))
				c.draw_rect(Rect2(at + Vector2(1, 1), Vector2(ceilf(46.0 * e.heat / 100.0), 3)), PALE if e.heat > 80.0 and main.time / 6 % 2 == 0 else (HOT if e.heat > 50.0 else RED))
		if e.species == "bellows" and e.state == "breathe" and e.alive():
			_breath(c, e)

func _breath(c: Node2D, e) -> void:
	var mouth := Vector2(e.x + e.facing * 16.0, e.y - e.h * 0.55)
	if e.t < e.DRAW: # the air goes in
		for i in 2:
			var from := mouth + Vector2(e.facing * randf_range(30, 110), randf_range(-26, 26))
			main.particles.append([from.x, from.y, (mouth.x - from.x) / 26.0, (mouth.y - from.y) / 26.0, STEAM if randf() < 0.6 else RED, 26, 0.0])
		return
	if e.t >= e.DRAW + e.BLOW_T:
		return
	var far: float = e.reach() * minf(1.0, (e.t - e.DRAW + 4) / 14.0)
	var n := int(far / 5.0)
	var big := 1.4 if e.role == "elite" else 1.0
	for layer in 4: # dark flames outside, white ones inside
		for i in n:
			var k := (i + 0.5) / n
			if k > [1.0, 0.86, 0.64, 0.38][layer]:
				break
			var wild := sin(i * 2.4 - main.time * 0.55) * 0.6 + sin(i * 0.9 - main.time * 0.31)
			var s: float = (4.0 + 15.0 * k) * big * [1.0, 0.72, 0.46, 0.24][layer] * (0.9 + 0.16 * wild)
			var at := Vector2(mouth.x + e.facing * far * k, lerpf(mouth.y + 8.0, e.y - 13.0 * big, minf(1.0, k * 1.5)) - wild * 4.0 * k - layer * 0.8)
			c.draw_rect(Rect2((at - Vector2(s, s * 0.62)).round(), Vector2(s * 2.0, s * 1.24).round()), [Color(0.42, 0.1, 0.04, 0.5), Color(0.8, 0.27, 0.06, 0.62), Color(0.97, 0.6, 0.2, 0.75), Color(1.0, 0.9, 0.62, 0.9)][layer])
			c.draw_rect(Rect2((at - Vector2(s * 0.6, s)).round(), Vector2(s * 1.2, s * 2.0).round()), [Color(0.42, 0.1, 0.04, 0.5), Color(0.8, 0.27, 0.06, 0.62), Color(0.97, 0.6, 0.2, 0.75), Color(1.0, 0.9, 0.62, 0.9)][layer])
	if main.time % 2 == 0:
		main.particles.append([mouth.x + e.facing * randf() * far, e.y - randf_range(0, 30), e.facing * randf_range(0.5, 2.0), randf_range(-0.9, 0.0), PALE, randi_range(10, 26), 0.0])

## Where something comes down. Red: now.
func _mark(on: CanvasItem, x: float, y: float, wide: float, k: float, red: bool) -> void:
	on.draw_set_transform(Vector2(x, y + 1.0), 0.0, Vector2(1.0, 0.11))
	on.draw_circle(Vector2.ZERO, wide * (0.3 + 0.7 * minf(1.0, k)), Color(0.35, 0.05, 0.0, 0.25 + 0.3 * k))
	if red:
		on.draw_arc(Vector2.ZERO, wide, 0.0, TAU, 40, Color(0.95, 0.3, 0.15, 0.35 + 0.6 * k), 5.0)
	on.draw_set_transform(Vector2.ZERO)

func _near(e: Dictionary, room := 460.0) -> bool:
	return absf(e.x - main.world.player.x) < room and absf(e.y - main.world.player.y) < 330.0

## Returns true when it was one of its own.
func event(e: Dictionary) -> bool:
	match e.type:
		"drips", "rattles":
			if _near(e):
				Sound.at(e.type, e.x, e.y, -4.0, randf_range(0.94, 1.06))
		"pours":
			if _near(e):
				Sound.at("pours", e.x, e.y)
				main.shake = maxf(main.shake, 2.0)
		"hammer_falls":
			if _near(e, 560.0):
				var near := clampf(1.0 - absf(e.x - main.world.player.x) / 500.0, 0.1, 1.0)
				Sound.at("hammer_falls", e.x, e.y, -7.0 + 6.0 * near, randf_range(0.95, 1.05))
				main._burst(e.x - e.value * 0.5, e.y, 10, Color("6b6270"), 130)
				main._burst(e.x + e.value * 0.5, e.y, 10, Color("6b6270"), 130)
				main._burst(e.x, e.y - 3.0, 8, HOT, 170)
				main.shake = maxf(main.shake, 7.0 * near)
				main.rumble(0.7 * near, 0.2)
		"chain_pulled":
			Sound.at("chain_pulled", e.x, e.y)
			main._burst(e.x, e.y, 8, HOT, 90)
		"rearmed":
			Sound.at("rattles", e.x, e.y, -4.0, 0.8)
		"iron_wakes":
			Sound.play("iron_wakes")
			main.rumble(0.8, 0.7)
			main.shake = maxf(main.shake, 6.0)
			main.ui.toast("The iron rises. Climb!", main.UI.RED)
		"glows":
			Sound.at("glows", e.x, e.y, -4.0)
			main._burst(e.x, e.y, 12, HOT, 90)
		"clank":
			if not main.world.forge.on: # the shield of a guard
				return false
			Sound.at("iron_clank", e.x, e.y, -3.0, randf_range(0.92, 1.08))
			main._burst(e.x, e.y, 5, PALE, 150)
		"quenched":
			Sound.at("quenched", e.x, e.y)
			for i in 40:
				main.particles.append([e.x + randf_range(-24, 24), e.y - randf_range(0, 50), randf_range(-0.5, 0.5), randf_range(-1.6, -0.4), STEAM, randi_range(30, 80), 0.0])
			main.shake = maxf(main.shake, 5.0)
			if e.get("value", 0.0) > 0.0:
				main.numbers.append([e.x, e.y - 70.0, str(int(e.value)), main.UI.GOLD, 70])
			main.ui.toast("The water cracks the hot iron", main.UI.GOLD)
		"anvil":
			var much: float = e.get("value", 0.0)
			Sound.at("anvil", e.x, e.y, 0.0 if much > 1.0 else -5.0, randf_range(0.97, 1.03) * (0.86 if much > 1.0 else 1.0))
			main._burst(e.x, e.y - 14.0, 26 if much > 1.0 else 14, HOT, 210)
			main._burst(e.x, e.y - 14.0, 8, PALE, 150)
			main.shake = maxf(main.shake, 5.0 if much > 1.0 else 3.0)
			main.flare = maxf(main.flare, 1.6 if much > 1.0 else 0.8)
		"anvil_slides":
			if e.get("value", 0.0) > 0.0:
				Sound.at("anvil_slides", e.x, e.y)
			main._burst(e.x, e.y - 2.0, 8, HOT, 120)
		"anvil_flies", "ball_flies":
			Sound.at("chain_whips", e.x, e.y, 0.0, 0.8 if e.type == "anvil_flies" else 1.1)
		"smith_grunt", "chain_pulls", "striker", "clinker", "drags", "wheeze", "ashwing", "hollow", "breathes_in", "chain_whips", "iron_arm":
			Sound.at(e.type, e.x, e.y, 0.0, randf_range(0.94, 1.06))
			if e.type == "iron_arm":
				main._burst(e.x, e.y, 20, HOT, 160)
		"breathes_out":
			Sound.at("breathes_out", e.x, e.y)
			main.shake = maxf(main.shake, 3.0)
			main.flare = 1.4
		"bellows_burst":
			Sound.at("bellows_burst", e.x, e.y)
			main._burst(e.x, e.y, 40, STEAM, 230)
			main._burst(e.x, e.y, 14, RED, 160)
			main.shake = maxf(main.shake, 5.0)
		"spills":
			Sound.at("spills", e.x, e.y)
			main._burst(e.x, e.y - 10.0, 34, HOT, 130)
		"breaks_open":
			Sound.at("breaks_open", e.x, e.y)
			main._burst(e.x, e.y, 34, HOT, 220)
			main._burst(e.x, e.y, 12, Color("586374"), 180)
			main.shake = maxf(main.shake, 5.0)
			main.flare = 1.6
		"white_hot":
			Sound.at("white_hot", e.x, e.y)
			main.ui.toast("It glows white. Get away from it!", main.UI.RED)
		"bursts_white":
			Sound.at("bursts_white", e.x, e.y)
			for i in 110:
				var a := randf() * TAU
				main.particles.append([e.x, e.y, cos(a) * randf_range(1.0, 5.0), sin(a) * randf_range(0.6, 4.0), [HOT, PALE, RED][i % 3], randi_range(20, 50), 0.08])
			main.flare = 3.4
			main.shake = 13.0
			main.rumble(1.0, 0.6)
		"flattened":
			Sound.at("hammer_falls", e.x, e.y, 2.0, 0.85)
			main._burst(e.x, e.y, 40, HOT, 240)
			main.numbers.append([e.x, e.y - 60.0, str(int(e.value)), main.UI.GOLD, 80])
			main.shake = 12.0
			main.rumble(1.0, 0.4)
		"chain_breaks":
			Sound.at("chain_breaks", e.x, e.y)
			main._burst(e.x, e.y, 30, Color("76482a"), 200)
			main.shake = 10.0
		_:
			return false
	return true
