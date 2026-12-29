extends "res://sim/cook_sim.gd"
## The Blind Archivist, boss of floor 80. He strikes where he heard you last. Who walks or stands is not there for him.
## Phase 1: the long pen, and the stamp. Phase 2: he writes lines that burn, and books fly. Phase 3: he puts the lamps out
## and reads your name. A bell drives him mad: he strikes it, and his back is open. Second life: The Thousand Eyes, his
## ink. It sees whatever moves. In the light of a lamp it dries.

const SLEEP_RANGE := 250.0
const REMEMBERS := 75    # ticks a noise stays in his ear
const FEELS := 50.0      # so near he feels your breath
const PATIENT := 130     # then he strikes around himself
const OPENS := 56        # the great eye
const LOOKS := 88
const SINK := 34
const HUNTS := 120
const RISES := 30
const BLAST := 92.0

var phase := 1
var wary := 0
var there := 0.0       # where he thinks you are
var knows := false
var lost_t := 0        # ticks without a sound
var bell_x := 0.0
var bell_seen := -9999
var write_wait := 90
var book_wait := 240
var name_wait := 60
var gaze_wait := 150
var arms_wait := 240
var sink_wait := 330
var dry_wait := 0
var seen := 0          # how long you have moved in front of the eye

func _body(_big: bool) -> void:
	species = "archivist"
	w = 34.0
	h = 126.0
	max_hp = 5400.0
	lives = 1
	rebirth = 0.55
	dmg = 200.0
	speed = 66.0
	stagger = 60
	tough = 200.0
	open_ticks = 110
	call_sound = "archivist"
	_moves()

func _moves() -> void:
	var i := mini(phase, 3) - 1
	attacks = {
		"stab": {"wind": [36, 33, 30][i], "hit": 6, "reach": 128.0, "tall": 70.0, "low": 14.0, "rest": 42, "push": 130.0, "steps": 13, "next": ["twice", [50, 65, 80][i]]},
		"twice": {"wind": [24, 22, 20][i], "hit": 6, "reach": 116.0, "tall": 76.0, "low": 10.0, "dmg": 0.85, "rest": 44, "push": 120.0, "steps": 13, "next": ["sweep", [30, 45, 60][i]]},
		"sweep": {"wind": [38, 35, 32][i], "hit": 7, "reach": 120.0, "tall": 58.0, "low": 0.0, "dmg": 0.95, "rest": 48, "push": 90.0, "steps": 14, "next": ["stamp", [0, 25, 45][i]]},
		"stamp": {"wind": [54, 51, 47][i], "hit": 6, "reach": 104.0, "tall": 126.0, "low": 0.0, "dmg": 1.45, "kind": "heavy", "rest": 84, "push": 50.0, "steps": 12},
		"grope": {"wind": 40, "hit": 8, "reach": 116.0, "tall": 60.0, "low": 0.0, "dmg": 0.8, "both": true, "rest": 60, "push": 0.0, "steps": 16},
		"ring": {"wind": 34, "hit": 6, "reach": 110.0, "tall": 140.0, "low": 0.0, "dmg": 1.5, "kind": "heavy", "rest": 10, "push": 40.0, "steps": 12},
	} if phase < 4 else {
		"arm": {"wind": 44, "hit": 9, "reach": 205.0, "tall": 22.0, "low": 0.0, "dmg": 0.85, "kind": "wave", "rest": 44, "push": 0.0, "steps": 17, "next": ["lash", 55]},
		"lash": {"wind": 33, "hit": 8, "reach": 152.0, "tall": 100.0, "low": 22.0, "rest": 48, "push": 50.0, "steps": 16, "next": ["crash", 35]},
		"crash": {"wind": 50, "hit": 6, "reach": 112.0, "tall": 120.0, "dmg": 1.35, "kind": "heavy", "both": true, "rest": 78, "push": 0.0, "steps": 14},
	}

func title() -> String:
	return "The Thousand Eyes" if phase == 4 else "The Blind Archivist"

func _always(world, p) -> void:
	for k in ["wary", "write_wait", "book_wait", "name_wait", "gaze_wait", "arms_wait", "sink_wait", "dry_wait"]:
		set(k, maxi(0, get(k) - 1))
	if phase < 4:
		_listens(world, p)
	elif alive() and not lying() and dry_wait == 0 and not state in ["open", "under", "erupt"] and world.library.in_light(x, y):
		_dries(world)

## Where is he? Only the ears know.
func _listens(world, p) -> void:
	var lib = world.library
	knows = false
	if world.ticks - lib.heard_at < REMEMBERS and lib.heard != Vector2.INF:
		there = lib.heard.x
		knows = true
	if absf(p.x - x) < FEELS and absf(p.y - y) < 90.0:
		there = p.x
		knows = true
	lost_t = 0 if knows else lost_t + 1

