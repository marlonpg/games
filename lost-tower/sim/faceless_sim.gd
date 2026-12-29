extends "res://sim/cook_sim.gd"
## The Faceless, boss of floor 50. Phase 1: it is you. Your weapon, your reach, your shield, your roll, one flask, and it
## has watched you: who always rolls meets blows that come late, who always blocks gets the boot. Phase 2: it takes the
## face off. A long thing with a mirror for a head, that goes in by one glass and out by another. Break the one that
## moves and it falls out. Phase 3: there are two of it, and you stand exactly in the middle. Then it gets up again, mended
## with gold, and remembers everybody who died in the tower: they come out of the glass and strike once.

const SLEEP_RANGE := 190.0
const TURN := 110       # it changes its shape
const ROLL := 28
const GUARD := 50
const DRINK := 62
const FAN := 36
const ENTER := 26
const INSIDE := 54
const MEND := 80
const CALL := 40
## Who comes: when the blow falls, how long it can hit, and how long the picture stays.
const PAST := {"widow": [58, 5, 30], "abbot": [54, 8, 26], "gristle": [62, 6, 34], "captain": [44, 70, 74]}

var phase := 1
var weapon := "sword"
var flask := 1
var late := 0           # how long it holds back its blow
var after := ""         # what it does out of a roll
var roll_wait := 0
var fan_wait := 200
var enter_wait := 130
var mend_wait := 300
var gate = null         # the mirror it will come out of
var copy := {}          # phase 3: x, facing, life, struck
var copy_wait := 0
var past := []          # the dead it remembers: who, x, facing, t, struck
var past_wait := 0
var last := ""

func _body(_big: bool) -> void:
	species = "faceless"
	w = 18.0
	h = 46.0
	max_hp = 2100.0
	lives = 1
	rebirth = 0.5
	dmg = 68.0
	speed = 104.0
	stagger = 50
	tough = 190.0
	open_ticks = 105
	_moves()

func _moves() -> void:
	if phase == 1:
		var q: Dictionary = Rules.WEAPONS[weapon]
		var slow: int = clampi(q.windup, 8, 18) - 8
		var far: float = clampf(q.reach, 46.0, 66.0) + 6.0
		attacks = {
			"slash": {"wind": 23 + slow, "hit": 5, "reach": far, "rest": 24, "push": 180.0, "next": ["rise", 65]},
			"rise": {"wind": 16 + slow, "hit": 5, "reach": far, "dmg": 0.85, "rest": 26, "push": 180.0, "next": ["smash", 60]},
			"smash": {"wind": 25 + slow, "hit": 6, "reach": far + 4.0, "tall": 62.0, "dmg": 1.25, "rest": 44, "push": 220.0},
			"heavy": {"wind": 40 + slow, "hit": 6, "reach": far + 10.0, "tall": 58.0, "dmg": 1.45, "kind": "heavy", "rest": 52, "push": 300.0},
			"kick": {"wind": 17, "hit": 4, "reach": 42.0, "tall": 40.0, "dmg": 0.35, "kind": "heavy", "rest": 18, "push": 90.0, "next": ["slash", 70]},
		}
		return
	var i := mini(phase, 3) - 2
	attacks = {
		"sweep": {"wind": [34, 31][i], "hit": 6, "reach": 124.0, "tall": 88.0, "rest": 36, "push": 60.0, "next": ["back", [55, 70][i]]},
		"back": {"wind": [24, 22][i], "hit": 6, "reach": 118.0, "tall": 88.0, "dmg": 0.9, "rest": 46, "push": 60.0, "next": ["spike", [0, 40][i]]},
		"spike": {"wind": [42, 38][i], "hit": 6, "reach": 158.0, "tall": 54.0, "low": 12.0, "dmg": 1.25, "kind": "heavy", "rest": 62, "push": 40.0},
		"rip": {"wind": [32, 29][i], "hit": 7, "reach": 82.0, "tall": 104.0, "dmg": 1.0, "kind": "heavy", "both": true, "rest": 52, "push": 0.0},
		"out": {"wind": 16, "hit": 7, "reach": 104.0, "tall": 100.0, "dmg": 1.25, "kind": "heavy", "rest": 66, "push": 170.0},
	}

