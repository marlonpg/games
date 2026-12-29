extends RefCounted
## The Black Library of floors 71 to 80: noise that brings high shelves down, lamps that burn for a while, ink that holds
## your feet, lines that burn on the floor, and seals with your name. All of it is counted in ticks, so a server gets the same.

const Rules := preload("res://sim/rules.gd")
const BURNS := 1500      # ticks a lamp burns
const GLOW := 138.0      # and so far
const HEARD := 150.0     # so near a shelf hears you
const LEAN := 30         # a shelf falls
const LIES := 230
const UP := 110
const LONG := 112.0      # and so far it reaches
const CRUSH := 165.0
const WRITES := 34       # a line is written
const FLARE := 58        # it burns
const OUT := 80
const FOLLOWS := 46      # a seal runs after you
const FALLS := 78        # then something comes down
const RING := 620        # before a bell can ring again
const WADE := 62.0       # nobody runs through ink

var on := false
var lamps := []   # x, y, lit (ticks left)
var inks := []    # x, w, y, life (-1: for ever), dry (0 to 1)
var cases := []   # x, dir, y, shake, t (-1: it stands)
var lines := []   # x, w, y, t, dmg, done
var seals := []   # x, y, t, dmg, done, look
var bells := []   # x, y, t (ticks until it can ring again)
var rung := Vector2.INF # the bell that rings
var rung_at := -9999
var loud := 0.0   # this tick, 0 to 1
var heard := Vector2.INF # where somebody was loud last
var heard_at := -9999

func setup(level: Dictionary) -> void:
	for q: Array in level.get("lanterns", []): # x, y, burns already
		lamps.append({"x": float(q[0]), "y": float(q[1]) if q.size() > 1 else Rules.GROUND, "lit": BURNS if q.size() > 2 else 0})
	for q: Array in level.get("inks", []): # x, w, y
		spill(float(q[0]) + float(q[1]) * 0.5, float(q[1]), float(q[2]) if q.size() > 2 else Rules.GROUND, -1)
	for q: Array in level.get("cases", []): # x, which way it leans, y
		cases.append({"x": float(q[0]), "dir": int(q[1]), "y": float(q[2]) if q.size() > 2 else Rules.GROUND, "shake": 0.0, "t": -1})
	for q: Array in level.get("handbells", []): # x, y: they hang
		bells.append({"x": float(q[0]), "y": float(q[1]) if q.size() > 1 else 236.0, "t": 0})
	on = level.get("library", false) or not (lamps.is_empty() and inks.is_empty() and cases.is_empty())

# --- what others do with it --------------------------------------------------------

func spill(x: float, w: float, y: float, life := 600) -> void:
	if inks.size() > 40:
		return
	inks.append({"x": x - w * 0.5, "w": w, "y": y, "life": life, "dry": 0.0})

func write(x: float, w: float, y: float, dmg: float, wait := 0) -> void:
	lines.append({"x": x, "w": w, "y": y, "t": -wait, "dmg": dmg, "done": false})

## look: "" a seal of wax, "arm" an arm of ink that comes up.
func seal(world, dmg: float, wait := 0, look := "") -> void:
	seals.append({"x": world.player.x, "y": _floor(world), "t": -wait, "dmg": dmg, "done": false, "look": look})

## The stone under the hero.
func _floor(world) -> float:
	var p = world.player
	return p.y if p.grounded or p.firm == Vector2.INF or absf(p.firm.y - p.y) > 130.0 else p.firm.y

func in_light(x: float, y: float) -> bool:
	return lamps.any(func(l): return l.lit > 0 and absf(l.x - x) < GLOW and absf(l.y - y) < 100.0)

func ink_at(x: float, y: float) -> bool:
	for q: Dictionary in inks:
		if q.dry < 0.6 and x > q.x and x < q.x + q.w and absf(q.y - y) < 3.0:
			return true
	return false

func snuff(world, l: Dictionary) -> void:
	l.lit = 0
	world.emit("lamp_out", l.x, l.y - 46.0)

func light_all(world, much := BURNS) -> void:
	for l: Dictionary in lamps:
		l.lit = maxi(l.lit, much)
		world.emit("lamp_lit", l.x, l.y - 46.0)

## A noise that is not the hero's.
func noise(world, x: float, y: float, much: float) -> void:
	if on:
		_hear(world, x, y, much)

func strike(world, box: Rect2) -> void:
	for l: Dictionary in lamps:
		if box.intersects(Rect2(l.x - 13.0, l.y - 62.0, 26.0, 62.0)):
			if l.lit < BURNS - 40:
				world.emit("lamp_lit", l.x, l.y - 46.0)
			l.lit = BURNS
	for b: Dictionary in bells:
		if b.t == 0 and box.intersects(Rect2(b.x - 16.0, b.y - 26.0, 32.0, 56.0)):
			b.t = RING
			rung = Vector2(b.x, b.y)
			rung_at = world.ticks
			world.emit("handbell", b.x, b.y)

# --- time --------------------------------------------------------------------------

func tick(world) -> void:
	if not on:
		return
	_listen(world)
	for l: Dictionary in lamps:
		if l.lit > 0:
			l.lit -= 1
			if l.lit == 0:
				world.emit("lamp_out", l.x, l.y - 46.0)
	for q: Dictionary in inks:
		q.dry = move_toward(q.dry, 1.0 if in_light(q.x + q.w * 0.5, q.y) else 0.0, 0.025)
		if q.life > 0:
			q.life -= 1
	inks = inks.filter(func(q): return q.life != 0)
	for b: Dictionary in bells:
		b.t = maxi(0, b.t - 1)
	_cases(world)
	_lines(world)
	_seals(world)

