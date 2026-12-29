extends "res://sim/planted_sim.gd"
## The Rotting Gardener, boss of floor 60. A duel about the ground. Phase 1: scythe, watering can, and beds that bloom if
## nobody cuts the sprout. Phase 2: roots, and he plants himself to heal: cut a flower, and he is torn open. Phase 3: heads
## fall from his branches and the scythe flies. Second life: the tree gets up, with him in it, and the room grows closed.

const SLEEP_RANGE := 250.0
const WATER := 40      # the can tips over
const SOW := 34
const DIG := 38        # he strikes the earth, then the roots run
const THROW := 34
const ROOTED := 330    # so long he stays in the earth
const SIP := 0.00034   # of all his health, each tick
const FEAST := 48      # the tree bends down
const SHAKE := 40
const CLOSE := 330.0   # how far from the middle the walls stop
const SPACE := [78.0, 1162.0]

var phase := 1
var wary := 0
var water_wait := 170
var sow_wait := 60
var dig_wait := 90
var plant_wait := 420
var throw_wait := 160
var fruit_wait := 120
var feast_wait := 330
var flowers := []      # x, y, t, hp: only while he is in the earth
var walls := []        # two walls of thorns: left and right
var wall_wait := 0
var chain := 0

func _body(_big: bool) -> void:
	species = "gardener"
	w = 32.0
	h = 112.0
	max_hp = 3500.0
	lives = 1
	rebirth = 0.52
	dmg = 115.0
	speed = 60.0
	stagger = 60
	tough = 170.0
	open_ticks = 110
	dry = 0.25
	call_sound = "creak"
	_moves()

func _moves() -> void:
	var i := mini(phase, 3) - 1
	attacks = {
		"mow": {"wind": [42, 38, 35][i], "hit": 7, "reach": 120.0, "tall": 21.0, "low": 0.0, "dmg": 0.85, "kind": "wave", "rest": 46, "push": 90.0, "steps": 15, "next": ["reap", [40, 60, 75][i]]},
		"reap": {"wind": [33, 30, 28][i], "hit": 6, "reach": 110.0, "tall": 92.0, "rest": 46, "push": 110.0, "steps": 14, "next": ["mow", 45] if phase >= 3 else []},
		"fell": {"wind": [54, 50, 47][i], "hit": 5, "reach": 106.0, "tall": 118.0, "dmg": 1.4, "kind": "heavy", "rest": 80, "push": 60.0, "steps": 12},
		"kick": {"wind": 22, "hit": 5, "reach": 54.0, "tall": 60.0, "dmg": 0.5, "kind": "heavy", "rest": 32, "push": 30.0},
	} if phase < 4 else {
		"low": {"wind": 44, "hit": 9, "reach": 186.0, "tall": 22.0, "low": 0.0, "dmg": 0.85, "kind": "wave", "rest": 50, "push": 0.0, "steps": 17, "next": ["high", 65]},
		"high": {"wind": 34, "hit": 9, "reach": 186.0, "tall": 100.0, "low": 24.0, "rest": 50, "push": 0.0, "steps": 17, "next": ["low", 40]},
		"slam": {"wind": 52, "hit": 6, "reach": 112.0, "tall": 120.0, "dmg": 1.35, "kind": "heavy", "both": true, "rest": 88, "push": 0.0, "steps": 14},
	}

func title() -> String:
	return "The Garden" if phase == 4 else "The Rotting Gardener"

func _always(world, p) -> void:
	for k in ["wary", "water_wait", "sow_wait", "dig_wait", "plant_wait", "throw_wait", "fruit_wait", "feast_wait", "wall_wait"]:
		set(k, maxi(0, get(k) - 1))
	if state != "rooted" and not flowers.is_empty():
		flowers = []
	if not walls.is_empty():
		if alive() and not lying():
			var middle: float = world.level.width * 0.5
			walls[0] = move_toward(walls[0], middle - CLOSE, 0.45)
			walls[1] = move_toward(walls[1], middle + CLOSE, 0.45)
		if state == "dead":
			walls = []
			return
		if wall_wait == 0 and p.state != "dead" and (p.x < walls[0] + 8.0 or p.x > walls[1] - 8.0):
			wall_wait = 36
			p.cut(world, dmg * 0.4)
			world.emit("pricked", p.x, p.y - 18.0)
			p.vx = 210.0 if p.x < x else -210.0
			p.vy = -80.0
		p.x = clampf(p.x, walls[0], walls[1])

