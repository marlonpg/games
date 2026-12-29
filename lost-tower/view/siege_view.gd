extends RefCounted
## Draws the war of the Broken Barracks (sim/siege.gd): volleys from the dark, kegs of powder, drums, and the head of the Captain.

const Levels := preload("res://sim/level_data.gd")
const Siege := preload("res://sim/siege.gd")
const Sound := preload("res://view/sound.gd")
const Text := preload("res://view/pixel_text.gd")
const LAMPS := 4
const FLAME := Color("f7a83c")
const WARN := Color(1.0, 0.3, 0.2)
const DUST := Color("6b6270")
const WOOD := Color("7a5334")
const SNOW := Color("c6cfda")

var main
var under: Node2D
var lamps := []
var things: CanvasTexture
var pike: CanvasTexture
var stuck := []    # bolts in the floor: x, y, angle, how long
var blasts := []   # x, y, age
var waves := []    # strokes of a drum: x, y, age

func build(p_main) -> void:
	main = p_main
	lamps = []
	stuck = []
	blasts = []
	waves = []
	things = main.sheet("siege_things")
	pike = main.sheet("pike")
	if is_instance_valid(under): # the old floor may draw once more before it is gone
		under.draw.disconnect(_draw_under)
	under = Node2D.new()
	under.z_index = 3
	under.draw.connect(_draw_under)
	main.stage.add_child(under)
	if on():
		for i in LAMPS:
			lamps.append(main._light(Color(1.0, 0.55, 0.24), 0.0, 170.0))

func on() -> bool:
	return main.world.level.id > 30 or not main.world.siege.empty()

func _captain():
	for e in main.world.enemies:
		if e.species == "captain":
			return e
	return null

func step() -> void:
	for list: Array in [stuck, blasts, waves]:
		for q: Array in list:
			q[-1] += 1
	stuck = stuck.filter(func(q): return q[-1] < 420)
	blasts = blasts.filter(func(q): return q[-1] < 26)
	waves = waves.filter(func(q): return q[-1] < 34)
	under.queue_redraw()
	if lamps.is_empty():
		return
	var w = main.world
	var places := []
	for q: Array in blasts:
		places.append([q[0], q[1], 5.0 * (1.0 - q[2] / 26.0)])
	for k: Dictionary in w.siege.kegs:
		if k.fuse >= 0:
			var tip := Vector2(k.x + 3.0, k.y - 36.0 + 6.0 * (1.0 - k.fuse / float(Siege.FUSE)))
			places.append([tip.x, tip.y, 1.5])
			for i in 2:
				main.particles.append([tip.x, tip.y, randf_range(-0.9, 0.9), randf_range(-1.3, 0.1), FLAME if randf() < 0.7 else Color("fff0b0"), randi_range(6, 16), 0.05])
	for e in w.enemies:
		if e.species == "sapper" and e.alive() and e.burning:
			places.append([e.x, e.y - e.h, 1.6])
			main.particles.append([e.x - e.facing * 5.0, e.y - e.h * 0.8, randf_range(-0.7, 0.7), randf_range(-1.2, -0.2), FLAME, randi_range(8, 22), 0.02])
		if e.species == "captain" and e.alive() and e.state != "sleep":
			var at := head_at(e)
			places.append([at.x, at.y, 1.1 if e.post.is_empty() or e.post.daze == 0 else 0.2])
	var x: float = w.player.x
	places.sort_custom(func(a, b): return absf(a[0] - x) < absf(b[0] - x))
	for i in lamps.size():
		var l: PointLight2D = lamps[i]
		var strong: float = places[i][2] if i < places.size() else 0.0
		if strong > 0.0:
			l.position = Vector2(places[i][0], places[i][1])
		l.energy = lerpf(l.energy, strong * (1.0 + 0.1 * sin(main.time * 0.6 + i)), 0.35)

func head_at(e) -> Vector2:
	if not e.head.is_empty():
		return Vector2(e.head.x, e.head.y)
	if not e.post.is_empty():
		return Vector2(e.post.x, e.y - 103.0)
	var s: Sprite2D = main.sprites.get(e.id)
	return Vector2(e.x, e.y) + (main.bosses.lamp(e, s.frame) if s else Vector2.ZERO)

