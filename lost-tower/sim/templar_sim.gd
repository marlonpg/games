extends "res://sim/cook_sim.gd"
## A knight with a sword as tall as you. Slow, and every blow is one too many. Sometimes he puts the sword in front of
## him and swears: whoever strikes him then gets the answer at once (red). After the oath his arms are heavy.

const OATH := 92
var oath_wait := 90

func _body(big: bool) -> void:
	species = "templar"
	spine = true
	w = 36.0 if big else 24.0
	h = 106.0 if big else 71.0
	max_hp = 1248.0 if big else 611.0
	dmg = 224.0
	speed = 66.0 if big else 54.0
	tough = 38.0
	sight = 280.0
	call_sound = "templar"
	var k := 1.4 if big else 1.0
	attacks = {
		"cleave": {"wind": 40, "hit": 6, "reach": 88.0 * k, "tall": 64.0 * k, "low": 4.0, "rest": 44, "push": 150.0, "steps": 13, "next": ["back", 60]},
		"back": {"wind": 28, "hit": 6, "reach": 86.0 * k, "tall": 56.0 * k, "low": 0.0, "dmg": 0.9, "rest": 48, "push": 150.0, "steps": 13, "next": ["fall", 40]},
		"fall": {"wind": 52, "hit": 6, "reach": 90.0 * k, "tall": 110.0 * k, "low": 0.0, "dmg": 1.45, "kind": "heavy", "rest": 76, "push": 80.0, "steps": 12},
		"answer": {"wind": 17, "hit": 7, "reach": 94.0 * k, "tall": 80.0 * k, "low": 0.0, "dmg": 1.35, "kind": "heavy", "both": true, "rest": 62, "push": 0.0, "steps": 14},
	}

func _always(_world, _p) -> void:
	oath_wait = maxi(0, oath_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 64.0 if role != "elite" else 88.0, speed)
	if not level_with(p):
		return
	if oath_wait == 0 and near < 130.0:
		oath_wait = world.rng.randi_range(270, 400)
		set_state("oath")
		world.emit("oath", x, y - 40.0)
	elif near < blow("cleave").reach - 8.0:
		start(world, "fall" if world.rng.randi_range(1, 100) <= 26 else "cleave")

func _lands(world, _p) -> void:
	if act in ["fall", "answer"]:
		world.emit("slam", x + facing * 60.0, y)

func _special(_world, _p, dx: float, _near: float) -> void:
	vx = 0.0
	if state == "oath":
		if t < 12:
			face(dx)
		if t >= OATH: # it is said. Now he is tired
			rest = 58
			act = "cleave"
			set_state("recover")

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if state == "oath" and t > 6 and not kick:
		hp -= maxf(1.0, roundf(amount * 0.12))
		flash = 5
		world.freeze = 5
		world.emit("oath_struck", x, y - h * 0.6)
		if hp > 0.0:
			face(world.player.x - x)
			start(world, "answer")
			return
	super(world, amount, dir, force, heavy, kick)

func steady() -> bool:
	return state == "oath" or super()

func call_help(world) -> void:
	help(world, "penitent", [-1, 1])
