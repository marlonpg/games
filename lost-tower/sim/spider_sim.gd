extends "res://sim/enemy_sim.gd"
## Jumps at you. Some wait on the ceiling. From 3x the Elite spits.

var spit_wait := 120

func _body(big: bool) -> void:
	species = "spider"
	w = 54.0 if big else 26.0
	h = 36.0 if big else 18.0
	max_hp = 36.0
	dmg = 14.0
	speed = 52.0
	leap_speed = 250.0 if big else 185.0
	if big:
		speed = 66.0
		windup = 32
		if power >= 4:
			speed = 92.0
			windup = 24

func tick(world) -> void:
	clock()
	spit_wait = maxi(0, spit_wait - 1)
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if not common(world):
		match state:
			"hang":
				if near < 46.0 and p.y > y:
					set_state("drop")
					world.emit("hiss", x, y)
				return
			"idle":
				vx = 0.0
				if near < 200.0 and absf(p.y - y) < 120.0 and p.state != "dead":
					set_state("chase")
			"chase":
				if p.state == "dead":
					set_state("idle")
				else:
					face(dx)
					vx = facing * speed if near > w * 0.45 else 0.0
					if blocked and grounded:
						vy = -260.0
					if grounded and cooldown == 0 and near < (104.0 if big else 62.0) and absf(p.y - y) < 70.0:
						set_state("windup")
						world.emit("hiss", x, y)
					elif grounded and power >= 3 and spit_wait == 0 and near > 110.0:
						set_state("spit")
			"windup":
				vx = 0.0
				if t >= windup:
					struck = false
					vx = facing * leap_speed
					vy = -170.0
					set_state("leap")
			"leap":
				strike(world, rect().grow(3.0))
				if grounded and t > 5:
					set_state("recover")
					world.emit("land", x, y)
			"spit":
				vx = 0.0
				if t == 26:
					world.shoot("venom", x + facing * w * 0.5, y - h * 0.7, facing * clampf(near * 1.25, 150.0, 330.0), -120.0, dmg * 0.7)
					world.emit("spit", x, y)
				if t >= 46:
					spit_wait = 150 + world.rng.randi_range(0, 60)
					set_state("chase")
			"recover":
				vx *= 0.7
				if t >= (24 if power >= 4 else 38):
					cooldown = world.rng.randi_range(8, 40)
					set_state("chase")
	move(world.level, Rules.DT)

func steady() -> bool:
	return state == "leap" or super()
