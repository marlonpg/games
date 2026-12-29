extends "res://sim/iron_sim.gd"
## The Chained Smith, boss of floor 70. A blind giant and the anvil on his chain. Black he is hard, glowing he is soft.
## Phase 1: hammer blows, and the anvil slides through the room. Phase 2: he rings the anvil, and the roof pours; his chain
## sweeps the floor. Phase 3: the anvil flies round him, and his hammer leaves fire. Two great hammers hang over the room:
## strike a chain when he stands below. Second life: he pours himself into the armor that he made for the King. It gets
## hotter with every blow until it bursts. In water it cracks.

const SLEEP_RANGE := 260.0
const PULL := 36       # he leans into the chain
const SLIDE := 400.0
const RINGS := [44, 70, 96]
const TURN := 34       # one round of the anvil
const SWELL := 74      # before it bursts
const WIDE := 176.0    # and how far
const SPIT := 44
const JUMP := 34

var phase := 1
var wary := 0
var drag_wait := 200
var ring_wait := 60
var sweep_wait := 120
var whirl_wait := 120
var spit_wait := 150
var call_wait := 260
var jump_wait := 200
var heat := 0.0        # second life: 0 to 100
var burst_next := false
var anvil := {"x": 0.0, "vx": 0.0, "done": true, "t": 0}

func _body(_big: bool) -> void:
	species = "chained"
	w = 38.0
	h = 116.0
	max_hp = 4500.0
	lives = 1
	rebirth = 0.55
	dmg = 142.0
	speed = 62.0
	stagger = 60
	tough = 190.0
	open_ticks = 110
	call_sound = "smith_grunt"
	_moves()

func _moves() -> void:
	var i := mini(phase, 3) - 1
	attacks = {
		"swing": {"wind": [37, 34, 31][i], "hit": 6, "reach": 112.0, "tall": 90.0, "low": 6.0, "rest": 44, "push": 120.0, "steps": 13, "next": ["back", [55, 70, 80][i]]},
		"back": {"wind": [27, 25, 23][i], "hit": 6, "reach": 112.0, "tall": 90.0, "low": 6.0, "dmg": 0.9, "rest": 46, "push": 110.0, "steps": 13, "next": ["over", [30, 40, 55][i]]},
		"over": {"wind": [54, 50, 46][i], "hit": 6, "reach": 108.0, "tall": 120.0, "low": 0.0, "dmg": 1.45, "kind": "heavy", "rest": 84, "push": 70.0, "steps": 12},
		"kick": {"wind": 22, "hit": 5, "reach": 56.0, "tall": 60.0, "dmg": 0.5, "kind": "heavy", "rest": 30, "push": 40.0},
		"sweep": {"wind": 42, "hit": 8, "reach": 176.0, "tall": 20.0, "low": 0.0, "dmg": 0.8, "kind": "wave", "rest": 44, "push": 0.0, "steps": 16, "next": ["high", 65]},
		"high": {"wind": 32, "hit": 8, "reach": 168.0, "tall": 84.0, "low": 24.0, "dmg": 0.85, "rest": 48, "push": 0.0, "steps": 16},
	} if phase < 4 else {
		"arm": {"wind": 44, "hit": 9, "reach": 190.0, "tall": 22.0, "low": 0.0, "dmg": 0.85, "kind": "wave", "rest": 44, "push": 0.0, "steps": 17, "next": ["hook", 60]},
		"hook": {"wind": 34, "hit": 8, "reach": 150.0, "tall": 104.0, "low": 22.0, "rest": 48, "push": 60.0, "steps": 16, "next": ["fists", 35]},
		"fists": {"wind": 50, "hit": 6, "reach": 118.0, "tall": 120.0, "dmg": 1.35, "kind": "heavy", "both": true, "rest": 78, "push": 0.0, "steps": 14},
	}

func title() -> String:
	return "The Masterpiece" if phase == 4 else "The Chained Smith"

func _always(world, p) -> void:
	for k in ["wary", "drag_wait", "ring_wait", "sweep_wait", "whirl_wait", "spit_wait", "call_wait", "jump_wait"]:
		set(k, maxi(0, get(k) - 1))
	if phase == 4 and not lying() and alive():
		if not state in ["open", "burst"]:
			heat = minf(100.0, heat + 0.045)
		glow = 30 if heat > 34.0 else 0
	_cool(world)
	if phase < 4:
		_anvil(world, p)

