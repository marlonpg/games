extends RefCounted
## Draws grease, fire, breathing ovens and the meat rail of the Bone Kitchens (sim/heat.gd), and what their cooks throw.

const Levels := preload("res://sim/level_data.gd")
const Rules := preload("res://sim/rules.gd")
const Heat := preload("res://sim/heat.gd")
const Sound := preload("res://view/sound.gd")
const LAMPS := 6      # fires are many, lights are not
const RAIL := 124.0
const FLAME := Color("f7a83c")
const THROWN := {"knife": 3, "hook": 4, "pot": 5, "tallow": 6, "ember": 7}

var main
var under: Node2D     # grease and meat, lit like everything else
var lamps := []
var things: CanvasTexture
var grease: CanvasTexture
var flames: Texture2D

func build(p_main) -> void:
	main = p_main
	lamps = []
	things = main.sheet("heat_things")
	grease = main.sheet("grease")
	flames = load("res://assets/sprites/flames.png")
	if is_instance_valid(under): # the old floor may draw once more before it is gone
		under.draw.disconnect(_draw_under)
	under = Node2D.new()
	under.z_index = 3
	under.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	under.draw.connect(_draw_under)
	main.stage.add_child(under)
	if main.world.level.id > 20:
		for i in LAMPS:
			lamps.append(main._light(Color(1.0, 0.5, 0.2), 0.0, 190.0))

## Every burning stretch of floor as [from, to, y, height].
func _fires() -> Array:
	var h = main.world.heat
	var list := []
	for f: Dictionary in h.fires:
		list.append([f.x, f.x + f.w, f.y, minf(1.0, f.left / 20.0)])
	for g: Dictionary in h.grease:
		if g.lit > 0:
			var b: Vector2 = h.burning(g)
			list.append([b.x, b.y, g.y, clampf((Heat.LONG + g.w / Heat.SPREAD - g.lit) / 24.0, 0.15, 1.0)])
	return list

func step() -> void:
	if lamps.is_empty():
		return
	under.queue_redraw()
	var w = main.world
	var places := []  # [x, y, strength]
	for f: Array in _fires():
		var n := maxi(1, int((f[1] - f[0]) / 110.0))
		for i in n:
			places.append([lerpf(f[0], f[1], (i + 0.5) / n), f[2] - 22.0, 2.2 * f[3]])
		if randf() < (f[1] - f[0]) / 260.0:
			main.particles.append([randf_range(f[0], f[1]), f[2] - 10.0, randf_range(-0.3, 0.3), randf_range(-1.4, -0.5), FLAME, randi_range(16, 44), -0.004])
	for o: Dictionary in w.heat.ovens:
		var at: int = w.heat.breath(w, o)
		if at >= 0:
			places.append([o.x + o.w * 0.5, o.y - 34.0, at / float(Heat.GLOW) * 1.6 if at < Heat.GLOW else 3.0])
			if at < Heat.GLOW and randf() < 0.4:
				main.particles.append([randf_range(o.x, o.x + o.w), o.y - 4.0, 0.0, randf_range(-0.8, -0.2), Color("e8782a"), randi_range(12, 30), -0.002])
	for x: float in w.level.decor.get("bigpot", []): # the fire under the cauldron never goes out
		if not w.cleared:
			places.append([x, 286.0, 1.7])
	for e in w.enemies:
		if e.species == "tallow" and (e.lit or e.kindle > 0) and (e.alive() or e.t < 60):
			var top: Vector2 = wick(e)
			places.append([top.x, top.y, 1.9 if e.lit else 0.7])
			if randf() < (0.5 if e.lit else 0.25):
				main.particles.append([top.x + randf_range(-2, 2), top.y - 4.0, randf_range(-0.1, 0.1), randf_range(-0.9, -0.3), FLAME if e.lit else Color("6b6270"), randi_range(10, 28), -0.003])
	for s: Dictionary in w.shots:
		if s.kind == "ember":
			places.append([s.x, s.y, 0.9])
			main.particles.append([s.x, s.y, 0.0, 0.1, FLAME, 12, 0.02])
	var x: float = w.player.x
	places.sort_custom(func(a, b): return absf(a[0] - x) < absf(b[0] - x))
	for i in lamps.size():
		var l: PointLight2D = lamps[i]
		var strong: float = places[i][2] if i < places.size() else 0.0
		if strong > 0.0:
			l.position = Vector2(places[i][0], places[i][1])
		l.energy = lerpf(l.energy, strong * (1.0 + 0.12 * sin(main.time * 0.5 + i)), 0.25)

