extends "res://sim/enemy_sim.gd"
## The Grave Eel. It lives in one basin and never leaves it. When the water is gone it lies on the stone and cannot
## defend itself. In deep water it swims past you, stops, and jumps. From 3x the Elite jumps three times.

const STRANDED := 12.0 # less water than this
const TAIL := 28

var home := {}
var act := "leap"
var leaps := 0
var goal := 0.0
var leapt := false

func _body(big: bool) -> void:
	species = "eel"
	w = 64.0 if big else 40.0
	h = 22.0 if big else 14.0
	max_hp = 150.0 if big else 60.0
	dmg = 21.6
	speed = 150.0
	tough = 14.0
	windup = 34
	open_ticks = 80

func stranded() -> bool:
	return wet < STRANDED and grounded and alive() and state != "held" and not downed

func tick(world) -> void:
	clock()
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if home.is_empty():
		home = world.basin_at(x)
		goal = x
	if stranded():
		if state != "open":
			poise = 0.0
			set_state("open")
			world.emit("flop", x, y)
		t = mini(t, open_ticks - 10) # until the water comes back
	if not common(world):
		match state:
			"idle", "chase":
				var here: bool = p.x > home.x - 60.0 and p.x < home.x + home.w + 60.0 and p.y > home.y - 90.0 and p.state != "dead"
				state = "chase" if here and near < 330.0 else "idle"
				if absf(goal - x) < 14.0 or blocked: # a new round, past the hero
					goal = clampf((p.x if state == "chase" else x) + (-1 if x > goal - 0.1 and facing > 0 else 1) * world.rng.randi_range(70, 130), home.x + w * 0.5 + 6.0, home.x + home.w - w * 0.5 - 6.0)
				if absf(goal - x) > 6.0:
					facing = 1 if goal > x else -1
				vx = move_toward(vx, facing * speed / wade * (1.0 if state == "chase" else 0.45), 14.0)
				if state == "chase" and cooldown == 0 and grounded:
					if near < 50.0 and p.y > home.y - 14.0 and world.rng.randi_range(1, 100) <= 8:
						face(dx)
						act = "tail"
						windup = TAIL
						leap_speed = 0.0
						set_state("windup")
						world.emit("hiss_wet", x, y)
					elif near > 66.0 and near < (170.0 if big else 116.0) and world.rng.randi_range(1, 100) <= 12:
						leaps = 2 if big and power >= 3 else 0
						_coil(world, dx)
			"windup":
				vx = move_toward(vx, 0.0, 20.0)
				if t >= windup:
					struck = false
					if act == "leap":
						leapt = true
						vx = facing * leap_speed
						vy = -235.0
						set_state("leap")
						world.emit("surge", x, y)
					else:
						world.emit("surge", x, y)
						set_state("strike")
			"strike":
				vx = 0.0
				if t <= 6:
					var r := 74.0 if big else 52.0
					strike(world, Rect2(x - r, y - 16.0, r * 2.0, 16.0), 0.7, "wave")
				if t >= 12:
					set_state("recover")
			"leap":
				strike(world, rect().grow(4.0))
				if grounded and t > 5:
					world.emit("splash_down", x, y)
					if leaps > 0:
						leaps -= 1
						_coil(world, dx)
						t = 12
					else:
						set_state("recover")
			"recover":
				vx *= 0.8
				if t >= (44 if act == "leap" else 36):
					cooldown = world.rng.randi_range(24, 64)
					goal = x
					set_state("chase")
	move(world.level, Rules.DT)
	if not home.is_empty():
		x = clampf(x, home.x + w * 0.5, home.x + home.w - w * 0.5)

func _coil(world, dx: float) -> void:
	face(dx)
	act = "leap"
	windup = 34
	leap_speed = 330.0 if role == "elite" else 260.0
	set_state("windup")
	world.emit("hiss_wet", x, y)

func contact_in(p) -> int:
	if state == "leap" or act == "leap":
		return super(p)
	return -1

func danger_in(_p) -> int:
	return TAIL - t if state == "windup" and act == "tail" else -1

func steady() -> bool:
	return state == "leap" or super()

func call_help(world) -> void:
	if not home.is_empty():
		world.spawn("eel", clampf(x - facing * 120.0, home.x + 30.0, home.x + home.w - 30.0), Rules.GROUND, "idle", "minion")