## The anvil lies where the chain left it, or it is on its way.
func _anvil(world, p) -> void:
	if anvil.x == 0.0:
		anvil.x = x + 60.0
	if state == "whirl" or absf(anvil.vx) < 20.0:
		anvil.vx = 0.0
		return
	anvil.x += anvil.vx * Rules.DT
	anvil.vx *= 0.988 if anvil.t < 44 else 0.9
	anvil.t += 1
	if anvil.x < 40.0 or anvil.x > world.level.width - 40.0:
		anvil.x = clampf(anvil.x, 40.0, world.level.width - 40.0)
		anvil.vx = 0.0
		world.emit("anvil", anvil.x, y - 10.0)
	if anvil.t % 9 == 0:
		world.emit("anvil_slides", anvil.x, y)
	if not anvil.done and Rect2(anvil.x - 24.0, y - 24.0, 48.0, 24.0).intersects(p.rect()):
		anvil.done = p.take_hit(world, dmg, 1 if anvil.vx > 0.0 else -1, null, "wave")

func _hunt(world, p, dx: float, near: float) -> void:
	if phase == 4:
		_made(world, p, dx, near)
		return
	face(dx)
	if p.state == "roll" and p.t == 1 and near < 74.0 and cooldown == 0 and world.rng.randi_range(1, 100) <= 55:
		cooldown = 13
	vx = facing * speed * (1.0 + 0.13 * (phase - 1)) if near > 78.0 else 0.0
	if grounded and blocked:
		vy = -230.0
	if cooldown > 0 or not grounded:
		return
	var there: float = (anvil.x - x) * signf(dx)
	if drag_wait == 0 and there > near + 40.0 or drag_wait == 0 and there < -60.0 and near < 260.0: # behind you, or behind him
		drag_wait = 430 - phase * 40
		set_state("drag")
		world.emit("chain_pulls", x, y - 60.0)
		return
	if phase >= 2 and ring_wait == 0:
		ring_wait = 720 - phase * 50
		set_state("anvil")
		world.emit("chain_pulls", x, y - 60.0)
		return
	if phase >= 3 and whirl_wait == 0 and near < 190.0:
		whirl_wait = 620
		set_state("whirl")
		world.emit("chain_pulls", x, y - 60.0)
		return
	var roll: int = world.rng.randi_range(1, 100)
	if phase >= 2 and sweep_wait == 0 and near > 70.0 and near < 168.0:
		sweep_wait = 260
		start(world, "sweep")
	elif near < 48.0 and roll <= 38:
		start(world, "kick")
	elif near < 104.0 and wary > 0:
		start(world, "over")
	elif near < 104.0:
		start(world, "over" if roll <= 26 else ("swing" if roll <= 75 else "back"))
	else:
		cooldown = 6

func _made(world, p, dx: float, near: float) -> void:
	face(dx)
	vx = facing * 46.0 if near > 88.0 else 0.0
	if cooldown > 0 or not grounded:
		return
	if heat >= 100.0:
		set_state("burst")
		world.emit("white_hot", x, y - 70.0)
		return
	if call_wait == 0:
		call_wait = 640
		set_state("call")
		world.emit("smith_grunt", x, y - 90.0)
		return
	if spit_wait == 0 and near < 260.0:
		spit_wait = 420
		set_state("spit")
		world.emit("breathes_in", x, y - 100.0)
		return
	if jump_wait == 0 and near > 150.0 or jump_wait == 0 and world.rng.randi_range(1, 100) <= 4:
		jump_wait = 380
		set_state("crouch")
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 100.0 and roll <= 36:
		start(world, "fists")
	elif near < 144.0 and roll <= 62:
		start(world, "hook")
	elif near < 182.0:
		start(world, "arm")
	else:
		cooldown = 6

func _hotter(much: float) -> void:
	heat = minf(100.0, heat + much)

