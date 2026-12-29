extends "res://sim/soldier_sim.gd"
## He ran away, and there was nowhere to run. A thin man with a long pike: he stabs from far away, steps back, and stabs
## again. Close to him the pike is only a stick. From 3x the Elite stabs three times, from 4x he jumps with it.

func _body(big: bool) -> void:
	species = "deserter"
	spine = true
	w = 25.0 if big else 17.0
	h = 78.0 if big else 52.0
	max_hp = 250.0 if big else 100.0
	dmg = 35.0
	speed = 92.0 if big else 80.0
	tough = 12.0
	call_sound = "shout"
	var k := 1.4 if big else 1.0
	var three := big and power >= 3
	attacks = {
		"stab": {"wind": 25, "hit": 5, "reach": 80.0 * k, "tall": 42.0 * k, "low": 12.0, "rest": 34, "push": 90.0, "next": ["again", 90 if three else 40]},
		"again": {"wind": 16, "hit": 5, "reach": 82.0 * k, "tall": 42.0 * k, "low": 12.0, "dmg": 0.85, "rest": 40, "push": 130.0, "next": ["stab", 50] if three else []},
		"run": {"wind": 38, "hit": 26, "reach": 60.0 * k, "tall": 40.0 * k, "low": 8.0, "dmg": 1.25, "kind": "heavy", "rest": 58, "push": 330.0, "steps": 28},
	}

func _hunt(world, p, dx: float, near: float) -> void:
	var busy := others(world, ["deserter"], ["windup", "strike"])
	var want := 62.0 if role != "elite" else 86.0
	follow(p, dx, near, want if busy < 2 else 130.0, pace() * (0.9 + 0.05 * (id % 5)))
	if near < want - 22.0 and grounded and not blocked: # keeps the length of the pike between you
		vx = -facing * pace() * 0.8
	if not level_with(p) or busy >= 2:
		return
	if near < blow("stab").reach - 8.0:
		start(world, "stab")
	elif near > 110.0 and near < 210.0 and world.rng.randi_range(1, 100) <= (4 if role == "elite" else 2):
		start(world, "run")

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	if act != "run" and absf(world.player.x - x) < 26.0 * (1.4 if role == "elite" else 1.0): # inside the point
		scale *= 0.35
	super(world, box, scale, kind)

func call_help(world) -> void:
	help(world, "deserter", [-1, 1])
