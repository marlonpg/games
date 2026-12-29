extends RefCounted
## Draws the Hall of Mirrors (sim/glass.gd): mirrors that show the hero and let him out, splinters, flames of the
## Chamberlain, and everybody who looks like you (reflections, and the Faceless before it takes the face off).

const Glass := preload("res://sim/glass.gd")
const Doll := preload("res://view/doll.gd")
const Items := preload("res://sim/items.gd")
const Sound := preload("res://view/sound.gd")
const LAMPS := 5
const COLD := Color("a9d6e6")
const PALE := Color("eaf6f6")
const WARM := Color("f7a83c")
const CHINA := Color("d8d2cd")
const WAX := Color(1.0, 0.62, 0.3)
const MOON := Color(0.55, 0.8, 1.0)
const SWINGS := {"slash": 39, "rise": 51, "smash": 63, "heavy": 132}
const KICK := 180

var main
var behind: Node2D   # the mirrors, behind everybody
var front: Node2D    # splinters, and the other one of the Faceless
var lamps := []
var mirror: CanvasTexture
var things: CanvasTexture

func build(p_main) -> void:
	main = p_main
	lamps = []
	mirror = main.sheet("mirror")
	things = main.sheet("glass_things")
	if is_instance_valid(behind): # the old floor may draw once more before it is gone
		behind.draw.disconnect(_draw_behind)
	behind = Node2D.new()
	behind.draw.connect(_draw_behind)
	main.stage.add_child(behind)
	if is_instance_valid(front): # the old floor may draw once more before it is gone
		front.draw.disconnect(_draw_front)
	front = Node2D.new()
	front.z_index = 2
	front.draw.connect(_draw_front)
	main.stage.add_child(front)
	if main.world.level.id > 40:
		for i in LAMPS:
			lamps.append(main._light(MOON, 0.0, 150.0))

# --- who looks like the hero ------------------------------------------------------------------------------------------

func mimic(e) -> bool:
	return e.species == "reflection" or e.species == "faceless" and (e.phase == 1 or e.phase == 2 and e.state == "shed" and e.t < 52)

func doll() -> Doll:
	var d := Doll.new()
	d.dress(Items.look(main.service.gear, main.service.hero.cls))
	return d

## Which of the hero's drawings it shows.
func pose(e, walked: float) -> int:
	var time: int = main.time
	match e.state:
		"windup":
			var k: float = float(e.t) / e.windup
			if e.act == "kick": return KICK + mini(2, int(k * 3.0))
			return SWINGS[e.act] + mini(4, int(k * 5.0))
		"strike":
			if e.act == "kick": return KICK + 3 + e.t % 2
			return SWINGS[e.act] + (5 if e.t < 2 else 6)
		"recover":
			if e.act == "kick" and e.t < 12: return KICK + 5
			if SWINGS.has(e.act) and e.t < 24: return SWINGS[e.act] + 7 + mini(4, e.t / 5)
		"roll": return 29 + mini(9, e.t * 10 / e.ROLL)
		"guard": return 200 + e.t / 3 if e.t < 5 else 202 + (posmod(int(walked / 3.6), 8) if absf(e.vx) > 6.0 else 0)
		"drink": return 88 + mini(7, e.t * 8 / e.DRINK)
		"open", "held": return 217 + mini(2, e.t / 8)
		"hurt": return 75 + mini(2, e.t / 6)
		"dead", "fallen": return 78 + mini(9, e.t / 5)
		"shed": return 75 + e.t / 5 % 3
	if absf(e.vx) > 14.0 and e.grounded:
		return 8 + posmod(int(walked / 4.77), 12)
	return int((time + e.id * 7) / 9.0) % 8

## Colour and how much of it one can see.
func tone(e, s: Sprite2D) -> void:
	if e.species == "reflection":
		s.modulate = Color(0.85, 1.15, 1.5, 0.86) if e.flash <= 3 else Color(2.2, 2.6, 2.8)
		if e.state == "born":
			s.modulate.a = clampf(e.t / 24.0, 0.0, 0.86)
	elif e.species == "faceless":
		if mimic(e):
			s.modulate = Color(0.72, 0.88, 1.28) if e.flash <= 3 else Color(2.4, 2.4, 2.6)
			if e.state == "shed":
				s.position.x += sin(main.time * 2.3) * e.t * 0.05
				s.modulate = s.modulate.lerp(Color(2.0, 2.5, 3.0), e.t / 52.0)
		elif e.state == "enter":
			var k := clampf(1.0 - e.t / 26.0, 0.0, 1.0)
			s.modulate.a = k
			s.scale.x = e.facing * (0.25 + 0.75 * k)
		elif e.state == "windup" and e.act == "out":
			s.modulate.a = clampf(0.35 + e.t / 10.0, 0.0, 1.0)
		s.visible = e.state != "inside"
	elif e.species == "chamberlain" and e.state in ["fade", "emerge"]:
		var k := clampf(e.t / 22.0, 0.0, 1.0)
		s.modulate.a = 1.0 - k if e.state == "fade" else k
	elif e.species == "porcelain" and e.cracked and e.alive() and main.time % 9 == 0 and absf(e.vx) > 20.0:
		main.particles.append([e.x + randf_range(-5, 5), e.y - randf_range(14, 44), randf_range(-0.3, 0.3), 0.2, CHINA, randi_range(16, 34), 0.05])

