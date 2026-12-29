extends "res://sim/cook_sim.gd"
## An old reader, chained to his book. He sleeps until somebody is loud. Then he reads your name: a seal runs after you,
## stops, and something falls on it. And he throws words. Whoever comes softly finds his back.

var noise := 0.0
var read_wait := 20
var word_wait := 90

func _body(big: bool) -> void:
	species = "lector"
	spine = true
	w = 32.0 if big else 22.0
	h = 82.0 if big else 54.0
	max_hp = 500.0 if big else 236.0
	dmg = 116.0
	speed = 46.0 if big else 40.0
	tough = 15.0
	sight = 330.0
	call_sound = "lector"
	var k := 1.4 if big else 1.0
	attacks = {
		"slap": {"wind": 25, "hit": 5, "reach": 44.0 * k, "tall": 52.0 * k, "low": 4.0, "dmg": 0.75, "rest": 34, "push": 180.0},
	}

func _always(_world, _p) -> void:
	read_wait = maxi(0, read_wait - 1)
	word_wait = maxi(0, word_wait - 1)
	noise = maxf(0.0, noise - 0.004)

func hears(world, much: float) -> void:
	if state != "reads":
		return
	noise += much * (1.0 if much > 0.5 else 0.12)
	if noise >= 1.0:
		_wakes(world)

func _wakes(world) -> void:
	cooldown = 24
	set_state("chase")
	world.emit("lector_wakes", x, y - 40.0)

func _hunt(world, p, dx: float, near: float) -> void:
	face(dx)
	vx = move_toward(vx, facing * speed if near > 200.0 else (-facing * speed * 0.8 if near < 90.0 and near > 40.0 and not blocked else 0.0), 10.0)
	if world.terrain.over_pit(x + signf(vx) * 20.0) and grounded:
		vx = 0.0
	if cooldown > 0 or not grounded:
		return
	if near < 42.0 and absf(p.y - y) < 48.0:
		start(world, "slap")
	elif read_wait == 0 and near < 300.0 and absf(p.y - y) < 150.0 and world.library.seals.size() < 2:
		read_wait = world.rng.randi_range(260, 360)
		set_state("name")
		world.emit("lector", x, y - 40.0)
	elif word_wait == 0 and near < 270.0 and near > 60.0 and absf(p.y - y) < 60.0:
		word_wait = world.rng.randi_range(150, 230)
		set_state("word")
		world.emit("lector", x, y - 40.0)

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"reads": # whoever stands right in front of him wakes him too
			if near < 26.0 and dx * facing > 0.0 and absf(p.y - y) < 40.0 and p.state != "dead":
				noise += 0.014
				if noise >= 1.0:
					_wakes(world)
		"name":
			if t == 26:
				world.library.on = true
				for i in 1 if role != "elite" or power < 3 else 3:
					world.library.seal(world, dmg * 1.2, i * 34)
			if t >= 96:
				cooldown = 20
				set_state("chase")
		"word":
			face(dx)
			if t == 34 or t == 48 or role == "elite" and t == 62:
				world.shoot("word", x + facing * 16.0, y - h * 0.62, facing * 205.0, (-26.0 if t == 48 else 6.0), dmg * 0.6, 0.0, 110)
				world.emit("word", x, y - 40.0)
			if t >= 84:
				cooldown = 20
				set_state("chase")

## Somebody came softly.
func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if state == "reads":
		set_state("chase")
		amount *= 2.2
		force = tough
		world.emit("lector_wakes", x, y - 40.0)
	super(world, amount, dir, force, heavy, kick)

func back_open(dir: int) -> bool:
	return state == "reads" and facing == dir or super(dir)

func call_help(world) -> void:
	help(world, "inkling", [-1, 1])
