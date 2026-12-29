extends "res://sim/cook_sim.gd"
## The Death King, boss of floor 100. He digs, and he has always done that. His shovel sweeps along the floor, comes back,
## and falls: where it falls, a grave stays open. Who steps into one has to get out again. When the shovel falls into a
## grave that is already open it sticks there, and his head hangs low. Then he takes the stones of the dead from his back
## and wakes them for one blow, and rings his bell. Second life: he puts his crown on again. A knight as tall as the spires,
## nobody in the armor, and a burning sword. It splits the roof, and what stays open there holds a sword as well as a shovel.

const NOTICE := 330.0
const FALL := 60        # ticks until the shovel is down
const LOCK := 16        # so long before that it no longer follows him
const NEAREST := 126.0  # between these two it can fall
const FAREST := 262.0
const GRAVES := 3       # open at the same time
const LASTS := 1200     # ticks a grave stays open
const HALF := 30.0      # half of its width
const STICKS := 190
const SINKS := 38       # the second life goes below ground
const BURSTS := 112
const SHINES := 64      # ticks from the light to the fire
const PAST := {"widow": [62, 7, 104], "abbot": [58, 7, 100], "gristle": [64, 6, 110], "captain": [46, 70, 130], "gardener": [60, 8, 104], "chained": [66, 6, 112]} # hits, how long, gone

var phase := 1
var graves := []        # x, t
var tip := 0.0          # where the shovel will fall
var past := []          # the dead he has called: who, x, facing, t, struck
var last := ""
var lights := []        # x, w, t, done
var stone_wait := 120
var bell_wait := 60
var throw_wait := 200
var sink_wait := 260
var lamp_wait := 420
var furrow_wait := 150
var stuck := false
var blaze := false      # below half of the second life the sword burns, and its blows run on along the floor

func _body(_big: bool) -> void:
	species = "king"
	w = 70.0
	h = 190.0
	max_hp = 14500.0
	lives = 1
	rebirth = 0.7
	dmg = 405.0
	speed = 34.0
	stagger = 60
	tough = 495.0
	open_ticks = 120
	call_sound = "king_breathes"
	_moves()

func _moves() -> void:
	var i := mini(phase, 3) - 1
	attacks = {
		"reap": {"wind": [54, 50, 47][i], "hit": 9, "reach": 252.0, "tall": 22.0, "low": 0.0, "dmg": 0.85, "kind": "wave", "rest": 50, "push": 0.0, "steps": 18, "next": ["back", [70, 80, 90][i]]},
		"back": {"wind": [36, 34, 32][i], "hit": 7, "reach": 242.0, "tall": 104.0, "low": 6.0, "rest": 54, "push": 0.0, "steps": 16},
		"hand": {"wind": [44, 41, 38][i], "hit": 6, "reach": 112.0, "tall": 90.0, "low": 0.0, "dmg": 1.1, "kind": "heavy", "both": true, "rest": 48, "push": 0.0, "steps": 14},
	} if phase < 4 else {
		"one": {"wind": 44, "hit": 6, "reach": 236.0, "tall": 150.0, "low": 6.0, "dmg": 0.95, "rest": 42, "push": 90.0, "steps": 14, "next": ["two", 92]},
		"two": {"wind": 38, "hit": 8, "reach": 244.0, "tall": 24.0, "low": 0.0, "dmg": 0.8, "kind": "wave", "rest": 44, "push": 60.0, "steps": 15, "next": ["three", 78 if not blaze else 92]},
		"three": {"wind": 42, "hit": 6, "reach": 236.0, "tall": 150.0, "low": 6.0, "dmg": 1.05, "rest": 53, "push": 90.0, "steps": 14},
		"stomp": {"wind": 36, "hit": 6, "reach": 96.0, "tall": 26.0, "low": 0.0, "dmg": 1.2, "kind": "wave", "both": true, "rest": 46, "push": 0.0},
	}

