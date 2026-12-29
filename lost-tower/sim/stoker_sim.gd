extends "res://sim/cook_sim.gd"
## Black with soot. He feeds the ovens and throws embers that light the grease. Fire does not hurt him. From 3x the Elite
## throws to both sides, from 4x his shovel burns the floor.

var coal_wait := 50

func _body(big: bool) -> void:
	species = "stoker"
	fireproof = true
	spine = true
	w = 30.0 if big else 20.0
	h = 84.0 if big else 56.0
	max_hp = 201.0 if big else 90.0
	dmg = 28.0
	speed = 62.0 if big else 50.0
	tough = 16.0
	call_sound = "cough"
	var k := 1.4 if big else 1.0
	attacks = {
		"swing": {"wind": 28, "hit": 6, "reach": 60.0 * k, "rest": 36, "push": 120.0, "next": ["turn", 45]},
		"turn": {"wind": 20, "hit": 6, "reach": 60.0 * k, "dmg": 0.9, "rest": 40, "push": 120.0},
		"rush": {"wind": 32, "hit": 22, "reach": 36.0 * k, "tall": 40.0 * k, "dmg": 1.15, "kind": "heavy", "rest": 54, "push": 300.0, "steps": 24},
	}

func _always(_world, _p) -> void:
	coal_wait = maxi(0, coal_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 48.0 if coal_wait > 0 else 130.0, speed)
	if coal_wait == 0 and near > 70.0 and near < 290.0 and grounded and cooldown == 0:
		set_state("coal")
		world.emit("cough", x, y)
	elif not level_with(p):
		pass
	elif near < blow("swing").reach - 6.0:
		start(world, "swing")
	elif near > 90.0 and near < 180.0 and world.rng.randi_range(1, 100) <= 3:
		start(world, "rush")

func _lands(world, _p) -> void:
	if role == "elite" and power >= 4 and act != "rush":
		world.add_fire(x + facing * 60.0, 70.0, 100, y)

func _special(world, _p, dx: float, _near: float) -> void:
	if state == "coal":
		vx = 0.0
		if t < 24:
			face(dx)
		if t == 36:
			for side in ([facing, -facing] if role == "elite" and power >= 3 else [facing]):
				for i in 3:
					world.shoot("ember", x + side * 20.0, y - h * 0.7, side * (95.0 + 68.0 * i), -190.0 - 12.0 * i, dmg * 0.55, 390.0, 150)
			world.emit("coal", x, y)
		if t >= 72:
			coal_wait = world.rng.randi_range(190, 320)
			set_state("chase")