func wick(e) -> Vector2:
	var tilt := 0.0
	if e.state == "strike" or e.state == "spit":
		tilt = 14.0
	return Vector2(e.x + e.facing * (e.h * 0.13 + tilt), e.y - e.h * (1.1 if tilt == 0.0 else 0.95) + (e.h * 0.9 * minf(1.0, e.t / 24.0) if not e.alive() else 0.0))

func _draw_under() -> void:
	var w = main.world
	for g: Dictionary in w.heat.grease:
		if g.dry > 0:
			if g.dry < 90: # it runs back out of the stones
				under.draw_texture_rect_region(grease, Rect2(g.x, g.y - 1.0, g.w, 12), Rect2(g.x, 0, g.w, 12), Color(1, 1, 1, 1.0 - g.dry / 90.0))
			continue
		var k: float = 1.0 if g.left < 0 else clampf(g.left / 60.0, 0.0, 1.0)
		under.draw_texture_rect_region(grease, Rect2(g.x, g.y - 1.0, g.w, 12), Rect2(g.x, 0, g.w, 12), Color(1.25, 1.2, 1.1, k) if g.lit < 0 else Color(0.5, 0.35, 0.3))
	for r: Dictionary in w.heat.rails:
		var i := 0
		for x: float in w.heat.meat(r):
			var near := minf(x - r.from, r.to - x)
			var sway: float = sin(main.time * 0.05 + i * 2.0) * (2.0 if w.heat.stop == 0 else 5.0 * w.heat.stop / 150.0)
			var fade := clampf(near / 22.0, 0.0, 1.0)
			under.draw_line(Vector2(x, RAIL), Vector2(x + sway * 0.6, r.y - 56.0), Color(0.42, 0.42, 0.47, fade), 2.0)
			under.draw_texture_rect_region(things, Rect2(x - 32.0 + sway, r.y - 62.0, 64, 72), Rect2(i % 3 * 64, 0, 64, 72), Color(1.35, 1.3, 1.3, fade))
			i += 1

func _flame(c: Node2D, x: float, y: float, size: float, seed_at: int) -> void:
	var f := (int(main.time / 4.0) + seed_at * 3) % 8
	c.draw_texture_rect_region(flames, Rect2(x - 16.0 * size, y - 52.0 * size, 32.0 * size, 56.0 * size), Rect2(f * 32, 0, 32, 56))

## On top of everything, not touched by the dark.
func draw(c: Node2D) -> void:
	if lamps.is_empty():
		return
	c.draw_set_transform(Vector2.ZERO)
	var w = main.world
	for f: Array in _fires():
		var x: float = ceilf(f[0] / 13.0) * 13.0
		if f[1] - f[0] < 20.0:
			_flame(c, (f[0] + f[1]) * 0.5, f[2], 0.5 * f[3], 0)
		while x < f[1]:
			var i := int(x / 13.0)
			_flame(c, x, f[2], (0.55 + 0.3 * absf(sin(i * 2.3))) * f[3], i)
			x += 13.0
	for o: Dictionary in w.heat.ovens:
		var at: int = w.heat.breath(w, o)
		if at < 0:
			continue
		if at < Heat.GLOW: # the warning lies on the floor where the fire will be
			c.draw_rect(Rect2(o.x, o.y - 1.0, o.w, 2.0), Color(1.0, 0.32, 0.12, at / float(Heat.GLOW)))
			c.draw_rect(Rect2(o.x + 2.0, o.y - 32.0, o.w - 4.0, 30.0), Color(1.0, 0.3, 0.08, 0.3 * at / Heat.GLOW))
		else:
			var k := minf(1.0, minf((at - Heat.GLOW + 3) / 8.0, (Heat.GLOW + Heat.TONGUE - at) / 10.0))
			for i in int(o.w / 10.0) + 1:
				_flame(c, o.x + i * 10.0, o.y, (0.9 + 0.25 * absf(sin(i * 1.9))) * k, i)
	for e in w.enemies:
		if e.species == "tallow" and e.lit and (e.alive() or e.t < 42):
			var top := wick(e)
			_flame(c, top.x, top.y + 3.0, 0.55 if e.role != "elite" else 0.8, e.id)