func _hunt(world, p, dx: float, near: float) -> void:
	if phase == 4:
		_garden(world, p, dx, near)
		return
	face(dx)
	if p.state == "roll" and p.t == 1 and near < 74.0 and cooldown == 0 and world.rng.randi_range(1, 100) <= 55: # he waits for the end of a roll
		cooldown = 13
	vx = facing * speed * (1.0 + 0.13 * (phase - 1)) if near > 76.0 else 0.0
	if grounded and blocked:
		vy = -230.0
	if cooldown > 0 or not grounded:
		return
	if phase >= 2 and plant_wait == 0 and hp < max_hp * 0.85 and near > 60.0:
		plant_wait = 1250
		flowers = [{"x": SPACE[0], "t": 0, "hp": 2, "still": 0}, {"x": world.level.width - SPACE[0], "t": 0, "hp": 2, "still": 0}]
		set_state("rooted")
		world.emit("roots_down", x, y)
		return
	if sow_wait == 0 and world.garden.beds.size() < 3:
		sow_wait = 460 - phase * 50
		set_state("sow")
		world.emit("seeds", x, y - 50.0)
		return
	if phase >= 2 and dig_wait == 0 and near > 50.0:
		dig_wait = 480 - phase * 40
		set_state("dig")
		world.emit("creak", x, y)
		return
	if phase >= 3 and fruit_wait == 0:
		fruit_wait = 520
		set_state("shake")
		world.emit("creak", x, y - 60.0)
		return
	if phase >= 3 and throw_wait == 0 and near > 90.0:
		throw_wait = 480
		set_state("throw")
		return
	if water_wait == 0 and near > 56.0 and near < 210.0:
		water_wait = 520 - phase * 50
		set_state("water")
		world.emit("can", x, y - 40.0)
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 46.0 and roll <= 38:
		start(world, "kick")
	elif near < 100.0 and wary > 0:
		start(world, "fell")
	elif near < 100.0:
		start(world, "fell" if roll <= 26 else ("mow" if roll <= 60 else "reap"))
	elif near < 116.0 and roll <= 50:
		start(world, "mow")
	else:
		cooldown = 6

func _garden(world, p, dx: float, near: float) -> void:
	face(dx)
	vx = facing * 40.0 if near > 88.0 else 0.0
	if cooldown > 0:
		return
	if feast_wait == 0 and near < 170.0:
		feast_wait = 560
		set_state("feast")
		world.emit("creak", x, y - 100.0)
		return
	if dig_wait == 0:
		dig_wait = 430
		set_state("dig")
		world.emit("creak", x, y)
		return
	if fruit_wait == 0:
		fruit_wait = 470
		set_state("shake")
		world.emit("creak", x, y - 100.0)
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 96.0 and roll <= 34:
		start(world, "slam")
	elif near < 176.0:
		start(world, "low" if roll <= 68 else "high")
	else:
		cooldown = 6

func _lands(world, _p) -> void:
	if act in ["fell", "slam"]:
		world.emit("slam", x + (facing * 66.0 if act == "fell" else 0.0), y)
		if act == "slam":
			world.emit("quake", x, y)
	elif act in ["low", "high"]:
		world.emit("branch", x + facing * 80.0, y - (10.0 if act == "low" else 50.0))

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	var was := struck
	super(world, box, scale, kind)
	if act == "kick" and state == "strike" and struck and not was and world.player.state != "dead":
		world.player.vx = facing * 300.0

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"sleep": # he digs, and does not look up
			if near < SLEEP_RANGE and p.state != "dead":
				set_state("wake")
		"wake":
			if t == 46:
				face(dx)
				world.emit("roar", x, y - 80.0)
			if t >= 96:
				cooldown = 14
				set_state("chase")
		"ring": # between the phases
			if t == 40:
				world.emit("roar", x, y - 80.0)
				if phase == 3:
					world.emit("bursts_open", x, y - 90.0)
			if t >= 88:
				cooldown = 16
				set_state("chase")
		"water": # a rain of dust in front of him. Behind him the air is clean
			if t < 26:
				face(dx)
			if t in [WATER, WATER + 9, WATER + 18]:
				var i := (t - WATER) / 9
				world.garden.puff(world, clampf(x + facing * (62.0 + 58.0 * i), 20.0, world.level.width - 20.0), y, 42.0, 210)
			if t >= 86:
				cooldown = 8
				set_state("chase")
		"sow":
			if t == SOW:
				var kinds := ["thorns", "pods", "grafts"]
				for i in (1 if phase == 1 else 2):
					var at: float = p.x + (dx * 0.0 + [70.0, -90.0][i]) * facing
					at = clampf(at, 90.0, world.level.width - 90.0)
					var kind: String = kinds[world.rng.randi_range(0, 2)]
					if kind == "grafts" and world.enemies.filter(func(e): return e != self and e.alive()).size() > 1:
						kind = "pods"
					if not world.garden.beds.any(func(b): return absf(b.x - at) < 40.0):
						world.garden.sow(at, y, kind)
						world.emit("sown", at, y)
			if t >= 64:
				cooldown = 8
				set_state("chase")
		"dig":
			if t < 24:
				face(dx)
			if t == DIG:
				world.emit("slam", x + facing * 40.0, y)
				world.emit("thorns_go", x + facing * 40.0, y)
				if phase == 4: # to both sides
					for i in 5:
						for side in [-1, 1]:
							world.garden.root(x + side * (76.0 + 48.0 * i), y, dmg * 0.7, i * 9)
				else:
					for i in 7:
						world.garden.root(x + facing * (58.0 + 42.0 * i), y, dmg * 0.7, i * 7)
			if t >= DIG + 44:
				cooldown = 10
				set_state("chase")
		"shake": # first their shadows
			if t == SHAKE:
				world.emit("bursts_open", x, y - 90.0)
				for i in (4 if phase < 4 else 5):
					var from: float = 60.0 if walls.is_empty() else walls[0] + 30.0
					var to: float = world.level.width - 60.0 if walls.is_empty() else walls[1] - 30.0
					world.shoot("ham", p.x if i == 0 else float(world.rng.randi_range(int(from), int(to))), 44.0, 0.0, 0.0, dmg * 0.65, 0.0, 300)
					world.shots[-1].merge({"wait": 42 + i * 13, "look": "fruit"}, true)
			if t >= SHAKE + 46:
				cooldown = 10
				set_state("chase")
		"throw":
			if t < 24:
				face(dx)
			if t == THROW:
				world.shoot("cleaver", x + facing * 44.0, y - 26.0, facing * 420.0, 0.0, dmg * 0.8, 0.0, 400)
				world.shots[-1].merge({"by": self, "way": facing, "wait": 0, "t": 0, "look": "scythe"})
				world.emit("throw", x + facing * 40.0, y - 60.0)
			if t > THROW and not world.shots.any(func(s): return s.kind == "cleaver"):
				cooldown = 10
				set_state("chase")
		"rooted": # he drinks. Cut a flower
			for f: Dictionary in flowers:
				f.t += 1
				f.still = maxi(0, f.still - 1)
			hp = minf(max_hp, hp + max_hp * SIP)
			if t % 30 == 0:
				world.emit("root_drinks", x, y - 90.0, roundf(max_hp * SIP * 30.0))
			if t % 78 == 40: # and his roots look for you
				world.garden.root(p.x, y, dmg * 0.6)
				world.garden.root(p.x + p.vx * 0.5, y, dmg * 0.6, 8)
			if t >= ROOTED:
				cooldown = 12
				set_state("chase")
		"feast": # the crown comes down with an open mouth. Red. When it misses, the heart is open
			if t < 32:
				face(dx)
			if t == FEAST:
				struck = false
				world.emit("slam", x + facing * 90.0, y)
			if t >= FEAST and t < FEAST + 7 and not struck and Rect2(x + (24.0 if facing > 0 else -148.0), y - 62.0, 124.0, 62.0).intersects(p.rect()):
				struck = p.take_hit(world, dmg * 1.3, facing, null, "wave")
				if struck:
					hp = minf(max_hp, hp + roundf(max_hp * 0.03))
					world.emit("root_drinks", x, y - 100.0, roundf(max_hp * 0.03))
			if t >= FEAST + 12:
				if struck:
					cooldown = 20
					set_state("chase")
				else:
					open_ticks = 130
					open(world)

