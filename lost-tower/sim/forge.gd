extends RefCounted
## The Ember Forge of floors 61 to 70: iron that pours from the roof, hammers that fall in time, belts that carry you, and
## one shaft in which the iron rises. All of it is counted in ticks, so a server gets the same.

const Rules := preload("res://sim/rules.gd")
const DRIP := 56        # so long the ladle drips before it pours
const FALL := 34        # then the iron falls
const HOT := 130        # and the floor stays hot
const SPLASH := 46.0
const SHAKE := 36       # a hammer warns
const DROP := 5         # ticks in the air
const LIES := 34
const UP := 60
const HANGS := 168.0    # how high its head hangs
const BLOW := 62.0
const PRESS := 26       # from the blow on the chain until it falls
const REARM := 700
const BITE := 24        # ticks between two bites of the rising iron
const SEAR := 0.16      # of all his health

var pours := []    # x, w, y, period, offset (period 0: once, t)
var hammers := []  # x, w, y, period, offset, t (only with a chain), pull (x of its chain or -1)
var belts := []    # x, w, y, speed
var lavas := []    # x, w, low, high, up, t, y
var bite := 0
var on := false

func setup(level: Dictionary) -> void:
	for q: Array in level.get("pours", []):
		pours.append({"x": float(q[0]), "w": float(q[1]), "period": int(q[2]), "offset": int(q[3]), "y": float(q[4]) if q.size() > 4 else Rules.GROUND, "t": 0})
	for q: Array in level.get("hammers", []):
		hammers.append({"x": float(q[0]), "w": float(q[1]), "period": int(q[2]), "offset": int(q[3]), "y": float(q[4]) if q.size() > 4 else Rules.GROUND, "t": -1, "pull": -1.0, "high": float(q[5]) if q.size() > 5 else HANGS})
	for q: Array in level.get("traps", []): # x, x of its chain
		hammers.append({"x": float(q[0]), "w": 74.0, "period": 0, "offset": 0, "y": Rules.GROUND, "t": -1, "pull": float(q[1]), "high": HANGS})
	for q: Array in level.get("belts", []):
		belts.append({"x": float(q[0]), "w": float(q[1]), "speed": float(q[2]), "y": float(q[3]) if q.size() > 3 else Rules.GROUND})
	for q: Dictionary in level.get("lavas", []):
		lavas.append(q.merged({"t": -1, "y": q.low}))
	on = not empty() or level.get("forge", false)

func empty() -> bool:
	return pours.is_empty() and hammers.is_empty() and belts.is_empty() and lavas.is_empty()

## One more pour, from a ladle that somebody tips over. wait: ticks before it drips.
func pour(x: float, y: float, w := 40.0, wait := 0) -> void:
	pours.append({"x": x - w * 0.5, "w": w, "period": 0, "offset": 0, "y": y, "t": -wait})

## -1: quiet. Below DRIP: warning. Then it falls for FALL ticks, then the floor is hot for HOT.
func flow(q: Dictionary, now: int) -> int:
	var at: int = q.t if q.period == 0 else (now + q.offset) % q.period
	return at if at >= 0 and at < DRIP + FALL + HOT else -1

## 0: it hangs. Below SHAKE: warning. Then DROP ticks, LIES ticks, and UP again.
func beat(q: Dictionary, now: int) -> int:
	if q.period == 0:
		return maxi(0, q.t) if q.t < SHAKE + DROP + LIES + UP else 0
	var at: int = (now + q.offset) % q.period
	return at if at < SHAKE + DROP + LIES + UP else 0

## How far the head is above the floor.
func height(q: Dictionary, now: int) -> float:
	var at := beat(q, now)
	if at < SHAKE:
		return q.high
	if at < SHAKE + DROP:
		var k := (at - SHAKE + 1) / float(DROP)
		return q.high * (1.0 - k * k)
	if at < SHAKE + DROP + LIES:
		return 0.0
	return q.high * smoothstep(0.0, 1.0, (at - SHAKE - DROP - LIES) / float(UP))

func molten_at(x: float, y: float, now: int) -> bool:
	for q: Dictionary in pours:
		if x > q.x - 3.0 and x < q.x + q.w + 3.0:
			var at := flow(q, now)
			if at >= DRIP + 6 and y > q.y - 14.0 and y < q.y + 4.0:
				return true
	return false

## Will it be dangerous here within these ticks? For the test player.
func danger(now: int, x: float, y: float, soon: int, wide := 8.0) -> bool:
	for q: Dictionary in pours:
		if absf(q.y - y) < 60.0 and x > q.x - wide and x < q.x + q.w + wide:
			for d in [0, soon / 2, soon]:
				var at: int = flow(q, now + d) if q.period > 0 else (q.t + d if q.t + d < DRIP + FALL + HOT else -1)
				if at >= DRIP - 6:
					return true
	for q: Dictionary in hammers:
		if absf(q.y - y) < 60.0 and absf(x - q.x) < q.w * 0.5 + wide:
			for d in range(0, soon + 1, 4):
				var at: int = beat(q, now + d) if q.period > 0 else (q.t + d if q.t >= 0 else 0)
				if at >= SHAKE - 3 and at < SHAKE + DROP + 3:
					return true
	return false

func strike(world, box: Rect2) -> void: # a blow on a chain lets its hammer go
	for q: Dictionary in hammers:
		if q.pull >= 0.0 and q.t < 0 and box.intersects(Rect2(q.pull - 9.0, q.y - 74.0, 18.0, 74.0)):
			q.t = SHAKE - PRESS
			world.emit("chain_pulled", q.pull, q.y - 40.0)