func title() -> String:
	return "Everybody" if phase == 4 else "The Faceless"

func blow(name := "") -> Dictionary:
	return super(name)

func start(world, name: String) -> void:
	super(world, name)
	windup += late
	late = 0
	if phase > 1:
		world.emit("glass_arm", x, y - h * 0.6)
	if not copy.is_empty():
		copy.struck = false

func _always(world, p) -> void:
	roll_wait = maxi(0, roll_wait - 1)
	fan_wait = maxi(0, fan_wait - 1)
	enter_wait = maxi(0, enter_wait - 1)
	mend_wait = maxi(0, mend_wait - 1)
	copy_wait = maxi(0, copy_wait - 1)
	past_wait = maxi(0, past_wait - 1)
	if state == "dead":
		return
	_remember(world, p)
	if phase == 3:
		_mirror(world, p)

## The other one: always as far behind you as this one is in front.
func _mirror(world, p) -> void:
	if state in ["shed", "inside", "enter", "open", "hurt", "held"]:
		if not copy.is_empty():
			copy = {}
			copy_wait = maxi(copy_wait, 40)
		return
	if copy.is_empty():
		if copy_wait == 0 and p.state != "dead":
			copy = {"x": x, "facing": facing, "life": 2, "struck": true, "age": 0}
			world.emit("copies", x, y - 50.0)
		return
	copy.age += 1
	var goal := clampf(2.0 * p.x - x, 20.0, world.level.width - 20.0)
	copy.x = move_toward(copy.x, goal, 9.0 if copy.age < 60 else 5.0)
	if state == "chase" or state == "windup" and t < windup - 12:
		copy.facing = 1 if p.x > copy.x else -1
	if state == "strike" and t <= blow().hit and not copy.struck and copy.age > 40:
		var a := blow()
		var tall: float = a.tall if a.tall > 0.0 else h * 0.95
		var box := Rect2(copy.x - 6.0 if copy.facing > 0 else copy.x - a.reach, y - tall, a.reach + 6.0, tall - a.low)
		if a.both:
			box = Rect2(copy.x - a.reach, y - tall, a.reach * 2.0, tall)
		if box.intersects(p.rect()):
			copy.struck = p.take_hit(world, dmg * a.dmg * 0.55, copy.facing, null, "heavy" if a.kind == "heavy" else "shot")
	for s: Dictionary in world.spells: # magic finds it too
		if not copy.is_empty() and s.kind in ["bolt", "orb"] and absf(s.x - copy.x) < 18.0 and s.y > y - h and s.life > 0:
			s.life = 1
			_hit_copy(world, 2 if s.kind == "orb" else 1)

## A dead boss steps out of the dark, strikes once and is gone. Nobody can parry a memory.
func _summon(world, p) -> void:
	var who: Array = PAST.keys().filter(func(k): return k != last)
	last = who[world.rng.randi_range(0, who.size() - 1)]
	var way := 1 if world.rng.randi_range(0, 1) == 1 else -1
	if p.x < 160.0: way = -1
	if p.x > world.level.width - 160.0: way = 1
	var at: float = {"widow": p.x, "abbot": p.x - way * 92.0, "gristle": p.x - way * 120.0, "captain": 30.0 if way > 0 else world.level.width - 30.0}[last]
	past.append({"who": last, "x": at, "facing": way, "t": 0, "struck": false})
	world.emit("remembers", at, y - 60.0)