func title() -> String:
	return "The Death King" if phase == 4 else "The Old Gravedigger"

# --- his graves, his dead and his light ---------------------------------------------------

func _always(world, p) -> void:
	for k in ["stone_wait", "bell_wait", "throw_wait", "sink_wait", "lamp_wait", "furrow_wait"]:
		set(k, maxi(0, get(k) - 1))
	for g: Dictionary in graves:
		g.t += 1
		if g.t > 18 and p.grounded and p.state in ["move", "guard", "drink", "attack"] and absf(p.x - g.x) < HALF * 0.5 and p.y > y - 6.0:
			g.t = LASTS # it closes over him
			p.x = g.x
			p.bitten(world, dmg * 0.3)
			if p.state != "dead":
				p.tie_up(world)
			world.emit("buried", g.x, y)
	graves = graves.filter(func(g): return g.t < LASTS)
	_remember(world, p)
	for q: Dictionary in lights:
		q.t += 1
		if q.t == SHINES:
			world.emit("hands_come", q.x + q.w * 0.5, y)
		if q.t >= SHINES and q.t < SHINES + 12 and not q.done and p.x > q.x and p.x < q.x + q.w and p.y > y - 34.0:
			q.done = p.take_hit(world, dmg * 0.8, 1 if p.x > q.x + q.w * 0.5 else -1, null, "wave")
	lights = lights.filter(func(q): return q.t < SHINES + 34)

func grave_at(at: float, far := 40.0) -> Dictionary:
	for g: Dictionary in graves:
		if g.t > 18 and absf(g.x - at) < far:
			return g
	return {}

func dig(world, at: float) -> void:
	at = clampf(at, 50.0, world.level.width - 50.0)
	if not grave_at(at, 70.0).is_empty():
		return
	graves.append({"x": at, "t": 0})
	if graves.size() > GRAVES:
		graves.pop_front()
	world.emit("grave_opens", at, y)

## A stone from his back: one of the nine stands up, strikes once, and is gone.
func _call(world, p) -> void:
	var who: Array = PAST.keys().filter(func(k): return k != last)
	last = who[world.rng.randi_range(0, who.size() - 1)]
	var way := 1 if world.rng.randi_range(0, 1) == 1 else -1
	if p.x < 180.0: way = -1
	if p.x > world.level.width - 180.0: way = 1
	var at: float = {"widow": p.x, "abbot": p.x - way * 92.0, "gristle": p.x - way * 120.0, "gardener": p.x - way * 96.0, "chained": p.x - way * 104.0, "captain": 30.0 if way > 0 else world.level.width - 30.0}[last]
	past.append({"who": last, "x": at, "facing": way, "t": 0, "struck": false})
	world.emit("remembers", at, y - 60.0)

func _past_box(g: Dictionary) -> Rect2:
	match g.who:
		"widow": return Rect2(g.x - 46.0, y - 60.0, 92.0, 60.0)
		"gristle": return Rect2(g.x - 60.0, y - 46.0, 120.0, 46.0)
		"captain": return Rect2(g.x - 26.0, y - 74.0, 52.0, 72.0)
		"chained": return Rect2(g.x if g.facing > 0 else g.x - 150.0, y - 90.0, 150.0, 90.0)
	return Rect2(g.x if g.facing > 0 else g.x - 124.0, y - 90.0, 124.0, 88.0)

func _remember(world, p) -> void:
	for g: Dictionary in past:
		g.t += 1
		var a: Array = PAST[g.who]
		if g.who == "widow" and g.t < a[0] - 14:
			g.x = move_toward(g.x, p.x, 3.0)
		if g.who == "captain" and g.t >= a[0]:
			g.x += g.facing * 7.6
		if g.t == a[0]:
			world.emit("memory_strikes", g.x, y - 30.0, PAST.keys().find(g.who))
		if g.t >= a[0] and g.t <= a[0] + a[1] and not g.struck and _past_box(g).intersects(p.rect()):
			g.struck = p.take_hit(world, dmg * 0.7, g.facing, null, "heavy")
	past = past.filter(func(g): return g.t < PAST[g.who][2])

