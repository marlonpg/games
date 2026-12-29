extends "res://sim/cook_sim.gd"
## The Choir, boss of floor 90. Thirty singers who grew together, with the pipes of an organ in their backs. Three voices:
## the bass sweeps and pounds. The tenor does every blow twice (the canon: a pale second one repeats it a moment later at
## the same place, and that one goes through a shield) and calls the chord of the windows. The soprano screams rings over the floor and lights it in stripes.
## The great censer that hangs in the room knocks it open. Second life: The First Voice. She strikes on the beat.

const SLEEP_RANGE := 260.0
const CANON := 54       # ticks after a blow its echo comes
const WARY := 430
const BEAT := 20        # her blows begin on it
const HOLDS := 92       # one long note
const CLOSE := 82.0     # near her it is still
const BREATH := 105
const STRIPE := 118.0
const GAP := 62.0

var phase := 1
var wary := 0
var chord_wait := 120
var scream_wait := 90
var verse_wait := 260
var note_wait := 200
var glide_wait := 100
var twins := 0
var canon := []         # act, x, y, dir, t, done, dmg

func _body(_big: bool) -> void:
	species = "choir"
	w = 62.0
	h = 126.0
	max_hp = 7400.0
	lives = 1
	rebirth = 0.55
	dmg = 300.0
	speed = 52.0
	stagger = 60
	tough = 220.0
	open_ticks = 110
	call_sound = "choir"
	_moves()

func _moves() -> void:
	var i := mini(phase, 3) - 1
	attacks = {
		"sweep": {"wind": [42, 39, 36][i], "hit": 7, "reach": 132.0, "tall": 78.0, "low": 4.0, "rest": 44, "push": 90.0, "steps": 14, "next": ["back", [60, 65, 80][i]]},
		"back": {"wind": [30, 28, 25][i], "hit": 7, "reach": 126.0, "tall": 70.0, "low": 4.0, "dmg": 0.85, "rest": 48, "push": 90.0, "steps": 14, "next": ["hands", [30, 30, 45][i]]},
		"hands": {"wind": [46, 43, 40][i], "hit": 9, "reach": 210.0, "tall": 22.0, "low": 0.0, "dmg": 0.8, "kind": "wave", "rest": 46, "push": 0.0, "steps": 17, "next": ["pound", [0, 25, 40][i]]},
		"pound": {"wind": [56, 53, 50][i], "hit": 6, "reach": 118.0, "tall": 124.0, "low": 0.0, "dmg": 1.4, "kind": "heavy", "both": true, "rest": 86, "push": 0.0, "steps": 13},
	} if phase < 4 else {
		"one": {"wind": 40, "hit": 5, "reach": 92.0, "tall": 60.0, "low": 6.0, "rest": 40, "push": 230.0, "steps": 12, "next": ["two", 92]},
		"two": {"wind": 28, "hit": 5, "reach": 92.0, "tall": 60.0, "low": 2.0, "dmg": 0.85, "rest": 40, "push": 230.0, "steps": 12, "next": ["three", 74]},
		"three": {"wind": 48, "hit": 6, "reach": 104.0, "tall": 110.0, "low": 0.0, "dmg": 1.35, "kind": "heavy", "rest": 72, "push": 200.0, "steps": 12},
		"glide": {"wind": 40, "hit": 17, "reach": 34.0, "tall": 70.0, "low": 0.0, "dmg": 1.05, "kind": "heavy", "rest": 44, "push": 640.0, "steps": 26, "next": ["one", 40]},
	}

func title() -> String:
	return "The First Voice" if phase == 4 else "The Choir"

func _always(world, p) -> void:
	for k in ["wary", "chord_wait", "scream_wait", "verse_wait", "note_wait", "glide_wait"]:
		set(k, maxi(0, get(k) - 1))
	for q: Dictionary in canon: # the second voice
		q.t += 1
		var a := blow(q.act)
		if q.t == CANON:
			world.emit("canon", q.x + q.dir * 60.0, q.y - 40.0)
		if q.t >= CANON and q.act == "glide":
			q.x += q.dir * a.push * Rules.DT * 0.8
		if q.t >= CANON and q.t <= CANON + a.hit and not q.done:
			if _ghost_box(q, a).intersects(p.rect()):
				q.done = p.take_hit(world, q.dmg * a.dmg, q.dir, null, "wave") # a shield does not stop a voice
	canon = canon.filter(func(q): return q.t < CANON + 24)