func _remember(world, p) -> void:
	for g: Dictionary in past:
		g.t += 1
		var a: Array = PAST[g.who]
		if g.who == "widow" and g.t < a[0] - 14: # she hangs over him
			g.x = move_toward(g.x, p.x, 3.0)
		if g.who == "captain" and g.t >= a[0]:
			g.x += g.facing * 7.6
		if g.t == a[0]:
			world.emit("memory_strikes", g.x, Rules.GROUND - 30.0, PAST.keys().find(g.who))
			if g.who == "gristle":
				for side in [-1, 1]:
					world.shoot("wave", g.x + side * 40.0, Rules.GROUND - 5.0, side * 200.0, 0.0, dmg * 0.5, 0.0, 100)
		if g.t < a[0] or g.t > a[0] + a[1] or g.struck:
			continue
		var box: Rect2 = {
			"widow": Rect2(g.x - 46.0, Rules.GROUND - 60.0, 92.0, 60.0),
			"abbot": Rect2(g.x if g.facing > 0 else g.x - 122.0, Rules.GROUND - 90.0, 122.0, 88.0),
			"gristle": Rect2(g.x - 60.0, Rules.GROUND - 46.0, 120.0, 46.0),
			"captain": Rect2(g.x - 26.0, Rules.GROUND - 74.0, 52.0, 72.0)}[g.who]
		if box.intersects(p.rect()):
			g.struck = p.take_hit(world, dmg * 0.62, g.facing, null, "heavy")
	past = past.filter(func(g): return g.t < PAST[g.who][0] + PAST[g.who][2])

## Ticks until a memory hits him here, or -1.
func memory_in(p) -> int:
	for g: Dictionary in past:
		var left: int = PAST[g.who][0] - g.t
		var away: float = (p.x - g.x) * g.facing
		if g.struck:
			continue
		match g.who:
			"captain":
				if away > -10.0:
					return maxi(0, left) + int(maxf(0.0, away - 34.0) / 7.6)
			"abbot":
				if left > -8 and away > -8.0 and away < 130.0: return maxi(0, left)
			_:
				if left > -5 and absf(away) < 70.0: return maxi(0, left)
	return -1

func _hit_copy(world, much: int) -> void:
	copy.life -= much
	copy.age = maxi(copy.age, 41)
	if copy.life > 0:
		world.emit("mirror_cracks", copy.x, y - 60.0)
		return
	world.emit("mirror_breaks", copy.x, y - 60.0)
	world.glass.scatter(copy.x, 70.0, y, 360)
	copy = {}
	copy_wait = 560
	if state in ["chase", "windup", "recover"]:
		rest = 46
		act = "sweep"
		set_state("recover")

## A blow of the hero met something.
func touched(world, box: Rect2, _dir: int) -> void:
	if alive() and not copy.is_empty() and copy.age > 20 and copy.get("still", -99) < world.ticks - 14 and box.intersects(Rect2(copy.x - 16.0, y - h, 32.0, h)):
		copy.still = world.ticks
		_hit_copy(world, 2 if world.player.act.get("heavy", false) else 1)

func guarding(dir: int) -> bool:
	return phase == 1 and state == "guard" and dir == -facing

func _hunt(world, p, dx: float, near: float) -> void:
	if phase == 1:
		_you(world, p, dx, near)
	else:
		_it(world, p, dx, near)

func _you(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, blow("slash").reach - 16.0, speed)
	if not grounded:
		return
	var rolls: int = world.glass.habit(world, "roll")
	var guards: int = world.glass.habit(world, "guard")
	var roll: int = world.rng.randi_range(1, 100)
	if p.state == "attack" and p.t == 2 and near < 86.0 and (p.x - x) * p.facing < 0.0:
		if roll <= 24 and roll_wait == 0:
			roll_wait = 90
			after = "slash" if world.rng.randi_range(0, 1) == 0 else "heavy"
			set_state("roll")
			world.emit("steps", x, y)
			return
		if roll <= 44:
			set_state("guard")
			return
	if flask > 0 and hp < max_hp * 0.8 and near > 130.0:
		flask -= 1
		set_state("drink")
		return
	if not level_with(p):
		return
	if near < blow("slash").reach - 4.0:
		if rolls > guards + 2 and roll <= 55: # you always roll: it waits for the end of it
			late = 13
		if guards > rolls + 1 and roll <= 50 or p.covered() and roll <= 35:
			start(world, "kick" if near < 38.0 else "heavy")
		else:
			start(world, "slash" if roll <= 72 else "heavy")
	elif near > 100.0 and near < 170.0 and roll <= 3:
		start(world, "heavy")