## Ticks until one of the dead hits him here, or -1.
func memory_in(p) -> int:
	for g: Dictionary in past:
		var left: int = PAST[g.who][0] - g.t
		var away: float = (p.x - g.x) * g.facing
		if g.struck:
			continue
		if g.who == "captain":
			if away > -10.0: return maxi(0, left) + int(maxf(0.0, away - 34.0) / 7.6)
		elif left > -8 and _past_box(g).grow(12.0).intersects(p.rect()):
			return maxi(0, left)
	return -1

## Ticks until hands come out of the light at this place, or -1.
func light_in(at: float) -> int:
	var best := -1
	for q: Dictionary in lights:
		if at > q.x - 8.0 and at < q.x + q.w + 8.0 and q.t < SHINES + 12:
			var left := maxi(0, SHINES - q.t)
			best = left if best < 0 else mini(best, left)
	return best

# --- what he does -------------------------------------------------------------------------

func _hunt(world, p, dx: float, near: float) -> void:
	face(dx)
	if phase == 4:
		_first(world, p, near)
		return
	vx = facing * speed * (1.0 + 0.15 * (phase - 1)) if near > 128.0 else 0.0
	if cooldown > 0 or not grounded:
		return
	if phase >= 3 and bell_wait == 0:
		bell_wait = 640
		set_state("bell")
		return
	if phase >= 2 and stone_wait == 0:
		stone_wait = 520 if phase == 2 else 430
		set_state("stone")
		return
	if near > 285.0 or throw_wait == 0 and near > 190.0:
		if throw_wait == 0 or near > 420.0:
			throw_wait = 330
			set_state("scoop")
			world.emit("king_scoops", x + facing * 90.0, y)
		return
	var roll: int = world.rng.randi_range(1, 100)
	if near < NEAREST - 12.0:
		start(world, "hand" if roll <= 58 else "reap")
	elif roll <= (72 if not grave_at(p.x, 74.0).is_empty() else 42):
		_fall(world)
	else:
		start(world, "reap")

func _fall(world) -> void:
	tip = x + facing * NEAREST
	struck = false
	set_state("fall")
	world.emit(call_sound, x, y)

func _first(world, p, near: float) -> void:
	vx = move_toward(vx, facing * speed if near > 150.0 else 0.0, 8.0)
	if cooldown > 0 or not grounded:
		return
	if not blaze and hp < max_hp * 0.5:
		blaze = true
		lamp_wait = mini(lamp_wait, 150)
		set_state("ignite")
		world.emit("king_ignites", x, y - 220.0)
	elif near < 74.0 and world.rng.randi_range(1, 100) <= 60:
		start(world, "stomp")
	elif lamp_wait == 0:
		lamp_wait = 700
		set_state("lamps")
		world.emit("king_lamps", x, y - 120.0)
	elif sink_wait == 0:
		sink_wait = 560
		struck = false
		set_state("sink")
		world.emit("king_sinks", x, y)
	elif furrow_wait == 0 and near > 120.0:
		furrow_wait = 420
		set_state("furrow")
		world.emit(call_sound, x, y)
	elif stone_wait == 0 and hp < max_hp * 0.6:
		stone_wait = 560
		set_state("stone")
	elif near > NEAREST and near < FAREST and world.rng.randi_range(1, 100) <= (70 if not grave_at(p.x, 74.0).is_empty() else 34):
		_fall(world)
	elif near < 214.0:
		start(world, "one")

func _lands(world, _p) -> void:
	match act:
		"hand":
			world.emit("slam", x + facing * 40.0, y)
		"stomp":
			world.emit("king_stomps", x + facing * 40.0, y)
		"one", "three":
			world.emit("sword_falls", x + facing * 200.0, y)
			if blaze and act == "three":
				_flame(world, x + facing * 215.0, 250.0, 0.5)
		"reap", "two":
			world.emit("shovel_runs", x + facing * 150.0, y)