func tick(world) -> void:
	if not on:
		return
	var now: int = world.ticks
	_pours(world, now)
	_hammers(world, now)
	_lavas(world)
	for e in world.enemies:
		e.gust = _belt(e) if not e.flies and e.role != "boss" else 0.0
	for s: Dictionary in world.spells:
		if s.kind in ["bolt", "orb"]:
			strike(world, Rect2(s.x - 5.0, s.y - 5.0, 10.0, 10.0))

func _belt(b) -> float:
	return belt_at(b.x, b.y) if b.grounded else 0.0

func belt_at(x: float, y: float) -> float:
	for q: Dictionary in belts:
		if x > q.x and x < q.x + q.w and absf(y - q.y) < 2.0:
			return q.speed
	return 0.0

func _pours(world, now: int) -> void:
	var p = world.player
	for q: Dictionary in pours:
		if q.period == 0:
			q.t += 1
		var at := flow(q, now)
		var c: float = q.x + q.w * 0.5
		if at == 0:
			world.emit("drips", c, q.y - 40.0)
		elif at == DRIP:
			world.emit("pours", c, q.y - 20.0)
		if at >= DRIP + 3 and at < DRIP + FALL and at % 6 == 0:
			var box := Rect2(q.x, q.y - 220.0, q.w, 220.0)
			if at % 24 == 0 or at < DRIP + 9:
				if box.intersects(p.rect()):
					p.take_hit(world, SPLASH * 2.0 * world.pain, 1 if p.x > c else -1, null, "wave")
			for e in world.enemies.duplicate():
				if e.alive() and not e.flies and box.intersects(e.rect()):
					if e.has_method("ignite"):
						e.ignite(world)
					if at < DRIP + 9 and not e.fireproof:
						e.burn(world, e.max_hp * (0.25 if e.role in ["normal", "minion"] else 0.04))
			world.garden.spark(world, c, q.y - 6.0)
			world.heat.light(world, c, q.y)
	pours = pours.filter(func(q): return q.period > 0 or q.t < DRIP + FALL + HOT)

func _hammers(world, now: int) -> void:
	var p = world.player
	for q: Dictionary in hammers:
		if q.period == 0 and q.t >= 0:
			q.t += 1
			if q.t > REARM:
				q.t = -1
				world.emit("rearmed", q.x, q.y - q.high)
		var at := beat(q, now)
		if at == 1 and q.period > 0:
			world.emit("rattles", q.x, q.y - q.high)
		var box := Rect2(q.x - q.w * 0.5, q.y - 70.0, q.w, 72.0)
		if at == SHAKE + DROP:
			world.emit("hammer_falls", q.x, q.y, q.w)
			if box.intersects(p.rect()):
				p.take_hit(world, BLOW * 2.4 * world.pain, 1 if p.x > q.x else -1, null, "wave")
			for e in world.enemies.duplicate():
				if e.alive() and not e.state in ["drop"] and box.intersects(e.rect()):
					if e.has_method("pressed"):
						e.pressed(world, q)
					elif e.role in ["normal", "minion", "elite"]:
						e.take_hit(world, roundf(e.max_hp * (0.5 if e.role != "elite" else 0.12)), 1 if e.x > q.x else -1, 90.0, true)
		if at >= SHAKE + DROP and at < SHAKE + DROP + LIES: # it lies there like a wall
			for b in [p] + world.enemies:
				if b != p and (b.role == "boss" or not b.alive()):
					continue
				if absf(b.x - q.x) < (q.w + b.w) * 0.5 - 1.0 and b.y > q.y - 60.0 and b.y < q.y + 6.0:
					b.x = move_toward(b.x, q.x + ((q.w + b.w) * 0.5) * (1.0 if b.x > q.x else -1.0), 7.0)

## The iron comes up behind him. It waits until he is on his way.
func _lavas(world) -> void:
	bite = maxi(0, bite - 1)
	var p = world.player
	for q: Dictionary in lavas:
		var inside: bool = p.x > q.x and p.x < q.x + q.w and p.state != "dead"
		if q.t < 0:
			if inside and p.y < q.low - q.wake and p.y > q.high - 40.0:
				q.t = 0
				world.emit("iron_wakes", q.x + q.w * 0.5, q.low - 20.0)
			continue
		q.t += 1
		if q.t < q.up:
			q.y = lerpf(q.low, q.high, q.t / float(q.up))
		elif q.t < q.up + 260:
			q.y = q.high
		else:
			q.y = lerpf(q.high, q.low, minf(1.0, (q.t - q.up - 260) / 240.0))
			if q.t > q.up + 500:
				q.t = -1
		if inside and p.y > q.y + 4.0 and p.y < q.low + 60.0 and bite == 0:
			bite = BITE
			p.burn(world, p.gear.hp * SEAR)
			if p.state != "dead" and p.state != "climb":
				p.vy = -260.0
		for e in world.enemies:
			if e.alive() and e.x > q.x and e.x < q.x + q.w and e.y > q.y + 8.0 and e.y < q.low + 40.0 and not e.fireproof:
				e.die(world, 1, false)

func marks() -> Array: # what a server compares
	var a := [pours.size()]
	for q: Dictionary in hammers:
		a.append(q.t)
	for q: Dictionary in lavas:
		a.append(q.y)
	return a