func _it(world, p, dx: float, near: float) -> void:
	follow(p, dx, near, 84.0, speed)
	if cooldown > 0 or not grounded:
		return
	var glass: Array = world.glass.standing()
	if glass.size() < 2 and mend_wait == 0:
		mend_wait = 1500
		set_state("mend")
		world.emit("whisper", x, y - h)
		return
	if enter_wait == 0 and glass.size() >= 2:
		enter_wait = 620 - mini(phase, 3) * 60
		set_state("enter")
		world.emit("fades", x, y - h * 0.5)
		return
	if phase == 4 and past_wait == 0:
		past_wait = 540 if hp > max_hp * 0.5 else 440
		set_state("recall")
		world.emit("whisper", x, y - h)
		return
	if fan_wait == 0 and near > 70.0:
		fan_wait = 520 - mini(phase, 3) * 50
		set_state("fan")
		world.emit("glass_arm", x, y - h)
		return
	if absf(p.y - y) > 90.0:
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 56.0 and roll <= 55:
		start(world, "rip")
	elif near < 116.0:
		if world.glass.habit(world, "roll") > world.glass.habit(world, "guard") + 2 and roll % 2 == 0:
			late = 11
		start(world, "spike" if roll > 76 else "sweep")
	elif near < 150.0 and roll <= 8:
		start(world, "spike")

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"sleep": # it stands with its back to you, before the glass
			if near < SLEEP_RANGE and p.state != "dead":
				set_state("wake")
				weapon = p.weapon.id
				_moves()
		"wake":
			if t == 50:
				face(dx)
				world.emit("roar", x, y - 80.0)
			if t >= 100:
				cooldown = 10
				set_state("chase")
		"shed":
			if t == 52:
				w = 32.0
				h = 106.0
				speed = 78.0
				world.emit("roar", x, y - 80.0)
				world.emit("sheds" if phase == 2 else "splits", x, y - 60.0)
				world.glass.mend(world)
			if t >= TURN:
				cooldown = 16
				set_state("chase")
		"roll":
			vx = facing * lerpf(262.0, 105.0, t / float(ROLL))
			if t >= ROLL:
				face(dx)
				if near < 80.0:
					start(world, after)
				else:
					set_state("chase")
		"guard":
			if t % 6 == 0:
				face(dx)
			vx = facing * 26.0
			if t >= GUARD or p.state in ["roll", "hurt", "drink"] and t > 12:
				cooldown = 0
				start(world, "slash") if near < 70.0 else set_state("chase")
		"drink":
			vx = -facing * 24.0
			if t == 34:
				hp = minf(max_hp, hp + max_hp * 0.05)
				world.emit("fed", x, y - 50.0, roundf(max_hp * 0.05))
			if t >= DRINK:
				set_state("chase")
		"fan":
			if t < FAN - 8:
				face(dx)
			for n in mini(phase, 3) - 1:
				if t == FAN + n * 22:
					for i in 5:
						var way := Vector2(facing, 0.0).rotated(facing * (-0.62 + i * 0.17 + n * 0.08)) * 330.0
						world.shoot("splinter", x + facing * 26.0, y - 84.0, way.x, way.y, dmg * 0.62, 190.0, 120)
					world.emit("splinters", x + facing * 26.0, y - 80.0)
			if t >= FAN + mini(phase, 3) * 22 + 12:
				set_state("chase")
		"enter":
			if t >= ENTER:
				var best = null
				for m: Dictionary in world.glass.standing(): # out near the hero, but not where it went in
					if absf(m.x - x) > 40.0 and (best == null or absf(absf(m.x - p.x) - 70.0) < absf(absf(best.x - p.x) - 70.0)):
						best = m
				gate = best
				if gate == null:
					set_state("chase")
					return
				gate.crack = 1 # thin: one blow is enough now
				set_state("inside")
				world.emit("mirror_stirs", gate.x, y - 50.0)
		"inside":
			if gate.broken: # somebody closed the door
				x = gate.x
				gate = null
				world.emit("falls_out", x, y - 40.0)
				hp -= roundf(max_hp * 0.035)
				flash = 8
				if hp <= 0.0:
					die(world, facing, true)
					return
				if not _next_phase():
					open_ticks = 150
					open(world)
			elif t >= INSIDE:
				x = gate.x
				gate.crack = 0
				gate = null
				face(p.x - x)
				world.emit("steps_out", x, y - 50.0)
				start(world, "out")
		"recall": # one, and below half of its health two of them
			if t == CALL or t == CALL + 74 and hp < max_hp * 0.5:
				_summon(world, p)
			if t >= CALL + 30 + (74 if hp < max_hp * 0.5 else 0):
				cooldown = 24
				set_state("chase")
		"mend":
			if t == 50:
				world.glass.mend(world)
			if t >= MEND:
				set_state("chase")

