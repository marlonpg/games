extends RefCounted
## Draws the court of the dead (sim/court.gd) and the Death King (sim/king_sim.gd): green ghosts and the lights they leave,
## the thrones and the way to the old rooms and back, the King's lantern, his graves, his stones, and the end.

const Levels := preload("res://sim/level_data.gd")
const Court := preload("res://sim/court.gd")
const World := preload("res://sim/world_sim.gd")
const Terrain := preload("res://sim/terrain.gd")
const Rules := preload("res://sim/rules.gd")
const Sound := preload("res://view/sound.gd")
const Text := preload("res://view/pixel_text.gd")
const SPIRIT := preload("res://view/ghost.gdshader")
const SOUL := preload("res://assets/sprites/soul.png")
const G := Levels.GROUND
const GREEN := Color("4fe88a")
const PALE := Color("c4ffd8")
const DEAD := Color(0.45, 1.5, 0.85)   # the ones he calls
const EARTH := Color("5a3d29")
const FLAME_C := Color("ffab52")
const STUFF := 96.0
const FEET := Vector2(48, 88)
const LAMPS := 6
const FLAME := preload("res://assets/sprites/king_flame.png")
const PILLAR := preload("res://assets/sprites/king_pillar.png")
const RIFT := preload("res://assets/sprites/king_rift.png")
const SHADE := preload("res://assets/sprites/king_shade.png")
const REACH := 46.0

var main
var behind: Node2D
var front: Node2D
var lamps := []
var kings_light: PointLight2D
var seat: Sprite2D
var seat_light: PointLight2D
var flood := 0          # the green light after he has touched it
var way := 0            # 1: into the old room, -1: back
var hall = null         # the World with the throne, while he is in the old room
var hall_loot := []
var hall_door := false
var broken := []        # tombs that came down: x, age
var bursts := []        # rings of green: x, y, age, how big
var told := false
var burns := 0.0        # floor 100: 0 = night, 1 = the black moon and the storm of fire
var skies := []         # the burning sky, the sea of clouds
var moon: PointLight2D
var risen := {}         # ghosts that stand up again: id, when

func build(p_main) -> void:
	main = p_main
	lamps = []
	broken = []
	bursts = []
	risen = {}
	seat = null
	seat_light = null
	kings_light = null
	var l: Dictionary = main.world.level
	if hall != null and main.world != hall and not l.has("of"): # he died there, or left
		hall = null
	if is_instance_valid(behind):
		behind.draw.disconnect(_draw_behind)
		front.draw.disconnect(_draw_front)
	behind = Node2D.new()
	behind.z_index = 1
	behind.draw.connect(_draw_behind)
	main.stage.add_child(behind)
	front = Node2D.new()
	front.z_index = 2
	front.material = main.glow
	front.draw.connect(_draw_front)
	main.stage.add_child(front)
	if l.has("ghost"):
		for i in LAMPS:
			lamps.append(main._light(Color(0.18, 1.0, 0.42), 0.0, 170.0))
	if l.has("throne_x"):
		var k: int = l.id - 91
		seat = main._sprite(main.lit("thrones"), 3, 3, k, l.throne_x, 88, 176)
		seat.modulate = Color(1.25, 1.25, 1.22)
		seat_light = main._light(GREEN, 0.0, 240.0)
		seat_light.position = Vector2(l.throne_x, G - 80.0)
	if l.has("graves"):
		kings_light = main._light(Color(1.0, 0.62, 0.28), 0.0, 330.0)
		moon = main._light(Color(0.72, 0.62, 0.80), 0.55, 900.0)
		moon.position = Vector2(l.width * 0.5, 40.0)

## Floor 100 is the roof of the tower: two skies, one over the other, and clouds far below.
func sky() -> void:
	burns = 0.0
	main.sheet("king_again") # ready before he needs it: the game must not stop when he gets up
	main._layer("floor100_sky", 0.06, Color.WHITE)
	main._layer("floor100_burning", 0.06, Color(1, 1, 1, 0))
	skies = [main.layers[-1][0]]
	main._layer("floor100_clouds", 0.16, Color.WHITE)
	skies.append(main.layers[-1][0])

## He has put his crown on.
func _burning() -> void:
	var k = _king()
	var goal := 1.0 if k != null and k.phase == 4 and (k.alive() or k.t < 240) or k != null and k.state == "rises" else 0.0
	burns = move_toward(burns, goal, 0.012)
	skies[0].modulate = Color(1, 1, 1, burns) * (1.0 + 0.10 * sin(main.time * 0.021) * burns)
	skies[0].modulate.a = burns
	skies[1].modulate = Color.WHITE.lerp(Color(1.5, 0.72, 0.52), burns)
	moon.color = Color(0.72, 0.62, 0.80).lerp(Color(1.0, 0.42, 0.20), burns)
	moon.energy = 0.55 + 0.45 * burns + 0.12 * burns * sin(main.time * 0.05)
	if burns > 0.1 and randf() < burns * 0.8: # ash and sparks in the wind
		main.particles.append([main.cam_x + randf() * 680.0, G - randf_range(0, 290), randf_range(-1.5, -0.5), randf_range(-0.7, 0.15), FLAME_C if randf() < 0.6 else Color("6b5a58"), randi_range(40, 110), 0.0])
	if burns > 0.5 and main.time % 230 == 0 and randf() < 0.6:
		main.flash = maxf(main.flash, 0.5)

