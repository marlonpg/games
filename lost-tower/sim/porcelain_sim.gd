extends "res://sim/cook_sim.gd"
## A dancer of porcelain with a rapier. She steps back when you swing, and answers into your open side. When half of her is
## broken off, the dance gets faster. From 3x the Elite lunges again and again.

const STEP := 17
var step_wait := 0
var cracked := false

func _body(big: bool) -> void:
	species = "porcelain"
	spine = true
	w = 24.0 if big else 16.0
	h = 82.0 if big else 55.0
	max_hp = 290.0 if big else 128.0
	dmg = 37.0
	speed = 104.0 if big else 92.0
	tough = 11.0
	call_sound = "steps"
	var k := 1.4 if big else 1.0
	attacks = {
		"stab": {"wind": 23, "hit": 4, "reach": 72.0 * k, "tall": 46.0 * k, "low": 14.0, "rest": 28, "push": 170.0, "next": ["again", 55]},
		"again": {"wind": 14, "hit": 4, "reach": 74.0 * k, "tall": 46.0 * k, "low": 14.0, "dmg": 0.8, "rest": 30, "push": 150.0, "next": ["third", 50]},
		"third": {"wind": 17, "hit": 5, "reach": 82.0 * k, "tall": 50.0 * k, "low": 12.0, "dmg": 1.1, "rest": 48, "push": 230.0},
		"lunge": {"wind": 34, "hit": 13, "reach": 64.0 * k, "tall": 42.0 * k, "low": 10.0, "dmg": 1.3, "kind": "heavy", "rest": 54, "push": 420.0, "steps": 18, "next": ["lunge", 60] if big and power >= 3 else []},
	}

func pace() -> float:
	return speed * (1.25 if cracked else 1.0)

func blow(name := "") -> Dictionary:
	var a := super(name)
	if cracked:
		a.rest = int(a.rest * 0.75)
	return a

func _always(_world, _p) -> void:
	step_wait = maxi(0, step_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	var busy: int = world.enemies.filter(func(e): return e != self and e.species == "porcelain" and e.alive() and e.state in ["windup", "strike"]).size()
	var want := 58.0 if role != "elite" else 80.0
	if near < 84.0 and step_wait == 0 and grounded and p.state == "attack" and p.t < p.act.windup + 3 and (p.x - x) * p.facing < 0.0:
		step_wait = 60
		if world.rng.randi_range(1, 100) <= (45 if role != "elite" else 60):
			set_state("step")
			world.emit("steps", x, y)
			return
	follow(p, dx, near, want if busy < 2 else 120.0, pace())
	if near < want - 20.0 and grounded and not blocked:
		vx = -facing * pace() * 0.7
	if not level_with(p) or busy >= 2:
		return
	if near < blow("stab").reach - 6.0:
		start(world, "stab")
	elif near > 96.0 and near < 190.0 and world.rng.randi_range(1, 100) <= 3:
		start(world, "lunge")

func _special(world, _p, dx: float, _near: float) -> void:
	if state == "step":
		vx = -facing * lerpf(330.0, 90.0, t / float(STEP))
		if t >= STEP:
			face(dx)
			start(world, "third" if world.rng.randi_range(0, 1) == 0 else "stab")

func _wounded(world) -> void:
	super(world)
	if not cracked and hp < max_hp * 0.5:
		cracked = true
		world.emit("cracks", x, y - h * 0.8)
