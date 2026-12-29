extends "res://sim/cook_sim.gd"
## Tall and black, with a candle snuffer on a pole. He puts the lamps out. In the dark he is gone, and comes back behind
## you. In the light he cannot do that, and he is soft.

const FADE := 26
const AWAY := 34
var fade_wait := 60
var to := 0.0

func _body(big: bool) -> void:
	species = "snuffer"
	spine = true
	w = 32.0 if big else 21.0
	h = 104.0 if big else 70.0
	max_hp = 690.0 if big else 348.0
	dmg = 136.0
	speed = 78.0 if big else 66.0
	tough = 24.0
	sight = 300.0
	call_sound = "snuffer"
	var k := 1.4 if big else 1.0
	attacks = {
		"reach": {"wind": 33, "hit": 6, "reach": 82.0 * k, "tall": 62.0 * k, "low": 8.0, "rest": 40, "push": 110.0, "next": ["pull", 50]},
		"pull": {"wind": 24, "hit": 6, "reach": 80.0 * k, "tall": 44.0 * k, "low": 2.0, "dmg": 0.9, "rest": 46, "push": -90.0},
		"cap": {"wind": 45, "hit": 5, "reach": 72.0 * k, "tall": 96.0 * k, "low": 0.0, "dmg": 1.5, "kind": "heavy", "rest": 66, "push": 40.0},
		"behind": {"wind": 27, "hit": 6, "reach": 70.0 * k, "tall": 62.0 * k, "low": 4.0, "dmg": 1.1, "rest": 50, "push": 130.0},
	}

func lit(world) -> bool:
	return world.library.in_light(x, y)

func _always(_world, _p) -> void:
	fade_wait = maxi(0, fade_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	var lamp = null
	if near > 70.0: # first the lamps
		for l: Dictionary in world.library.lamps:
			if l.lit > 0 and absf(l.y - y) < 40.0 and absf(l.x - x) < 210.0 and (lamp == null or absf(l.x - x) < absf(lamp.x - x)):
				lamp = l
	if lamp != null:
		var way: float = lamp.x - x
		face(way)
		vx = move_toward(vx, facing * speed if absf(way) > 40.0 else 0.0, 16.0)
		if grounded and blocked:
			vy = -300.0
		if absf(way) <= 44.0 and grounded:
			set_state("snuff")
			world.emit("snuffer", x, y - 50.0)
		return
	follow(p, dx, near, 64.0, speed)
	if not level_with(p):
		return
	if fade_wait == 0 and not lit(world) and near > 60.0 and near < 260.0:
		fade_wait = world.rng.randi_range(240, 340)
		set_state("fade")
		world.emit("snuffs_out", x, y - 40.0)
	elif near < blow("reach").reach - 8.0:
		start(world, "cap" if world.rng.randi_range(1, 100) <= 28 else "reach")

func _special(world, p, dx: float, _near: float) -> void:
	vx = 0.0
	match state:
		"snuff":
			if t == 30:
				for l: Dictionary in world.library.lamps:
					if l.lit > 0 and absf(l.x - x) < 90.0 and absf(l.y - y) < 40.0:
						world.library.snuff(world, l)
			if t >= 48:
				set_state("chase")
		"fade": # there is nobody
			if t == FADE:
				var side: int = -p.facing
				to = p.x + side * 48.0
				if not world.terrain.floor_below(world.level, to, p.y, 40.0) or world.level.solids.any(func(s): return s.has_point(Vector2(to, p.y - 20.0))):
					to = x
				else:
					y = p.y if p.grounded else y
				x = to
			if t >= FADE + AWAY:
				face(p.x - x)
				world.emit("comes_back", x, y - 40.0)
				start(world, "behind")

func immune() -> bool:
	return state == "fade" and t > 12 or super()

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	super(world, roundf(amount * (1.35 if lit(world) else 1.0)), dir, force, heavy, kick)

func _lands(world, _p) -> void:
	if act == "cap":
		world.emit("chop", x + facing * 54.0, y)
		if role == "elite" and power >= 3:
			world.library.on = true
			world.library.spill(x + facing * 60.0, 90.0, y, 420)

func steady() -> bool:
	return state in ["fade", "snuff"] or super()

func call_help(world) -> void:
	help(world, "inkling", [-1, 1])