# --- every tick -------------------------------------------------------------------------------------------------------

func _faceless():
	for e in main.world.enemies:
		if e.species == "faceless":
			return e
	return null

func step() -> void:
	behind.queue_redraw()
	front.queue_redraw()
	if lamps.is_empty():
		return
	var w = main.world
	var places := [] # x, y, energy, colour
	var boss = _faceless()
	for m: Dictionary in w.glass.mirrors:
		if m.broken:
			continue
		var moves: bool = m.stir > 0 or boss != null and boss.gate != null and boss.gate.id == m.id
		if moves:
			places.append([m.x, m.y - 44.0, 2.4, MOON])
			if randf() < 0.6:
				main.particles.append([m.x + randf_range(-14, 14), m.y - randf_range(8, 82), randf_range(-0.5, 0.5), randf_range(-0.4, 0.1), COLD, randi_range(14, 34), 0.0])
		elif absf(m.x - w.player.x) < 200.0:
			places.append([m.x, m.y - 50.0, 0.35, MOON])
	for e in w.enemies:
		if e.species == "chamberlain" and e.alive() and not e.state in ["fade", "emerge"]:
			var at: Vector2 = e.tip()
			places.append([at.x, at.y, 1.7 if e.state == "cast" else 1.0, WAX])
			if randf() < 0.1:
				main.particles.append([at.x + randf_range(-6, 6), at.y - 4.0, randf_range(-0.1, 0.1), randf_range(-0.7, -0.3), WARM, randi_range(12, 30), 0.0])
		elif e.species == "faceless" and e.alive() and e.phase > 1 and not e.state in ["inside", "shed"]:
			places.append([e.x + e.facing * 20.0, e.y - 100.0, 1.0, MOON])
	for s: Dictionary in w.shots:
		if s.kind == "flare":
			places.append([s.x, s.y, 1.5, WAX])
	var x: float = w.player.x
	places.sort_custom(func(a, b): return absf(a[0] - x) - a[2] * 30.0 < absf(b[0] - x) - b[2] * 30.0)
	for i in lamps.size():
		var l: PointLight2D = lamps[i]
		var strong: float = places[i][2] if i < places.size() else 0.0
		if strong > 0.0:
			l.position = Vector2(places[i][0], places[i][1])
			l.color = places[i][3]
		l.energy = lerpf(l.energy, strong * (1.0 + 0.08 * sin(main.time * 0.4 + i)), 0.35)

## A drawing of the hero inside the glass of a mirror. Only what fits in the frame.
func _in_glass(m: Dictionary, x: float, facing: float, color: Color) -> void:
	var local := [(m.x - 14.0 - x) * facing, (m.x + 14.0 - x) * facing]
	local.sort()
	var from := Vector2(local[0], -72.0) + Doll.FOOT
	var size := Vector2(28.0, 66.0)
	var area := Rect2(from, size).intersection(Rect2(Vector2.ZERO, Vector2(Doll.SIZE)))
	if area.size.x <= 0.0:
		return
	behind.draw_set_transform(Vector2(x, m.y - 7.0), 0.0, Vector2(facing, 1.0))
	behind.draw_texture_rect_region(main.hero.color_tex, Rect2(area.position - Doll.FOOT, area.size), area, color)
	behind.draw_set_transform(Vector2.ZERO)

