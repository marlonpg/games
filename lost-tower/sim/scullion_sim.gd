extends "res://sim/cook_sim.gd"
## A small bent ghoul with a pot on its head. Weak alone, but it is never alone. Two quick stabs, then it runs away and
## throws knives. From 3x the Elite throws pots of fat, from 4x they burn.

var throw_wait := 60
var knives := 1

func _body(big: bool) -> void:
	species = "scullion"
	spine = true
	w = 22.0 if big else 15.0
	h = 52.0 if big else 35.0
	max_hp = 150.0 if big else 53.0
	dmg = 28.0
	speed = 118.0 if big else 104.0
	tough = 7.0
	call_sound = "snicker"
	attacks = {
		"stab": {"wind": 18, "hit": 5, "reach": 46.0 if big else 33.0, "dmg": 0.8, "rest": 22, "push": 150.0, "steps": 8, "next": ["again", 55]},
		"again": {"wind": 13, "hit": 5, "reach": 46.0 if big else 33.0, "dmg": 0.8, "rest": 26, "push": 150.0},
	}

func _always(_world, _p) -> void:
	throw_wait = maxi(0, throw_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	var others: int = world.enemies.filter(func(e): return e != self and e.species == "scullion" and e.alive() and e.state in ["windup", "strike"]).size()
	follow(p, dx, near, 24.0 if others < 2 else 100.0, speed * (0.86 + 0.07 * (id % 5)))
	var throwing: int = world.enemies.filter(func(e): return e.species == "scullion" and e.state == "throw").size()
	if throw_wait == 0 and throwing == 0 and (role == "elite" or world.knife_wait == 0) and near > 84.0 and near < 260.0 and absf(p.y - y) < 110.0 and grounded and cooldown == 0:
		knives = [1, 1, 3, 3, 5, 5][power] if role == "elite" else 1
		set_state("throw")
		world.knife_wait = 50 # never a rain of knives
		world.emit("snicker", x, y)
	elif near < 36.0 * (1.4 if role == "elite" else 1.0) and level_with(p) and others < 2:
		start(world, "stab")

func _special(world, p, dx: float, near: float) -> void:
	match state:
		"throw":
			vx *= 0.7
			if t < 24:
				face(dx)
			if t == 28:
				var from := Vector2(x + facing * 12.0, y - h * 0.7)
				var to := (Vector2(p.x, p.y - 24.0) - from).normalized()
				if role == "elite" and power >= 3 and world.rng.randi_range(1, 100) <= 45:
					world.shoot("pot", from.x, from.y, clampf(dx * 1.05, -330.0, 330.0), -190.0, dmg * 0.8, 420.0, 120)
					world.shots[-1].hot = power >= 4
				else:
					for i in knives:
						var way := to.rotated((i - (knives - 1) * 0.5) * 0.16) * 245.0
						world.shoot("knife", from.x, from.y, way.x, way.y, dmg * 0.6, 20.0, 100)
				world.emit("knife", x, y)
			if t >= 46:
				throw_wait = world.rng.randi_range(120, 240) / (2 if role == "elite" else 1)
				cooldown = 10
				set_state("chase")
		"flee":
			face(-dx)
			vx = facing * speed * 1.15
			if blocked and grounded:
				vy = -300.0
			if t >= 34 or near > 150.0:
				throw_wait = mini(throw_wait, 40)
				set_state("chase")
	if state == "chase" and near < 1.0:
		vx = 0.0

func set_state(s: String) -> void:
	var before := state
	super(s)
	if s == "chase" and before == "recover": # it never stays after a blow
		state = "flee"
