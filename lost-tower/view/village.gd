extends Node2D
## The Village: houses, people, fires, smoke and falling leaves. The pictures come from art/scripts/village.lua,
## which uses the same positions. This node draws what flies in front of the houses.

const BASE := 40.0 # the camera sits lower here, to show the bridge
## Each house: its picture, where that picture was drawn, and how far it moved from there. Everything below uses the
## numbers of the picture, so a house can move with all its lamps by changing one number.
const HOUSES := [
	["smith", 96, 96, 0], ["lamp", 364, 176, 100], ["tavern", 408, 72, 150], ["vault", 758, 200, 250], ["market", 824, 160, 330],
	["lamp", 364, 176, 1110], ["lamp", 364, 176, 2050],
]
## The glow in the air around lanterns, windows and fires: x, y, size, strength.
const HALOS := {
	"smith": [[195, 227, 60, 0.55], [333, 233, 60, 0.55], [225, 250, 120, 0.42]],
	"lamp": [[410, 214, 70, 0.5]],
	"tavern": [[510, 248, 60, 0.55], [688, 250, 60, 0.55], [634, 262, 140, 0.3], [612, 145, 36, 0.3], [538, 193, 40, 0.3], [620, 204, 50, 0.3], [700, 276, 80, 0.45]],
	"vault": [[773, 270, 40, 0.45], [827, 270, 40, 0.45]],
	"market": [[850, 276, 60, 0.4], [907, 250, 56, 0.5], [1001, 250, 56, 0.5]],
}
## What really lights the stones and the people. Everything far from these is almost black: x, y, energy, size.
const LIGHTS := {
	"smith": [[232, 256, 1.5, 230], [333, 236, 0.8, 130]],
	"lamp": [[410, 222, 1.0, 170]],
	"tavern": [[510, 250, 0.8, 130], [634, 262, 1.1, 200], [700, 272, 1.0, 190], [620, 190, 0.7, 150]],
	"vault": [[773, 270, 0.6, 110], [827, 270, 0.6, 110]],
	"market": [[850, 272, 1.0, 180], [907, 252, 0.8, 140], [1001, 252, 0.8, 140]],
}
## Clouds around the tower: height, how fast they pass (1 is the wall itself), wind, strength.
const CLOUDS_BEHIND := [[-560, 0.7, 5.0, 0.7], [-1500, 0.7, -4.0, 0.9], [-2350, 0.75, 6.0, 0.7], [-3300, 0.7, -5.0, 0.9], [-4150, 0.75, 4.0, 0.8], [-4950, 0.8, -6.0, 0.9]]
const CLOUDS_BEFORE := [[-1450, 1.25, -9.0, 0.8], [-1520, 1.6, 14.0, 0.55], [-2630, 1.3, 10.0, 0.6], [-3760, 1.25, -11.0, 0.85], [-3830, 1.6, 16.0, 0.55], [-4870, 1.2, 9.0, 0.85], [-4960, 1.5, -14.0, 0.5], [-5270, 1.1, 7.0, 0.5], [-5360, 1.35, -12.0, 0.45]]
## The fires of the great tower: height, distance from the middle, size, strength.
const TOWER_HALOS := [[-16, 0, 110, 0.4], [-2270, 62, 330, 0.6], [-2782, -41, 74, 0.75], [-2782, 41, 74, 0.75], [-3430, 0, 100, 0.4], [-4470, 0, 340, 0.45]]
## Crows: height, how wide they circle, speed, how many.
const CROWS := [[-420, 470, 0.006, 5], [-1150, 380, -0.007, 6], [-2050, 400, 0.008, 4], [-3180, 330, -0.007, 7], [-4080, 330, 0.008, 5], [-5130, 300, -0.008, 7]]
## The storm that hides the top: height, how fast it passes, wind, colour.
const STORM_BEHIND := [[-5520, 0.4, -2.0, Color(1.3, 1.36, 1.5)], [-5500, 0.6, 4.0, Color(0.95, 1.0, 1.1)]]
const STORM_BEFORE := [[-5530, 1.0, -5.0, Color(0.95, 0.97, 1.0)], [-5610, 1.15, 8.0, Color(1.1, 1.14, 1.22)], [-5640, 1.3, -14.0, Color(0.7, 0.73, 0.8)], [-5730, 1.55, 24.0, Color(0.5, 0.52, 0.58)]]
## The gate of the tower, measured from its middle: two great fires and the light that comes out.
const GATE_HALOS := [[-98, 256, 120, 0.55], [98, 256, 120, 0.55], [0, 262, 90, 0.35]]
const GATE_LIGHTS := [[-98, 250, 1.8, 300], [98, 250, 1.8, 300], [0, 262, 1.0, 200]]
const HIT_FRAME := 6 # of the blacksmith
const SMOKE := [[232.0, 100.0], [284.0, 118.0], [706.0, 90.0], [782.0, 100.0]]
const SPARKS := [Vector2(225, 246), Vector2(850, 270), Vector2(1180, 270), Vector2(1907, 250), Vector2(2103, 250)]
const MUSHROOMS := [2530, 2672, 2832, 2968, 3106, 3248]
const EYES := [[2574, 236], [2716, 262], [2776, 188], [3020, 250], [3074, 214], [3150, 268], [3216, 226], [3290, 252]] # something looks at you
const LEAVES := [Color("8c3529"), Color("6f2723"), Color("a4502f"), Color("4a1c1e")]

