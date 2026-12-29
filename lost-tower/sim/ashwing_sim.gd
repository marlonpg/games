extends "res://sim/flyer_sim.gd"
## The bones of a bird, with embers between its ribs. It lets some of them fall on you, and then it comes itself.

const SHED := 28

func _body(big: bool) -> void:
	species = "ashwing"
	fireproof = true
	w = 42.0 if big else 28.0
	h = 32.0 if big else 21.0
	max_hp = 300.0 if big else 108.0
	dmg = 62.0
	many = 2
	windup = 29
	fast = 305.0
	calm = 116.0
	tough = 7.0
	stagger = 24
	open_ticks = 90
	sight = 240.0
	high = 78.0
	wide = 66.0
	rest = 56
	cry = "ashwing"

func _attack(world, p) -> void:
	if absf(p.x - x) < 70.0 and y < p.y - 50.0 and world.rng.randi_range(1, 100) <= 45:
		set_state("shed")
		world.emit(cry, x, y)
		return
	super(world, p)

func tick(world) -> void:
	if state == "shed" and alive():
		clock()
		vx *= 0.9
		vy = move_toward(vy, 0.0, 6.0)
		weight = 0.0
		drop = 2
		if t == SHED:
			for i in [-1, 0, 1]:
				world.shoot("ember", x + i * 8.0, y + 6.0, i * 46.0, 30.0, dmg * 0.5, 260.0, 130)
			world.emit("spark", x, y)
		if t >= SHED + 14:
			cooldown = world.rng.randi_range(40, 90)
			set_state("chase")
		move(world.level, Rules.DT)
		return
	super(world)