func _draw_behind() -> void:
	var w = main.world
	var p = w.player
	var boss = _faceless()
	for m: Dictionary in w.glass.mirrors:
		var i := 2 if m.broken else (1 if m.crack > 0 else 0)
		behind.draw_texture_rect_region(mirror, Rect2(m.x - 32.0, m.y - 106.0, 64, 112), Rect2(i * 64, 0, 64, 112), Color(1.75, 1.7, 1.7))
		if m.broken:
			continue
		if boss != null and boss.gate != null and boss.gate.id == m.id: # it looks out
			var k := clampf(boss.t / float(boss.INSIDE), 0.0, 1.0)
			behind.draw_rect(Rect2(m.x - 14.0, m.y - 74.0, 28.0, 66.0), Color(0.5, 0.8, 1.0, 0.12 + 0.25 * k + 0.1 * sin(main.time * 0.7)))
			var up := 26.0 * k
			behind.draw_circle(Vector2(m.x, m.y - 30.0 - up), 9.0 + 2.0 * k, Color(0.05, 0.07, 0.11, 0.95))
			behind.draw_arc(Vector2(m.x, m.y - 30.0 - up), 9.0 + 2.0 * k, 0.0, TAU, 20, Color(0.85, 0.65, 0.3), 2.0)
			for s: float in [-1.0, 1.0]: # two hands of glass on the other side
				behind.draw_line(Vector2(m.x + s * 9.0, m.y - 12.0 - up), Vector2(m.x + s * 11.0, m.y - 30.0 - up * 1.2), Color(0.8, 0.95, 1.0), 2.0)
		elif m.stir > 0: # you, but it does not do what you do
			var k: float = 1.0 - m.stir / float(Glass.STIR)
			var way := 1.0 if p.x > m.x else -1.0
			_in_glass(m, m.x + sin(main.time * 0.9) * 2.0 * k, way, Color(0.7, 0.95, 1.3, 0.5 + 0.5 * k))
			behind.draw_rect(Rect2(m.x - 14.0, m.y - 74.0, 28.0, 66.0), Color(0.6, 0.85, 1.0, 0.06 + 0.16 * k * absf(sin(main.time * 0.35))))
		elif absf(p.y - m.y) < 40.0 and absf(p.x - m.x) < 90.0 and p.state != "dead":
			_in_glass(m, p.x, p.facing, Color(0.55, 0.68, 0.9, 0.62))
	behind.draw_set_transform(Vector2.ZERO)

func _draw_front() -> void:
	var w = main.world
	for s: Dictionary in w.glass.shards:
		var fade := 1.0 if s.left < 0 else clampf(s.left / 50.0, 0.0, 1.0)
		var n := maxi(1, int(s.w / 30.0))
		for i in n:
			var x: float = s.x + s.w * (i + 0.5) / n
			if absf(x - main.cam_x - 320.0) < 360.0:
				front.draw_texture_rect_region(things, Rect2(x - 32.0, s.y - 38.0, 64, 64), Rect2((5 + (int(s.x) + i) % 3) * 64, 0, 64, 64), Color(1.7, 1.75, 1.8, fade))
	var e = _faceless()
	if e and e.alive() and not e.copy.is_empty() and main.sprites.has(e.id):
		var s: Sprite2D = main.sprites[e.id]
		if not s is Doll:
			var k := clampf(e.copy.age / 40.0, 0.0, 1.0)
			main.bosses._ghost(front, "faceless", s.frame, Vector2(e.copy.x, e.y), e.copy.facing, Color(0.95, 1.35, 1.7, 0.8 * k) if e.copy.life > 1 else Color(1.5, 1.7, 1.9, 0.62 * k))

## On top, not touched by the dark: a little glitter, so that nobody can say he did not see the splinters.
func draw(c: Node2D) -> void:
	var w = main.world
	for s: Dictionary in w.glass.shards:
		var n := maxi(2, int(s.w / 14.0))
		for i in n:
			var x: float = s.x + s.w * (i + 0.5) / n
			var shine := maxf(0.0, sin(main.time * 0.07 + x * 0.61)) ** 6.0
			if shine > 0.1 and absf(x - main.cam_x - 320.0) < 340.0:
				c.draw_rect(Rect2(roundf(x), s.y - 3.0 - i % 3, 1.0, 1.0), Color(PALE, shine))
				if shine > 0.8:
					c.draw_rect(Rect2(roundf(x) - 1.0, s.y - 3.0 - i % 3, 3.0, 1.0), Color(PALE, 0.4))
	for m: Dictionary in w.glass.mirrors:
		if m.stir > 0 and not m.broken: # it can still be stopped
			var k: float = 1.0 - m.stir / float(Glass.STIR)
			c.draw_arc(Vector2(m.x, m.y - 46.0), 46.0 - 16.0 * k, 0.0, TAU, 40, Color(0.7, 0.92, 1.0, 0.15 + 0.4 * k), 1.0)

