extends "res://sim/cook_sim.gd"
## Tall, thin, with a sack over his head. The cleaver goes left and right, or down into the floor, where it sticks.
## His hook flies out of the dark and pulls you to him. From 3x the Elite throws it twice, from 4x he cuts three times.

var hook_wait := 40
var hooks := 0
var caught := 0      # ticks he has been pulling

func _body(big: bool) -> void:
	species = "butcher"
	spine = true
	w = 32.0 if big else 22.0
	h = 92.0 if big else 62.0
	max_hp = 192.0 if big else 117.0
	dmg = 35.0
	speed = 58.0 if big else 44.0
	tough = 26.0
	call_sound = "grunt"
	var k := 1.4 if big else 1.0
	attacks = {
		"slice": {"wind": 30, "hit": 6, "reach": 60.0 * k, "rest": 40, "push": 120.0, "next": ["back", 50]},
		"back": {"wind": 22, "hit": 6, "reach": 60.0 * k, "dmg": 0.9, "rest": 44, "push": 120.0, "next": ["slice", 40] if big and power >= 4 else []},
		"chop": {"wind": 44, "hit": 5, "reach": 54.0 * k, "tall": h + 12.0, "dmg": 1.45, "kind": "heavy", "rest": 66, "push": 60.0},
	}

func _always(_world, _p) -> void:
	hook_wait = maxi(0, hook_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 46.0 if role != "elite" else 66.0, speed)
	if hook_wait == 0 and near > 90.0 and near < 210.0 and absf(p.y - y) < 40.0 and grounded and cooldown == 0:
		hooks = 1 if role == "elite" and power >= 3 else 0
		set_state("hook")
		world.emit("chain", x, y)
	elif near < blow("slice").reach - 4.0 and level_with(p):
		start(world, "chop" if world.rng.randi_range(1, 100) <= 36 else "slice")

func _lands(world, _p) -> void:
	if act == "chop":
		world.emit("chop", x + facing * 40.0, y)

func _special(world, p, dx: float, near: float) -> void:
	match state:
		"hook":
			vx = 0.0
			if t < 26:
				face(dx)
			if t == 38:
				world.shoot("hook", x + facing * 16.0, y - (24.0 if role != "elite" else 30.0), facing * 390.0, 0.0, dmg * 0.45, 0.0, 34)
				world.shots[-1].by = self
				world.emit("hook", x, y)
			if t >= 84:
				if hooks > 0:
					hooks -= 1
					state = "hook"
					t = 16
					return
				hook_wait = world.rng.randi_range(200, 330)
				set_state("chase")
		"pull": # you can roll as soon as you stand again
			vx = 0.0
			if near > 40.0 and p.state in ["hurt", "guard", "broken"] and t < 40:
				p.x -= signf(dx) * minf(6.5, near - 38.0)
			else:
				hook_wait = world.rng.randi_range(220, 340)
				face(dx)
				start(world, "chop")
				t = 14

func hooked() -> void:
	if alive() and state == "hook":
		hooks = 0
		set_state("pull")

func danger_in(p) -> int:
	if state == "hook" and t <= 38:
		return 38 - t + int(maxf(0.0, absf(p.x - x) - 24.0) / 6.5)
	return super(p)

func steady() -> bool:
	return state in ["hook", "pull"] or super()

func call_help(world) -> void:
	help(world, "scullion", [-1, 1])