var time := 0
var struck := false # the hammer of the blacksmith just hit
var halos := []
var moving := []  # [sprite, ticks per frame, frames, first]
var windows := [] # the glowing part of each picture
var smoke: Node2D
var hearth: Node2D
var flames := [] # one in each burning arch of the tower
var king: Sprite2D # a red light deep in the storm, now and then
var leaves := []
var main

func build(p_main) -> void:
	main = p_main
	smoke = Node2D.new()
	smoke.material = main.glow
	smoke.draw.connect(_draw_smoke)
	main.stage.add_child(smoke)
	for i in 14:
		_house("village_tower%d" % i, Vector2(main.world.level.door_x - 450.0, main.TOWER_TOP + 428.0 * i)).modulate = Color(1.45, 1.42, 1.5)
		for at: Array in JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/village_tower%d_fires.json" % i)):
			flames.append(Vector2(at[0], at[1]))
	hearth = Node2D.new()
	hearth.material = main.glow
	hearth.draw.connect(_draw_flames)
	main.stage.add_child(hearth)
	for i in 2:
		_house("forest_near%d" % i, Vector2(2420 + 490 * i, 0))
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	for h: Array in HOUSES:
		_house("village_" + h[0], Vector2(h[1] + h[3], h[2]))
	_person("smith", 10, 5, 2, 258, 304, 40, 80, 6)
	_person("keeper", 8, 8, 1, 754, 304, 24, 68, 9)
	_person("dog", 8, 8, 1, 886, 305, 22, 21, 16)
	_person("merchant", 8, 8, 1, 1292, 273, 30, 44, 13)
	_fire("brazier", 850, 289)
	_fire("brazier", 1180, 289)
	_fire("brazier", 1907, 277)
	_fire("brazier", 2103, 277)
	_fire("violet", 1261, 274)
	for h: Array in HOUSES:
		for q: Array in HALOS[h[0]]:
			_halo(add, q[0] + h[3], q[1], q[2], q[3], Color(1.0, 0.5, 0.2))
		for q: Array in LIGHTS[h[0]]:
			var light: PointLight2D = main._light(Color(1.0, 0.6, 0.32), q[2], q[3])
			light.position = Vector2(q[0] + h[3], q[1])
	for q: Array in GATE_HALOS:
		_halo(add, main.world.level.door_x + q[0], q[1], q[2], q[3], Color(1.0, 0.5, 0.2))
	for q: Array in GATE_LIGHTS:
		var light: PointLight2D = main._light(Color(1.0, 0.6, 0.32), q[2], q[3])
		light.position = Vector2(main.world.level.door_x + q[0], q[1])
	for q: Array in TOWER_HALOS:
		_halo(add, main.world.level.door_x + q[1], q[0], q[2], q[3], Color(1.0, 0.38, 0.14))
	_halo(add, 1261, 262, 40, 0.5, Color(0.62, 0.3, 0.9))
	for x: int in MUSHROOMS:
		_halo(add, x, 296, 34, 0.55, Color(0.2, 0.6, 0.55))
	_halo(add, 2888, 170, 230, 0.3, Color(0.4, 0.5, 0.64)) # pale light falls into the open place
	for i in 26:
		leaves.append([randf_range(0, 700), randf_range(0, 360), randf_range(0.25, 0.7), randf() * TAU, LEAVES[i % 4], 1 + i % 2])
	z_index = 7
	material = main.glow
	main.stage.add_child(self)

