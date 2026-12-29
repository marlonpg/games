extends "res://sim/cook_sim.gd"
## A swollen man with a bellows for a chest. He breathes in for a long time, and then the air in front of him burns (red).
## While he breathes in he pulls you a little. Behind him there is nothing to fear. When he dies the bellows bursts.

const DRAW := 52
const BLOW_T := 46
const LONG := 128.0
var breath_wait := 30
var burst := false

func _body(big: bool) -> void:
	species = "bellows"
	fireproof = true
	w = 44.0 if big else 30.0
	h = 84.0 if big else 56.0
	max_hp = 540.0 if big else 268.0
	dmg = 90.0
	speed = 52.0 if big else 44.0
	tough = 22.0
	sight = 290.0
	call_sound = "wheeze"
	var k := 1.4 if big else 1.0
	attacks = {
		"belly": {"wind": 25, "hit": 6, "reach": 46.0 * k, "tall": 50.0 * k, "dmg": 0.9, "rest": 40, "push": 200.0},
		"stomp": {"wind": 38, "hit": 6, "reach": 62.0 * k, "tall": 26.0 * k, "low": 0.0, "dmg": 1.2, "kind": "wave", "both": true, "rest": 54, "push": 0.0},
	}

func reach() -> float:
	return LONG * (1.45 if role == "elite" else 1.0)

func _always(world, p) -> void:
	breath_wait = maxi(0, breath_wait - 1)
	if state == "dead" and not burst and t >= 22:
		burst = true
		world.emit("bellows_burst", x, y - 20.0)
		if Vector2(p.x - x, p.y - y).length() < 70.0 and p.state != "dead":
			p.vx = 260.0 if p.x > x else -260.0

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 42.0 if near < 70.0 else 96.0, speed)
	if cooldown > 0 or not grounded or absf(p.y - y) > 60.0:
		return
	if breath_wait == 0 and near < reach() - 14.0 and busy_ones(world) == 0:
		breath_wait = 230 if role != "elite" else 150
		set_state("breathe")
		world.emit("breathes_in", x, y - 30.0)
	elif near < 46.0:
		start(world, "stomp" if world.rng.randi_range(1, 100) <= 45 else "belly")

func busy_ones(world) -> int:
	return world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state == "breathe").size()

func _lands(world, _p) -> void:
	if act == "stomp":
		world.emit("slam", x, y)

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	if t < 34:
		face(dx)
	if t < DRAW and near < 150.0 and absf(p.y - y) < 60.0 and p.grounded and p.state == "move":
		p.x -= signf(dx) * 0.35
	if t == DRAW:
		struck = false
		world.emit("breathes_out", x + facing * 40.0, y - 26.0)
	if t >= DRAW and t < DRAW + BLOW_T:
		var far := reach() * minf(1.0, (t - DRAW + 4) / 14.0)
		if not struck or (t - DRAW) % 22 == 0:
			var box := ahead(far, 46.0 if role != "elite" else 66.0, 2.0)
			if box.intersects(p.rect()):
				struck = p.take_hit(world, dmg * 0.95, facing, null, "wave") or struck
		if t % 8 == 0:
			for d in [30.0, far * 0.6, far]:
				world.light(x + facing * d, y)
			for e in world.enemies: # it heats iron, too
				if e != self and e.alive() and e.has_method("hot") and ahead(far, 50.0).intersects(e.rect()):
					e.ignite(world)
	if t == DRAW + BLOW_T and role == "elite" and power >= 3:
		world.add_fire(x + facing * reach() * 0.6, reach() * 0.7, 160, y)
	if t >= DRAW + BLOW_T + 34:
		cooldown = 20
		set_state("chase")

func danger_in(p) -> int:
	if state == "breathe" and t <= DRAW:
		return DRAW - t
	return super(p)

func steady() -> bool:
	return state == "breathe" or super()
