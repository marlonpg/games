extends "res://sim/planted_sim.gd"
## One of the under-gardeners: a tall thin man with long shears. Two quick snips, and then the shears open wide (red):
## that one takes a third of you. Roll through it. From 3x the Elite runs with open shears.

func _body(big: bool) -> void:
	species = "pruner"
	spine = true
	w = 26.0 if big else 17.0
	h = 90.0 if big else 60.0
	max_hp = 410.0 if big else 192.0
	dmg = 88.0
	speed = 88.0 if big else 78.0
	tough = 14.0
	call_sound = "snip"
	var k := 1.4 if big else 1.0
	attacks = {
		"snip": {"wind": 27, "hit": 4, "reach": 62.0 * k, "tall": 50.0 * k, "low": 10.0, "rest": 34, "push": 150.0, "next": ["snap", 65]},
		"snap": {"wind": 15, "hit": 4, "reach": 62.0 * k, "tall": 50.0 * k, "low": 10.0, "dmg": 0.85, "rest": 34, "push": 150.0, "next": ["wide", 45]},
		"wide": {"wind": 42, "hit": 5, "reach": 70.0 * k, "tall": 54.0 * k, "low": 2.0, "dmg": 1.75, "kind": "heavy", "rest": 66, "push": 210.0},
		"run": {"wind": 32, "hit": 24, "reach": 54.0 * k, "tall": 50.0 * k, "low": 2.0, "dmg": 1.4, "kind": "heavy", "rest": 60, "push": 290.0, "steps": 30},
	}

func _hunt(world, p, dx: float, near: float) -> void:
	var many := busy(world, ["windup", "strike"])
	follow(p, dx, near, 50.0 if many < 2 else 116.0, speed)
	if not level_with(p) or many >= 2:
		return
	if near < blow("snip").reach - 4.0:
		start(world, "wide" if world.rng.randi_range(1, 100) <= 24 else "snip")
	elif role == "elite" and power >= 3 and near > 110.0 and near < 230.0 and world.rng.randi_range(1, 100) <= 4:
		start(world, "run")

func _lands(world, _p) -> void:
	world.emit("snip", x + facing * 30.0, y - 34.0)