func shot(c: Node2D, s: Dictionary) -> bool:
	if s.kind == "flare":
		c.draw_set_transform(Vector2(s.x, s.y), atan2(s.vy, s.vx))
		c.draw_texture_rect_region(things.diffuse_texture, Rect2(-32, -40, 64, 64), Rect2(main.time / 4 % 4 * 64, 0, 64, 64))
		if main.time % 3 == 0:
			main.particles.append([s.x, s.y, randf_range(-0.2, 0.2), randf_range(-0.4, 0.0), WARM, 16, 0.0])
		return true
	if s.kind == "splinter":
		c.draw_line(Vector2(s.x, s.y) - Vector2(s.vx, s.vy) * 0.06, Vector2(s.x, s.y), Color(0.7, 0.9, 1.0, 0.3), 1.0)
		c.draw_set_transform(Vector2(s.x, s.y), atan2(s.vy, s.vx))
		c.draw_texture_rect_region(things.diffuse_texture, Rect2(-32, -40, 64, 64), Rect2(4 * 64, 0, 64, 64))
		return true
	return false

## Returns false for events that have nothing to do with glass.
func event(e: Dictionary) -> bool:
	match e.type:
		"tinkle", "steps", "plates", "whisper", "flare", "glass_arm", "fades":
			Sound.at(e.type, e.x, e.y)
			if e.type == "fades":
				main._burst(e.x, e.y, 22, COLD, 90)
		"splinters":
			Sound.at("splinters", e.x, e.y)
			main._burst(e.x, e.y, 14, COLD, 150)
		"splinter_breaks":
			Sound.at("tinkle", e.x, e.y, -4.0, 1.2)
			main._burst(e.x, e.y, 6, COLD, 90)
		"flare_out":
			Sound.at("flare_out", e.x, e.y)
			main._burst(e.x, e.y, 12, WARM, 100)
		"cracks":
			Sound.at("cracks", e.x, e.y)
			main._burst(e.x, e.y, 22, CHINA, 120)
		"plate_bends":
			Sound.at("plate_bends", e.x, e.y)
			main._burst(e.x, e.y, 18, PALE, 150)
			main.shake = maxf(main.shake, 4.0)
		"ring_back":
			Sound.at("ring_back", e.x, e.y)
			main._burst(e.x, e.y, 12, PALE, 130)
			main.numbers.append([e.x, e.y - 16.0, "Turned", main.UI.DIM, 34])
			main.rumble(0.4, 0.12)
		"player_cut":
			Sound.at("cut_foot", e.x, e.y)
			main._burst(e.x, e.y, 10, Color("8a1f22"), 80)
			main.numbers.append([e.x, e.y - 34.0, str(int(e.value)), main.UI.RED, 45])
			main.shake = maxf(main.shake, 2.0)
		"mirror_cracks":
			Sound.at("mirror_cracks", e.x, e.y)
			main._burst(e.x, e.y, 14, COLD, 110)
		"mirror_breaks", "shatters":
			Sound.at("mirror_breaks" if e.type == "mirror_breaks" else "shatters", e.x, e.y)
			for i in 3:
				main._burst(e.x + randf_range(-10, 10), e.y + (i - 1) * 22.0, 16, PALE if i == 1 else COLD, 190)
			main.shake = maxf(main.shake, 5.0)
			main.flare = maxf(main.flare, 1.3)
		"mirror_mends":
			Sound.at("mirror_mends", e.x, e.y)
			main._burst(e.x, e.y, 20, COLD, 60)
		"mirror_stirs":
			Sound.at("mirror_stirs", e.x, e.y)
		"steps_out":
			Sound.at("steps_out", e.x, e.y)
			main._burst(e.x, e.y, 26, COLD, 120)
		"copies":
			Sound.at("steps_out", e.x, e.y, 0.0, 0.8)
		"sheds":
			Sound.at("sheds", e.x, e.y)
			for i in 3:
				main._burst(e.x, e.y - 20.0 + i * 24.0, 24, [CHINA, PALE, COLD][i], 210)
			main.shake = 9.0
			main.flare = 2.0
			main.ui.toast("It goes in by one mirror and out by another", main.UI.DIM)
		"splits":
			Sound.at("splits", e.x, e.y)
			main._burst(e.x, e.y, 50, PALE, 230)
			main.shake = 9.0
			main.flare = 2.0
			main.ui.toast("You stand between it and itself", main.UI.DIM)
		"falls_out":
			Sound.at("falls_out", e.x, e.y)
			main._burst(e.x, e.y, 30, PALE, 170)
			main.shake = 8.0
			main.rumble(0.9, 0.3)
		_:
			return false
	return true