## How loud he is now.
func _listen(world) -> void:
	var p = world.player
	loud = 0.0
	match p.state:
		"roll": loud = 0.8 if p.t == 2 else 0.35
		"attack": loud = (1.0 if p.act.get("heavy", false) else 0.55) if p.t == p.act.windup else 0.0
		"skill": loud = 0.5
		"move": loud = 0.4 if p.sprinting() and p.grounded else 0.0
	if p.landed == 0:
		loud = maxf(loud, clampf((p.land_speed - 150.0) / 200.0, 0.0, 1.0))
	loud *= 1.0 - clampf(p.gear.get("quiet", 0.0) / 100.0, 0.0, 0.8)
	if loud > 0.0 and p.state != "dead":
		_hear(world, p.x, p.y, loud)
		if loud > 0.14:
			heard = Vector2(p.x, p.y)
			heard_at = world.ticks

func _hear(world, x: float, y: float, much: float) -> void:
	for q: Dictionary in cases:
		if q.t < 0 and absf(q.y - y) < 80.0 and absf(q.x + q.dir * 40.0 - x) < HEARD:
			var was: float = q.shake
			q.shake += much * (22.0 if much > 0.5 else 4.6)
			if was < 45.0 and q.shake >= 45.0:
				world.emit("case_trembles", q.x, q.y - 100.0)
			if q.shake >= 100.0:
				q.t = 0
				q.shake = 0.0
				world.emit("case_leans", q.x, q.y - 60.0)
	for e in world.enemies: # whoever sleeps
		if e.alive() and e.has_method("hears") and absf(e.x - x) < 240.0 and absf(e.y - y) < 110.0:
			e.hears(world, much * (1.0 - absf(e.x - x) / 300.0))

func _cases(world) -> void:
	var p = world.player
	for q: Dictionary in cases:
		if q.t < 0:
			q.shake = maxf(0.0, q.shake - 0.55)
			continue
		q.t += 1
		if q.t == LEAN:
			world.emit("case_falls", q.x + q.dir * 56.0, q.y, q.dir)
			var box := Rect2(q.x if q.dir > 0 else q.x - LONG, q.y - 44.0, LONG, 46.0)
			if box.intersects(p.rect()):
				p.take_hit(world, CRUSH * world.pain, q.dir, null, "wave")
			for e in world.enemies.duplicate():
				if e.alive() and not e.flies and not e.state in ["drop"] and box.intersects(e.rect()):
					if e.has_method("crushed"):
						e.crushed(world)
					elif e.role in ["normal", "minion", "elite", "robber"]:
						e.take_hit(world, roundf(e.max_hp * (0.55 if e.role != "elite" else 0.12)), q.dir, 90.0, true)
			_hear(world, q.x + q.dir * LONG, q.y, 0.7) # and the next one hears that
		elif q.t >= LEAN + LIES + UP:
			q.t = -1

func _lines(world) -> void:
	var p = world.player
	for q: Dictionary in lines:
		q.t += 1
		if q.t == 1:
			world.emit("writes", q.x + q.w * 0.5, q.y)
		elif q.t == FLARE:
			world.emit("line_burns", q.x + q.w * 0.5, q.y, q.w)
		if q.t >= FLARE and q.t < FLARE + 14 and not q.done:
			if Rect2(q.x, q.y - 20.0, q.w, 22.0).intersects(p.rect()):
				q.done = p.take_hit(world, q.dmg, 1 if p.x > q.x + q.w * 0.5 else -1, null, "wave")
	lines = lines.filter(func(q): return q.t < OUT)

func _seals(world) -> void:
	var p = world.player
	for q: Dictionary in seals:
		q.t += 1
		if q.t < FOLLOWS:
			q.x = lerpf(q.x, p.x, 0.25)
			q.y = _floor(world)
			if q.t == 1:
				world.emit("seal", q.x, q.y, 0.0 if q.look == "" else 1.0)
		elif q.t == FOLLOWS:
			world.emit("seal_stops", q.x, q.y)
		elif q.t == FALLS:
			world.emit("seal_falls", q.x, q.y, 0.0 if q.look == "" else 1.0)
		if q.t >= FALLS and q.t < FALLS + 7 and not q.done:
			if Rect2(q.x - 25.0, q.y - 120.0, 50.0, 122.0).intersects(p.rect()):
				q.done = p.take_hit(world, q.dmg, 1 if p.x > q.x else -1, null, "wave")
	seals = seals.filter(func(q): return q.t < FALLS + 26)

## Will it be dangerous here within these ticks? For the test player.
func danger(x: float, y: float, soon: int, wide := 9.0) -> bool:
	for q: Dictionary in lines:
		if absf(q.y - y) < 40.0 and x > q.x - wide and x < q.x + q.w + wide and q.t + soon >= FLARE and q.t < FLARE + 14:
			return true
	for q: Dictionary in seals:
		if q.t >= FOLLOWS - 2 and q.t < FALLS + 7 and absf(q.y - y) < 60.0 and absf(q.x - x) < 25.0 + wide:
			return true
	for q: Dictionary in cases:
		if q.t >= 0 and q.t <= LEAN and absf(q.y - y) < 60.0 and (x - q.x) * q.dir > -wide and (x - q.x) * q.dir < LONG + wide:
			return true
	return false

func marks() -> Array: # what a server compares
	var a := [inks.size(), lines.size(), seals.size(), heard_at]
	for l: Dictionary in lamps:
		a.append(l.lit)
	for b: Dictionary in bells:
		a.append(b.t)
	for q: Dictionary in cases:
		a.append_array([q.t, q.shake])
	return a
