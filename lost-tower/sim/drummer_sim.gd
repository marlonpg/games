extends "res://sim/soldier_sim.gd"
## A boy's drum on a very old man. While he beats it, every soldier near him is fast and does not feel your blows. He
## himself runs away. Kill him, and all the others stand still for a second. From 3x the Elite's drum pushes you away.

const STROKE := 34
var tired := 0

func _body(big: bool) -> void:
	species = "drummer"
	spine = true
	w = 30.0 if big else 20.0
	h = 78.0 if big else 52.0
	max_hp = 300.0 if big else 110.0
	dmg = 32.0
	speed = 88.0 if big else 78.0
	tough = 14.0
	sight = 300.0
	call_sound = "drum"
	var k := 1.4 if big else 1.0
	attacks = {
		"sticks": {"wind": 24, "hit": 5, "reach": 42.0 * k, "rest": 26, "push": 150.0, "next": ["again", 70]},
		"again": {"wind": 15, "hit": 5, "reach": 42.0 * k, "dmg": 0.8, "rest": 40, "push": 150.0},
	}

func _always(world, p) -> void:
	super(world, p)
	tired = maxi(0, tired - 1)

func _friends(world) -> Array:
	return world.enemies.filter(func(e): return e != self and e.alive() and e.has_method("drummed") and absf(e.x - x) < DRUM and not e.state in ["idle", "drop"])

func _hunt(world, p, dx: float, near: float) -> void:
	face(dx)
	var alone := _friends(world).is_empty() and role != "elite"
	if near < 40.0 * (1.4 if role == "elite" else 1.0) and level_with(p):
		start(world, "sticks")
	elif tired == 0 and grounded and (not alone or near < 220.0 and role == "elite") and near > 60.0:
		set_state("drum")
	elif near < 110.0 and not alone and grounded and not blocked:
		vx = -facing * pace()
	else:
		follow(p, dx, near, 36.0 if alone else 170.0, pace())

func _special(world, p, dx: float, near: float) -> void:
	if state != "drum":
		return
	vx = 0.0
	face(dx)
	if t % STROKE == 12:
		world.emit("drum", x, y - 24.0)
		for e in _friends(world):
			e.drummed()
			if e.state == "idle":
				e.set_state("chase")
		if role == "elite" and power >= 3 and t % (STROKE * 3) == 12 + STROKE * 2:
			for side in [-1, 1]:
				world.shoot("wave", x + side * 20.0, y - 6.0, side * 190.0, 0.0, dmg * (0.9 if power >= 4 else 0.7), 0.0, 60)
	if near < 44.0 and t > 20 or t > 330:
		tired = 90
		set_state("chase")

func steady() -> bool:
	return super() and state != "drum"

func die(world, dir: int, heavy: bool) -> void:
	super(world, dir, heavy)
	world.emit("drum_breaks", x, y - 20.0)
	for e in _friends(world):
		e.silence(world)

func call_help(world) -> void:
	help(world, "deserter", [-1, 1])
