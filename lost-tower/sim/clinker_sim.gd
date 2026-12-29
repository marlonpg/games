extends "res://sim/cook_sim.gd"
## A child of slag and coal. There are always many. Where one dies, the floor burns for a moment.

var gone := false
var thrown := 0

func _body(big: bool) -> void:
	species = "clinker"
	fireproof = true
	w = 40.0 if big else 23.0
	h = 56.0 if big else 31.0
	max_hp = 400.0 if big else 138.0
	dmg = 77.0
	speed = 138.0 if big else 128.0
	tough = 8.0
	sight = 260.0
	stagger = 18
	call_sound = "clinker"
	attacks = {
		"claw": {"wind": 19, "hit": 5, "reach": 54.0 if big else 36.0, "dmg": 0.8, "rest": 27, "push": 170.0, "steps": 9, "next": ["claw", 60 if big and power >= 3 else 30]},
		"pounce": {"wind": 26, "leap": 360.0 if big else 310.0, "up": -210.0, "dmg": 1.1, "rest": 44},
	}

func _always(world, _p) -> void:
	if state == "dead" and not gone and t >= 22:
		gone = true
		world.add_fire(x, 78.0 if role == "elite" else 38.0, 110 if role == "elite" else 75, y)

func _hunt(world, p, dx: float, near: float) -> void:
	var many: int = world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state in ["windup", "strike", "leap"]).size()
	if (many >= 2 or cooldown > 0) and near < 110.0: # they run round him in a ring
		var way := 1.0 if (world.ticks / 52 + id) % 2 == 0 else -1.0
		vx = move_toward(vx, way * speed * 0.6, 16.0)
		facing = 1 if dx > 0.0 else -1
		return
	follow(p, dx, near, 27.0, speed)
	if not level_with(p):
		return
	if near < blow("claw").reach + 4.0:
		start(world, "claw")
	elif near > 74.0 and near < 160.0 and world.rng.randi_range(1, 100) <= 9:
		start(world, "pounce")

func _lands(world, _p) -> void:
	if role == "elite" and act == "pounce" and power >= 3:
		world.add_fire(x, 60.0, 130, y)