## Fire that runs along the floor.
func _flame(world, at: float, fast: float, part: float) -> void:
	world.shoot("wave", at, y - 6.0, facing * fast, 0.0, dmg * part, 0.0, 200)
	world.shots[-1].look = "flame"

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"digs": # he works
			if near < NOTICE and p.state != "dead":
				set_state("wake")
			elif t % 110 == 70:
				world.emit("king_digs", x + facing * 100.0, y)
		"wake":
			if t == 74:
				face(dx)
				world.emit("roar", x, y - 150.0)
			if t >= 132:
				cooldown = 16
				set_state("chase")
		"ring":
			if t == 34:
				world.emit("roar", x, y - 150.0)
			if t >= 84:
				cooldown = 14
				set_state("chase")
		"fall":
			var wait := FALL if phase < 4 else FALL - 10
			if t <= wait - LOCK:
				face(dx)
				tip = x + facing * clampf((p.x - x) * facing, NEAREST, FAREST)
			if t == wait:
				var g := grave_at(tip)
				if not g.is_empty(): # nothing stops it, and then everything does
					graves.erase(g)
					stuck = true
				world.emit("shovel_falls", tip, y, 1.0 if stuck else 0.0)
			if t >= wait and t < wait + 6 and not struck and Rect2(tip - 38.0, y - 130.0, 76.0, 132.0).intersects(p.rect()):
				struck = p.take_hit(world, dmg * 1.35, facing, null, "wave")
			if t == wait + 8 and not stuck:
				dig(world, tip)
			if t >= wait + 8 and stuck:
				open_ticks = STICKS
				open(world)
			elif t >= wait + 58:
				cooldown = world.rng.randi_range(8, 30)
				set_state("chase")
		"scoop":
			if t < 44:
				face(dx)
			if t == 50:
				world.emit("king_throws", x + facing * 80.0, y - 110.0)
				var n := 3 if phase == 1 else 5
				for i in n: # some fall in front of him, one on him, some behind
					var goal: float = p.x + (i - n / 2) * 74.0
					var fly := 0.95
					world.shoot("clod", x + facing * 70.0, y - 120.0, (goal - x - facing * 70.0) / fly, (100.0 - 0.5 * 560.0 * fly * fly) / fly, dmg * 0.48, 560.0, 110)
			if t >= 104:
				cooldown = 12
				set_state("chase")
		"stone":
			if t == 34:
				world.emit("king_stone", x, y - 150.0)
			if t == 44 or t == 78 and (phase >= 3 and hp < max_hp * 0.5):
				_call(world, p)
			if t >= 96:
				cooldown = 10
				set_state("chase")
		"bell":
			if t in [30, 66, 102]:
				world.emit("king_bell", x, y - 130.0)
				var from: float = p.x + world.rng.randf_range(-20.0, 20.0)
				for i in 5:
					var at: float = from + (i - 2) * 118.0 + (59.0 if t == 66 else 0.0)
					if at > 30.0 and at < world.level.width - 30.0:
						world.shoot("ham", at, 20.0, 0.0, 0.0, dmg * 0.9, 0.0, 170)
						world.shots[-1].merge({"wait": 52, "look": "tomb"})
			if t == 120:
				world.emit("slam", x, y)
				for side in [-1, 1]:
					world.shoot("wave", x + side * 60.0, y - 6.0, side * 230.0, 0.0, dmg * 0.6, 0.0, 200)
			if t >= 176:
				cooldown = 12
				set_state("chase")
		"furrow":
			if t < 40:
				face(dx)
			if t in [46, 76, 106]:
				world.emit("sword_runs", x + facing * 130.0, y)
				_flame(world, x + facing * 130.0, 265.0 if t < 100 else 330.0, 0.52)
			if t >= 168: # he is out of breath
				cooldown = 10
				set_state("chase")
		"sink":
			if t > SINKS and t < BURSTS - 20:
				x = move_toward(x, p.x, 5.2)
				if t % 9 == 0:
					world.emit("earth_moves", x, y)
			if t == BURSTS:
				face(dx)
				world.emit("king_bursts", x, y)
			if t >= BURSTS and t < BURSTS + 8 and not struck and Rect2(x - 78.0, y - 230.0, 156.0, 232.0).intersects(p.rect()):
				struck = p.take_hit(world, dmg * 1.25, 1 if dx > 0.0 else -1, null, "wave")
			if t == BURSTS + 10:
				dig(world, x - facing * 90.0)
			if t >= BURSTS + 74:
				cooldown = 10
				set_state("chase")
		"ignite":
			if t >= 104:
				cooldown = 14
				set_state("chase")
		"lamps": # where the light falls, somebody reaches up. First these places, then the others
			if t in [30, 92]:
				var bar: float = fposmod(p.x - 50.0, 200.0) - 200.0 + (100.0 if t == 92 else 0.0)
				while bar < world.level.width:
					lights.append({"x": bar, "w": 104.0, "t": 0, "done": false})
					bar += 200.0
			if t >= 128:
				cooldown = 12
				set_state("chase")

