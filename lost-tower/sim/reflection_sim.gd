extends "res://sim/cook_sim.gd"
## You, a moment too late. It does what you did a second ago: you strike, it strikes; you roll, it rolls. When you do
## nothing for a while, it begins by itself.

const LATE := 62
const ROLL := 28
const GUARD := 44
var queue := []       # [tick, deed]
var heard := 0        # the last deed it saw
var bored := 0

func _body(big: bool) -> void:
	species = "reflection"
	spine = true
	w = 16.0
	h = 45.0
	max_hp = 240.0 if big else 126.0
	dmg = 34.0
	speed = 100.0
	tough = 13.0
	sight = 300.0
	attacks = {
		"slash": {"wind": 20, "hit": 5, "reach": 52.0, "rest": 24, "push": 160.0},
		"heavy": {"wind": 36, "hit": 6, "reach": 60.0, "dmg": 1.45, "kind": "heavy", "rest": 46, "push": 210.0},
	}

func _always(world, _p) -> void:
	bored += 1
	for d: Array in world.glass.deeds:
		if d[0] > heard:
			heard = d[0]
			if state != "idle":
				queue.append([d[0] + LATE, d[1]])
	if queue.size() > 3: # it cannot keep up with somebody who only hacks away
		queue.pop_front()

func guarding(dir: int) -> bool:
	return state == "guard" and dir == -facing

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 40.0, speed)
	if not grounded:
		return
	if not queue.is_empty() and world.ticks >= queue[0][0]:
		var deed: String = queue.pop_front()[1]
		if near < 120.0 and absf(p.y - y) < 48.0:
			bored = 0
			match deed:
				"roll":
					set_state("roll")
				"guard":
					set_state("guard")
				_:
					start(world, deed)
	elif bored > 100 and near < 50.0 and level_with(p):
		bored = 0
		start(world, "slash")

func _special(world, _p, dx: float, _near: float) -> void:
	match state:
		"born":
			vx = facing * 34.0
			if t >= 34:
				heard = world.ticks
				set_state("chase")
		"roll":
			vx = facing * lerpf(250.0, 100.0, t / float(ROLL))
			if t >= ROLL:
				face(dx)
				set_state("chase")
		"guard":
			vx = 0.0
			if t % 8 == 0:
				face(dx)
			if t >= GUARD:
				set_state("chase")

func immune() -> bool:
	return super() or state == "born" or state == "roll" and t >= 2 and t <= 19

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if guarding(dir) and not immune():
		if not heavy and not kick:
			world.emit("ring_back", x + facing * 12.0, y - 30.0)
			super(world, maxf(1.0, amount * 0.15), dir, 0.0)
			return
		set_state("chase")
	super(world, amount, dir, force, heavy, kick)

func die(world, dir: int, heavy: bool) -> void:
	super(world, dir, heavy)
	world.emit("shatters", x, y - 24.0)
	world.glass.scatter(x, 40.0, y if grounded else Rules.GROUND, 300)