func ghosts() -> bool:
	return main.world.level.has("ghost")

## The floor of the tower that this is, also in the old rooms.
func floor_id() -> int:
	return main.world.level.get("of", main.world.level.id)

func _far(x: float, room := 460.0) -> bool:
	return absf(x - main.cam_x - 320.0) > room

# --- the throne ----------------------------------------------------------------------

## What he can do here: [words, call], or nothing.
func near(x: float) -> Array:
	var l: Dictionary = main.world.level
	if l.has("of"):
		if main.door_open and absf(x - l.door_x) < 28.0:
			return ["[E] Back to the throne", leave]
		if x < 68.0:
			return ["[E] Back to the throne", leave]
		if absf(x - l.door_x) < 28.0:
			return ["Locked while the ghost sits here", main._locked]
		return []
	if l.has("throne_x"):
		if absf(x - l.throne_x) < REACH and not main.service.throne:
			if main.service.chest in ["elite", "elite_fight"]:
				return ["Not while the Elite lives", main._locked]
			return ["[E] Touch the throne", touch]
		if absf(x - l.door_x) < 28.0 and not main.door_open and not main.service.throne:
			return ["Locked. The throne keeps this door", main._locked]
	if l.has("graves") and main.door_open and absf(x - l.door_x) < 28.0:
		return ["[E] Go through", end]
	return []

func touch() -> void:
	flood = 1
	way = 1
	Sound.play("throne")
	main.rumble(0.8, 0.8)
	_ring(main.world.level.throne_x, G - 70.0, 1.6)

func leave() -> void:
	flood = 1
	way = -1
	Sound.play("throne")

## The picture is all green: now the other room is there.
func _change() -> void:
	var p = main.world.player
	var has := {"hp": p.hp, "mana": p.mana, "flasks": p.flasks}
	if way > 0:
		hall = main.world
		hall_loot = main.loot.list
		hall_door = main.door_open
		var id: int = hall.level.id
		var room := World.new()
		room.setup(Levels.arena(id), main.service.rng.randi(), main.service.weapon(), p.flasks, main.service.stats())
		room.command("carry", has)
		main.world = room
		main.door_open = false
		_arrive()
		main.ui.big(_name(Court.FLOORS[id].boss), "It has been waiting for the one who buried it", 130, main.UI.BONE)
	else:
		var left: Array = main.loot.list
		main.world = hall
		hall = null
		main.world.command("weapon", main.service.weapon())
		main.world.command("gear", main.service.stats())
		main.world.command("carry", has)
		main.world.player.vx = 0.0
		main.door_open = main.service.throne or hall_door
		_arrive()
		for q: Dictionary in left: # what he did not pick up came with him
			q.x = main.world.level.throne_x + randf_range(-70.0, 70.0)
			q.y = G - 40.0
			q.vx = 0.0
			q.vy = 0.1
		main.loot.list = hall_loot + left
		hall_loot = []

func _name(boss: String) -> String:
	return Rules.SPECIES.get(boss, boss.capitalize())

func _arrive() -> void:
	main.ui.world = main.world
	main.ui.boss = null
	main.ui.trail = 0.0
	main.ui.life_before = 0.0
	main.particles.clear()
	main.numbers.clear()
	main.coins.clear()
	main.nudge = 0
	main.was_state = ""
	main._build(main.world.level)

# --- every tick ----------------------------------------------------------------------

func _ring(x: float, y: float, size := 1.0) -> void:
	bursts.append([x, y, 0, size])

func step() -> void:
	behind.queue_redraw()
	front.queue_redraw()
	for q: Array in bursts:
		q[2] += 1
	bursts = bursts.filter(func(q): return q[2] < 40)
	for q: Array in broken:
		q[1] += 1
	broken = broken.filter(func(q): return q[1] < 200)
	var w = main.world
	if flood > 0:
		flood += 1
		if flood == 40:
			_change()
			w = main.world
		if flood > 84:
			flood = 0
	if ghosts():
		_glow(w)
	if seat != null:
		var free: bool = main.service.throne
		var close := clampf(1.0 - absf(w.player.x - w.level.throne_x) / 260.0, 0.0, 1.0)
		seat_light.energy = lerpf(seat_light.energy, 0.0 if free else 0.7 + 1.3 * close + 0.25 * sin(main.time * 0.05), 0.06)
		if not free and main.time % (3 if close > 0.6 else 7) == 0 and not _far(w.level.throne_x):
			main.particles.append([w.level.throne_x + randf_range(-46, 46), G - randf_range(0, 60), randf_range(-0.08, 0.08), randf_range(-0.8, -0.2), GREEN, randi_range(30, 70), 0.0])
	if kings_light != null:
		_burning()
		var on := false
		for e in w.enemies:
			if e.species == "king":
				var at: Vector2 = main.bosses.lamp(e, main._enemy_frame(e))
				kings_light.position = Vector2(e.x, e.y) + at
				on = not e.below() and e.alive()
				kings_light.color = Color(1.0, 0.62, 0.28) if e.phase < 4 else Color(1.0, 0.45, 0.16)
				if e.phase == 4 and on: # the fire is in the blade, not in the helmet
					kings_light.position = Vector2(e.x + e.facing * 90.0, e.y - 110.0)
		kings_light.energy = lerpf(kings_light.energy, 1.5 + 0.15 * sin(main.time * 0.17) if on else 0.0, 0.1)

