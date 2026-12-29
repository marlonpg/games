extends "res://sim/cook_sim.gd"
## She binds books, and the leather comes from somewhere. Shears from both sides. Her needle flies on a thread (red), and
## pulls you to her. Then comes the press.

var needle_wait := 70

func _body(big: bool) -> void:
	species = "binder"
	spine = true
	w = 40.0 if big else 27.0
	h = 92.0 if big else 62.0
	max_hp = 760.0 if big else 384.0
	dmg = 133.0
	speed = 60.0 if big else 50.0
	tough = 30.0
	sight = 280.0
	call_sound = "binder"
	var k := 1.4 if big else 1.0
	attacks = {
		"snip": {"wind": 31, "hit": 6, "reach": 58.0 * k, "tall": 52.0 * k, "low": 6.0, "rest": 36, "push": 150.0, "next": ["snap", 60]},
		"snap": {"wind": 22, "hit": 6, "reach": 60.0 * k, "tall": 52.0 * k, "low": 6.0, "dmg": 0.9, "rest": 42, "push": 150.0, "next": ["press", 30]},
		"press": {"wind": 46, "hit": 6, "reach": 58.0 * k, "tall": 70.0 * k, "low": 0.0, "dmg": 1.5, "kind": "heavy", "rest": 72, "push": 60.0},
	}

func _always(_world, _p) -> void:
	needle_wait = maxi(0, needle_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 44.0 if role != "elite" else 64.0, speed)
	if needle_wait == 0 and near > 84.0 and near < 215.0 and absf(p.y - y) < 40.0 and grounded and cooldown == 0:
		set_state("needle")
		world.emit("thread", x, y - 30.0)
	elif near < blow("snip").reach - 5.0 and level_with(p):
		start(world, "press" if world.rng.randi_range(1, 100) <= 28 else "snip")

func _lands(world, _p) -> void:
	if act == "press":
		world.emit("slam", x + facing * 40.0, y)
		world.library.noise(world, x + facing * 40.0, y, 0.9)

func _special(world, p, dx: float, near: float) -> void:
	match state:
		"needle":
			vx = 0.0
			if t < 26:
				face(dx)
			if t == 38:
				world.shoot("needle", x + facing * 18.0, y - (26.0 if role != "elite" else 34.0), facing * 400.0, 0.0, dmg * 0.4, 0.0, 34)
				world.shots[-1].by = self
				world.emit("needle", x, y - 30.0)
			if t >= 86:
				needle_wait = world.rng.randi_range(210, 330)
				set_state("chase")
		"pull": # you can roll as soon as you stand again
			vx = 0.0
			if near > 42.0 and p.state in ["hurt", "guard", "broken"] and t < 40:
				p.x -= signf(dx) * minf(6.5, near - 40.0)
			else:
				needle_wait = world.rng.randi_range(230, 350)
				face(dx)
				start(world, "press")
				t = 12

func hooked() -> void:
	if alive() and state == "needle":
		set_state("pull")

func danger_in(p) -> int:
	if state == "needle" and t <= 38:
		return 38 - t + int(maxf(0.0, absf(p.x - x) - 24.0) / 6.6)
	return super(p)

func steady() -> bool:
	return state in ["needle", "pull"] or super()

func call_help(world) -> void:
	help(world, "inkling", [-1, 1])