## Things that stand in the light of the torches.
func _draw_under() -> void:
	var w = main.world
	for q: Array in stuck:
		under.draw_set_transform(Vector2(q[0], q[1]), q[2])
		under.draw_texture_rect_region(things, Rect2(-46, -32, 64, 64), Rect2(3 * 64, 0, 64, 64), Color(1.5, 1.45, 1.45, minf(1.0, (420 - q[3]) / 60.0)))
	for k: Dictionary in w.siege.kegs:
		var f := 0 if k.fuse < 0 else clampi(3 - int(k.fuse * 3.0 / Siege.FUSE) - 1, 0, 2)
		var red: bool = k.fuse >= 0 and k.fuse < 30 and k.fuse / 4 % 2 == 0
		under.draw_set_transform(Vector2(k.x, k.y - 13.0), 0.0 if absf(k.vy) < 5.0 and absf(k.vx) < 60.0 else main.time * 0.2 * signf(k.vx))
		under.draw_texture_rect_region(things, Rect2(-32, -32, 64, 64), Rect2(f * 64, 0, 64, 64), Color(2.6, 1.5, 1.2) if red else Color(1.5, 1.42, 1.36))
	var e = _captain()
	if e and not e.head.is_empty():
		var h: Dictionary = e.head
		under.draw_set_transform(Vector2(h.x, h.y), main.time * 0.24 * signf(h.vx), Vector2(1.0 if h.way > 0 else -1.0, 1.0))
		under.draw_texture_rect_region(things, Rect2(-32, -32, 64, 64), Rect2((5 if not h.back else 6) * 64, 0, 64, 64), Color(1.6, 1.55, 1.5))
	if e and not e.post.is_empty():
		var p: Dictionary = e.post
		under.draw_set_transform(Vector2(p.x, e.y))
		under.draw_texture_rect_region(pike, Rect2(-24, -122, 64, 128), Rect2(int(main.time / 9.0) % 4 * 64, 0, 64, 128), Color(1.4, 1.35, 1.35))
		var way: float = p.way
		if p.t > e.LOOK - 40 and p.daze == 0: # it is about to look the other way
			way *= absf(cos((p.t - e.LOOK + 40) / 40.0 * PI * 0.5)) + 0.12
		under.draw_set_transform(Vector2(p.x, e.y - 103.0), sin(main.time * 0.7) * 0.12 if p.daze > 0 else 0.0, Vector2(way, 1.0))
		under.draw_texture_rect_region(things, Rect2(-32, -32, 64, 64), Rect2((6 if p.daze > 0 or not e.alive() else (5 if p.t > e.LOOK - 40 else 4)) * 64, 0, 64, 64), Color(1.6, 1.55, 1.5))
	under.draw_set_transform(Vector2.ZERO)