## Six lights for the nearest of them.
func _glow(w) -> void:
	var all := []
	for e in w.enemies:
		if e.alive() and not e.state in ["gone", "buried"] and not _far(e.x, 420.0):
			all.append([absf(e.x - w.player.x), e.x, e.y - e.h * 0.55, 1.15 if e.role == "normal" else 2.2, 1.0 if e.role == "normal" else 2.0])
			if randf() < 0.07:
				main.particles.append([e.x + randf_range(-e.w, e.w) * 0.6, e.y - randf_range(2, e.h), randf_range(-0.1, 0.1), randf_range(-0.6, -0.15), GREEN, randi_range(16, 44), 0.0])
	for s: Dictionary in w.souls:
		all.append([absf(s.x - w.player.x) * 0.6, s.x, s.y, 1.2, 0.9])
	all.sort_custom(func(a, b): return a[0] < b[0])
	for i in lamps.size():
		var l: PointLight2D = lamps[i]
		if i < all.size():
			if l.position.distance_squared_to(Vector2(all[i][1], all[i][2])) > 3600.0:
				l.energy = 0.0
			l.position = Vector2(all[i][1], all[i][2])
			l.texture_scale = 150.0 / 128.0 * all[i][4]
		l.energy = lerpf(l.energy, all[i][3] * (1.0 + 0.12 * sin(main.time * 0.09 + i)) if i < all.size() else 0.0, 0.12)

## A ghost is light. Called last, after every other colour.
func tone(e, s: Node2D) -> void:
	if e.species == "king":
		s.modulate = Color(2.4, 2.2, 2.1) if e.flash > 3 else (Color(1.16, 1.1, 1.12) if e.phase == 4 else Color(1.3, 1.24, 1.26))
		s.visible = not (e.state == "sink" and e.t > e.SINKS and e.t < e.BURSTS)
		if not e.alive():
			s.modulate.a = clampf((420 - e.t) / 60.0, 0.0, 1.0)
		return
	if not e.ghost:
		return
	var gone := 0.0
	if not e.alive():
		gone = clampf((e.t - 10) / (34.0 if e.role != "boss" else 90.0), 0.0, 1.0)
	elif risen.has(e.id): # it stands up again
		gone = clampf(1.0 - (main.time - risen[e.id]) / 34.0, 0.0, 1.0)
	var hit := Color(1.9, 1.7, 1.8) if e.flash > 3 else (Color(0.8, 1.3, 2.0) if e.frozen > 0 else (Color(1.25, 1.12, 0.8) if e.role in ["elite", "robber"] else Color.WHITE))
	if not s is Sprite2D: # it wears your face
		s.modulate = Color(0.35, 1.7, 1.1, 0.7 * (1.0 - gone)) * hit
		return
	if s.material == null or not s.material is ShaderMaterial:
		s.material = ShaderMaterial.new()
		s.material.shader = SPIRIT
		s.material.set_shader_parameter("seed", fposmod(e.id * 1.7, 20.0))
	var m: ShaderMaterial = s.material
	m.set_shader_parameter("now", float(main.time))
	m.set_shader_parameter("rows", float(s.vframes))
	m.set_shader_parameter("cols", float(s.hframes))
	m.set_shader_parameter("foot", -s.offset.y / (s.texture.get_height() / float(s.vframes)))
	m.set_shader_parameter("strong", 1.14 if e.role == "normal" else 1.18)
	m.set_shader_parameter("gone", gone)
	m.set_shader_parameter("tint", hit)
	s.modulate = Color.WHITE

# --- drawing -------------------------------------------------------------------------

func _stuff(on: CanvasItem, i: int, x: float, y: float, c := Color(1.4, 1.36, 1.36), facing := 1, turn := 0.0, size := 1.0) -> void:
	on.draw_set_transform(Vector2(roundf(x), roundf(y)), turn, Vector2(facing * size, size))
	on.draw_texture_rect_region(main.sheet("court_stuff"), Rect2(-FEET, Vector2(STUFF, STUFF)), Rect2(i % 4 * STUFF, i / 4 * STUFF, STUFF, STUFF), c)
	on.draw_set_transform(Vector2.ZERO)

