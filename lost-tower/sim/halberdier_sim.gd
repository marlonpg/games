extends "res://sim/soldier_sim.gd"
## Tall, in broken plate, with a halberd as long as the room is wide. His blade cuts far away from him: the safe place is
## close to his chest, until he kicks. From 3x the Elite turns with it twice, from 4x the floor shakes.

func _body(big: bool) -> void:
	species = "halberdier"
	spine = true
	w = 34.0 if big else 23.0
	h = 96.0 if big else 65.0
	max_hp = 340.0 if big else 205.0
	dmg = 48.0
	speed = 56.0 if big else 46.0
	tough = 30.0
	call_sound = "grunt"
	var k := 1.4 if big else 1.0
	attacks = {
		"hew": {"wind": 33, "hit": 6, "reach": 88.0 * k, "rest": 44, "push": 70.0, "next": ["reap", 45]},
		"reap": {"wind": 34, "hit": 7, "reach": 92.0 * k, "tall": 28.0, "low": 0.0, "dmg": 0.9, "kind": "heavy", "both": true, "rest": 50, "push": 0.0, "next": ["reap", 60] if big and power >= 3 else []},
		"fell": {"wind": 48, "hit": 5, "reach": 82.0 * k, "tall": h + 14.0, "dmg": 1.45, "kind": "heavy", "rest": 72, "push": 50.0},
		"kick": {"wind": 20, "hit": 5, "reach": 40.0 * k, "tall": 44.0 * k, "dmg": 0.45, "kind": "heavy", "rest": 26, "push": 40.0},
	}

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 60.0 if role != "elite" else 84.0, pace())
	if not level_with(p):
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 32.0 * (1.4 if role == "elite" else 1.0):
		start(world, "kick" if roll <= 60 else "reap")
	elif near < blow("hew").reach - 8.0:
		start(world, "fell" if roll <= 30 else ("reap" if roll <= 50 else "hew"))

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	if act in ["hew", "fell"] and absf(world.player.x - x) < 30.0 * (1.4 if role == "elite" else 1.0): # only the shaft
		scale *= 0.35
	var was := struck
	super(world, box, scale, kind)
	if act == "kick" and struck and not was and world.player.state != "dead":
		world.player.vx = facing * 280.0

func _lands(world, _p) -> void:
	if act == "fell":
		world.emit("chop", x + facing * 62.0, y)
		if role == "elite" and power >= 4:
			for side in [-1, 1]:
				world.shoot("wave", x + facing * 60.0, y - 6.0, side * 210.0, 0.0, dmg * 0.6, 0.0, 46)

func call_help(world) -> void:
	help(world, "arbalest", [-1, 1])
