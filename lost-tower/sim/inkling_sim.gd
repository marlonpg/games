extends "res://sim/cook_sim.gd"
## A drop of ink with hands. There are always many. In the light of a lamp it dries: it is slow, and every blow hurts it
## more. Where one dies, it leaves a puddle.

var gone := false

func _body(big: bool) -> void:
	species = "inkling"
	fireproof = false
	w = 40.0 if big else 23.0
	h = 52.0 if big else 29.0
	max_hp = 460.0 if big else 158.0
	dmg = 97.0
	speed = 142.0 if big else 132.0
	tough = 8.0
	sight = 260.0
	stagger = 18
	call_sound = "inkling"
	attacks = {
		"claw": {"wind": 20, "hit": 5, "reach": 54.0 if big else 36.0, "dmg": 0.8, "rest": 28, "push": 170.0, "steps": 9, "next": ["claw", 60 if big and power >= 3 else 25]},
		"pounce": {"wind": 27, "leap": 360.0 if big else 300.0, "up": -220.0, "dmg": 1.1, "rest": 46},
	}

func dry(world) -> bool:
	return world.library.in_light(x, y)

func _always(world, _p) -> void:
	if state == "dead" and not gone and t >= 20:
		gone = true
		world.library.on = true
		world.library.spill(x, 120.0 if role == "elite" else 46.0, y, 720 if role == "elite" else 420)
		world.emit("ink_spills", x, y)

func _hunt(world, p, dx: float, near: float) -> void:
	var lit := dry(world)
	var many: int = world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state in ["windup", "strike", "leap"]).size()
	if (many >= 2 or cooldown > 0 or lit and many >= 1) and near < 110.0: # they run round him in a ring
		var way := 1.0 if (world.ticks / 52 + id) % 2 == 0 else -1.0
		vx = move_toward(vx, way * speed * (0.6 if not lit else 0.3), 16.0)
		facing = 1 if dx > 0.0 else -1
		return
	follow(p, dx, near, 27.0, speed * (1.0 if not lit else 0.5))
	if not level_with(p):
		return
	if near < blow("claw").reach + 4.0:
		start(world, "claw")
	elif near > 74.0 and near < 160.0 and not lit and world.rng.randi_range(1, 100) <= 9:
		start(world, "pounce")

func _lands(world, _p) -> void:
	if role == "elite" and act == "pounce" and power >= 3:
		world.library.on = true
		world.library.spill(x, 80.0, y, 420)

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	super(world, roundf(amount * (1.45 if dry(world) else 1.0)), dir, force, heavy, kick)
