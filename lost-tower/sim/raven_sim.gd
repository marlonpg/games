extends "res://sim/flyer_sim.gd"
## A raven of the ramparts. It learned to wait until somebody stands on a narrow plank. Its second attack cannot be
## parried: it takes you by the shoulders and pushes you off.

func _body(_big: bool) -> void:
	species = "raven"
	w = 30.0
	h = 24.0
	max_hp = 96.0
	dmg = 34.0
	windup = 28
	tough = 9.0
	stagger = 20
	fast = 330.0
	calm = 120.0
	high = 84.0
	wide = 96.0
	sight = 260.0
	cry = "caw"

func _attack(world, p) -> void:
	act = "shove" if world.rng.randi_range(1, 100) <= (55 if p.covered() else 25) else "swoop"
	windup = 40 if act == "shove" else 28
	super(world, p)

func _kind() -> String:
	return "heavy" if act == "shove" else ""

func _bites(_world, p) -> void:
	if act == "shove" and t < long - 6 and p.state in ["hurt", "guard"]:
		p.vx = signf(vx) * 270.0
	super(_world, p)
