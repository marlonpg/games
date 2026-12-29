extends "res://sim/cook_sim.gd"
## The Headless Captain, boss of floor 40. His own men took his head off, and he carries it by the hair: the head sees,
## the body strikes. Phase 1: saber, a charge that ends in the wall, volleys on his order, and the head itself, thrown
## along the floor. Strike it, and it flies back into him. Phase 2: nobody leaves, dead soldiers come back. Phase 3: he
## plants the head on a pike. The body knows only what the head sees: stay behind its eyes and he hunts a memory.

const SLEEP_RANGE := 250.0
const TURN := 90
const READY := 40        # before he charges
const RUN := 92
const SHOUT := 30        # the order is given
const BOWL := 30         # the head leaves his hand
const LOOK := 230        # so long the planted head looks one way
const STRIPES := 5
const SOAR := 116         # he jumps out of sight, and comes down so late
const GONE := 34

var phase := 1
var wary := 0
var charge_wait := 170
var shout_wait := 260
var bowl_wait := 330
var call_wait := 200
var head := {}           # when it is not in his hand: x, y, vx, way, t, stuck
var post := {}           # the head on its pike: x, way, t, daze
var turned := 0
var seen_x := 0.0        # where the head saw the hero last
var seen := true
var daze_wait := 0
var runs := 0            # how often he turns round before the wall
var soar_wait := 0
var march_wait := 0
var after := ""          # what he does when he has made room

func _body(_big: bool) -> void:
	species = "captain"
	w = 36.0
	h = 104.0
	max_hp = 2250.0
	lives = 1
	rebirth = 0.56
	dmg = 64.0
	speed = 66.0
	stagger = 60
	tough = 230.0
	open_ticks = 110
	call_sound = "growl_iron"
	_moves()

func _moves() -> void:
	var i := mini(phase, 3) - 1
	attacks = {
		"slice": {"wind": [34, 31, 28][i], "hit": 6, "reach": 98.0, "tall": 92.0, "rest": 40, "push": 130.0, "steps": 14, "next": ["back", [55, 65, 80][i]]},
		"back": {"wind": [24, 23, 22][i], "hit": 6, "reach": 98.0, "tall": 92.0, "dmg": 0.9, "rest": 44, "push": 130.0, "steps": 14, "next": ["turn", [0, 45, 60][i]]},
		"turn": {"wind": [34, 32, 30][i], "hit": 8, "reach": 104.0, "tall": 60.0, "low": 0.0, "dmg": 1.0, "kind": "heavy", "both": true, "rest": 54, "push": 0.0, "steps": 16},
		"fell": {"wind": [52, 48, 45][i], "hit": 5, "reach": 92.0, "tall": 124.0, "dmg": 1.45, "kind": "heavy", "rest": 74, "push": 80.0, "steps": 12},
		"one": {"wind": 30, "hit": 5, "reach": 98.0, "tall": 92.0, "dmg": 0.7, "rest": 40, "push": 150.0, "steps": 10, "next": ["two", 100]}, # four arms, four blows. The last one waits
		"two": {"wind": 15, "hit": 5, "reach": 98.0, "tall": 92.0, "dmg": 0.7, "rest": 40, "push": 150.0, "steps": 10, "next": ["three", 100]},
		"three": {"wind": 15, "hit": 5, "reach": 98.0, "tall": 92.0, "dmg": 0.7, "rest": 48, "push": 150.0, "steps": 10, "next": ["four", 70]},
		"four": {"wind": 50, "hit": 7, "reach": 108.0, "tall": 70.0, "low": 0.0, "dmg": 1.25, "kind": "heavy", "both": true, "rest": 84, "push": 0.0, "steps": 16},
		"kick": {"wind": 21, "hit": 5, "reach": 56.0, "tall": 62.0, "dmg": 0.5, "kind": "heavy", "rest": 30, "push": 30.0},
	}

func title() -> String:
	return "The Captain and His Company" if phase == 4 else "The Headless Captain"

