extends "res://sim/cook_sim.gd"
## He carries the smoke. A burning censer on a long chain goes round him, far and slowly, and then once from above (red).
## Whoever stands close to him stands under the chain: there he can only push.

func _body(big: bool) -> void:
	species = "thurifer"
	spine = true
	w = 32.0 if big else 21.0
	h = 98.0 if big else 65.0
	max_hp = 936.0 if big else 436.0
	dmg = 196.0
	speed = 62.0 if big else 52.0
	tough = 22.0
	sight = 290.0
	call_sound = "thurifer"
	var k := 1.35 if big else 1.0
	attacks = {
		"round": {"wind": 36, "hit": 15, "reach": 98.0 * k, "tall": 46.0 * k, "low": 4.0, "hollow": 31.0 * k, "both": true, "rest": 40, "push": 36.0, "steps": 20, "next": ["again", 55]},
		"again": {"wind": 24, "hit": 15, "reach": 102.0 * k, "tall": 46.0 * k, "low": 4.0, "hollow": 31.0 * k, "both": true, "dmg": 0.9, "rest": 48, "push": 46.0, "steps": 20, "next": ["above", 40]},
		"above": {"wind": 48, "hit": 6, "reach": 100.0 * k, "tall": 110.0 * k, "low": 0.0, "hollow": 34.0 * k, "dmg": 1.45, "kind": "heavy", "rest": 74, "push": 20.0, "steps": 12},
		"push": {"wind": 27, "hit": 5, "reach": 38.0 * k, "tall": 50.0 * k, "low": 6.0, "dmg": 0.55, "rest": 46, "push": 90.0},
	}

func _hunt(world, p, dx: float, near: float) -> void:
	face(dx)
	var goal := 74.0 if role != "elite" else 98.0
	vx = move_toward(vx, facing * speed if near > goal else (-facing * speed * 0.75 if near < 44.0 and not blocked and not world.terrain.over_pit(x - facing * 26.0) else 0.0), 12.0)
	if grounded and blocked and near > goal:
		vy = -300.0
	if not level_with(p):
		if near > goal or p.y > y + 30.0:
			follow(p, dx, near, goal, speed)
		return
	if near < 30.0:
		start(world, "push")
	elif near < blow("round").reach - 6.0:
		start(world, "above" if world.rng.randi_range(1, 100) <= 30 else "round")

func _lands(world, _p) -> void:
	if act == "above":
		var at := x + facing * (72.0 if role != "elite" else 98.0)
		world.emit("slam", at, y)
		world.add_fire(at, 46.0 if role != "elite" else 80.0, 110, y)
	else:
		world.emit("censer_round", x, y - 30.0)

func contact_in(p) -> int:
	return -1 if absf(p.x - x) < blow().get("hollow", 0.0) else super(p)

func call_help(world) -> void:
	help(world, "penitent", [-1, 1])
