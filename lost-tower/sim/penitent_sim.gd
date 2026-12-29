extends "res://sim/cook_sim.gd"
## He came to be forgiven, and nobody came. A pointed hood, a chain for his own back. There are always many. When he has
## lost half of his blood he goes mad: quicker, and he does not stop.

var mad := false

func _body(big: bool) -> void:
	species = "penitent"
	spine = true
	w = 28.0 if big else 18.0
	h = 90.0 if big else 58.0
	max_hp = 702.0 if big else 266.0
	dmg = 155.0
	speed = 118.0 if big else 96.0
	tough = 11.0
	sight = 235.0
	stagger = 18
	call_sound = "penitent"
	_moves(big)

func _moves(big: bool) -> void:
	var k := 1.4 if big else 1.0
	var q := 0.74 if mad else 1.0
	attacks = {
		"lash": {"wind": int(26 * q), "hit": 5, "reach": 60.0 * k, "tall": 50.0 * k, "low": 4.0, "rest": 32 if not mad else 20, "push": 140.0, "steps": 10, "next": ["back", 45 if not mad else 80]},
		"back": {"wind": int(20 * q), "hit": 5, "reach": 58.0 * k, "tall": 42.0 * k, "low": 0.0, "dmg": 0.85, "rest": 38 if not mad else 26, "push": 150.0, "steps": 10, "next": ["lash", 0 if not mad else 45]},
	}

func _always(world, _p) -> void:
	if not mad and alive() and hp < max_hp * 0.5 and state in ["chase", "recover", "hurt"]:
		mad = true
		_moves(role == "elite")
		cooldown = 0
		world.emit("goes_mad", x, y - h)

func _hunt(world, p, dx: float, near: float) -> void:
	var many: int = world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state in ["windup", "strike"]).size()
	if (many >= 2 or cooldown > 0 and not mad) and near < 120.0:
		var way := 1.0 if (world.ticks / 60 + id) % 2 == 0 else -1.0
		vx = move_toward(vx, way * speed * 0.5, 14.0)
		facing = 1 if dx > 0.0 else -1
		return
	follow(p, dx, near, 40.0, speed * (1.45 if mad else 1.0))
	if level_with(p) and near < blow("lash").reach - 4.0:
		start(world, "lash")

func marks() -> Array:
	return [mad]