func _always(world, p) -> void:
	if state != "soar":
		weight = 1.0
	wary = maxi(0, wary - 1)
	charge_wait = maxi(0, charge_wait - 1)
	shout_wait = maxi(0, shout_wait - 1)
	bowl_wait = maxi(0, bowl_wait - 1)
	call_wait = maxi(0, call_wait - 1)
	daze_wait = maxi(0, daze_wait - 1)
	soar_wait = maxi(0, soar_wait - 1)
	march_wait = maxi(0, march_wait - 1)
	if state == "dead":
		return
	if not head.is_empty():
		_roll(world, p)
	seen = true
	if not post.is_empty():
		_look(world, p)
	if seen:
		seen_x = p.x

## The head on the pike turns, and says what it sees.
func _look(world, p) -> void:
	if post.daze > 0:
		post.daze -= 1
		if post.daze == 0:
			world.emit("head_wakes", post.x, y - 92.0)
	else:
		post.t += 1
		if post.t == LOOK - 40:
			world.emit("head_turns", post.x, y - 92.0)
		if post.t >= LOOK:
			post.t = 0
			post.way = -post.way
	seen = post.daze == 0 and (p.x - post.x) * post.way > -8.0

## Is the hero out of its sight?
func blind() -> bool:
	return not post.is_empty() and not seen

func _hunt(world, p, dx: float, near: float) -> void:
	var to: float = seen_x - x if blind() else dx
	face(to)
	if blind(): # he walks to the place he remembers, and cuts the air there
		vx = facing * speed * 0.8 if absf(to) > 30.0 else 0.0
		if cooldown == 0 and grounded and (absf(to) < 60.0 or near < 60.0 and world.rng.randi_range(1, 100) <= 3):
			start(world, "slice" if world.rng.randi_range(1, 100) <= 70 else "turn")
			cooldown = 30
		return
	if p.state == "roll" and p.t == 1 and near < 74.0 and cooldown == 0 and world.rng.randi_range(1, 100) <= 55:
		cooldown = 13
	if p.state == "roll" and p.t == 12 and near < 110.0 and cooldown < 14 and grounded and world.rng.randi_range(1, 100) <= 45 + phase * 10: # he strikes where the roll ends
		start(world, "back")
		return
	vx = facing * speed * (1.0 + 0.14 * (mini(phase, 3) - 1)) if near > 72.0 else 0.0
	if grounded and blocked:
		vy = -230.0
	if cooldown > 0 or not grounded:
		return
	if phase == 4 and soar_wait == 0 and near > 60.0:
		soar_wait = 620
		set_state("soar")
		world.emit("growl_iron", x, y)
		return
	if phase == 4 and march_wait == 0:
		march_wait = 760
		set_state("march")
		world.emit("order", x, y - 70.0)
		return
	if phase < 4 and shout_wait == 0:
		shout_wait = 760 - phase * 70
		set_state("shout")
		world.emit("order", x, y - 70.0)
		return
	if phase == 2 and call_wait == 0 and world.enemies.filter(func(e): return e != self and e.alive()).size() < 2:
		call_wait = 900
		set_state("call")
		return
	if charge_wait == 0:
		charge_wait = 560 - phase * 60
		runs = mini(phase, 3) - 1 if world.rng.randi_range(0, 1) == 1 else mini(1, phase - 1)
		turned = 0
		after = "ready"
	elif phase < 4 and bowl_wait == 0 and head.is_empty() and post.is_empty():
		bowl_wait = 700 - phase * 60
		after = "bowl"
	if after != "":
		if near < 130.0: # first he makes room for it
			set_state("hop")
		else:
			set_state(after)
			after = ""
		world.emit("growl_iron", x, y)
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < 44.0 and roll <= 38:
		start(world, "kick")
	elif near < 96.0 and phase == 4 and wary == 0 and roll <= 75:
		start(world, "one")
	elif near < 92.0 and wary > 0:
		start(world, "fell")
	elif near < 92.0:
		start(world, "fell" if roll <= 24 else ("turn" if roll <= 40 and phase > 1 else "slice"))
	else:
		cooldown = 6