func _hunt(world, p, dx: float, near: float) -> void:
	if phase == 4:
		_eyes(world, p, dx, near)
		return
	var lib = world.library
	if lib.rung_at > bell_seen and world.ticks - lib.rung_at < 40:
		bell_seen = lib.rung_at
		bell_x = lib.rung.x
		set_state("maddened")
		world.emit("archivist", x, y - 90.0)
		return
	var gx := there - x
	near = absf(gx)
	if not knows:
		vx = move_toward(vx, 0.0, 14.0)
		if lost_t >= 40:
			set_state("listen")
			world.emit("listens", x, y - 100.0)
		return
	face(gx)
	vx = facing * speed * (1.0 + 0.14 * (phase - 1)) if near > 84.0 else 0.0
	if grounded and blocked:
		vy = -230.0
	if cooldown > 0 or not grounded:
		return
	if phase >= 3 and name_wait == 0:
		name_wait = 560
		set_state("name")
		world.emit("lector", x, y - 90.0)
		return
	if phase >= 2 and write_wait == 0:
		write_wait = 520 - phase * 40
		set_state("write")
		world.emit("scribe", x, y - 60.0)
		return
	if phase >= 2 and book_wait == 0 and near > 90.0:
		book_wait = 460
		set_state("books")
		world.emit("archivist", x, y - 90.0)
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 124.0 and wary > 0:
		start(world, "stamp")
	elif near < 124.0:
		start(world, "stamp" if roll <= 24 else ("stab" if roll <= 66 else "sweep"))
	else:
		cooldown = 5

func _eyes(world, _p, dx: float, near: float) -> void:
	face(dx)
	vx = facing * 48.0 if near > 92.0 else 0.0
	if cooldown > 0 or not grounded:
		return
	if gaze_wait == 0:
		gaze_wait = 560
		seen = 0
		set_state("gaze")
		world.emit("eye_opens", x, y - 100.0)
		return
	if sink_wait == 0:
		sink_wait = 520
		set_state("sink")
		world.emit("sinks", x, y)
		return
	if arms_wait == 0 and near < 300.0:
		arms_wait = 470
		set_state("arms")
		world.emit("eyes_voice", x, y - 90.0)
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 96.0 and roll <= 36:
		start(world, "crash")
	elif near < 146.0 and roll <= 62:
		start(world, "lash")
	elif near < 196.0:
		start(world, "arm")
	else:
		cooldown = 6

func _lands(world, _p) -> void:
	match act:
		"stamp", "ring":
			world.emit("slam", x + facing * 76.0, y)
			world.emit("stamped", x + facing * 76.0, y)
			if act == "stamp" and phase >= 3:
				for side in [-1, 1]:
					world.shoot("wave", x + facing * 76.0, y - 6.0, side * 215.0, 0.0, dmg * 0.55, 0.0, 44)
		"crash":
			world.emit("slam", x, y)
			world.emit("quake", x, y)
			for side in [-1, 1]:
				world.library.spill(x + side * 120.0, 90.0, y, 330)
		"arm", "lash":
			world.emit("ink_arm", x + facing * 80.0, y - (10.0 if act == "arm" else 50.0))

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"sleep": # he reads with his fingers
			if near < SLEEP_RANGE and p.state != "dead":
				set_state("wake")
		"wake":
			if t == 46:
				face(dx)
				world.emit("roar", x, y - 90.0)
			if t >= 96:
				cooldown = 14
				there = p.x
				set_state("chase")
		"ring": # between the phases
			if t == 40:
				world.emit("roar", x, y - 90.0)
			if t == 60 and phase == 3:
				for l: Dictionary in world.library.lamps:
					world.library.snuff(world, l)
			if t >= 88:
				cooldown = 16
				set_state("chase")
		"listen": # a hand at his ear
			if knows:
				face(there - x)
				cooldown = 4
				set_state("chase")
			elif t % 50 == 25:
				facing = -facing
			if t >= PATIENT:
				lost_t = 0
				start(world, "grope")
		"maddened": # to the bell
			var way := bell_x - x
			face(way)
			if absf(way) > 74.0 and t < 150:
				vx = facing * 190.0
			elif t > 10:
				start(world, "ring")
		"write": # the floor in front of him, piece by piece
			if t < 10:
				face(there - x)
			for i in 2 + (1 if phase == 3 else 0):
				if t == 20 + i * 16:
					var long := 150.0
					world.library.write(x + facing * 30.0 + i * long * facing - (0.0 if facing > 0 else long), long - 4.0, y, dmg * 0.95)
			if t >= 104:
				cooldown = 10
				set_state("chase")
		"books": # out of all the shelves
			if t in [34, 50, 66]:
				var from := Vector2(x + facing * 20.0, y - 112.0)
				var way := Vector2(there - from.x, y - 22.0 - from.y).normalized()
				for i in 3:
					var v := way.rotated((i - 1) * 0.2) * 215.0
					world.shoot("page", from.x, from.y, v.x, v.y, dmg * 0.42, 0.0, 120)
				world.emit("pages", from.x, from.y)
			if t >= 96:
				cooldown = 10
				set_state("chase")
		"name":
			if t == 30:
				for i in 3:
					world.library.seal(world, dmg * 1.1, i * 36)
			if t >= 84:
				cooldown = 10
				set_state("chase")
		# --- the ink
		"gaze": # who moves now is seen
			if t < OPENS - 10:
				face(dx)
			if t == OPENS:
				world.emit("eye_looks", x, y - 100.0)
			if t >= OPENS and t < OPENS + LOOKS:
				if moving(p):
					seen += 1
				if seen >= 7 and p.state != "dead":
					seen = -26
					world.emit("eye_burns", p.x, p.y - 24.0)
					p.take_hit(world, dmg * 0.9, 1 if dx > 0.0 else -1, null, "wave")
			if t >= OPENS + LOOKS + 40: # and then it is dry and tired
				cooldown = 8
				set_state("chase")
		"arms": # one after the other under his feet
			if t == 26:
				for i in 4:
					world.library.seal(world, dmg * 0.95, i * 30, "arm")
			if t >= 100:
				cooldown = 8
				set_state("chase")
		"sink":
			if t >= SINK:
				set_state("under")
		"under": # only a puddle that runs
			face(dx)
			vx = facing * 172.0 if near > 10.0 else 0.0
			if t >= 40 and near < 16.0 or t >= HUNTS:
				set_state("erupt")
				world.emit("bubbles", x, y)
		"erupt":
			if t == RISES:
				world.emit("slam", x, y)
				world.emit("quake", x, y)
				world.emit("erupts", x, y)
				if near < BLAST and absf(p.y - y) < 110.0:
					p.take_hit(world, dmg * 1.25, 1 if dx > 0.0 else -1, null, "heavy")
			if t >= RISES + 70:
				cooldown = 10
				set_state("chase")

