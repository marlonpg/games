extends "res://sim/cook_sim.gd"
## A nun who sings. As long as she does, no blow goes deep into the others around her. She is weak herself. When you are
## near she screams (red). When she is the last one, she throws her voice.

var note_wait := 60
var sing_wait := 10

func _body(big: bool) -> void:
	species = "votary"
	spine = true
	w = 30.0 if big else 20.0
	h = 88.0 if big else 59.0
	max_hp = 728.0 if big else 299.0
	dmg = 163.0
	speed = 92.0 if big else 78.0
	tough = 12.0
	sight = 340.0
	call_sound = ""
	var k := 1.4 if big else 1.0
	attacks = {
		"scream": {"wind": 36, "hit": 6, "reach": 84.0 * k, "tall": 78.0 * k, "low": 0.0, "dmg": 1.0, "kind": "heavy", "both": true, "rest": 66, "push": 0.0},
	}

func _others(world) -> Array:
	return world.enemies.filter(func(e): return e != self and e.alive() and e.species != species and not e.flies and absf(e.x - x) < 420.0 and absf(e.y - y) < 130.0)

func _always(_world, _p) -> void:
	note_wait = maxi(0, note_wait - 1)
	sing_wait = maxi(0, sing_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	face(dx)
	var others := _others(world)
	var goal := 175.0 if role != "elite" else 130.0
	var back: bool = near < goal * 0.6 and not blocked and world.terrain.floor_below(world.level, x - facing * 30.0, y, 30.0)
	vx = move_toward(vx, facing * speed if near > goal + 60.0 else (-facing * speed if back else 0.0), 12.0)
	if grounded and blocked and near > goal:
		vy = -300.0
	if cooldown > 0 or not grounded:
		return
	if near < 58.0 and absf(p.y - y) < 60.0:
		start(world, "scream")
		world.emit("votary_screams", x, y - 40.0)
	elif sing_wait == 0 and not others.is_empty() and near < 420.0:
		set_state("sing")
		world.emit("votary", x, y - 40.0)
	elif note_wait == 0 and near < 290.0 and near > 56.0 and absf(p.y - y) < 70.0:
		note_wait = world.rng.randi_range(110, 170)
		set_state("voice")
		world.emit("votary", x, y - 40.0)

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"sing":
			face(dx)
			if near < 58.0 and absf(p.y - y) < 60.0 or t > 60 and _others(world).is_empty() or t >= 420:
				sing_wait = 60
				cooldown = 4
				set_state("chase")
			elif t % 105 == 104:
				world.emit("votary", x, y - 40.0)
		"voice":
			face(dx)
			for i in 1 if role != "elite" else 3:
				if t == 34 + i * 14:
					var from := Vector2(x + facing * 14.0, y - h * 0.78)
					var way: Vector2 = (Vector2(p.x, p.y - 22.0) - from).normalized() * 200.0
					world.shoot("note", from.x, from.y, way.x, way.y, dmg * 0.62, 0.0, 110)
					world.emit("voice", x, y - 40.0)
			if t >= 72:
				cooldown = 16
				set_state("chase")

func call_help(world) -> void:
	help(world, "penitent", [-1, 1])
