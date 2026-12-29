extends "res://sim/soldier_sim.gd"
## He dug under the wall of his own house. He throws kegs of black powder with a burning fuse: hit one, and it flies back.
## Badly hurt he lights the one on his back and runs at you. From 3x the Elite throws two, from 4x three.

const RUN := 170
var keg_wait := 40
var burning := false
var gone := false

func _body(big: bool) -> void:
	species = "sapper"
	spine = true
	w = 30.0 if big else 20.0
	h = 76.0 if big else 50.0
	max_hp = 310.0 if big else 140.0
	dmg = 39.0
	speed = 70.0 if big else 62.0
	tough = 16.0
	sight = 300.0
	call_sound = "cackle"
	var k := 1.4 if big else 1.0
	attacks = {
		"pick": {"wind": 34, "hit": 5, "reach": 54.0 * k, "tall": h + 8.0, "dmg": 1.2, "rest": 46, "push": 100.0},
	}

func _always(world, p) -> void:
	super(world, p)
	keg_wait = maxi(0, keg_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	if not burning and role != "elite" and hp < max_hp * 0.4:
		burning = true
		set_state("mad")
		world.emit("fuse", x, y - h)
		return
	follow(p, dx, near, 40.0 if keg_wait > 60 else 150.0, pace())
	if near < 90.0 and keg_wait < 60 and grounded and not blocked:
		vx = -facing * pace()
	if keg_wait == 0 and near > 70.0 and near < 300.0 and grounded and cooldown == 0 and world.siege.kegs.filter(func(k): return k.fuse >= 0).size() < 3:
		set_state("throw")
		world.emit("cackle", x, y)
	elif near < blow("pick").reach - 8.0 and level_with(p):
		start(world, "pick")

func _special(world, _p, dx: float, near: float) -> void:
	match state:
		"throw":
			vx = 0.0
			if t < 28:
				face(dx)
			if t == 34:
				var n := clampi(power - 1, 1, 3) if role == "elite" else 1
				for i in n:
					world.siege.add_keg(x + facing * 12.0, y - h * 0.9, 84 + i * 10, clampf(dx * (0.95 + 0.4 * i), -380.0, 380.0), -250.0)
				world.emit("fuse", x, y - h)
			if t >= 64:
				keg_wait = world.rng.randi_range(170, 290)
				set_state("chase")
		"mad": # he laughs, then he runs
			vx = 0.0
			if t == 8:
				world.emit("cackle", x, y)
			if t >= 34:
				set_state("run")
		"run":
			face(dx)
			vx = facing * speed * 2.3
			if blocked and grounded:
				vy = -300.0
			if near < 24.0 or t >= RUN:
				_burst(world)

func _burst(world) -> void:
	if gone:
		return
	gone = true
	world.siege.blast(world, {"x": x, "y": y})
	if alive():
		die(world, -facing, true)

func danger_in(p) -> int:
	if state == "run":
		return int(maxf(0.0, absf(p.x - x) - 24.0) / 2.4)
	return super(p)

## With the powder burning on his back he goes up anyway.
func die(world, dir: int, heavy: bool) -> void:
	super(world, dir, heavy)
	if burning and not gone:
		gone = true
		world.siege.add_keg(x, y - 20.0, 40, dir * 120.0, -160.0)

func call_help(world) -> void:
	help(world, "deserter", [-1, 1])