## On top, not touched by the dark: what the player must see.
func draw(c: Node2D) -> void:
	c.draw_set_transform(Vector2.ZERO)
	var w = main.world
	for n: Array in w.siege.now(w):
		var t: int = n[2]
		var k := clampf(t / float(Siege.WARN), 0.0, 1.0)
		var x: float = n[0]
		while x < n[0] + n[1]: # a mark on whatever the bolts will meet
			var wide := minf(8.0, n[0] + n[1] - x)
			var y: float = Siege.roof(w.level, x + wide * 0.5)
			if t < Siege.WARN + 6:
				c.draw_rect(Rect2(x, y - 1.0, wide, 2.0), Color(WARN, (0.25 + 0.7 * k) * (0.6 if k > 0.6 and t / 4 % 2 == 0 else 1.0)))
				if int(x / 8.0) % 3 == 0:
					c.draw_rect(Rect2(x + 3.0, y - 3.0 - 9.0 * k, 1.0, 9.0 * k), Color(WARN, 0.5 * k))
			x += 8.0
		if t >= Siege.WARN - 6: # they fall
			for i in int(n[1] / 11.0):
				var bx: float = n[0] + 5.0 + i * 11.0 + 4.0 * sin(i * 7.3 + t / Siege.BEAT)
				var y1: float = Siege.roof(w.level, bx)
				var y: float = 30.0 + fposmod((t - Siege.WARN + 6) * 26.0 - absf(sin(i * 3.7)) * 210.0, 330.0)
				if (t - Siege.WARN + 6) * 26.0 < absf(sin(i * 3.7)) * 210.0 or y > y1:
					continue
				c.draw_line(Vector2(bx, y - 26.0), Vector2(bx, y - 8.0), Color(0.75, 0.68, 0.6, 0.35), 1.0)
				c.draw_line(Vector2(bx, y - 12.0), Vector2(bx, y), Color(0.86, 0.82, 0.78, 0.95), 1.0)
				if y > y1 - 27.0 and randf() < 0.6:
					main._burst(bx, y1 - 1.0, 2, DUST, 60)
					if stuck.size() < 60 and randf() < 0.3:
						stuck.append([bx + randf_range(-9.0, 9.0), y1 + 1.0, PI * 0.5 + randf_range(-0.25, 0.25), 0])
	for k: Dictionary in w.siege.kegs:
		if k.fuse >= 0:
			var near: float = 1.0 - k.fuse / float(Siege.FUSE)
			c.draw_set_transform(Vector2(k.x, k.y), 0.0, Vector2(1.0, 0.13))
			c.draw_circle(Vector2.ZERO, Siege.BLAST, Color(WARN, 0.07 + 0.1 * clampf(near, 0.0, 1.0)))
			c.draw_arc(Vector2.ZERO, Siege.BLAST, 0.0, TAU, 40, Color(WARN, 0.35 + 0.5 * clampf(near, 0.0, 1.0)), 4.0)
	for q: Array in blasts:
		var k: float = q[2] / 26.0
		c.draw_set_transform(Vector2(q[0], q[1]))
		for i in 16: # balls of fire that grow, darken and tear apart
			var a: float = i * 2.4 + q[0]
			var far: float = Siege.BLAST * (0.18 + 0.72 * absf(sin(i * 5.1 + 0.6))) * sqrt(k)
			var r: float = (9.0 + 13.0 * absf(sin(i * 3.3))) * (1.0 - k * k)
			c.draw_circle(Vector2(cos(a) * far, sin(a) * far * 0.62 - k * 16.0).round(), roundf(r), Color(1.0, 0.72 - 0.55 * k, 0.32 - 0.3 * k, 0.75 * (1.0 - k)) if i % 3 else Color(0.2, 0.15, 0.16, 0.55 * (1.0 - k)))
		if q[2] < 5:
			c.draw_circle(Vector2.ZERO, 34.0 - q[2] * 4.0, Color(1.0, 0.95, 0.75, 0.9 - q[2] * 0.15))
	for q: Array in waves:
		var k: float = q[2] / 34.0
		c.draw_set_transform(Vector2(q[0], q[1]), 0.0, Vector2(1.0, 0.3))
		c.draw_arc(Vector2.ZERO, 16.0 + 130.0 * k, 0.0, TAU, 40, Color(0.95, 0.6, 0.45, 0.42 * (1.0 - k)), 2.0)
	c.draw_set_transform(Vector2.ZERO)
	for e in w.enemies:
		if e.alive() and e.get("beat") is int and e.beat > 0: # the drum is in his legs
			var up: float = 3.0 * absf(sin(main.time * 0.18))
			for i in 2:
				c.draw_line(Vector2(e.x - 4.0, e.y - e.h - 9.0 - i * 4.0 - up), Vector2(e.x, e.y - e.h - 12.0 - i * 4.0 - up), Color(0.95, 0.42, 0.3, 0.8), 1.0)
				c.draw_line(Vector2(e.x + 4.0, e.y - e.h - 9.0 - i * 4.0 - up), Vector2(e.x, e.y - e.h - 12.0 - i * 4.0 - up), Color(0.95, 0.42, 0.3, 0.8), 1.0)
		if e.species == "captain" and not e.post.is_empty() and e.alive() and e.post.daze == 0: # what the head sees
			var from := Vector2(e.post.x + e.post.way * 8.0, e.y - 103.0)
			var fade: float = 0.5 + 0.5 * sin(main.time * 0.3) if e.post.t > e.LOOK - 40 else 1.0
			for i in 3:
				var far: float = 230.0 + i * 60.0
				c.draw_polygon([from, Vector2(from.x + e.post.way * far, e.y - 60.0 + i * 8.0), Vector2(from.x + e.post.way * far, e.y), Vector2(from.x + e.post.way * (24.0 - i * 6.0), e.y)], [Color(1.0, 0.62, 0.3, 0.11 * fade), Color(1.0, 0.5, 0.2, 0.0), Color(1.0, 0.5, 0.2, 0.02), Color(1.0, 0.55, 0.25, 0.05 * fade)])

