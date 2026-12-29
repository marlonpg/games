extends "res://sim/flyer_sim.gd"
## A face between burning wings. It hangs over you, draws a red line down to the floor, and then the light comes. Now and
## then it falls on you itself.

const AIMS := 34   # it follows you
const BURNS := 58  # the line stays where it is, and burns
const LONG := 14
var ground := 0.0  # where the light ends

func _body(big: bool) -> void:
	species = "seraph"
	w = 40.0 if big else 26.0
	h = 38.0 if big else 25.0
	max_hp = 533.0 if big else 198.0
	dmg = 132.0
	many = 2
	windup = 30
	fast = 325.0
	calm = 118.0
	tough = 8.0
	stagger = 24
	open_ticks = 90
	sight = 260.0
	high = 92.0
	wide = 66.0
	rest = 58
	cry = "seraph"

func _attack(world, p) -> void:
	if world.rng.randi_range(1, 100) <= 62 and not world.enemies.any(func(e): return e != self and e.species == species and e.alive() and e.state == "beam"):
		set_state("beam")
		struck = false
		world.emit("seraph_aims", x, y)
		return
	super(world, p)

func _floor(world) -> float:
	var best := y + 420.0
	for s: Rect2 in world.Terrain.near(world.level, x).solids:
		if x > s.position.x and x < s.end.x and s.position.y > y - 4.0:
			best = minf(best, s.position.y)
	return best

func tick(world) -> void:
	if state == "beam" and alive():
		clock()
		weight = 0.0
		drop = 2
		var p = world.player
		if t < AIMS:
			face(p.x - x)
			vx = move_toward(vx, clampf((p.x - x) * 5.0, -170.0, 170.0), 16.0)
			vy = move_toward(vy, clampf((p.y - 112.0 - y) * 3.0, -90.0, 90.0), 10.0)
		else:
			vx = 0.0
			vy = 0.0
		ground = _floor(world)
		if t == BURNS:
			world.emit("seraph_burns", x, ground)
		if t >= BURNS and t < BURNS + LONG and not struck:
			var half := 15.0 if role != "elite" else 25.0
			if Rect2(x - half, y, half * 2.0, ground - y + 2.0).intersects(p.rect()):
				struck = p.take_hit(world, world.cathedral.holy(p, dmg * 1.35), 1 if p.x > x else -1, null, "wave")
		if t >= BURNS + LONG + 22:
			cooldown = world.rng.randi_range(60, 120)
			set_state("chase")
		move(world.level, Rules.DT)
		return
	super(world)

func danger_in(p) -> int:
	if state == "beam" and t <= BURNS and t > AIMS - 6 and absf(p.x - x) < 26.0:
		return BURNS - t
	return super(p)