func _king():
	for e in main.world.enemies:
		if e.species == "king":
			return e
	return null

func _draw_behind() -> void:
	var w = main.world
	for m: Dictionary in w.terrain.movers:
		if m.kind == "lantern" and not _far(m.x):
			behind.draw_line(Vector2(m.x, m.y - 420.0), Vector2(m.x, m.y - 64.0), Color(0.3, 0.3, 0.36), 1.0)
	for q: Array in broken:
		_stuff(behind, 11, q[0], G, Color(1.3, 1.28, 1.3, clampf((200 - q[1]) / 50.0, 0.0, 1.0)))
	var k = _king()
	if k == null:
		return
	for g: Dictionary in k.graves:
		var closing: bool = g.t > k.LASTS - 40
		if k.phase == 4: # his sword leaves fire open
			var a := clampf(g.t / 8.0, 0.0, 1.0) * clampf((k.LASTS - g.t) / 30.0, 0.0, 1.0)
			behind.draw_texture_rect_region(RIFT, Rect2(roundf(g.x) - 56, G - 34, 112, 72), Rect2((main.time / 5 + int(g.x)) % 6 * 112, 0, 112, 72), Color(1.5, 1.45, 1.4, a))
		elif g.t < 10 or closing:
			_stuff(behind, 2, g.x, G, Color(1.35, 1.3, 1.3, clampf((k.LASTS - g.t) / 14.0, 0.0, 1.0)))
		else:
			_stuff(behind, 3, g.x, G + 30.0)
	if k.state == "dead" and k.t > 330: # the only thing that he leaves
		_stuff(behind, 10, k.x + k.facing * 90.0, G, Color(1.4, 1.36, 1.36, clampf((k.t - 330) / 60.0, 0.0, 1.0)))

## Everything that shines or must be seen in the dark.
func _draw_front() -> void:
	var w = main.world
	for m: Dictionary in w.terrain.movers:
		if m.kind == "lantern" and not _far(m.x, 700.0):
			for q: Array in [[150.0, 0.035], [92.0, 0.06], [44.0, 0.12]]:
				front.draw_circle(Vector2(m.x, m.y - 8.0), q[0] + 3.0 * sin(main.time * 0.07), Color(FLAME_C, q[1]))
			_stuff(front, 0, m.x, m.y + 32.0, Color(1.15, 1.1, 1.05), 1, 0.05 * sin(main.time * 0.04))
	for s: Dictionary in w.souls:
		if _far(s.x):
			continue
		var left: float = 1.0 - s.t / float(World.SOUL)
		var beat := sin(main.time * (0.09 if left > 0.3 else 0.5))
		var at := Vector2(s.x, s.y + 2.5 * sin(main.time * 0.06 + s.x))
		for q: Array in [[24.0, 0.06], [15.0, 0.12], [8.0, 0.25]]:
			front.draw_circle(at, q[0] + 2.0 * beat, Color(GREEN, q[1] * (1.0 if left > 0.3 else 1.4)))
		front.draw_set_transform(at, -PI * 0.5)
		front.draw_texture_rect_region(SOUL, Rect2(-28, -12, 40, 24), Rect2(main.time / 5 % 6 * 40, 0, 40, 24), Color(0.75, 1.0, 0.85))
		front.draw_set_transform(Vector2.ZERO)
		front.draw_arc(at, 17.0, -PI * 0.5, -PI * 0.5 + TAU * left, 28, Color(PALE if left > 0.3 else Color("ff8a66"), 0.55), 1.0) # until it stands up
	for q: Array in bursts:
		var k: float = q[2] / 40.0
		front.draw_arc(Vector2(q[0], q[1]), (14.0 + 120.0 * k) * q[3], 0.0, TAU, 48, Color(GREEN, 0.5 * (1.0 - k)), 2.0)
	if seat != null and not main.service.throne:
		_sitter(w)

## Who is not there yet: a face of light over the seat.
func _sitter(w) -> void:
	var x: float = w.level.throne_x
	var close := clampf(1.0 - absf(w.player.x - x) / 200.0, 0.0, 1.0)
	for i in 5:
		var a: float = main.time * 0.021 + i * TAU / 5.0
		var at := Vector2(x + cos(a) * (34.0 + 6.0 * sin(a * 2.0)), G - 84.0 + sin(a) * 15.0)
		front.draw_circle(at, 5.0, Color(GREEN, 0.09 + 0.12 * close))
		front.draw_circle(at, 1.6, Color(PALE, 0.35 + 0.6 * close))
	for i in 4:
		front.draw_circle(Vector2(x, G - 78.0), 62.0 - i * 13.0, Color(GREEN, 0.012 + 0.03 * close))