## Something of his was struck: a flower.
func touched(world, box: Rect2, _dir: int) -> void:
	if state != "rooted":
		return
	for f: Dictionary in flowers:
		if f.still == 0 and f.t > 20 and box.intersects(Rect2(f.x - 16.0, y - 48.0, 32.0, 48.0)):
			f.still = 9
			f.hp -= 1
			world.emit("flower_cut", f.x, y - 34.0)
			if f.hp <= 0:
				hp -= roundf(max_hp * 0.03)
				flowers = []
				if hp <= 0.0:
					die(world, 1, true)
					return
				if not _next_phase():
					open_ticks = 140
					open(world)
				return

func immune() -> bool:
	return lying() or state in ["sleep", "wake", "ring", "held"] or downed

func danger_in(p) -> int:
	match state:
		"feast": return FEAST - t if t <= FEAST else -1
		"throw": return THROW - t + int(maxf(0.0, absf(p.x - x) - 50.0) / 6.8) if t <= THROW else -1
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
	h = 150.0
	poise = 0.0
	tough = 190.0
	_moves()
	dig_wait = 150
	fruit_wait = 280
	feast_wait = 330
	walls = [40.0, world.level.width - 40.0]
	world.emit("walls_grow", x, y)

func _clear(world) -> void:
	flowers = []
	world.garden.beds.clear()
	world.garden.roots.clear()
	world.garden.hedges.clear()
	world.garden.pods.clear()
	world.shots = world.shots.filter(func(s): return not s.kind in ["cleaver", "ham"])
	for e in world.enemies:
		if e != self and e.alive():
			e.die(world, 1, false)

func _next_phase() -> bool:
	var now := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if now <= phase:
		return false
	phase += 1
	_moves()
	poise = 0.0
	plant_wait = 300 if phase == 2 else 600
	dig_wait = 60
	throw_wait = 200
	fruit_wait = 30
	set_state("ring")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, _kick := false) -> void:
	if immune():
		return
	if state == "rooted": # bark
		amount = roundf(amount * 0.4)
	hp -= amount
	flash = 6
	world.emit("hit", x, y - minf(h * 0.5, 56.0), amount, self)
	world.freeze = 6 if heavy else 3
	if hp <= 0.0:
		die(world, dir, heavy)
		return
	if _next_phase() or state in ["open", "rooted"]:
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
	return [phase, flowers.size(), walls]