func below() -> bool:
	return state == "sink" and t > SINKS - 8 and t < BURSTS

func immune() -> bool:
	return lying() or state in ["digs", "wake", "ring", "ignite", "held"] or downed or below()

func danger_in(p) -> int:
	match state:
		"fall":
			var wait := FALL if phase < 4 else FALL - 10
			return wait - t if t <= wait and absf(p.x - tip) < 52.0 else -1
		"sink":
			return BURSTS - t if t <= BURSTS and absf(p.x - x) < 96.0 else -1
	return super(p)

func parried(world) -> void:
	open_ticks = 84
	poise = maxf(poise, tough * 0.4)
	if poise >= tough * 0.95:
		open(world)
		return
	poise += tough * 0.32
	poise_rest = 520
	rest = 62
	vx = 0.0
	set_state("recover")

func take_critical(world, amount: float, dir: int) -> void:
	super(world, amount, dir)
	vx = 0.0
	stuck = false
	open_ticks = 120
	if alive() and state == "hurt":
		_next_phase()

func set_state(s: String) -> void:
	if state == "open" and s != "held":
		stuck = false
	super(s)

func _second_life(world) -> void:
	phase = 4
	w = 84.0
	h = 236.0
	dmg *= 1.15
	speed = 84.0
	poise = 0.0
	tough = 390.0
	_moves()
	furrow_wait = 90
	sink_wait = 330
	lamp_wait = 560
	stone_wait = 500
	world.emit("stones_fall", x, y)

func _clear(world) -> void:
	if world.player.state == "webbed": # the earth lets him go too
		world.player.silk = mini(world.player.silk, 8)
	past.clear()
	lights.clear()
	graves.clear()
	world.shots = world.shots.filter(func(s): return not s.kind in ["clod", "wave", "ham"])

func _next_phase() -> bool:
	var now := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if phase == 4 or now <= phase:
		return false
	phase += 1
	_moves()
	poise = 0.0
	stone_wait = 20 if phase == 2 else 300
	bell_wait = 30
	set_state("ring")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, _kick := false) -> void:
	if immune():
		return
	hp -= amount
	flash = 6
	world.emit("hit", clampf(world.player.x, x - w * 0.5, x + w * 0.5), world.player.y - 40.0, amount, self)
	world.freeze = 6 if heavy else 3
	if hp <= 0.0:
		die(world, dir, heavy)
		return
	if _next_phase() or state == "open":
		return
	poise += force
	poise_rest = 520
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
	world.emit("kill", x, y - 110.0, 0.0, self)

func marks() -> Array:
	return [phase, graves.size(), past.size(), lights.size(), tip, stone_wait, bell_wait, sink_wait, blaze]