## On top of everything: his marks, his dead, and the light that takes you away.
func draw(on: CanvasItem) -> void:
	on.draw_set_transform(Vector2.ZERO)
	var k = _king()
	if k != null and k.alive():
		_his(on, k)
	if flood > 0:
		var a := clampf(flood / 38.0, 0.0, 1.0) if flood < 40 else clampf(1.0 - (flood - 44) / 40.0, 0.0, 1.0)
		on.draw_rect(Rect2(main.camera.position - Vector2(20, 20), Vector2(680, 400)), Color(0.30, 0.86, 0.58, a * a))
		for i in 4:
			main.particles.append([main.cam_x + randf() * 640.0, main.cam_y + 200.0 + randf() * 160.0, 0.0, randf_range(-5.0, -2.0), GREEN, randi_range(16, 40), 0.0])

func _his(on: CanvasItem, k) -> void:
	var time: int = main.time
	if k.state == "fall":
		var wait: int = k.FALL if k.phase < 4 else k.FALL - 10
		if k.t < wait:
			main.bosses._mark(on, k.tip, 44.0, k.t / float(wait), k.t > wait - k.LOCK)
			on.draw_set_transform(Vector2(k.tip, G + 1.0), 0.0, Vector2(1.0, 0.11))
			on.draw_arc(Vector2.ZERO, 44.0, 0.0, TAU, 32, Color(1.0, 0.72, 0.4, 0.25 + 0.4 * k.t / float(wait)), 4.0)
			on.draw_set_transform(Vector2.ZERO)
			if not k.grave_at(k.tip).is_empty() and k.t > wait - k.LOCK: # look: it goes in there
				on.draw_arc(Vector2(k.tip, G - 4.0), 30.0, PI, TAU, 24, Color(1.0, 0.86, 0.5, 0.8), 1.5)
	if k.state == "sink" and k.t > k.SINKS - 8:
		if k.t < k.BURSTS:
			on.draw_texture_rect_region(SHADE, Rect2(roundf(k.x) - 100, G - 58, 200, 72), Rect2(time / 5 % 6 * 200, 0, 200, 72), Color(1, 1, 1, clampf((k.t - k.SINKS + 8) / 12.0, 0.0, 1.0)))
			if time % 3 == 0:
				main.particles.append([k.x + randf_range(-80, 80), G - randf_range(0, 30), randf_range(-0.3, 0.3), randf_range(-1.2, -0.3), Color("1a121c") if time % 2 == 0 else FLAME_C, randi_range(20, 46), 0.0])
			main.bosses._mark(on, k.x, 72.0, clampf((k.t - k.SINKS) / float(k.BURSTS - k.SINKS), 0.0, 1.0), k.t > k.BURSTS - 24)
	for q: Dictionary in k.lights:
		var a: float = clampf(q.t / 16.0, 0.0, 1.0) * clampf((k.SHINES + 34 - q.t) / 16.0, 0.0, 1.0)
		var late: bool = q.t > k.SHINES - 20
		var mid: float = q.x + q.w * 0.5
		for i in 3: # it falls from high above
			var half: float = q.w * (0.5 - i * 0.11)
			on.draw_colored_polygon(PackedVector2Array([Vector2(mid - half * 0.45, -40.0), Vector2(mid + half * 0.45, -40.0), Vector2(mid + half, G), Vector2(mid - half, G)]), Color(FLAME_C, 0.10 * a * (1.7 if late and time / 4 % 2 == 0 else 1.0)))
		on.draw_rect(Rect2(q.x, G - 2.0, q.w, 3.0), Color(1.0, 0.32, 0.2, 0.9 * a) if late else Color(FLAME_C, 0.7 * a))
		var up: int = q.t - k.SHINES
		if up > -5: # the sky falls down
			var thick := clampf((up + 5) / 7.0, 0.0, 1.0) * clampf((26 - up) / 12.0, 0.0, 1.0)
			on.draw_texture_rect_region(PILLAR, Rect2(mid - 52.0 * thick * 1.1, G - 298.0, 104.0 * thick * 1.1, 300.0), Rect2((time / 3 + int(q.x)) % 6 * 104, 0, 104, 300), Color(1, 1, 1, minf(1.0, thick * 1.6)))
			if up > 0 and up < 20:
				main.particles.append([mid + randf_range(-40, 40), G - randf_range(0, 20), randf_range(-1.6, 1.6), randf_range(-2.6, -0.8), FLAME_C, randi_range(14, 40), 0.06])
	for g: Dictionary in k.past:
		_dead(on, g, k.PAST[g.who][0], time)
	for g: Dictionary in k.graves: # its edge, so that you see it in the dark
		if g.t > 10 and g.t < k.LASTS - 40:
			on.draw_rect(Rect2(g.x - k.HALF, G, k.HALF * 2.0, 1.0), Color(0.75, 0.5, 0.36, 0.5) if k.phase < 4 else Color(1.0, 0.75, 0.3, 0.9))