## Something burns up there, but the clouds never open.
func storm_light() -> void:
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	king = main._picture(main._light_texture())
	king.material = add
	king.centered = true
	king.z_index = 6
	king.position = Vector2(main.world.level.door_x, -5400)
	king.scale = Vector2(3.4, 1.7)

func _house(name: String, at: Vector2) -> Sprite2D:
	var s: Sprite2D = main._picture(main.lit(name))
	s.position = at
	var w: Sprite2D = main._picture(load("res://assets/sprites/%s_lit.png" % name))
	w.position = at
	w.material = main.glow
	windows.append(w)
	return s

func _halo(add: Material, x: float, y: float, size: float, power: float, color: Color) -> void:
	var g: Sprite2D = main._picture(main._light_texture())
	g.material = add
	g.centered = true
	g.position = Vector2(x, y)
	g.scale = Vector2.ONE * size / 128.0
	halos.append([g, power, color])

func _person(name: String, frames: int, cols: int, rows: int, x: float, y: float, foot_x: int, foot_y: int, ticks: int) -> void:
	var s: Sprite2D = main._sprite(main.lit(name), cols, rows, 0, x, foot_x, foot_y)
	s.position.y = y
	moving.append([s, ticks, frames, int(x)])

func _fire(name: String, x: float, y: float) -> void:
	var tex: Texture2D = load("res://assets/sprites/%s.png" % name)
	var s: Sprite2D = main._sprite(tex, 8, 1, 0, x, tex.get_width() / 16, tex.get_height() - 2)
	s.position.y = y
	s.material = main.glow
	moving.append([s, 5, 8, int(x)])

func step() -> void:
	time += 1
	for m: Array in moving:
		m[0].frame = (time / m[1] + m[3]) % m[2]
	struck = time % 6 == 0 and moving[0][0].frame == HIT_FRAME
	king.modulate = Color(0.75, 0.13, 0.07).lerp(Color(0.6, 0.7, 1.0), main.flash) + Color(0, 0, 0, main.flash * 0.6 - 0.95 + 0.17 * pow(maxf(0.0, sin(time * 0.013)), 3.0))
	for i in halos.size():
		var h: Array = halos[i]
		h[0].modulate = Color(h[2], 0.55 * h[1] * (0.86 + 0.1 * sin(time * 0.11 + i * 1.7) + 0.05 * sin(time * 0.31 + i * 2.9)))
	for i in windows.size():
		windows[i].modulate = Color(0.92, 0.88, 0.84) * (1.0 + 0.07 * sin(time * 0.05 + i * 2.0))
	if time % 5 == 0 and main.lift > 0.2: # embers fly out of the wound in the tower
		main.particles.append([main.world.level.door_x + randf_range(0, 120), randf_range(-2350, -2200), randf_range(0.2, 0.9), randf_range(-0.9, -0.2), Color("f7a83c"), randi_range(80, 170), -0.003])
	if time % 9 == 0: # sparks of the forge and the braziers
		var from: Vector2 = SPARKS[randi() % SPARKS.size()]
		main.particles.append([from.x + randf_range(-8, 8), from.y, randf_range(-0.2, 0.3), randf_range(-0.8, -0.3), Color("f7a83c"), randi_range(40, 90), -0.002])
	for l: Array in leaves:
		l[0] = fposmod(l[0] - 0.35 - 0.5 * sin(time * 0.017 + l[3]) * l[2], 720.0)
		l[1] = fposmod(l[1] + l[2] * (0.7 + 0.4 * sin(time * 0.05 + l[3])), 380.0)
	smoke.queue_redraw()
	hearth.queue_redraw()
	queue_redraw()

