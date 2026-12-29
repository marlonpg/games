extends "res://sim/soldier_sim.gd"
## A crossbow and a tall shield on his back. He shoots, then he turns his back to you and winds the bow: only a heavy
## blow, a kick or magic goes through the wood. From 3x the Elite shoots three at once, from 4x they burn.

const AIM := 46
const WIND := 120
var bow_wait := 20
var loaded := true

func _body(big: bool) -> void:
	species = "arbalest"
	w = 27.0 if big else 18.0
	h = 80.0 if big else 54.0
	max_hp = 270.0 if big else 118.0
	dmg = 41.0
	speed = 66.0 if big else 58.0
	tough = 14.0
	sight = 330.0
	call_sound = "shout"
	var k := 1.4 if big else 1.0
	attacks = {
		"butt": {"wind": 22, "hit": 5, "reach": 40.0 * k, "dmg": 0.7, "rest": 30, "push": 140.0},
	}

func _always(world, p) -> void:
	super(world, p)
	bow_wait = maxi(0, bow_wait - (2 if beat > 0 else 1))

func shelter() -> bool:
	return state == "reload"

## The wood on his back is between him and a blow from there.
func behind_wood(dir: int) -> bool:
	return state == "reload" and dir == facing

func _hunt(world, p, dx: float, near: float) -> void:
	face(dx)
	if near < 44.0 and level_with(p):
		start(world, "butt")
	elif not loaded and grounded and near > 40.0:
		set_state("reload")
		facing = -facing
		world.emit("winch", x, y - 20.0)
	elif loaded and bow_wait == 0 and grounded and near < 340.0 and absf(p.y - y) < 120.0 and (role == "elite" or world.knife_wait == 0):
		set_state("aim")
		world.knife_wait = 34 # one after the other
		world.emit("aim", x, y - 20.0)
	else:
		follow(p, dx, near, 190.0, pace())
		if near < 120.0 and grounded and not blocked:
			vx = -facing * pace()

func _special(world, p, dx: float, near: float) -> void:
	match state:
		"aim":
			vx = 0.0
			if t < AIM - 10:
				face(dx)
			if t == AIM:
				var from := Vector2(x + facing * h * 0.4, y - h * 0.62)
				var to := (Vector2(x + facing * maxf(near, 40.0), p.y - 24.0) - from).normalized()
				var n := 3 if role == "elite" and power >= 3 else 1
				for i in n:
					var way := to.rotated((i - (n - 1) * 0.5) * 0.2) * 430.0
					world.shoot("bolt", from.x, from.y, way.x, way.y, dmg, 16.0, 70)
					world.shots[-1].hot = role == "elite" and power >= 4
				loaded = false
				world.emit("bow", x, y - 20.0)
			if t >= AIM + 16:
				set_state("chase")
		"reload":
			vx = 0.0
			if t % 24 == 10:
				world.emit("winch", x, y - 20.0)
			if t >= (WIND if beat == 0 else WIND * 2 / 3):
				loaded = true
				bow_wait = world.rng.randi_range(10, 50)
				facing = -facing
				set_state("chase")

func danger_in(p) -> int:
	if state == "aim" and t <= AIM:
		return AIM - t + int(maxf(0.0, absf(p.x - x) - 30.0) / 7.2)
	return super(p)

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if behind_wood(dir) and not immune():
		if heavy or kick:
			world.emit("wood", x, y - 26.0)
			super(world, amount * 0.5, dir, force, heavy, kick)
			if alive():
				facing = -facing
				open_ticks = 80
				open(world)
			return
		world.emit("wood", x, y - 26.0)
		super(world, maxf(1.0, amount * 0.15), dir, 0.0)
		return
	super(world, amount, dir, force, heavy, kick)

func call_help(world) -> void:
	help(world, "deserter", [-1, 1])
