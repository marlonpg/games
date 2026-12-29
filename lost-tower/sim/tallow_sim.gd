extends "res://sim/cook_sim.gd"
## A man of candle fat. He leaves grease where he walks. Below 45% health, or when fire touches him, his wick burns: then
## he is fast, lights everything under him, burns down slowly and bursts when he dies.

var lit := false
var kindle := 0      # the wick smokes for a moment first
var last_x := 0.0
var spit_wait := 100
var burst := false

func _body(big: bool) -> void:
	species = "tallow"
	fireproof = true
	w = 34.0 if big else 24.0
	h = 96.0 if big else 65.0
	max_hp = 174.0 if big else 120.0
	dmg = 27.0
	speed = 34.0 if big else 26.0
	tough = 38.0
	call_sound = "slurp"
	var k := 1.4 if big else 1.0
	attacks = {
		"swipe": {"wind": 28, "hit": 6, "reach": 56.0 * k, "dmg": 0.85, "rest": 38, "push": 110.0, "next": ["swipe", 35]},
		"slam": {"wind": 42, "hit": 6, "reach": 62.0 * k, "tall": h + 8.0, "dmg": 1.2, "kind": "heavy", "rest": 58, "push": 80.0},
	}

func ignite(world) -> void:
	if not lit and kindle == 0 and alive():
		kindle = 50
		world.emit("kindle", x, y - h)

func _always(world, _p) -> void:
	spit_wait = maxi(0, spit_wait - 1)
	if state == "dead":
		if lit and not burst and t == 40: # step back
			burst = true
			world.emit("burst", x, y)
			world.add_fire(x, 110.0, 150, y)
			if absf(world.player.x - x) < 70.0 and absf(world.player.y - y) < 70.0:
				world.player.take_hit(world, dmg * 1.3, 1 if world.player.x > x else -1, null, "wave")
		return
	if state == "idle":
		return
	if hp < max_hp * 0.45:
		ignite(world)
	if kindle > 0 and not lit:
		kindle -= 1
		if kindle == 0:
			lit = true
			kindle = 1
			world.emit("ignite", x, y - h)
	if absf(x - last_x) > (38.0 if lit else 74.0) and grounded:
		last_x = x
		if lit:
			world.add_fire(x, 40.0, 100, y)
		else:
			world.add_grease(x, 46.0, 800, y)
	if lit and t % 40 == 0:
		world.light(x, y)
		hp = maxf(1.0, hp - max_hp * 0.008)

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 40.0, speed * (2.2 if lit else 1.0))
	if near < blow("swipe").reach - 6.0 and level_with(p):
		start(world, "slam" if world.rng.randi_range(1, 100) <= 45 else "swipe")
	elif spit_wait == 0 and not lit and near > 90.0 and near < 260.0 and grounded:
		set_state("spit")
		world.emit("slurp", x, y)

func _lands(world, _p) -> void:
	if act == "slam":
		world.emit("slam", x + facing * 40.0, y)
		if lit:
			world.add_fire(x + facing * 50.0, 80.0, 110, y)
		else:
			world.add_grease(x + facing * 50.0, 70.0, 800, y)
		if role == "elite" and power >= 3:
			for side in [-1, 1]:
				world.shoot("wave", x + side * 40.0, y - 5.0, side * 170.0, 0.0, dmg * 0.6, 0.0, 70)

func _special(world, _p, dx: float, _near: float) -> void:
	if state == "spit":
		vx = 0.0
		if t < 22:
			face(dx)
		if t == 34:
			for i in (3 if role == "elite" else 1):
				world.shoot("tallow", x + facing * 14.0, y - h * 0.8, clampf(dx * (0.9 + i * 0.35), -330.0, 330.0), -170.0, dmg * 0.5, 400.0, 140)
			world.emit("spit", x, y - h * 0.8)
		if t >= 64:
			spit_wait = world.rng.randi_range(170, 300)
			set_state("chase")