func _lands(world, _p) -> void:
	match act:
		"over":
			ignite(world)
			world.emit("anvil", x + facing * 70.0, y)
			world.emit("slam", x + facing * 70.0, y)
			if phase >= 3:
				world.add_fire(x + facing * 78.0, 70.0, 120, y)
		"swing", "back":
			if phase >= 3 and world.rng.randi_range(0, 1) == 0:
				world.add_fire(x + facing * 84.0, 34.0, 80, y)
		"fists":
			world.emit("slam", x, y)
			world.emit("quake", x, y)
			for side in [-1, 1]:
				world.shoot("ember", x + side * 70.0, y - 14.0, side * 120.0, -230.0, dmg * 0.3, 520.0, 130)
		"sweep", "high":
			world.emit("chain_whips", x + facing * 80.0, y - (10.0 if act == "sweep" else 50.0))
		"arm", "hook":
			world.emit("iron_arm", x + facing * 80.0, y - (10.0 if act == "arm" else 50.0))
	if phase == 4:
		_hotter(9.0)

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	var was := struck
	super(world, box, scale, kind)
	if act == "kick" and state == "strike" and struck and not was and world.player.state != "dead":
		world.player.vx = facing * 300.0

func _special(world, p, dx: float, near: float) -> void:
	if state != "vault":
		vx = 0.0
	match state:
		"sleep": # he works, and does not hear you
			if t % 78 == 40:
				world.emit("anvil", x + facing * 60.0, y - 20.0, 1.0)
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
			if t >= 88:
				cooldown = 16
				set_state("chase")
		"drag": # the anvil comes home, and it does not stop for you
			if t < 24:
				face(signf(anvil.x - x) * 10.0)
			if t == PULL:
				anvil.vx = signf(x - anvil.x) * SLIDE * (1.0 + 0.1 * phase)
				anvil.t = 0
				anvil.done = false
				world.emit("anvil_slides", anvil.x, y, 1.0)
			if t >= PULL + 40:
				cooldown = 6
				set_state("chase")
		"anvil": # three strokes, three pours
			if t < 34:
				face(dx)
				anvil.x = move_toward(anvil.x, clampf(x + facing * 62.0, 40.0, world.level.width - 40.0), 14.0)
			if t in RINGS:
				world.emit("anvil", anvil.x, y - 20.0, 2.0)
				var ahead_x: float = clampf(p.x + p.vx * 0.5, 40.0, world.level.width - 40.0)
				world.forge.pour(ahead_x, y, 52.0)
				if phase >= 3:
					world.forge.pour(clampf(ahead_x + (150.0 if world.rng.randi_range(0, 1) == 0 else -150.0), 40.0, world.level.width - 40.0), y, 52.0, 10)
			if t == RINGS[2]:
				ignite(world)
			if t >= RINGS[2] + 40:
				cooldown = 12
				set_state("chase")
		"whirl": # round and round
			if t == PULL:
				world.emit("anvil_flies", x, y - 40.0)
			if t >= PULL and t < PULL + TURN * 2:
				var at := t - PULL
				if at % TURN == 0:
					struck = false
				if at % (TURN / 2) < 9:
					super.strike(world, Rect2(x - 158.0, y - 44.0, 316.0, 42.0), 1.1, "heavy")
				if at % (TURN / 2) == 0:
					world.emit("chain_whips", x, y - 30.0)
				vx = facing * 44.0
			if t == PULL + TURN * 2:
				anvil.x = clampf(x + facing * 130.0, 40.0, world.level.width - 40.0)
				world.emit("anvil", anvil.x, y - 6.0, 2.0)
				world.emit("quake", anvil.x, y)
				ignite(world)
			if t >= PULL + TURN * 2 + 86: # his head goes on turning
				cooldown = 10
				set_state("chase")
		"burst": # white. Away from him
			if t == SWELL:
				world.emit("bursts_white", x, y - 60.0, WIDE)
				world.emit("quake", x, y)
				if near < WIDE and absf(p.y - y) < 120.0:
					p.take_hit(world, dmg * 1.7, 1 if dx > 0.0 else -1, null, "wave")
				heat = 0.0
				glow = 0
			if t >= SWELL + 96:
				cooldown = 10
				set_state("chase")
		"spit": # it stays on the floor
			if t < 28:
				face(dx)
			if t == SPIT:
				_hotter(12.0)
				world.emit("breathes_out", x + facing * 50.0, y - 60.0)
			if t >= SPIT and t < SPIT + 30 and (t - SPIT) % 6 == 0:
				var k := (t - SPIT) / 6
				var at: float = x + facing * (66.0 + 44.0 * k)
				world.add_fire(at, 46.0, 190 - k * 8, y)
				if Rect2(at - 26.0, y - 40.0, 52.0, 40.0).intersects(p.rect()):
					p.take_hit(world, dmg * 0.8, facing, null, "wave")
			if t >= SPIT + 66:
				cooldown = 10
				set_state("chase")
		"call": # his hands go up, and all the ladles tip over
			if t == 40:
				_hotter(8.0)
				world.emit("anvil", x, y - 120.0, 2.0)
				var gap: float = (world.level.width - 200.0) / 6.0
				var shift: float = world.rng.randi_range(0, 60)
				for i in 6: # from one end to the other. Between them is room
					world.forge.pour(100.0 + shift + gap * i, y, 58.0, (i if dx > 0.0 else 5 - i) * 13)
			if t >= 78:
				cooldown = 10
				set_state("chase")
		"crouch":
			if t >= JUMP:
				struck = false
				vx = clampf(p.x - x, -330.0, 330.0) * 1.12
				vy = -350.0
				set_state("vault")
				world.emit("branch", x, y - 30.0)
		"vault":
			if grounded and t > 6:
				vx = 0.0
				_hotter(12.0)
				world.emit("slam", x, y)
				world.emit("quake", x, y)
				if near < 92.0 and absf(p.y - y) < 60.0:
					p.take_hit(world, dmg * 1.2, 1 if dx > 0.0 else -1, null, "heavy")
				rest = 56
				act = "fists"
				set_state("recover")

