extends "res://sim/flyer_sim.gd"
## It lives where the water never goes away. It needs no eyes: it feels you swim.

func _body(_big: bool) -> void:
	species = "lamprey"
	w = 40.0
	h = 16.0
	max_hp = 66.0
	dmg = 20.0
	windup = 30
	tough = 9.0
	stagger = 24
	fast = 250.0
	calm = 70.0
	high = 10.0
	wide = 92.0
	many = 1
	rest = 60
	open_ticks = 100
	swim = 1.0
	cry = "eel_gurgle"

func tick(world) -> void:
	super(world)
	if world.level.get("basins", []).is_empty() or not alive():
		return
	if wet < 26.0: # never out of the water
		vy = maxf(vy, 70.0)
	var was := x
	x += signf(vx) * 24.0
	var there := soak(world.level)
	x = was
	if there <= 0.0:
		vx = 0.0

func move(level: Dictionary, dt: float) -> void:
	sink = 20.0 if state in ["open", "held", "dead"] else vy
	super(level, dt)

func _bites(_world, p) -> void: # it holds on, and takes some of his breath
	if t < long - 6:
		p.air = maxf(0.0, p.air - 0.12)
	super(_world, p)
