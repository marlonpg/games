extends "res://sim/planted_sim.gd"
## A swollen man with a sack. What he throws takes root and becomes a puffball. When he dies he bursts into dust:
## do not stand there. Somebody with fire may enjoy that.

const THROW := 36
const BURST := 26
var sow_wait := 40
var burst := false

func _body(big: bool) -> void:
	species = "sower"
	w = 40.0 if big else 27.0
	h = 84.0 if big else 56.0
	max_hp = 420.0 if big else 202.0
	dmg = 76.0
	speed = 56.0 if big else 48.0
	tough = 20.0
	sight = 290.0
	dry = 2.0
	call_sound = "seeds"
	var k := 1.4 if big else 1.0
	attacks = {
		"swing": {"wind": 36, "hit": 6, "reach": 60.0 * k, "tall": 46.0 * k, "dmg": 1.25, "kind": "heavy", "both": true, "rest": 56, "push": 40.0},
		"belly": {"wind": 24, "hit": 6, "reach": 42.0 * k, "tall": 50.0 * k, "dmg": 0.9, "rest": 40, "push": 190.0},
	}

func _always(world, _p) -> void:
	sow_wait = maxi(0, sow_wait - 1)
	if state == "dead" and not burst and t >= BURST:
		burst = true
		world.garden.puff(world, x, y, 104.0 if role == "elite" else 72.0, 320)

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 44.0 if near < 110.0 else 170.0, speed)
	if cooldown > 0 or not grounded or absf(p.y - y) > 90.0:
		return
	if near < 46.0 and level_with(p):
		start(world, "swing" if world.rng.randi_range(0, 1) == 0 else "belly")
	elif near > 64.0 and near < 260.0 and sow_wait == 0 and world.garden.pods.size() < 16:
		sow_wait = 230 if role != "elite" else 150
		set_state("throw")
		world.emit("seeds", x, y - 30.0)

func _special(world, _p, dx: float, near: float) -> void:
	vx = 0.0
	if t < 24:
		face(dx)
	if t == THROW:
		for i in (2 if role != "elite" else 2 + mini(power, 4) / 2):
			var far: float = clampf(near + (i - 0.5) * 70.0, 50.0, 280.0)
			world.shoot("seed", x + facing * 14.0, y - h * 0.8, facing * far * 1.05, -190.0, dmg * 0.6, 420.0, 170)
		world.emit("throw", x + facing * 20.0, y - h * 0.8)
	if t >= THROW + 30:
		cooldown = 20
		set_state("chase")
