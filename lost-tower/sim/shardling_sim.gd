extends "res://sim/cook_sim.gd"
## Splinters that learned to walk together. They are quick and break easily, and where one breaks the floor is sharp.
## The Elite is a whole broken window: small ones fall out of it.

var fell := 0

func _body(big: bool) -> void:
	species = "shardling"
	w = 44.0 if big else 24.0
	h = 50.0 if big else 27.0
	max_hp = 230.0 if big else 74.0
	dmg = 27.0
	speed = 138.0 if big else 128.0
	tough = 7.0
	sight = 260.0
	call_sound = "tinkle"
	attacks = {
		"cut": {"wind": 17, "hit": 5, "reach": 58.0 if big else 38.0, "dmg": 0.8, "rest": 26, "push": 170.0, "steps": 9, "next": ["cut", 60 if big and power >= 3 else 30]},
		"spring": {"wind": 26, "leap": 360.0 if big else 310.0, "up": -185.0, "dmg": 1.1, "rest": 44},
	}

func _hunt(world, p, dx: float, near: float) -> void:
	var busy: int = world.enemies.filter(func(e): return e != self and e.species == "shardling" and e.alive() and e.state in ["windup", "strike", "leap"]).size()
	if (busy >= 2 or cooldown > 0) and near < 110.0:
		var way := 1.0 if (world.ticks / 60 + id) % 2 == 0 else -1.0
		vx = move_toward(vx, way * speed * 0.55, 14.0)
		facing = 1 if dx > 0.0 else -1
		return
	follow(p, dx, near, 28.0, speed)
	if not level_with(p):
		return
	if near < blow("cut").reach + 4.0:
		start(world, "cut")
	elif near > 70.0 and near < 150.0 and world.rng.randi_range(1, 100) <= 9:
		start(world, "spring")

func _wounded(world) -> void:
	super(world)
	if role == "elite" and fell < 3 and hp < max_hp * (0.75 - 0.25 * fell):
		fell += 1
		world.spawn("shardling", clampf(x - facing * 30.0, 30.0, world.level.width - 30.0), y - 20.0, "drop", "minion")

func die(world, dir: int, heavy: bool) -> void:
	super(world, dir, heavy)
	world.glass.scatter(x, 120.0 if role == "elite" else 44.0, y if grounded else Rules.GROUND, 420)