func _draw_flames() -> void:
	var view: Vector2 = main.camera.position
	for i in flames.size():
		var at: Vector2 = flames[i]
		if at.y > view.y - 10.0 and at.y < view.y + 400.0 and absf(at.x - view.x - 320.0) < 350.0:
			hearth.draw_texture_rect_region(main.TORCH, Rect2(at.x - 16.0, at.y - 32.0, 32, 34), Rect2(((time / 5 + i * 3) % 8) * 32, 0, 32, 34))

func _draw_smoke() -> void:
	for i in SMOKE.size():
		for k in 9:
			var t := fposmod(time / 420.0 + k / 9.0 + i * 0.13, 1.0)
			var at := Vector2(SMOKE[i][0] + t * 46.0 + 7.0 * sin(t * 7.0 + i + k), SMOKE[i][1] - t * 92.0)
			smoke.draw_circle(at.floor(), 3.0 + t * 13.0, Color(0.36, 0.31, 0.45, 0.32 * (1.0 - t) * minf(1.0, t * 8.0)))

func _draw() -> void:
	var view: Vector2 = main.camera.position
	for i in EYES.size(): # they close when you come near
		var e := Vector2(EYES[i][0], EYES[i][1])
		var far := absf(main.world.player.x - e.x)
		if far > 80.0 and far < 420.0 and fposmod(time * 0.004 + i * 0.37, 1.0) < 0.62 and fposmod(time * 0.013 + i * 0.7, 1.0) > 0.05:
			for k in 2:
				draw_rect(Rect2(e + Vector2(k * 4, 0), Vector2(2, 1)), Color(0.86, 0.55, 0.22, minf(0.85, (far - 80.0) / 70.0)))
	for i in CROWS.size():
		var c: Array = CROWS[i]
		if absf(c[0] - view.y - 180.0) < 420.0:
			for k: int in c[3]:
				var a: float = time * c[2] + k * 0.55 + sin(k * 7.0) * 0.4
				var wide: float = c[1] * (1.0 + 0.12 * sin(k * 3.1))
				var at := Vector2(main.world.level.door_x + sin(a) * wide, c[0] + 34.0 * sin(k * 2.3) + 26.0 * cos(a) + 7.0 * sin(time * 0.03 + k)).floor()
				if cos(a) > 0.0 or absf(sin(a)) > 0.86: # the others are behind the tower
					var big := 5.0 if cos(a) > 0.4 else 3.0
					var flap := roundf(big * 0.6 * sin(time * 0.24 + k * 1.9)) if fposmod(time * 0.004 + k * 0.31, 1.0) < 0.7 else -1.0
					for s: float in [-1.0, 1.0]:
						draw_line(at, at + Vector2(s * big, -flap), Color("08070c"), 2.0)
						draw_line(at + Vector2(s * big, -flap), at + Vector2(s * big * 1.8, -flap * 0.2), Color("08070c"), 1.0)
	for l: Array in leaves:
		var at := Vector2(fposmod(l[0] - view.x * 1.1, 720.0) - 40.0 + view.x, l[1] - 10.0 + view.y).floor()
		var turn := sin(time * 0.07 * l[2] + l[3])
		draw_rect(Rect2(at, Vector2(1 + l[5], 1 if absf(turn) < 0.5 else 2)), l[4] if turn > -0.2 else l[4].darkened(0.35))