## One of the nine, for one blow.
func _dead(on: CanvasItem, g: Dictionary, hit: int, time: int) -> void:
	if g.who in ["widow", "abbot", "gristle", "captain"]:
		main.bosses._memory(on, g, hit, time, DEAD)
		return
	var move: String = {"gardener": "mow", "chained": "over"}[g.who]
	var since: int = g.t - hit
	var k := clampf(g.t / float(hit), 0.0, 1.0)
	var f: int = main.bosses.part(g.who, move + "_up", k * 1.1) if since < 0 else main.bosses.one(g.who, move, since / 2.6)
	main.bosses._ghost(on, g.who, f, Vector2(g.x, G), g.facing, Color(DEAD, 0.14 + 0.6 * k if since < 0 else 0.8 * clampf(1.0 - (since - 8) / 24.0, 0.0, 1.0)))

## What he throws. Returns true if it knew the shot.
func shot(on: CanvasItem, s: Dictionary) -> bool:
	var time: int = main.time
	if s.kind == "clod":
		on.draw_set_transform(Vector2(s.x, G + 1.0), 0.0, Vector2(1.0, 0.18))
		on.draw_circle(Vector2.ZERO, 13.0, Color(0.02, 0.0, 0.0, 0.45))
		on.draw_set_transform(Vector2(s.x, s.y), time * 0.12 * signf(s.vx))
		on.draw_texture_rect_region(main.sheet("court_stuff").diffuse_texture, Rect2(-48, -72, 96, 96), Rect2(96, 192, 96, 96), Color(0.85, 0.78, 0.76))
		on.draw_set_transform(Vector2.ZERO)
		if time % 3 == 0:
			main.particles.append([s.x, s.y, randf_range(-0.3, 0.3), 0.2, EARTH, randi_range(10, 26), 0.1])
		return true
	if s.get("look", "") is String and s.get("look", "") == "tomb":
		var k := clampf(1.0 - s.wait / 52.0, 0.0, 1.0)
		on.draw_set_transform(Vector2(s.x, G + 1.0), 0.0, Vector2(1.0, 0.2))
		on.draw_circle(Vector2.ZERO, 8.0 + 14.0 * k, Color(0.03, 0.0, 0.0, 0.25 + 0.4 * k))
		on.draw_arc(Vector2.ZERO, 22.0, 0.0, TAU, 24, Color(1.0, 0.3, 0.2, 0.3 + 0.5 * k), 1.5)
		_stuff(on, 1, s.x + (sin(time * 1.3) * 1.5 if s.wait > 0 else 0.0), s.y + 26.0, Color(0.8, 0.76, 0.78), 1, 0.04 * sin(s.x))
		return true
	if s.get("look", "") is String and s.get("look", "") == "flame":
		on.draw_set_transform(Vector2(roundf(s.x), G + 2.0), 0.0, Vector2(signf(s.vx), 1.0))
		on.draw_texture_rect_region(FLAME, Rect2(-78, -86, 112, 88), Rect2(time / 3 % 6 * 112, 0, 112, 88))
		on.draw_set_transform(Vector2.ZERO)
		if time % 2 == 0:
			main.particles.append([s.x + randf_range(-20, 20), G - randf_range(4, 40), s.vx * 0.003, randf_range(-1.8, -0.6), FLAME_C, randi_range(14, 34), 0.0])
		return true
	return false

## He fell into a grave: earth up to his chest.
func buried(on: CanvasItem, at: Vector2) -> bool:
	if not main.world.level.has("graves"):
		return false
	_stuff(on, 2, at.x, at.y, Color(0.8, 0.74, 0.74))
	for i in 3:
		on.draw_circle(Vector2(at.x - 12.0 + i * 12.0, at.y - 3.0 - 3.0 * sin(main.time * 0.4 + i)), 7.0, EARTH.darkened(0.25 + 0.1 * (i % 2)))
	return true

# --- the King's drawings ---------------------------------------------------------------

func frame(e, time: int, walked: float) -> int:
	return _first(e, time, walked) if e.phase == 4 else _hunched(e, time, walked)

func _fall(n: String, e, wait: int) -> int:
	var b = main.bosses
	var hit := "fall" if absf(e.tip - e.x) > 200.0 else "fallnear"
	if e.t < wait: return b.part(n, "fall_up", minf(1.0, e.t / float(wait - 6)))
	return b.one(n, hit, (e.t - wait) / 2.6) if e.t < wait + 30 else b.part(n, "lift", (e.t - wait - 30) / 28.0)

