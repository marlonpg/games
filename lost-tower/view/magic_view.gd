extends RefCounted
## Draws the magic of the hero and plays its sounds: bolts, fire, stones, ice, and the light around him.

const Text := preload("res://view/pixel_text.gd")
const Rules := preload("res://sim/rules.gd")
const Hero := preload("res://sim/hero.gd")
const Sound := preload("res://view/sound.gd")
const BOLT := preload("res://assets/sprites/spell_bolt.png")
const ORB := preload("res://assets/sprites/spell_orb.png")
const BURST := preload("res://assets/sprites/spell_burst.png")
const PILLAR := preload("res://assets/sprites/spell_pillar.png")
const STONES := preload("res://assets/sprites/spell_stones.png")
const FROST := preload("res://assets/sprites/spell_frost.png")
const LIGHT := [Color("ff9a3a"), Color("55e0b8"), Color("ff7a30"), Color("ffb040"), Color("9cc8ff"), Color("ff5a68"), Color("ff9430"), Color("9a78f0"), Color("ffb858"), Color("62e8b0")] # of each staff
const ICE := Color("a4d8e4")
const MANA := Color("5f8fd0")

var main
var bursts := []  # [x, y, look, size, age]
var rings := []   # [x, y, color, age, size]
var lamps := []   # lights that follow the spells
var levels := 0   # ticks since he grew

func build(p_main) -> void:
	main = p_main
	bursts.clear()
	rings.clear()
	lamps.clear()
	levels = 0
	for i in 4:
		lamps.append(main._light(Color.WHITE, 0.0, 170.0))

func color(look: int) -> Color:
	return LIGHT[clampi(look, 0, LIGHT.size() - 1)]

## Returns true when it was one of its own events.
func event(e: Dictionary) -> bool:
	var x: float = e.get("x", 0.0)
	var y: float = e.get("y", 0.0)
	match e.type:
		"cast_bolt", "cast_orb":
			Sound.at(e.type, x, y)
			main._burst(x, y, 6, color(_look()), 60)
			if e.type == "cast_orb":
				main.shake = maxf(main.shake, 2.0 + 2.0 * e.value)
				main.rumble(0.4, 0.1)
		"burst_bolt":
			Sound.at("burst_bolt", x, y)
			bursts.append([x, y, int(e.value), 0.42, 0])
			main._burst(x, y, 7, color(int(e.value)), 90)
		"burst_orb":
			Sound.at("burst_orb", x, y)
			bursts.append([x, y, int(e.value), 1.0, 0])
			main._burst(x, y, 26, color(int(e.value)), 170)
			main.shake = maxf(main.shake, 5.0)
			main.flare = maxf(main.flare, 1.0)
			main.rumble(0.5, 0.15)
		"pillar":
			Sound.at("pillar", x, y)
			main._burst(x, y - 6.0, 26, LIGHT[0], 170)
			main.shake = maxf(main.shake, 4.0)
		"blink_out", "blink_in":
			Sound.at(e.type, x, y)
			for i in 20:
				main.particles.append([x + randf_range(-9, 9), y + randf_range(-28, 24), randf_range(-0.6, 0.6), randf_range(-0.7, 0.2), Color("8c68a2") if i % 3 else Color("dcd4ff"), randi_range(14, 40), 0.0])
		"frost":
			Sound.at("frost", x, y)
			rings.append([x, y + 16.0, ICE, 0, 135.0])
			main.shake = maxf(main.shake, 4.0)
			for i in 40:
				var a := randf() * TAU
				main.particles.append([x + cos(a) * 14.0, y + sin(a) * 10.0, cos(a) * randf_range(1.0, 3.4), sin(a) * randf_range(0.5, 1.8), ICE if i % 3 else Color.WHITE, randi_range(18, 42), 0.02])
		"thaw":
			Sound.at("thaw", x, y)
			main._burst(x, y, 14, ICE, 90)
		"burial":
			Sound.at("burial", x, y)
			rings.append([x, y, Color("c4b291"), 0, 84.0])
			main.shake = maxf(main.shake, 9.0)
			main.rumble(1.0, 0.3)
			main._burst(x, y, 40, Color("6b6270"), 190)
		"no_mana":
			Sound.play("no_mana")
			main.ui.no_mana = 28
		"no_level":
			Sound.play("ui_no")
		_:
			if not e.type.begins_with("skill_"):
				return false
			var name: String = e.type.trim_prefix("skill_")
			main.ui.skill_used = [name, 24]
			if name in ["whirl", "wave", "iron", "barrier", "burial"]:
				Sound.at("skill_" + name, x, y)
			if name in ["iron", "barrier"]:
				rings.append([x, y - 26.0, ICE if name == "barrier" else Color("e8c65a"), -10, 46.0])
	return true

