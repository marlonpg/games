extends "res://sim/planted_sim.gd"
## A skull that walks on roots. It lies in the earth like an onion until somebody is near. There are always many.
## The Elite pulls new ones out of the ground.

var pulled := 0

func _body(big: bool) -> void:
	species = "graft"
	w = 44.0 if big else 25.0
	h = 50.0 if big else 27.0
	max_hp = 310.0 if big else 106.0
	dmg = 66.0
	speed = 132.0 if big else 122.0
	tough = 7.0
	sight = 250.0
	stagger = 18
	call_sound = "root_step"
	attacks = {
		"bite": {"wind": 19, "hit": 5, "reach": 58.0 if big else 37.0, "dmg": 0.8, "rest": 28, "push": 165.0, "steps": 9, "next": ["bite", 60 if big and power >= 3 else 25]},
		"spring": {"wind": 27, "leap": 350.0 if big else 300.0, "up": -200.0, "dmg": 1.1, "rest": 46},
	}

func immune() -> bool:
	return state == "buried" or super()

func _hunt(world, p, dx: float, near: float) -> void:
	if (busy(world, ["windup", "strike", "leap"]) >= 2 or cooldown > 0) and near < 110.0: # they wait in a ring
		var way := 1.0 if (world.ticks / 64 + id) % 2 == 0 else -1.0
		vx = move_toward(vx, way * speed * 0.5, 14.0)
		facing = 1 if dx > 0.0 else -1
		return
	follow(p, dx, near, 28.0, speed)
	if not level_with(p):
		return
	if near < blow("bite").reach + 4.0:
		start(world, "bite")
	elif near > 70.0 and near < 150.0 and world.rng.randi_range(1, 100) <= 8:
		start(world, "spring")

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"buried":
			if near < 104.0 + (id * 37) % 40 and absf(p.y - y) < 70.0 and p.state != "dead":
				face(dx)
				set_state("rise")
				world.emit("root_step", x, y)
		"rise":
			if t >= 30:
				cooldown = 8
				set_state("chase")

func _wounded(world) -> void:
	super(world)
	if role == "elite" and pulled < 3 and hp < max_hp * (0.8 - 0.25 * pulled):
		pulled += 1
		world.spawn("graft", clampf(x + facing * 70.0, 30.0, world.level.width - 30.0), y, "rise", "minion")