## Things in the air. Returns false when it does not know them.
func thrown(c: Node2D, s: Dictionary) -> bool:
	if not THROWN.has(s.kind):
		return false
	var turn := atan2(s.vy, s.vx)
	if s.kind == "knife": turn = main.time * 0.5 * signf(s.vx) if s.life < 94 else turn
	elif s.kind == "pot": turn = main.time * 0.12
	elif s.kind == "hook":
		var from := Vector2(s.by.x + s.by.facing * 14.0, s.by.y - s.by.h * 0.68)
		var to := Vector2(s.x, s.y)
		c.draw_set_transform(Vector2.ZERO)
		var n := int(from.distance_to(to) / 5.0)
		for i in n:
			var p := from.lerp(to, i / float(n)) + Vector2(0, sin(i / float(n) * PI) * 5.0)
			c.draw_rect(Rect2(p.x - 1.5, p.y - 1.0, 3.0, 2.0) if i % 2 == 0 else Rect2(p.x - 1.0, p.y - 1.5, 2.0, 3.0), Color("6d7178"))
	c.draw_set_transform(Vector2(s.x, s.y), turn, Vector2(1.0, 1.0 if s.vx > 0.0 or s.kind != "hook" else -1.0))
	c.draw_texture_rect_region(things.diffuse_texture, Rect2(-32, -36, 64, 72), Rect2(THROWN[s.kind] * 64, 0, 64, 72), Color(0.86, 0.8, 0.76) if s.kind != "ember" else Color.WHITE)
	return true

## Returns false for events that have nothing to do with the kitchens.
func event(e: Dictionary) -> bool:
	match e.type:
		"snicker", "grunt", "growl", "slurp", "cough", "hum", "knife", "hook", "coal", "chew", "kindle", "scrape":
			Sound.at(e.type, e.x, e.y)
			if e.type == "chew":
				main._burst(e.x, e.y, 10, Color("8a2a2a"), 70)
		"chop":
			Sound.at("chop", e.x, e.y)
			main._burst(e.x, e.y, 12, Color("9a8a7a"), 110)
			main.shake = maxf(main.shake, 4.0)
		"clink":
			Sound.at("clink", e.x, e.y)
			main._burst(e.x, e.y, 5, Color("e8c65a"), 70)
		"blot":
			Sound.at("splat", e.x, e.y)
			main._burst(e.x, e.y, 12, Color("d3ac5c"), 80)
		"spark":
			main._burst(e.x, e.y, 9, FLAME, 80)
		"glow_red":
			Sound.at("glow_red", e.x, e.y, -4.0)
		"tongue", "lit", "ignite":
			Sound.at("whoosh_fire", e.x, e.y, 0.0 if e.type == "tongue" else 2.0, 1.0 if e.type != "ignite" else 1.2)
			main._burst(e.x, e.y, 12, FLAME, 110)
		"burst":
			Sound.at("burst", e.x, e.y)
			main._burst(e.x, e.y - 30.0, 44, FLAME, 230)
			main._burst(e.x, e.y - 30.0, 26, Color("d3ac5c"), 170)
			main.shake = maxf(main.shake, 7.0)
			main.flare = 2.0
		"singe":
			main._burst(e.x, e.y, 4, FLAME, 50)
			main.numbers.append([e.x, e.y - 14, str(int(maxf(1.0, e.value))), FLAME, 32])
		"player_burn":
			Sound.at("sizzle", e.x, e.y)
			main.rumble(0.4, 0.12)
			main.numbers.append([e.x, e.y - 24, str(int(e.value)), Color("ff8a3c"), 45])
			main._burst(e.x, e.y + 14.0, 8, FLAME, 80)
			main.shake = maxf(main.shake, 2.5)
		"meat":
			Sound.at("meat", e.x, e.y)
			main._burst(e.x, e.y, 14, Color("7a1c1a"), 110)
			main.shake = maxf(main.shake, 3.0)
		"pour":
			Sound.play("pour_fat")
			main._burst(e.x, e.y - 10.0, 60, Color("d3ac5c"), 260)
			main.shake = 9.0
			main.ui.toast("Boiling fat runs over the floor!", main.UI.DIM)
		"ladle":
			Sound.at("ladle", e.x, e.y)
			main.shake = maxf(main.shake, 3.0)
		"snatch":
			Sound.at("snicker", e.x, e.y, 2.0, 1.3)
			main.ui.toast("She eats. Hit her hard!", main.UI.RED)
		"fed":
			Sound.play("fed")
			main.numbers.append([e.x, e.y - 20, "+%d" % int(e.value), Color("7fc25a"), 80, 2])
		_:
			return false
	return true