func _lands(world, _p) -> void:
	if act == "fell":
		world.emit("slam", x + facing * 62.0, y)

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	var was := struck
	super(world, box, scale, kind)
	if act == "kick" and state == "strike" and struck and not was and world.player.state != "dead":
		world.player.vx = facing * 300.0

## The volley: five stripes, and only some of them are safe. One of the ledges always is.
func _order(world, p) -> void:
	var wide: float = world.level.width / STRIPES
	var free: int = world.rng.randi_range(0, STRIPES - 1)
	if free == int(p.x / wide): # not where he stands now
		free = (free + 1) % STRIPES
	for i in STRIPES:
		if i != free:
			world.siege.order(i * wide + 6.0, wide - 12.0, absi(i - int(p.x / wide)) * 8)

## The head on its way over the floor.
func _roll(world, p) -> void:
	head.t += 1
	head.wait = maxi(0, head.wait - 1)
	if head.back: # he, too, can be hit by it
		head.y = lerpf(head.y, y - 70.0, 0.12)
		head.x += head.vx * Rules.DT
		if (head.x - x) * signf(head.vx) > -14.0:
			world.emit("head_hits", head.x, head.y)
			head = {}
			hp -= roundf(max_hp * 0.03)
			flash = 8
			if hp <= 0.0:
				die(world, facing, true)
				return
			open_ticks = 85
			if not _next_phase():
				open(world)
		return
	head.vx = move_toward(head.vx, -head.way * 300.0, 5.0)
	head.x += head.vx * Rules.DT
	if head.x < 16.0 or head.x > world.level.width - 16.0:
		head.x = clampf(head.x, 16.0, world.level.width - 16.0)
		head.vx = -head.way * 60.0
		world.emit("head_bumps", head.x, y - 10.0)
	head.y = Siege.roof(world.level, head.x) - 10.0 if world.level.solids.any(func(s): return head.x > s.position.x and head.x < s.end.x and s.position.y > 240.0 and s.position.y < Rules.GROUND) else Rules.GROUND - 10.0
	if head.t % 16 == 0:
		world.emit("head_rolls", head.x, head.y)
	if head.wait == 0 and Rect2(head.x - 12.0, head.y - 12.0, 24.0, 22.0).intersects(p.rect()) and p.take_hit(world, dmg * 0.7, 1 if head.vx > 0.0 else -1, null, "heavy"):
		head.wait = 40
		world.emit("head_bites", head.x, head.y)
	if head.vx * head.way < 0.0 and (head.x - x) * head.way < 24.0:
		head = {}
		world.emit("caught", x, y - 60.0)

const Siege := preload("res://sim/siege.gd")

## A blow of the hero met something: the rolling head, or the one on the pike.
func touched(world, box: Rect2, dir: int) -> void:
	if not alive():
		return
	if not head.is_empty() and not head.back and box.intersects(Rect2(head.x - 13.0, head.y - 13.0, 26.0, 26.0)):
		head.back = true
		head.vx = (1.0 if x > head.x else -1.0) * 380.0
		world.emit("head_struck", head.x, head.y)
	elif not post.is_empty() and daze_wait == 0 and box.intersects(Rect2(post.x - 13.0, y - 104.0, 26.0, 104.0)):
		daze_wait = 900
		post.daze = 260
		post.way = dir
		world.emit("head_struck", post.x, y - 92.0)
		if state in ["chase", "windup", "recover"]:
			open_ticks = 80
			open(world)