func immune() -> bool:
	return lying() or state in ["sleep", "wake", "shed", "inside", "held"] or downed or state == "roll" and t >= 2 and t <= 19 or state == "enter" and t > 14

func danger_in(p) -> int:
	var m := memory_in(p)
	if m >= 0 and m < 40:
		return m
	if state == "inside" and gate != null and t > INSIDE - 24:
		return INSIDE - t + 16 if absf(gate.x - p.x) < 120.0 else -1
	return super(p)

func parried(world) -> void:
	open_ticks = 80
	poise += tough * 0.5
	poise_rest = 480
	if poise >= tough * 0.95 or act == "smash":
		open(world)
		return
	rest = 56
	vx = -facing * 60.0
	set_state("recover")

func take_critical(world, amount: float, dir: int) -> void:
	super(world, amount, dir)
	vx = 0.0
	if alive() and state == "hurt":
		_next_phase()

func _second_life(world) -> void:
	phase = 4
	w = 32.0
	h = 106.0
	speed = 78.0
	_moves()
	poise = 0.0
	past_wait = 60
	fan_wait = 300
	enter_wait = 380
	mend_wait = 900
	world.glass.mend(world)

func _clear(_world) -> void:
	copy = {}
	past = []
	gate = null

func _next_phase() -> bool:
	var now := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if now <= phase:
		return false
	phase += 1
	_moves()
	late = 0
	poise = 0.0
	copy = {}
	copy_wait = 0
	gate = null
	fan_wait = 90
	enter_wait = 200
	act = ""
	set_state("shed")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if immune():
		return
	if guarding(dir):
		world.emit("ring_back", x + facing * 12.0, y - 30.0)
		if not heavy and not kick:
			world.player.vx = -world.player.facing * 90.0
			hp -= maxf(1.0, amount * 0.12)
			flash = 3
			if hp <= 0.0:
				die(world, dir, heavy)
			return
		amount *= 0.6
		force *= 2.0
		rest = 34
		act = "slash"
		set_state("recover")
	hp -= amount
	flash = 6
	world.emit("hit", x, y - h * 0.55, amount, self)
	world.freeze = 6 if heavy else 3
	if hp <= 0.0:
		die(world, dir, heavy)
		return
	if _next_phase() or state == "open":
		return
	if state == "drink":
		rest = 20
		act = "slash"
		set_state("recover")
	poise += force
	poise_rest = 480
	if poise >= tough:
		open_ticks = 110
		open(world)

func steady() -> bool:
	return true

func call_help(_world) -> void:
	pass

func marks() -> Array:
	return [phase, flask, past.size(), copy.get("x", 0.0), copy_wait, -1 if gate == null else gate.id]

func die(world, _dir: int, _heavy: bool) -> void:
	if _not_yet(world):
		_clear(world)
		return
	hp = 0.0
	vx = 0.0
	copy = {}
	past = []
	set_state("dead")
	world.emit("kill", x, y - h, 0.0, self)
	for m: Dictionary in world.glass.standing(): # and no glass holds without it
		world.glass.smash(world, m)
	world.glass.shards.clear()
