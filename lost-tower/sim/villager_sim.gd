extends "res://sim/enemy_sim.gd"
## Slow and strong. It stands up once more unless you hit it on the ground or kill it with a heavy swing.
## From 3x the Elite smashes the floor and sends waves both ways.

var stood_up := false
var slam_wait := 100

func _body(big: bool) -> void:
	species = "villager"
	w = 32.0 if big else 18.0
	h = 74.0 if big else 44.0
	max_hp = 62.0 if big else 53.0
	dmg = 18.0
	speed = 36.0
	windup = 36
	tough = 18.0
	spine = true
	stood_up = role == "minion"
	if big:
		speed = 58.0
		windup = 34
		if power >= 4:
			speed = 78.0
			windup = 27

func tick(world) -> void:
	clock()
	slam_wait = maxi(0, slam_wait - 1)
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if not common(world):
		match state:
			"buried":
				vx = 0.0
				if near < 74.0 and absf(p.y - y) < 60.0 and p.state != "dead":
					face(dx)
					set_state("rise")
					world.emit("dirt", x, y)
			"rise":
				vx = 0.0
				if t >= 44:
					set_state("chase")
			"idle":
				vx = 0.0
				if near < 210.0 and absf(p.y - y) < 120.0 and p.state != "dead":
					set_state("chase")
			"chase":
				if p.state == "dead":
					set_state("idle")
				else:
					face(dx)
					vx = facing * speed if near > w * 0.6 else 0.0
					if grounded and blocked:
						vy = -290.0
					elif grounded and p.y > y + 30.0 and p.grounded:
						drop = 8
					if grounded and cooldown == 0 and absf(p.y - y) < 50.0:
						if big and power >= 3 and slam_wait == 0:
							set_state("raise")
							world.emit("moan", x, y)
						elif near < (92.0 if big else 58.0):
							set_state("windup")
							world.emit("moan", x, y)
			"windup":
				vx = 0.0
				if t >= windup:
					struck = false
					vx = facing * (190.0 if big else 130.0)
					set_state("strike")
			"strike":
				vx *= 0.86
				if t <= 7:
					strike(world, ahead(92.0 if big else 58.0, h * 0.9, 8.0))
				if t >= 12:
					set_state("recover")
			"raise":
				vx = 0.0
				if t >= slam_ticks():
					struck = false
					strike(world, ahead(80.0, 70.0), 1.2, "heavy")
					for side in [-1, 1]:
						world.shoot("wave", x + side * 40.0, y - 5.0, side * 175.0, 0.0, dmg * 0.75, 0.0, 95)
					world.emit("slam", x + facing * 40.0, y)
					slam_wait = 210 + world.rng.randi_range(0, 80)
					set_state("recover")
			"recover":
				vx *= 0.8
				if t >= ((28 if power >= 4 else 42) if big else 44):
					cooldown = world.rng.randi_range(6, 34)
					set_state("chase")
			"down":
				vx *= 0.85
				if t >= 170:
					hp = roundf(max_hp * 0.4)
					stood_up = true
					set_state("rise")
					world.emit("moan", x, y)
	move(world.level, Rules.DT)

func slam_ticks() -> int:
	return 34 if power >= 4 else 44

func danger_in(_p) -> int:
	return slam_ticks() - t if state == "raise" else -1

func immune() -> bool:
	return super() or state == "buried" or (state == "rise" and not stood_up and t < 20)

func steady() -> bool:
	return state in ["strike", "rise"] or super()

func die(world, dir: int, heavy: bool) -> void:
	if role != "elite" and not stood_up and state != "down" and not heavy:
		hp = 1.0
		vx = dir * 70.0
		set_state("down")
		world.emit("collapse", x, y)
		return
	super(world, dir, heavy)

func call_help(world) -> void:
	var at := clampf(world.player.x + world.player.facing * 80.0, 60.0, world.level.width - 60.0)
	world.spawn("villager", at, Rules.GROUND, "rise", "minion")