func _special(world, p, dx: float, near: float) -> void:
	match state:
		"sleep": # he kneels, his head stands on the drum beside him
			vx = 0.0
			if near < SLEEP_RANGE and p.state != "dead":
				set_state("wake")
		"wake":
			vx = 0.0
			if t == 46:
				face(dx)
				world.emit("roar", x, y - 80.0)
			if t >= 96:
				cooldown = 14
				set_state("chase")
		"ring": # between the phases
			vx = 0.0
			if t == 46:
				world.emit("roar", x, y - 80.0)
				if phase == 3:
					post = {"x": clampf(x + facing * 40.0, 200.0, world.level.width - 200.0), "way": facing, "t": 0, "daze": 0}
					head = {}
					world.emit("planted", post.x, y)
			if t >= TURN:
				cooldown = 20
				shout_wait = 40
				set_state("chase")
		"soar": # up into the dark. He falls where the hero is a moment before
			vx = 0.0
			weight = 0.0
			if t == 18:
				world.emit("lunge", x, y)
			if t > 18 and t <= GONE:
				vy = -900.0
			elif t > GONE and t < SOAR - 6:
				vy = 0.0
				y = -200.0
				if t < SOAR - 30:
					x = move_toward(x, clampf(p.x, 40.0, world.level.width - 40.0), 9.0)
			elif t >= SOAR - 6:
				if t == SOAR - 6:
					y = Rules.GROUND - 180.0
				vy = 1.0
				y = minf(Rules.GROUND, y + 32.0)
				weight = 1.0
				if y >= Rules.GROUND:
					struck = false
					grounded = true
					world.emit("quake", x, y)
					world.emit("slam", x, y)
					strike(world, Rect2(x - 58.0, y - 60.0, 116.0, 60.0), 1.3, "heavy")
					for side in [-1, 1]:
						world.shoot("wave", x + side * 50.0, y - 5.0, side * 210.0, 0.0, dmg * 0.55, 0.0, 90)
					rest = 62
					act = "fell"
					set_state("recover")
		"march": # the volleys walk through the room. Go through them, not away from them
			vx = 0.0
			if t == 30:
				var wide: float = world.level.width / 8.0
				var from_left: bool = p.x > world.level.width * 0.5
				for i in 8:
					world.siege.order((i if from_left else 7 - i) * wide + 3.0, wide - 6.0, i * 24)
				world.emit("order", x, y - 80.0)
			if t >= 76:
				cooldown = 6
				set_state("chase")
		"call":
			vx = 0.0
			if t == 26:
				world.emit("order", x, y - 80.0)
				for i in 2:
					world.spawn("deserter", clampf(x + [-190.0, 190.0][i], 60.0, world.level.width - 60.0), 70.0, "drop", "minion")
			if t >= 60:
				set_state("chase")
		"shout":
			vx = 0.0
			if t < SHOUT:
				face(dx)
			if t == SHOUT:
				_order(world, p)
			if t >= 74:
				set_state("chase")
		"hop":
			vx = -facing * (330.0 if t < 20 else 60.0)
			if t >= 26:
				set_state(after)
				after = ""
		"ready":
			vx = 0.0
			if t < READY - 8:
				face(dx)
			if t >= (READY if runs == 0 or turned == 0 else 26):
				struck = false
				set_state("charge")
				world.emit("lunge", x, y)
		"charge": # nothing stops him but a wall
			vx = facing * 440.0
			strike(world, ahead(58.0, 74.0, 6.0), 1.15, "heavy")
			for k: Dictionary in world.siege.kegs:
				if absf(k.x - x - facing * 20.0) < 30.0 and k.fuse < 0:
					world.siege.light(world, k, 6)
			var wall: bool = x < 40.0 and facing < 0 or x > world.level.width - 40.0 and facing > 0
			if grounded and blocked and not wall:
				vy = -230.0
			if t % 9 == 0:
				world.emit("scratch", x, y)
			if struck: # the shield stopped him, or he ran somebody down
				rest = 34
				act = "slice"
				set_state("recover")
			elif runs > turned and (x < 110.0 and facing < 0 or x > world.level.width - 110.0 and facing > 0):
				turned += 1
				vx *= 0.3
				world.emit("scratch", x, y)
				facing = -facing
				set_state("ready")
			elif wall:
				world.emit("crash", x + facing * 24.0, y - 40.0)
				vx = -facing * 90.0
				open_ticks = 95
				open(world)
			elif t >= RUN:
				rest = 40
				act = "turn"
				set_state("recover")
		"bowl":
			vx = 0.0
			if t < BOWL - 8:
				face(dx)
			if t == BOWL:
				head = {"x": x + facing * 40.0, "y": y - 10.0, "vx": facing * 390.0, "way": facing, "t": 0, "wait": 0, "back": false}
				world.emit("bowl", x + facing * 40.0, y - 20.0)
			if t > BOWL and head.is_empty() or t > 420:
				head = {}
				cooldown = 10
				set_state("chase")