func _look() -> int:
	return Rules.WEAPONS[main.world.player.weapon.id].get("bolt", 0)

## He reached a new level: light falls on him.
func grow() -> void:
	levels = 1

func step() -> void:
	for q: Array in bursts: q[4] += 1
	bursts = bursts.filter(func(q): return q[4] < 24)
	for q: Array in rings: q[3] += 1
	rings = rings.filter(func(q): return q[3] < 26)
	var p = main.world.player
	if levels > 0:
		levels = levels + 1 if levels < 130 else 0
		if levels < 90 and levels % 2 == 0:
			main.particles.append([p.x + randf_range(-16, 16), p.y - randf_range(0, 12), 0.0, randf_range(-1.8, -0.7), Color("ffe6a0") if levels % 4 else Color("e8c65a"), randi_range(24, 60), 0.0])
	if p.iron > 0 and main.time % 5 == 0:
		main.particles.append([p.x + randf_range(-9, 9), p.y - randf_range(4, 50), 0.0, randf_range(-0.6, -0.2), Color("e8c65a"), randi_range(12, 26), 0.0])
	for s: Dictionary in main.world.spells:
		if s.kind in ["bolt", "orb"] and main.time % (3 if s.kind == "bolt" else 1) == 0:
			main.particles.append([s.x - s.vx * 0.03 + randf_range(-3, 3), s.y + randf_range(-3, 3), s.vx * 0.001, randf_range(-0.3, 0.1), color(s.look), randi_range(8, 24), 0.0])
		elif s.kind == "stones" and main.time % 2 == 0:
			main._burst(s.x, s.y, 2, Color("6b6270"), 90)
		elif s.kind == "pillar" and s.t > 10 and s.t < 32:
			main.particles.append([s.x + randf_range(-14, 14), s.y - randf_range(0, 90), randf_range(-0.3, 0.3), randf_range(-1.6, -0.6), LIGHT[0], randi_range(14, 40), 0.0])
	# lights
	var n := 0
	for s: Dictionary in main.world.spells:
		if n < lamps.size() and s.kind != "stones":
			lamps[n].position = Vector2(s.x, s.y - (40.0 if s.kind == "pillar" else 0.0))
			lamps[n].color = color(s.look)
			lamps[n].energy = {"bolt": 1.5, "orb": 2.6}.get(s.kind, 0.4 + 0.25 * s.t if s.t < 14 else maxf(0.0, 3.6 - (s.t - 26) * 0.25 if s.t > 26 else 3.6))
			n += 1
	for q: Array in bursts:
		if n < lamps.size() and q[3] > 0.6:
			lamps[n].position = Vector2(q[0], q[1])
			lamps[n].color = color(q[2])
			lamps[n].energy = 3.4 * (1.0 - q[4] / 24.0)
			n += 1
	if n < lamps.size() and levels > 0:
		lamps[n].position = Vector2(p.x, p.y - 40.0)
		lamps[n].color = Color("ffe0a0")
		lamps[n].energy = 3.0 * (1.0 - levels / 130.0)
		n += 1
	if n < lamps.size() and p.state == "attack" and p.act.get("spell", "") != "" and p.t <= p.act.windup: # it gathers at the head of the staff
		lamps[n].position = tip(p)
		lamps[n].color = color(_look())
		lamps[n].energy = 0.5 + 1.6 * p.t / maxf(1.0, p.act.windup) + 1.4 * minf(1.0, p.charge / 34.0)
		n += 1
	for i in range(n, lamps.size()):
		lamps[i].energy = move_toward(lamps[i].energy, 0.0, 0.3)

## About where the head of the staff is.
func tip(p) -> Vector2:
	if p.act.name == "orb":
		return Vector2(p.x + p.facing * 6.0, p.y - 92.0)
	return Vector2(p.x + p.facing * 0.0, p.y - 76.0)

