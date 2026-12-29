extends "res://sim/cook_sim.gd"
## A dog without skin. They come in packs, run round you and jump from both sides. Whoever hides behind his shield loses
## it: they tear it down. From 3x the Elite jumps three times.

func _body(big: bool) -> void:
	species = "hound"
	w = 50.0 if big else 34.0
	h = 42.0 if big else 27.0
	max_hp = 174.0 if big else 62.0
	dmg = 32.0
	speed = 170.0 if big else 156.0
	tough = 9.0
	sight = 290.0
	call_sound = "growl"
	attacks = {
		"bite": {"wind": 17, "hit": 5, "reach": 52.0 if big else 36.0, "dmg": 0.8, "rest": 26, "push": 170.0, "steps": 9, "next": ["bite", 30]},
		"lunge": {"wind": 27, "leap": 380.0 if big else 320.0, "up": -150.0, "rest": 42, "next": ["lunge", 70 if big and power >= 3 else 0]},
		"tear": {"wind": 25, "hit": 6, "reach": 54.0 if big else 40.0, "dmg": 0.45, "kind": "heavy", "rest": 44, "push": 190.0},
	}

func _hunt(world, p, dx: float, near: float) -> void:
	var busy: int = world.enemies.filter(func(e): return e != self and e.species == "hound" and e.alive() and e.state in ["windup", "strike", "leap"]).size()
	var wait: bool = busy >= 2 or cooldown > 0
	if wait and near < 130.0: # it circles
		var way := 1.0 if (world.ticks / 70 + id) % 2 == 0 else -1.0
		vx = move_toward(vx, way * speed * 0.6, 14.0)
		facing = 1 if vx > 0.0 else -1
		if blocked and grounded:
			vy = -290.0
		return
	follow(p, dx, near, 30.0, speed)
	if not level_with(p):
		return
	if near < 46.0:
		start(world, "tear" if p.covered() and world.rng.randi_range(1, 100) <= 70 else "bite")
	elif near > 70.0 and near < (190.0 if role == "elite" else 150.0) and world.rng.randi_range(1, 100) <= 12:
		start(world, "lunge")

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	var p = world.player
	var had: bool = p.covered() and signf(p.x - x) == -p.facing
	var was := struck
	super(world, box, scale, kind)
	if act == "tear" and struck and not was and had and p.state == "guard":
		p.stamina = 0.0
		p.set_state("broken")
		world.emit("guard_broken", p.x, p.y - 40.0)
