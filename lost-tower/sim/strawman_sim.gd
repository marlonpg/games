extends "res://sim/planted_sim.gd"
## A scarecrow that is not straw all the way through. He hangs on his pole among others, until you walk past. Light blows do
## not stop him. Fire does: he burns like nothing else here.

func _body(big: bool) -> void:
	species = "strawman"
	w = 30.0 if big else 20.0
	h = 92.0 if big else 62.0
	max_hp = 530.0 if big else 268.0
	dmg = 84.0
	speed = 82.0 if big else 72.0
	tough = 30.0
	dry = 3.2
	stagger = 20
	call_sound = "straw"
	var k := 1.4 if big else 1.0
	attacks = {
		"reap": {"wind": 32, "hit": 7, "reach": 64.0 * k, "tall": 50.0 * k, "low": 6.0, "both": true, "rest": 40, "push": 60.0, "next": ["cross", 40]},
		"cross": {"wind": 25, "hit": 5, "reach": 66.0 * k, "tall": 54.0 * k, "low": 4.0, "dmg": 1.1, "rest": 46, "push": 210.0},
		"fall": {"wind": 40, "leap": 260.0, "up": -300.0, "dmg": 1.45, "kind": "heavy", "rest": 66},
	}

func _hunt(world, p, dx: float, near: float) -> void:
	var many := busy(world, ["windup", "strike", "leap"])
	follow(p, dx, near, 46.0 if many < 2 else 120.0, speed)
	if not level_with(p) or many >= 2:
		return
	if near < blow("reap").reach - 8.0:
		start(world, "cross" if world.rng.randi_range(1, 100) <= 30 else "reap")
	elif near > 90.0 and near < 190.0 and world.rng.randi_range(1, 100) <= 4:
		start(world, "fall")

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	if state == "hang" and near < 74.0 and absf(p.y - y) < 60.0 and p.state != "dead":
		face(dx)
		world.emit("straw", x, y - 40.0)
		start(world, "reap")

## Somebody was careful and struck him first.
func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if state == "hang":
		set_state("chase")
		amount *= 1.6
		force = tough
	super(world, amount, dir, force, heavy, kick)

func burn(world, amount: float) -> void:
	if state == "hang":
		set_state("chase")
	super(world, amount)