func _ghost_box(q: Dictionary, a: Dictionary) -> Rect2:
	var tall: float = a.tall
	if a.both:
		return Rect2(q.x - a.reach, q.y - tall, a.reach * 2.0, tall - a.low)
	return Rect2(q.x - 6.0 if q.dir > 0 else q.x - a.reach, q.y - tall, a.reach + 6.0, tall - a.low)

## Ticks until an echo reaches him, or -1.
func memory_in(p) -> int:
	var best := -1
	for q: Dictionary in canon:
		var box := _ghost_box(q, blow(q.act)).grow(10.0)
		if q.act == "glide":
			box = box.merge(Rect2(box.position + Vector2(q.dir * 170.0, 0.0), box.size))
		if q.t <= CANON and box.intersects(p.rect()):
			best = CANON - q.t if best < 0 else mini(best, CANON - q.t)
	return best

func _hunt(world, p, dx: float, near: float) -> void:
	if phase == 4:
		_first(world, p, dx, near)
		return
	face(dx)
	vx = facing * speed * (1.0 + 0.12 * (phase - 1)) if near > 96.0 else 0.0
	if cooldown > 0 or not grounded:
		return
	if phase >= 3 and verse_wait == 0:
		verse_wait = 620
		set_state("verses")
		world.emit("choir", x, y - 100.0)
		return
	if phase >= 3 and scream_wait == 0:
		scream_wait = 480
		set_state("scream")
		world.emit("choir_screams", x, y - 100.0)
		return
	if phase >= 2 and chord_wait == 0 and world.cathedral.sung < 0:
		chord_wait = 620
		set_state("chord")
		world.emit("choir", x, y - 100.0)
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 122.0:
		start(world, "pound" if roll <= 24 or wary > WARY - 60 else ("hands" if roll <= 44 else "sweep"))
	elif near < 205.0 and roll <= 45:
		start(world, "hands")
	else:
		cooldown = 6

func _first(world, _p, dx: float, near: float) -> void:
	face(dx)
	var goal := 74.0
	vx = move_toward(vx, facing * 122.0 if near > goal else 0.0, 14.0)
	if cooldown > 0 or not grounded or world.ticks % BEAT != 0:
		return
	if note_wait == 0:
		note_wait = 600
		set_state("note")
		world.emit("first_note", x, y - 70.0)
		return
	if verse_wait == 0:
		verse_wait = 640
		set_state("verses")
		world.emit("first", x, y - 70.0)
		return
	if glide_wait == 0 and near > 96.0 and near < 330.0:
		glide_wait = 210
		start(world, "glide")
		if hp < max_hp * 0.6: # somebody comes from the other side, too
			canon.append({"act": "glide", "x": 2.0 * world.player.x - x, "y": y, "dir": -facing, "t": CANON - 40, "done": false, "dmg": dmg * 0.7})
		return
	if near < 96.0:
		start(world, "one")

func _lands(world, _p) -> void:
	match act:
		"pound":
			world.emit("slam", x, y)
			world.emit("quake", x, y)
			for side in [-1, 1]:
				world.shoot("wave", x + side * 60.0, y - 6.0, side * 215.0, 0.0, dmg * 0.5, 0.0, 46)
		"hands":
			world.emit("hands_run", x + facing * 90.0, y)
		"three":
			world.emit("slam", x + facing * 60.0, y)
	if phase in [2, 3] and act != "pound":
		canon.append({"act": act, "x": x, "y": y, "dir": facing, "t": 0, "done": false, "dmg": dmg * 0.7})

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"sleep": # it hums
			if near < SLEEP_RANGE and p.state != "dead":
				set_state("wake")
		"wake":
			if t == 46:
				face(dx)
				world.emit("roar", x, y - 90.0)
			if t >= 96:
				cooldown = 14
				set_state("chase")
		"ring": # another voice takes over
			if t == 40:
				world.emit("roar", x, y - 90.0)
			if t >= 86:
				cooldown = 14
				set_state("chase")
		"chord":
			if t == 30:
				world.cathedral.call_chord()
			if t >= 76:
				cooldown = 10
				set_state("chase")
		"scream":
			for i in 3:
				if t == 44 + i * 30:
					for side in [-1, 1]:
						world.shoot("wave", x + side * 40.0, y - 6.0, side * 250.0, 0.0, dmg * 0.62, 0.0, 150)
						world.shots[-1].look = "voice"
					world.emit("ring_goes", x, y)
			if t >= 150:
				cooldown = 14
				set_state("chase")
		"verses": # first these stripes, then the others
			if t == 24:
				var first: float = fposmod(p.x + GAP * 0.5 + 8.0, STRIPE + GAP) # his own place burns first or second, never both
				var bar: float = first - (STRIPE + GAP) + (0.0 if world.rng.randi_range(0, 1) == 0 else GAP + 10.0)
				while bar < world.level.width:
					world.cathedral.verse(bar, STRIPE, y, dmg * 0.85, 62)
					world.cathedral.verse(bar + STRIPE - 26.0, GAP + 52.0, y, dmg * 0.85, 62, 58)
					bar += STRIPE + GAP
			if t >= (110 if phase < 4 else 80):
				cooldown = 12
				set_state("chase")
		"note": # run to her
			if t == HOLDS:
				world.emit("note_burns", x, y - 40.0)
				if near > CLOSE and p.state != "dead":
					p.take_hit(world, world.cathedral.holy(p, dmg * 1.3), 1 if dx > 0.0 else -1, null, "wave")
			if t >= HOLDS + 10:
				set_state("breath")
		"breath": # nothing is left in her
			if t >= BREATH:
				cooldown = 8
				set_state("chase")

