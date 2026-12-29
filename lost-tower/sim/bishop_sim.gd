extends "res://sim/cook_sim.gd"
## He blesses with what is in the cup. Lances of blood run along the floor (red): jump, one after the other. When he or
## one of his is hurt he drinks. Strike him while he does, and the cup falls.

const DRINKS := 74
var lance_wait := 50
var cup_wait := 150

func _body(big: bool) -> void:
	species = "bishop"
	spine = true
	w = 34.0 if big else 23.0
	h = 104.0 if big else 70.0
	max_hp = 1040.0 if big else 500.0
	dmg = 199.0
	speed = 62.0 if big else 50.0
	tough = 26.0
	sight = 320.0
	call_sound = "bishop"
	var k := 1.4 if big else 1.0
	attacks = {
		"staff": {"wind": 32, "hit": 6, "reach": 72.0 * k, "tall": 60.0 * k, "low": 4.0, "rest": 38, "push": 140.0, "next": ["turn", 50]},
		"turn": {"wind": 24, "hit": 6, "reach": 70.0 * k, "tall": 50.0 * k, "low": 0.0, "dmg": 0.85, "rest": 46, "push": 120.0},
	}

func _always(_world, _p) -> void:
	lance_wait = maxi(0, lance_wait - 1)
	cup_wait = maxi(0, cup_wait - 1)

## Who needs it most?
func _hurt_one(world):
	var best = self if hp < max_hp * 0.55 else null
	for e in world.enemies:
		if e.alive() and e != self and e.role != "boss" and not e.flies and absf(e.x - x) < 260.0 and absf(e.y - y) < 60.0 and e.hp < e.max_hp * 0.6 and (best == null or e.hp / e.max_hp < best.hp / best.max_hp):
			best = e
	return best

func _hunt(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 58.0 if lance_wait > 70 else 130.0, speed)
	if cooldown > 0 or not grounded:
		return
	if cup_wait == 0 and near > 44.0 and _hurt_one(world) != null:
		cup_wait = world.rng.randi_range(330, 450)
		set_state("drinks")
		world.emit("bishop_drinks", x, y - 50.0)
	elif lance_wait == 0 and near > 50.0 and near < 330.0 and absf(p.y - y) < 60.0:
		lance_wait = world.rng.randi_range(210, 300)
		set_state("lances")
		world.emit("bishop", x, y - 50.0)
	elif near < blow("staff").reach - 6.0 and level_with(p):
		start(world, "staff")

func _special(world, _p, dx: float, _near: float) -> void:
	vx = 0.0
	match state:
		"lances":
			if t < 30:
				face(dx)
			for i in 2 if role != "elite" else 4:
				if t == 40 + i * 27:
					world.shoot("lance", x + facing * 24.0, y - 9.0, facing * 215.0, 0.0, dmg * 0.95, 0.0, 95)
					world.emit("lance", x + facing * 24.0, y)
			if t >= 104:
				cooldown = 14
				set_state("chase")
		"drinks":
			if t == DRINKS:
				var who = _hurt_one(world)
				if who != null:
					who.hp = minf(who.max_hp, who.hp + who.max_hp * (0.3 if who.role != "elite" else 0.12))
					world.emit("blood_heals", who.x, who.y - who.h * 0.6, 0.0, who)
			if t >= DRINKS + 26:
				cooldown = 10
				set_state("chase")

func danger_in(p) -> int:
	if state == "lances" and t <= 40:
		return 40 - t + int(maxf(0.0, absf(p.x - x) - 40.0) / 3.6) if absf(p.x - x) < 130.0 else -1
	return super(p)

## The cup.
func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if state == "drinks" and t < DRINKS and not immune():
		hp -= roundf(amount * 1.3)
		flash = 8
		world.freeze = 6
		world.emit("hit", x, y - h * 0.6, roundf(amount * 1.3), self)
		world.emit("cup_falls", x, y - 40.0)
		if hp <= 0.0:
			die(world, dir, heavy)
			return
		open_ticks = 90
		open(world)
		return
	super(world, amount, dir, force, heavy, kick)

func call_help(world) -> void:
	help(world, "penitent", [-1, 1])