func immune() -> bool:
	return lying() or state in ["sleep", "wake", "ring", "held"] or state == "soar" and t > 18 or downed

## Powder under his feet: that is the other trap.
func blasted(world, k: Dictionary) -> void:
	if immune() or not alive():
		return
	take_hit(world, roundf(max_hp * 0.045), 1 if x > k.x else -1, 90.0, true)
	if alive() and state == "charge":
		open_ticks = 135
		open(world)

func danger_in(p) -> int:
	match state:
		"soar": return SOAR - t if absf(p.x - x) < 76.0 else -1
		"ready": return charge_in(p, maxi(0, (READY if turned == 0 else 26) - t), 440.0, 58.0)
		"charge": return int(maxf(0.0, (p.x - x) * facing - 58.0) / 7.3) if not struck and (p.x - x) * facing > 0.0 else -1
		"bowl": return BOWL - t + int(maxf(0.0, absf(p.x - x) - 50.0) / 6.4) if t <= BOWL else -1
	return super(p)

func contact_in(p) -> int:
	return super(p)

## Behind the back of a man who does not see you.
func back_open(dir: int) -> bool:
	return blind() and facing == dir and grounded and state in ["idle", "chase", "windup", "recover"]

func parried(world) -> void:
	open_ticks = 80
	poise = maxf(poise, tough * 0.5)
	if poise >= tough * 0.95 or act == "back":
		open(world)
		return
	poise += tough * 0.5
	poise_rest = 480
	rest = 58
	vx = -facing * 60.0
	set_state("recover")

func take_critical(world, amount: float, dir: int) -> void:
	super(world, amount, dir)
	vx = 0.0
	wary = 240
	open_ticks = 110
	if alive() and state == "hurt":
		_next_phase()

func _second_life(_world) -> void:
	phase = 4
	_moves()
	poise = 0.0
	head = {}
	post = {}
	after = ""
	wary = 0
	soar_wait = 150
	march_wait = 330
	charge_wait = 480

func _clear(world) -> void:
	head = {}
	post = {}
	weight = 1.0
	world.siege.orders.clear()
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
	head = {}
	charge_wait = 200
	bowl_wait = 260
	after = ""
	call_wait = 60
	set_state("ring")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, _kick := false) -> void:
	if immune():
		return
	hp -= amount
	flash = 6
	world.emit("hit", x, y - h * 0.55, amount, self)
	world.freeze = 6 if heavy else 3
	if hp <= 0.0:
		die(world, dir, heavy)
		return
	if _next_phase() or state == "open":
		return
	if state in ["charge", "soar"]:
		return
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
	return [phase, head.get("x", 0.0), post.get("t", -1), post.get("daze", 0), seen_x]

func die(world, _dir: int, _heavy: bool) -> void:
	if _not_yet(world):
		_clear(world)
		return
	hp = 0.0
	vx = 0.0
	head = {}
	set_state("dead")
	world.siege.orders.clear()
	world.emit("kill", x, y - h, 0.0, self)
	for e in world.enemies: # now they may leave
		if e != self and e.alive():
			e.die(world, 1, false)