## The great censer.
func censed(world) -> void:
	if immune() or wary > 0 or phase == 4 or state == "open":
		return
	wary = WARY
	hp -= roundf(max_hp * 0.035)
	flash = 8
	world.freeze = 7
	world.emit("censed", x, y - 90.0, roundf(max_hp * 0.035), self)
	if hp <= 0.0:
		die(world, 1, true)
	elif not _next_phase():
		open_ticks = 135
		open(world)

func immune() -> bool:
	return lying() or state in ["sleep", "wake", "ring", "held"] or downed

func danger_in(p) -> int:
	if state == "note" and t <= HOLDS and absf(p.x - x) > CLOSE - 8.0:
		return HOLDS - t
	return super(p)

func parried(world) -> void:
	open_ticks = 80
	poise = maxf(poise, tough * 0.5) # the first one only shakes it
	if poise >= tough * 0.95:
		open(world)
		return
	poise += tough * 0.5
	poise_rest = 480
	rest = 56
	vx = -facing * 60.0
	set_state("recover")

func take_critical(world, amount: float, dir: int) -> void:
	super(world, amount, dir)
	vx = 0.0
	open_ticks = 110
	if alive() and state == "hurt":
		_next_phase()

func _second_life(_world) -> void:
	phase = 4
	w = 24.0
	h = 84.0
	speed = 122.0
	poise = 0.0
	tough = 170.0
	_moves()
	note_wait = 200
	verse_wait = 470
	glide_wait = 60

func _clear(world) -> void:
	canon.clear()
	world.cathedral.verses.clear()
	world.cathedral.sung = -1
	world.shots = world.shots.filter(func(s): return not s.kind in ["note", "wave", "lance"])
	for e in world.enemies:
		if e != self and e.alive():
			e.die(world, 1, false)

func _next_phase() -> bool:
	var now := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if phase == 4 or now <= phase:
		return false
	phase += 1
	_moves()
	poise = 0.0
	canon.clear()
	chord_wait = 20 if phase == 2 else 420
	scream_wait = 30
	verse_wait = 250
	set_state("ring")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, _kick := false) -> void:
	if immune():
		return
	if state == "breath":
		amount = roundf(amount * 1.35)
	hp -= amount
	flash = 6
	world.emit("hit", x, y - h * 0.55, amount, self)
	world.freeze = 6 if heavy else 3
	if hp <= 0.0:
		die(world, dir, heavy)
		return
	if _next_phase() or state == "open":
		return
	poise += force
	poise_rest = 480
	if poise >= tough:
		open_ticks = 110
		open(world)

func call_help(_world) -> void:
	pass

func die(world, _dir: int, _heavy: bool) -> void:
	if _not_yet(world):
		_clear(world)
		return
	hp = 0.0
	vx = 0.0
	set_state("dead")
	_clear(world)
	world.emit("kill", x, y - minf(h, 112.0), 0.0, self)

func marks() -> Array:
	return [phase, wary, canon.size(), chord_wait, verse_wait]
