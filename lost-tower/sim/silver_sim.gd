extends "res://sim/cook_sim.gd"
## A Silver Knight, polished like a mirror. A light blow on his shield runs back into your own arms. Kick, strike heavy,
## or come from behind. From 4x the Elite throws part of the pain back too.

func _body(big: bool) -> void:
	species = "silver"
	spine = true
	w = 34.0 if big else 23.0
	h = 90.0 if big else 61.0
	max_hp = 370.0 if big else 210.0
	dmg = 45.0
	speed = 62.0 if big else 54.0
	tough = 26.0
	call_sound = "plates"
	var k := 1.4 if big else 1.0
	attacks = {
		"cut": {"wind": 31, "hit": 6, "reach": 64.0 * k, "rest": 40, "push": 120.0, "next": ["back", 50]},
		"back": {"wind": 21, "hit": 6, "reach": 66.0 * k, "dmg": 0.9, "rest": 44, "push": 130.0},
		"bash": {"wind": 22, "hit": 5, "reach": 42.0 * k, "tall": 48.0 * k, "dmg": 0.5, "kind": "heavy", "rest": 26, "push": 150.0},
		"fell": {"wind": 47, "hit": 5, "reach": 68.0 * k, "tall": h + 12.0, "dmg": 1.5, "kind": "heavy", "rest": 68, "push": 60.0},
	}

func guarding(dir: int) -> bool:
	return dir == -facing and grounded and state in ["idle", "chase", "windup"] and not (state == "windup" and t > windup / 2)

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 44.0 if role != "elite" else 62.0, speed)
	if not level_with(p):
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 38.0 * (1.4 if role == "elite" else 1.0) and roll <= 45:
		start(world, "bash")
	elif near < blow("cut").reach - 6.0:
		start(world, "fell" if roll > 78 else "cut")

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	var before := struck
	super(world, box, scale, kind)
	if act == "bash" and struck and not before and world.player.state != "dead":
		world.player.vx = facing * 290.0

func _lands(world, _p) -> void:
	if act == "fell":
		world.emit("chop", x + facing * 48.0, y)
		if role == "elite" and power >= 3:
			for side in [-1, 1]:
				world.shoot("wave", x + facing * 50.0, y - 6.0, side * 210.0, 0.0, dmg * 0.6, 0.0, 46)

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if immune():
		return
	if guarding(dir):
		var p = world.player
		if heavy or kick: # it goes through, and his arm goes down
			world.emit("plate_bends", x + facing * 14.0, y - h * 0.6)
			super(world, amount * 0.6, dir, force * 1.6, heavy, kick)
			if alive() and state in ["idle", "chase", "windup"]:
				rest = 34
				set_state("recover")
			return
		world.emit("ring_back", x + facing * 14.0, y - h * 0.6)
		if absf(p.x - x) < 90.0 and p.state == "attack":
			p.stamina = maxf(0.0, p.stamina - 14.0)
			p.vx = -p.facing * 130.0
			if role == "elite" and power >= 4:
				p.cut(world, minf(24.0, amount * 0.2))
		super(world, maxf(1.0, amount * 0.12), dir, 0.0)
		return
	super(world, amount, dir, force, heavy, kick)