func _hunched(e, time: int, walked: float) -> int:
	var b = main.bosses
	var n := "king"
	match e.state:
		"digs": return b.loop(n, "digs", (e.t - 70) / 110.0 * 8.0 + 2.0)
		"wake": return b.part(n, "wake", e.t / 74.0) if e.t < 74 else (b.loop(n, "ring", e.t / 6.0) if e.t < 120 else b.loop(n, "idle", time / 10.0))
		"ring": return b.loop(n, "ring", e.t / 6.0) if e.t > 8 and e.t < 78 else b.loop(n, "idle", time / 10.0)
		"fall": return _fall(n, e, e.FALL)
		"scoop": return b.part(n, "scoop", e.t / 84.0)
		"stone": return b.part(n, "stone", e.t / 92.0)
		"bell":
			if e.t < 118: return b.loop(n, "bell", (e.t - 30) / 36.0 * 6.0 + 3.0)
			return b.loop(n, "idle", time / 10.0) if e.t > 160 else b.one(n, "hand", (e.t - 118) / 3.0)
		"windup": return b.part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.12, 1.0))
		"strike": return b.one(n, e.act, e.t / 2.8)
		"recover": return b.one(n, e.act, 3.0 + e.t / 12.0) if e.t < 18 and e.act != "" else b.part(n, "recover", (e.t - 18) / 32.0)
		"open", "held": return b.loop(n, "stuck" if e.stuck else "open", e.t / 10.0)
		"hurt": return b.one(n, "hurt", e.t / 9.0)
		"dead": return b.one(n, "dead", e.t / 9.0)
	return b.loop(n, "walk", walked / 8.5) if absf(e.vx) > 4.0 else b.loop(n, "idle", time / 11.0)

func _first(e, time: int, walked: float) -> int:
	var b = main.bosses
	var n := "king_again"
	match e.state:
		"fall": return _fall(n, e, e.FALL - 10)
		"furrow":
			for h: int in [46, 76, 106]:
				if e.t < h: return b.part(n, "furrow_up", 1.0 - (h - e.t) / (46.0 if h == 46 else 22.0))
				if e.t < h + 8: return b.one(n, "furrow", (e.t - h) / 2.6)
			return b.one(n, "furrow", 3.0) if e.t < 130 else b.loop(n, "open", e.t / 9.0)
		"sink": return b.part(n, "sink", e.t / float(e.SINKS)) if e.t < e.BURSTS else (b.one(n, "burst", (e.t - e.BURSTS) / 4.0) if e.t < e.BURSTS + 44 else b.part(n, "recover", (e.t - e.BURSTS - 44) / 28.0))
		"lamps": return b.part(n, "lamps", e.t / 40.0) if e.t < 40 else b.loop(n, "ignite", e.t / 7.0)
		"ignite": return b.part(n, "lamps", e.t / 26.0) if e.t < 26 else b.loop(n, "ignite", e.t / 5.0)
		"stone": return b.part(n, "stone", e.t / 92.0)
		"windup": return b.part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.12, 1.0))
		"strike": return b.one(n, e.act, e.t / 2.8)
		"recover": return b.one(n, e.act, 3.0) if e.t < 14 and e.act != "" else b.part(n, "recover", (e.t - 14) / 26.0)
		"open", "held": return b.loop(n, "stuck" if e.stuck else "open", e.t / 9.0)
		"hurt": return b.one(n, "hurt", e.t / 9.0)
		"dead": return b.one(n, "dead", e.t / 9.0)
	return b.loop(n, "walk", walked / 13.0) if absf(e.vx) > 5.0 else b.loop(n, "idle", time / 10.0)

# --- sounds and sparks ------------------------------------------------------------------

