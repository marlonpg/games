extends "res://sim/enemy_sim.gd"
## The Bone Cantor sings the dead awake. Weak alone: kill it first, and everything it raised falls down again.
## From 3x the Elite sings a low note that runs along the floor.

const RAISE := 90
const LIGHT := 40
const BLOW := 26
const NOTE := 44
const FAR := 260.0 # how far it can raise bones

var raise_wait := 150
var light_wait := 60
var note_wait := 130
var target := {}   # the bones it sings to
var act := "blow"
var choir := []    # those it raised

func _body(big: bool) -> void:
	species = "cantor"
	bones = true
	spine = true
	w = 26.0 if big else 18.0
	h = 80.0 if big else 54.0
	max_hp = 150.0 if big else 57.0
	dmg = 17.55
	speed = 40.0 if big else 26.0
	tough = 12.0
	windup = BLOW

func tick(world) -> void:
	clock()
	raise_wait = maxi(0, raise_wait - 1)
	light_wait = maxi(0, light_wait - 1)
	note_wait = maxi(0, note_wait - 1)
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if not common(world):
		match state:
			"idle":
				vx = 0.0
				if near < 300.0 and absf(p.y - y) < 150.0 and p.state != "dead":
					set_state("chase")
			"chase":
				if p.state == "dead":
					set_state("idle")
				else:
					_sing(world, p, dx, near, big)
			"raise":
				vx = 0.0
				if t == 4:
					world.emit("sing", x, y)
				if t >= RAISE:
					raise_wait = 300 if big and power >= 4 else 480
					_wake_bones(world)
					set_state("recover")
			"light":
				vx = 0.0
				if t == LIGHT:
					var from := Vector2(x + facing * 16.0, y - h * 0.62)
					var way := (Vector2(p.x, p.y - 22.0) - from).normalized() * (140.0 if big else 110.0)
					world.shoot("light", from.x, from.y, way.x, way.y, dmg * 0.9, 0.0, 190)
					world.emit("light", from.x, from.y)
				if t >= LIGHT + 40:
					light_wait = world.rng.randi_range(110, 200)
					set_state("chase")
			"note":
				vx = 0.0
				if t == NOTE:
					for side in [-1, 1]:
						world.shoot("wave", x + side * 20.0, y - 5.0, side * 175.0, 0.0, dmg, 0.0, 100)
					world.emit("bell_low", x, y)
				if t >= NOTE + 34:
					note_wait = 260
					set_state("recover")
			"windup":
				vx = 0.0
				if t >= windup:
					struck = false
					vx = facing * 90.0
					set_state("strike")
			"strike":
				vx *= 0.85
				if t <= 5:
					strike(world, ahead(54.0 if big else 38.0, h * 0.8, 6.0), 0.8)
				if t >= 12:
					set_state("recover")
			"recover":
				vx *= 0.8
				if t >= 50:
					cooldown = world.rng.randi_range(10, 40)
					set_state("chase")
	move(world.level, Rules.DT)

func _sing(world, p, dx: float, near: float, big: bool) -> void:
	face(dx)
	var way := 0.0
	if near < 140.0:
		way = -1.3
	elif near > 230.0 and near < 420.0:
		way = 1.0
	vx = facing * speed * way
	if way != 0.0 and grounded and (blocked or not ground_at(world.level, x + signf(vx) * 14.0)): # it stays on its balcony
		vx = 0.0
	if not grounded:
		return
	if near < 42.0 and absf(p.y - y) < 50.0 and cooldown == 0:
		act = "blow"
		set_state("windup")
		world.emit("rattle", x, y)
	elif big and power >= 3 and note_wait == 0 and absf(p.y - y) < 60.0 and near < 260.0:
		set_state("note")
		world.emit("sing", x, y)
	elif raise_wait == 0 and _find_bones(world):
		set_state("raise")
	elif light_wait == 0 and near < 320.0:
		set_state("light")
		world.emit("glow", x, y)

func _find_bones(world) -> bool:
	for b: Dictionary in world.remains:
		if not b.used and world.ticks > b.when + 60 and absf(b.x - x) < FAR and absf(b.y - y) < 160.0:
			target = b
			return true
	return false

func _wake_bones(world) -> void:
	if target.is_empty() or target.used:
		return
	target.used = true
	var e = world.spawn(target.species, target.x, target.y, "rise", "minion")
	e.raised = true
	e.facing = 1 if world.player.x > e.x else -1
	choir.append(e)
	world.emit("raised", e.x, e.y)

func contact_in(p) -> int:
	return super(p) if state == "windup" else -1

func danger_in(_p) -> int:
	return NOTE - t if state == "note" and t <= NOTE else -1

func steady() -> bool: # any real blow stops the song
	return role == "elite" and state in ["note", "windup", "strike"]

func die(world, dir: int, heavy: bool) -> void:
	super(world, dir, heavy)
	for e in choir: # the singing stops
		if e.alive():
			e.hp = 0.0
			e.set_state("dead")
			world.emit("collapse", e.x, e.y)

func call_help(world) -> void:
	for side in [-1, 1]:
		world.spawn("wretch", clampf(x + side * 80.0, 40.0, world.level.width - 40.0), Rules.GROUND, "rise", "minion")
