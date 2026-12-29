extends "res://sim/cook_sim.gd"
## A thin monk with a pen as long as a spear. Two stabs, a wide stroke, and then he writes on the floor (red): the line
## burns when it is finished. While he writes he does not look up.

const WRITE := 46
var write_wait := 60

func _body(big: bool) -> void:
	species = "scribe"
	spine = true
	w = 30.0 if big else 20.0
	h = 92.0 if big else 61.0
	max_hp = 590.0 if big else 282.0
	dmg = 126.0
	speed = 84.0 if big else 72.0
	tough = 18.0
	sight = 270.0
	call_sound = "scribe"
	var k := 1.4 if big else 1.0
	attacks = {
		"stab": {"wind": 28, "hit": 5, "reach": 72.0 * k, "tall": 46.0 * k, "low": 16.0, "rest": 34, "push": 170.0, "next": ["again", 65]},
		"again": {"wind": 18, "hit": 5, "reach": 74.0 * k, "tall": 46.0 * k, "low": 16.0, "dmg": 0.85, "rest": 38, "push": 160.0, "next": ["stroke", 40]},
		"stroke": {"wind": 32, "hit": 6, "reach": 66.0 * k, "tall": 58.0 * k, "low": 2.0, "dmg": 1.15, "rest": 52, "push": 120.0},
	}

func _always(_world, _p) -> void:
	write_wait = maxi(0, write_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	var many: int = busy_ones(world)
	follow(p, dx, near, 58.0 if many < 2 else 128.0, speed)
	if not level_with(p):
		return
	if write_wait == 0 and near < 190.0 and near > 40.0 and not world.enemies.any(func(e): return e != self and e.species == species and e.alive() and e.state == "write"):
		write_wait = world.rng.randi_range(230, 340)
		set_state("write")
		world.emit("scribe", x, y - 30.0)
	elif many < 2 and near < blow("stab").reach - 6.0:
		start(world, "stab" if world.rng.randi_range(1, 100) <= 72 else "stroke")

func busy_ones(world) -> int:
	return world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state in ["windup", "strike"]).size()

func _special(world, _p, dx: float, _near: float) -> void:
	vx = 0.0
	if state != "write":
		return
	if t < 8:
		face(dx)
	if t == 14:
		world.library.on = true
		var long := 190.0 if role != "elite" else 270.0
		world.library.write(x + 18.0 if facing > 0 else x - 18.0 - long, long, y, dmg * 1.05)
		if role == "elite" and power >= 3: # and one behind him
			world.library.write(x - 18.0 - long * 0.6 if facing > 0 else x + 18.0, long * 0.6, y, dmg * 1.05, 16)
	if t >= WRITE + 40:
		cooldown = 10
		set_state("chase")

func danger_in(p) -> int:
	if state == "write":
		var left := 14 + 58 - t
		return left if left >= 0 and (p.x - x) * facing > 0.0 else -1
	return super(p)

func call_help(world) -> void:
	help(world, "inkling", [-1, 1])
