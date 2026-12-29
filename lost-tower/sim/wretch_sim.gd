extends "res://sim/enemy_sim.gd"
## The bare dead of the Flooded Crypts. Weak and fast. They wait inside walls of bones, come in twos and threes, claw
## twice and throw themselves at you. After that jump they lie on their face. From 3x the Elite goes into a frenzy.

const CLAW := 22
const CLAW_AGAIN := 14
const JUMP := 26
const FRENZY := 34      # then one claw every BEAT ticks
const BEAT := 12
const CLAWS := 5
const CLIMB := 40

var act := "claw"
var second := false
var rest := 34
var frenzy_wait := 110

func _body(big: bool) -> void:
	species = "wretch"
	bones = true
	spine = true
	w = 24.0 if big else 16.0
	h = 62.0 if big else 42.0
	max_hp = 69.0 if big else 36.0
	dmg = 18.9 if big else 14.85
	tough = 6.0
	speed = 96.0
	windup = CLAW
	open_ticks = 90
	if big and power >= 4:
		speed = 120.0

func start(name: String) -> void:
	act = name
	leap_speed = 0.0
	match name:
		"claw":
			windup = CLAW
			second = true
		"again":
			windup = CLAW_AGAIN
			second = false
		"jump":
			windup = JUMP
			leap_speed = 300.0 if role == "elite" else 250.0
	set_state("windup")

func tick(world) -> void:
	clock()
	frenzy_wait = maxi(0, frenzy_wait - 1)
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if not common(world):
		match state:
			"buried": # two pale eyes between the skulls
				vx = 0.0
				if near < 62.0 and absf(p.y - y) < 70.0 and p.state != "dead":
					face(dx)
					set_state("rise")
					world.emit("unwall", x, y)
			"rise":
				vx = facing * 14.0
				if t >= CLIMB:
					cooldown = world.rng.randi_range(4, 26)
					set_state("chase")
			"idle":
				vx = 0.0
				if near < 220.0 and absf(p.y - y) < 120.0 and p.state != "dead":
					world.emit("chitter", x, y)
					set_state("chase")
			"chase":
				if p.state == "dead":
					vx = 0.0
					set_state("idle")
				else:
					_hunt(world, p, dx, near, big)
			"windup":
				vx = 0.0 if act != "again" else facing * 30.0
				if t >= windup:
					struck = false
					if act == "jump":
						vx = facing * leap_speed
						vy = -165.0
						set_state("leap")
					else:
						vx = facing * 150.0
						set_state("strike")
			"strike":
				vx *= 0.8
				if t <= 5:
					strike(world, ahead(50.0 if big else 36.0, h * 0.95, 6.0), 0.7)
				if t >= 7:
					if second: # it does not turn: roll through, and its back is open
						start("again")
					else:
						rest = 26 if big and power >= 4 else 34
						set_state("recover")
			"leap":
				strike(world, rect().grow(4.0))
				if grounded and t > 4:
					rest = 50
					world.emit("collapse", x, y)
					set_state("recover")
			"frenzy": # one parry stops it
				if t < FRENZY:
					vx = 0.0
				else:
					face(dx)
					vx = facing * (150.0 if power >= 4 else 120.0) if near > 26.0 else 0.0
					var beat := (t - FRENZY) % BEAT
					if beat == 0:
						struck = false
					if beat < 4:
						strike(world, ahead(50.0, h * 0.95, 6.0), 0.6)
					if t >= FRENZY + BEAT * CLAWS - 1:
						frenzy_wait = 260 + world.rng.randi_range(0, 90)
						act = "jump" # it falls over
						rest = 70
						set_state("recover")
			"recover":
				vx *= 0.86
				if t >= rest:
					cooldown = world.rng.randi_range(10, 40)
					set_state("chase")
	move(world.level, Rules.DT)

func _hunt(world, p, dx: float, near: float, big: bool) -> void:
	if near > 8.0:
		face(dx)
	var burst: bool = (world.ticks + id * 17) % 46 < 30 # it runs, stops, and runs again
	vx = move_toward(vx, facing * (speed if burst else 18.0) if near > w else 0.0, 14.0)
	if not grounded:
		return
	if blocked:
		vy = -290.0
	elif p.y < y - 36.0 and near < 70.0 and t % 40 == 0:
		vy = -300.0
	elif p.y > y + 30.0 and p.grounded:
		drop = 8
	if cooldown > 0 or absf(p.y - y) >= 50.0:
		return
	if big and power >= 3 and frenzy_wait == 0 and near < 130.0:
		set_state("frenzy")
		world.emit("chitter", x, y)
	elif near < (46.0 if big else 34.0):
		start("claw")
		world.emit("chitter", x, y)
	elif near > 58.0 and near < (135.0 if big else 104.0) and world.rng.randi_range(1, 100) <= 7:
		start("jump")
		world.emit("chitter", x, y)

func contact_in(p) -> int:
	if state == "frenzy":
		if t < FRENZY:
			return FRENZY - t
		var beat := (t - FRENZY) % BEAT
		return -1 if beat < 5 or t + BEAT - beat >= FRENZY + BEAT * CLAWS - 1 else BEAT - beat
	return super(p)

func immune() -> bool:
	return super() or state == "buried"

## Lying on its face it cannot be stabbed in the back, but everything else works.
func back_open(dir: int) -> bool:
	return super(dir) and not (state == "recover" and act == "jump")

func steady() -> bool:
	return state in ["leap", "frenzy"] or super()

func call_help(world) -> void:
	for side in [-1, 1]:
		world.spawn("wretch", clampf(x + side * 80.0, 40.0, world.level.width - 40.0), 70.0, "drop", "minion")
