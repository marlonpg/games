extends "res://sim/flyer_sim.gd"
## A moth as big as a dog, with a face on its back. It shakes dust over you, then it comes down.

const SHED := 30

func _body(big: bool) -> void:
	species = "moth"
	w = 38.0 if big else 24.0
	h = 30.0 if big else 19.0
	max_hp = 240.0 if big else 82.0
	dmg = 52.0
	many = 2
	windup = 30
	fast = 270.0
	calm = 100.0
	tough = 6.0
	stagger = 24
	open_ticks = 90
	sight = 230.0
	high = 74.0
	wide = 60.0
	rest = 60
	cry = "moth"

func _attack(world, p) -> void:
	if absf(p.x - x) < 60.0 and y < p.y - 50.0 and world.garden.clouds.size() < 5 and world.rng.randi_range(1, 100) <= 45:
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
			world.shoot("dust", x, y + 6.0, 0.0, 40.0, 0.0, 160.0, 120)
			world.emit("shed", x, y)
		if t >= SHED + 14:
			cooldown = world.rng.randi_range(40, 90)
			set_state("chase")
		move(world.level, Rules.DT)
		return
	super(world)
