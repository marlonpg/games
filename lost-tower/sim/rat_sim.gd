extends "res://sim/enemy_sim.gd"
## Comes in packs, bites and runs away. From 3x the Elite charges across the room.

var away := 0
var rush_wait := 150

func _body(big: bool) -> void:
	species = "rat"
	w = 58.0 if big else 24.0
	h = 34.0 if big else 14.0
	max_hp = 46.0 if big else 22.0
	dmg = 15.0 if big else 8.5
	tough = 6.0
	speed = 112.0
	leap_speed = 265.0 if big else 215.0
	windup = 20
	if big:
		speed = 96.0
		windup = 30
		if power >= 4:
			speed = 120.0
			windup = 23

func tick(world) -> void:
	clock()
	rush_wait = maxi(0, rush_wait - 1)
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if not common(world):
		match state:
			"idle":
				vx = 0.0
				if near < 230.0 and absf(p.y - y) < 120.0 and p.state != "dead":
					set_state("chase")
			"chase":
				if p.state == "dead":
					set_state("idle")
				else:
					if near > 10.0:
						face(dx)
					vx = move_toward(vx, facing * speed if near > w * 0.5 else 0.0, 9.0)
					_climb(p)
					if grounded and cooldown == 0 and near < (112.0 if big else 56.0) and absf(p.y - y) < 60.0:
						set_state("windup")
						world.emit("squeak", x, y)
					elif big and grounded and power >= 3 and rush_wait == 0 and near > 120.0 and absf(p.y - y) < 40.0:
						set_state("rev")
						world.emit("squeak", x, y)
			"windup":
				vx = 0.0
				if t >= windup:
					struck = false
					vx = facing * leap_speed
					vy = -130.0
					set_state("leap")
			"leap":
				strike(world, rect().grow(3.0))
				if grounded and t > 5:
					set_state("recover")
			"recover":
				vx *= 0.75
				if t >= ((24 if power >= 4 else 40) if big else 28):
					cooldown = world.rng.randi_range(10, 30)
					# sometimes it runs, and never twice in a row, so it can be caught
					away = world.rng.randi_range(24, 48) if away == 0 and not (big and power >= 4) and world.rng.randi_range(1, 100) <= 55 else 0
					set_state("flee" if away > 0 else "chase")
			"flee":
				face(-dx)
				vx = move_toward(vx, facing * speed, 14.0)
				if blocked or t >= away:
					set_state("chase")
			"rev": # scratches the ground before the charge
				vx = -facing * 14.0
				if t >= rev_ticks():
					struck = false
					set_state("rush")
			"rush":
				vx = facing * 320.0
				strike(world, rect().grow(2.0), 1.15, "heavy")
				if blocked or t > 95:
					rush_wait = 200 + world.rng.randi_range(0, 80)
					if blocked: # it hit the wall: a free opening
						world.emit("slam", x + facing * w * 0.5, y)
						set_state("hurt")
						hurt_ticks = 62
					else:
						set_state("recover")
	move(world.level, Rules.DT)

func rev_ticks() -> int:
	return 30 if power >= 4 else 40

func danger_in(p) -> int:
	if state == "rev":
		return charge_in(p, rev_ticks() - t, 320.0)
	return charge_in(p, 0, 320.0) if state == "rush" and not struck and (p.x - x) * facing > 0.0 else -1

func _climb(p) -> void:
	if not grounded:
		return
	if blocked:
		vy = -290.0
	elif p.y < y - 36.0 and absf(p.x - x) < 60.0 and t % 40 == 0:
		vy = -300.0
	elif p.y > y + 30.0 and p.grounded:
		drop = 8

func steady() -> bool:
	return state == "leap" or super()

func call_help(world) -> void:
	for side in [-1, 1]:
		world.spawn("rat", clampf(x + side * 80.0, 40.0, world.level.width - 40.0), 70.0, "drop", "minion")