## Does the eye see him?
static func moving(p) -> bool:
	return absf(p.vx) > 16.0 or absf(p.vy) > 30.0 or p.state in ["roll", "attack", "skill"]

## The light has him.
func _dries(world) -> void:
	dry_wait = 900
	var much := roundf(max_hp * 0.05)
	for l: Dictionary in world.library.lamps:
		if absf(l.x - x) < world.library.GLOW:
			l.lit = mini(l.lit, 110)
	world.emit("dries", x, y - 60.0, much, self)
	hp -= much
	if hp <= 0.0:
		die(world, 1, true)
		return
	open_ticks = 130
	open(world)

## A shelf fell on him.
func crushed(world) -> void:
	if immune():
		return
	hp -= roundf(max_hp * 0.03)
	flash = 8
	if hp <= 0.0:
		die(world, 1, true)
	elif not _next_phase():
		open_ticks = 110
		open(world)

func immune() -> bool:
	return lying() or state in ["sleep", "wake", "ring", "held", "under"] or state == "sink" and t > 14 or state == "erupt" and t < RISES or downed

func danger_in(p) -> int:
	var near := absf(p.x - x)
	match state:
		"erupt": return RISES - t if t <= RISES and near < BLAST + 10.0 else -1
	return super(p)

func parried(world) -> void:
	open_ticks = 80
	poise = maxf(poise, tough * 0.5) # the first one only shakes him
	if poise >= tough * 0.95:
		open(world)
		return
	poise += tough * 0.5
	poise_rest = 480
	rest = 56
	vx = -facing * 60.0
	set_state("recover")

## The pen sticks in the floor below the bell.
func set_state(s: String) -> void:
	if s == "recover" and act == "ring" and state == "strike":
		act = ""
		open_ticks = 150
		super("open")
		return
	super(s)

func take_critical(world, amount: float, dir: int) -> void:
	super(world, amount, dir)
	vx = 0.0
	wary = 240
	open_ticks = 110
	if alive() and state == "hurt":
		_next_phase()

func _second_life(world) -> void:
	phase = 4
	w = 54.0
	h = 138.0
	poise = 0.0
	tough = 220.0
	_moves()
	gaze_wait = 90
	arms_wait = 260
	sink_wait = 420
	dry_wait = 240
	for l: Dictionary in world.library.lamps:
		world.library.snuff(world, l)

func _clear(world) -> void:
	world.library.lines.clear()
	world.library.seals.clear()
	world.shots = world.shots.filter(func(s): return not s.kind in ["page", "word", "wave"])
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
	write_wait = 30
	name_wait = 50
	set_state("ring")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, _kick := false) -> void:
	if immune():
		return
	if phase == 4 and world.library.in_light(x, y):
		amount = roundf(amount * 1.2)
	hp -= amount
	flash = 6
	world.emit("hit", x, y - 60.0, amount, self)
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
	super.set_state("dead")
	_clear(world)
	if phase == 4:
		world.library.light_all(world) # all the lamps, by themselves
	world.emit("kill", x, y - minf(h, 112.0), 0.0, self)

func marks() -> Array:
	return [phase, there, knows, dry_wait, seen]