## Bolts in the air. Returns false when it does not know them.
func shot(c: Node2D, s: Dictionary) -> bool:
	if s.kind != "bolt":
		return false
	c.draw_line(Vector2(s.x, s.y) - Vector2(s.vx, s.vy) * 0.07, Vector2(s.x, s.y), Color(0.9, 0.85, 0.8, 0.28), 1.0)
	c.draw_set_transform(Vector2(s.x, s.y), atan2(s.vy, s.vx))
	c.draw_texture_rect_region(things.diffuse_texture, Rect2(-32, -32, 64, 64), Rect2(3 * 64, 0, 64, 64), Color(0.95, 0.9, 0.88))
	if s.get("hot", false):
		main.particles.append([s.x, s.y, 0.0, randf_range(-0.4, 0.1), FLAME, 14, 0.0])
	return true

## Returns false for events that have nothing to do with this war.
func event(e: Dictionary) -> bool:
	match e.type:
		"shout", "growl_iron", "winch", "aim", "bow", "cackle", "fuse", "head_rolls", "head_turns", "head_wakes":
			Sound.at(e.type, e.x, e.y)
		"order":
			Sound.at("order", e.x, e.y)
			waves.append([e.x, e.y, 0])
		"wood":
			Sound.at("wood_hit", e.x, e.y)
			main._burst(e.x, e.y, 9, WOOD, 100)
		"drum":
			Sound.at("drum", e.x, e.y)
			waves.append([e.x, e.y + 20.0, 0])
			main.shake = maxf(main.shake, 1.2)
		"drum_breaks":
			Sound.at("drum_breaks", e.x, e.y)
			main._burst(e.x, e.y, 26, Color("8f2320"), 130)
			main._burst(e.x, e.y, 12, SNOW, 110)
		"volley":
			Sound.at("volley", e.x, e.y)
		"volley_falls":
			Sound.at("volley_falls", e.x, 250.0)
			main.shake = maxf(main.shake, 3.0)
		"bolt_sticks":
			Sound.at("bolt_sticks", e.x, e.y)
			main._burst(e.x, e.y, 5, WOOD, 70)
		"keg_hit":
			Sound.at("keg_hit", e.x, e.y)
			main._burst(e.x, e.y, 9, WOOD, 100)
		"keg_lands":
			Sound.at("keg_lands", e.x, e.y)
			main._burst(e.x, e.y, 7, DUST, 60)
		"boom":
			Sound.at("keg_boom", e.x, e.y)
			blasts.append([e.x, e.y, 0])
			main._burst(e.x, e.y, 50, FLAME, 330)
			main._burst(e.x, e.y, 26, Color("3a3238"), 230)
			main._burst(e.x, e.y, 18, WOOD, 290)
			main.rumble(1.0, 0.4)
			main.shake = maxf(main.shake, 10.0)
			main.flare = 2.4
		"bowl":
			Sound.at("bowl", e.x, e.y)
			main.shake = maxf(main.shake, 3.0)
		"head_bumps":
			Sound.at("head_bumps", e.x, e.y)
			main._burst(e.x, e.y, 10, DUST, 90)
			main.shake = maxf(main.shake, 3.0)
		"head_bites":
			Sound.at("head_bites", e.x, e.y)
		"head_struck":
			Sound.at("head_struck", e.x, e.y)
			main._burst(e.x, e.y, 26, Color("7a1c1a"), 170)
			main.shake = maxf(main.shake, 6.0)
			main.flare = 1.4
		"head_hits":
			Sound.at("head_hits", e.x, e.y)
			main._burst(e.x, e.y, 40, Color("7a1c1a"), 210)
			main._burst(e.x, e.y, 20, Color("e8c65a"), 190)
			main.shake = 10.0
			main.rumble(1.0, 0.4)
		"planted":
			Sound.at("planted", e.x, e.y)
			main._burst(e.x, e.y, 34, DUST, 170)
			main.shake = 9.0
			main.ui.toast("He sees only what the head sees", main.UI.DIM)
		_:
			return false
	return true