## Behind the hero: rings on the floor.
func draw(c: CanvasItem, time: int) -> void:
	var p = main.world.player
	for s: Dictionary in main.world.spells:
		c.draw_set_transform(Vector2(s.x, s.y), 0.0, Vector2(s.way, 1.0))
		match s.kind:
			"bolt":
				c.draw_set_transform(Vector2(s.x, s.y), atan2(s.vy, s.vx))
				c.draw_texture_rect_region(BOLT, Rect2(-24, -10, 36, 20), Rect2(time / 3 % 6 * 36, s.look * 20, 36, 20))
			"orb":
				var k: float = 0.75 + 0.45 * s.full
				c.draw_set_transform(Vector2(s.x, s.y), atan2(s.vy, s.vx), Vector2(k, k))
				c.draw_texture_rect_region(ORB, Rect2(-26, -20, 48, 40), Rect2(time / 3 % 6 * 48, s.look * 40, 48, 40))
			"pillar":
				c.draw_texture_rect_region(PILLAR, Rect2(-36, -128, 72, 136), Rect2(clampi(s.t / 4 if s.t < 12 else 3 + (s.t - 12) / 3, 0, 11) * 72, 0, 72, 136))
			"stones":
				c.draw_texture_rect_region(STONES, Rect2(-36, -46, 72, 52), Rect2(time / 3 % 8 * 72, 0, 72, 52), Color(1.5, 1.45, 1.6, minf(1.0, s.life / 8.0)))
	for q: Array in bursts:
		c.draw_set_transform(Vector2(q[0], q[1]), 0.0, Vector2(q[3], q[3]))
		c.draw_texture_rect_region(BURST, Rect2(-48, -48, 96, 96), Rect2(q[4] / 3 * 96, q[2] * 96, 96, 96))
	for q: Array in rings:
		if q[3] >= 0:
			var k: float = 1.0 - pow(1.0 - q[3] / 26.0, 2.0)
			c.draw_set_transform(Vector2(q[0], q[1]), 0.0, Vector2(1.0, 0.34))
			for i in 3:
				c.draw_arc(Vector2.ZERO, maxf(1.0, q[4] * k - i * 5.0), 0.0, TAU, 44, Color(q[2], (1.0 - k) * (0.9 - i * 0.28)), 4.0 - i)
	for e in main.world.enemies:
		if e.frozen > 0:
			var f := mini(5, (120 - e.frozen) / 2)
			var wide: float = maxf(1.0, (e.w + 14.0) / 40.0)
			c.draw_set_transform(Vector2(e.x, e.y), 0.0, Vector2(wide, maxf(0.7, e.h / 46.0)))
			c.draw_texture_rect_region(FROST, Rect2(-24, -50, 48, 56), Rect2(f * 48, 0, 48, 56), Color(1, 1, 1, 0.85 if e.frozen > 14 else 0.85 * e.frozen / 14.0))
	if p.barrier > 0:
		var a := minf(1.0, p.barrier / 40.0) * (0.62 + 0.14 * sin(time * 0.12))
		c.draw_set_transform(Vector2(p.x, p.y - 29.0), 0.0, Vector2(0.72, 1.0))
		c.draw_circle(Vector2.ZERO, 39.0, Color(MANA, 0.10 * a))
		for i in 7: # slow patches of light run around it
			c.draw_arc(Vector2.ZERO, 39.0, time * 0.022 + i * TAU / 7.0, time * 0.022 + i * TAU / 7.0 + 0.55, 8, Color(ICE, a), 2.0)
		c.draw_arc(Vector2.ZERO, 37.0, 0.0, TAU, 48, Color(MANA, 0.5 * a), 1.0)
	c.draw_set_transform(Vector2.ZERO)
	if levels > 0 and levels < 70: # a pillar of pale light
		var a := (1.0 - levels / 70.0)
		for i in 6:
			c.draw_rect(Rect2(p.x - 20.0 + i * 3.0, p.y - 190.0, 40.0 - i * 6.0, 190.0), Color(1.0, 0.86, 0.5, 0.075 * a))
	if p.state == "attack" and p.act.get("spell", "") != "" and p.t <= p.act.windup:
		var at := tip(p)
		var full := minf(1.0, p.charge / 34.0)
		for i in 1 + int(full * 3.0):
			var a := time * 0.2 + i * TAU / 4.0
			main.particles.append([at.x + cos(a) * (14.0 - full * 4.0), at.y + sin(a) * (14.0 - full * 4.0), -cos(a) * 0.7, -sin(a) * 0.7, color(_look()), 14, 0.0])