## A great hammer fell on him.
func pressed(world, _q: Dictionary) -> void:
	if immune():
		return
	hp -= roundf(max_hp * 0.045)
	flash = 8
	world.emit("flattened", x, y - 30.0, roundf(max_hp * 0.045), self)
	if hp <= 0.0:
		die(world, 1, true)
		return
	ignite(world)
	if phase == 4:
		_hotter(30.0)
	if not _next_phase():
		open_ticks = 150 if phase < 4 else 100
		open(world)

func quench(world) -> void:
	glow = 0
	cracked = 900
	var much := roundf(max_hp * (0.035 if phase < 4 else 0.06))
	world.emit("quenched", x, y - 10.0, much, self)
	heat = 0.0
	hp -= much
	if hp <= 0.0:
		die(world, 1, true)
	elif not _next_phase():
		open_ticks = 120
		open(world)

func immune() -> bool:
	return lying() or state in ["sleep", "wake", "ring", "held"] or downed

func danger_in(p) -> int:
	var near := absf(p.x - x)
	match state:
		"burst": return SWELL - t if t <= SWELL and near < WIDE + 10.0 else -1
		"spit": return SPIT - t if t <= SPIT else -1
		"whirl": return PULL - t if t <= PULL else ((TURN / 2) - (t - PULL) % (TURN / 2) if t < PULL + TURN * 2 - 9 else -1)
		"vault": return 1 if vy > 120.0 and near < 100.0 else -1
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
	w = 52.0
	h = 146.0
	poise = 0.0
	tough = 210.0
	heat = 40.0
	_moves()
	spit_wait = 120
	call_wait = 300
	jump_wait = 220
	world.emit("chain_breaks", x, y - 60.0)

func _clear(world) -> void:
	anvil.vx = 0.0
	world.forge.pours = world.forge.pours.filter(func(q): return q.period > 0)
	world.heat.fires.clear()
	world.shots = world.shots.filter(func(s): return s.kind != "ember")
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
	ring_wait = 30
	whirl_wait = 50
	set_state("ring")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, _kick := false) -> void:
	if immune():
		return
	if state != "open":
		if glow == 0:
			world.emit("clank", x, y - 56.0)
		amount = roundf(amount * (1.35 if glow > 0 else 0.8))
	hp -= amount
	flash = 6
	world.emit("hit", x, y - 56.0, amount, self)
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
	return [phase, heat, anvil.x, glow]