## Returns true if it knew the event.
func event(e: Dictionary) -> bool:
	var graves: bool = main.world.level.has("graves")
	match e.type:
		"kill":
			if e.who == null or not e.who.ghost or e.who.rested: # those are gone for good. main.gd counts them
				return false
			Sound.at("ghost_falls", e.x, e.y)
			main._burst(e.x, e.y + 8.0, 22, GREEN, 120)
			if not told:
				told = true
				main.ui.toast("Walk through the green light, or it stands up again.", GREEN)
		"rest":
			Sound.at("rest", e.x, e.y)
			main._burst(e.x, e.y, 26, PALE, 90)
			_ring(e.x, e.y, 0.5)
			var got: Dictionary = main.service.report_kill(e.who.role, e.who.species, e.x)
			main._rewards(got, e.x, e.y)
			main._learn(got, e.x, e.y)
		"ghost_rises":
			risen[e.who.id] = main.time
			Sound.at("ghost_rises", e.x, e.y)
			main._burst(e.x, e.y, 30, GREEN, 130)
			_ring(e.x, e.y - 20.0, 0.8)
		"lantern_calls":
			if absf(e.x - main.world.player.x) < 700.0:
				Sound.at("lantern_calls", e.x, e.y)
		"road_fades":
			if not _far(e.x):
				Sound.at("pane_fades", e.x, e.y, -8.0, 0.8)
		"king_breathes": Sound.at("king_breathes", e.x, e.y)
		"king_digs":
			Sound.at("king_digs", e.x, e.y)
			main._burst(e.x, e.y, 18, EARTH, 130)
		"king_scoops":
			Sound.at("king_digs", e.x, e.y, 0.0, 0.85)
			main._burst(e.x, e.y, 26, EARTH, 150)
		"king_throws": Sound.at("king_throws", e.x, e.y)
		"king_stone":
			Sound.at("king_stone", e.x, e.y)
			main._burst(e.x, e.y, 14, Color("8a9795"), 90)
		"king_bell":
			Sound.play("king_bell")
			main.rumble(0.7, 0.5)
			main.shake = maxf(main.shake, 5.0)
			_ring(e.x, e.y, 2.6)
		"king_lamps":
			Sound.play("king_lamps")
			main.flare = 1.6
			main.ui.toast("The sky burns. Out of the light!", FLAME_C)
		"king_sinks":
			Sound.at("king_sinks", e.x, e.y)
			main._burst(e.x, e.y, 60, Color("1a121c"), 170)
		"earth_moves":
			Sound.at("earth_moves", e.x, e.y, -4.0, randf_range(0.9, 1.1))
			main._burst(e.x, e.y, 9, Color("241a26"), 110)
			main.shake = maxf(main.shake, 1.6)
		"king_bursts":
			Sound.at("king_bursts", e.x, e.y)
			main._burst(e.x, e.y, 60, Color("241a26"), 260)
			main._burst(e.x, e.y, 50, FLAME_C, 280)
			main.flare = 1.6
			main.rumble(1.0, 0.5)
			main.shake = 11.0
		"shovel_falls":
			Sound.at("shovel_sticks" if e.value > 0.0 else "shovel_falls", e.x, e.y)
			main._burst(e.x, e.y, 40, EARTH, 210)
			main.rumble(1.0, 0.45)
			main.shake = 11.0
			if e.value > 0.0:
				main.flare = 2.0
				main.ui.toast("%s is stuck. Now!" % ("His sword" if burns > 0.0 else "His shovel"), main.UI.GOLD)
			if burns > 0.0:
				Sound.at("sword_falls", e.x, e.y)
				main._burst(e.x, e.y, 50, FLAME_C, 260)
		"shovel_runs":
			Sound.at("shovel_runs", e.x, e.y)
			for i in 26:
				main.particles.append([e.x + randf_range(-110, 110), G - 2.0, randf_range(-0.6, 0.6), randf_range(-1.8, -0.3), FLAME_C if i % 4 == 0 else EARTH, randi_range(12, 34), 0.12])
		"sword_falls":
			Sound.at("sword_falls", e.x, e.y)
			main._burst(e.x, e.y, 30, FLAME_C, 220)
			main._burst(e.x, e.y, 20, Color("575060"), 180)
			main.rumble(0.8, 0.3)
			main.shake = maxf(main.shake, 8.0)
		"sword_runs":
			Sound.at("sword_runs", e.x, e.y)
			main._burst(e.x, e.y, 26, FLAME_C, 200)
			main.shake = maxf(main.shake, 4.0)
		"king_stomps":
			Sound.at("king_stomps", e.x, e.y)
			main._burst(e.x, e.y, 40, Color("575060"), 220)
			main.rumble(0.9, 0.35)
			main.shake = maxf(main.shake, 9.0)
		"king_ignites":
			Sound.play("king_ignites")
			main.flare = 2.4
			main.flash = 1.0
			main.shake = 9.0
			main.rumble(1.0, 1.0)
			main.ui.toast("His sword burns. The fire runs on along the floor.", FLAME_C)
			for i in 90:
				main.particles.append([e.x + randf_range(-70, 70), e.y + randf_range(-60, 190), randf_range(-1.2, 1.2), randf_range(-3.0, -0.6), FLAME_C, randi_range(24, 70), 0.0])
		"grave_opens":
			Sound.at("grave_opens", e.x, e.y)
			main._burst(e.x, e.y, 24, EARTH, 120)
		"buried":
			Sound.at("buried", e.x, e.y)
			main._burst(e.x, e.y - 8.0, 34, EARTH, 120)
			main.rumble(0.9, 0.5)
			main.shake = maxf(main.shake, 6.0)
			main.ui.toast("You fell into a grave!", main.UI.RED)
		"hands_come": Sound.at("hands_come", e.x, e.y)
		"stones_fall":
			Sound.play("stones_fall")
			main.shake = 10.0
			for i in 9:
				broken.append([e.x - 100.0 + i * 24.0 + randf_range(-6, 6), -i * 5])
			main._burst(e.x - 30.0, G - 20.0, 50, Color("8a9795"), 220)
			main.flash = 1.0
		"ham_falls", "ham_lands":
			if not graves:
				return false
			if e.type == "ham_lands":
				Sound.at("tomb_lands", e.x, e.y)
				main._burst(e.x, e.y - 4.0, 22, Color("8a9795"), 150)
				main.shake = maxf(main.shake, 4.0)
				broken.append([e.x, 0])
		"clod_lands":
			Sound.at("clod_lands", e.x, e.y)
			main._burst(e.x, e.y, 14, EARTH, 120)
		_:
			return false
	return true

# --- the end -----------------------------------------------------------------------------

func end() -> void:
	main.ui.ending(func(): main.travel(0))
