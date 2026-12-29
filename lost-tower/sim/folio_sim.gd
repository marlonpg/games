extends "res://sim/flyer_sim.gd"
## A book that flies, and has teeth. It spits three of its pages, and then it comes itself.

const SPIT := 30

func _body(big: bool) -> void:
	species = "folio"
	w = 42.0 if big else 27.0
	h = 32.0 if big else 21.0
	max_hp = 330.0 if big else 124.0
	dmg = 79.0
	many = 2
	windup = 28
	fast = 315.0
	calm = 122.0
	tough = 7.0
	stagger = 24
	open_ticks = 90
	sight = 250.0
	high = 76.0
	wide = 82.0
	rest = 56
	cry = "folio"

func _attack(world, p) -> void:
	var d := Vector2(p.x - x, p.y - 20.0 - y)
	if d.length() > 70.0 and world.rng.randi_range(1, 100) <= 42:
		set_state("spit")
		world.emit(cry, x, y)
		return
	super(world, p)

func tick(world) -> void:
	if state == "spit" and alive():
		clock()
		vx *= 0.9
		vy = move_toward(vy, 0.0, 6.0)
		weight = 0.0
		drop = 2
		if t < SPIT:
			face(world.player.x - x)
		if t == SPIT:
			var way: Vector2 = Vector2(world.player.x - x, world.player.y - 22.0 - y).normalized()
			for i in 3 if role != "elite" else 5:
				var v := way.rotated((i - (1.0 if role != "elite" else 2.0)) * 0.24) * 185.0
				world.shoot("page", x + facing * 8.0, y - 8.0, v.x, v.y, dmg * 0.5, 0.0, 95)
			world.emit("pages", x, y)
		if t >= SPIT + 16:
			cooldown = world.rng.randi_range(40, 90)
			set_state("chase")
		move(world.level, Rules.DT)
		return
	super(world)
