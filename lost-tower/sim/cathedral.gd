extends RefCounted
## The Blood Cathedral of floors 81 to 90: the hymn and its red windows, chalices, censers on long chains, wards, and
## stripes of light on the floor. All of it is counted in ticks, so a server gets the same.

const Rules := preload("res://sim/rules.gd")
const ROUND := 660       # from chord to chord
const NOTES := [480, 530, 580] # three notes warn
const CHORD := 630
const RINGS := 20        # ticks the light burns
const LIGHT := 215.0
const TALL := 170.0      # so high above the floor the light can burn
const SCORCH := 0.36     # what the chord takes from a monster
const BLOOD := 1080      # ticks
const POWER := 1.3
const FRAIL := 1.15
const WARD := 205.0      # so far a song reaches
const HELD := 0.28       # what is left of a blow on a warded one
const PULL := 900.0      # of the earth, on a censer
const IRON := 185.0
const BOB := 15.0
const HOT := 300         # ticks a censer swings far after a blow

var on := false
var hymn := false   # the windows sing by themselves
var sung := -1      # somebody called the chord: ticks since then, or -1
var at := 0         # where in the song we are
var roses := []     # x, w, y, done, hit
var verses := []    # x, w, y, t, warn, dmg, done
var chalices := []  # x, y, used
var censers := []   # x, y (of the hook), long, a, v, base, hot, mine, hit, great, dmg
var blood := 0

func setup(level: Dictionary) -> void:
	for q: Array in level.get("roses", []): # x, w, y
		roses.append({"x": float(q[0]), "w": float(q[1]), "y": float(q[2]) if q.size() > 2 else Rules.GROUND, "done": false, "hit": []})
	for q: Array in level.get("chalices", []): # x, y
		chalices.append({"x": float(q[0]), "y": float(q[1]) if q.size() > 1 else Rules.GROUND, "used": false})
	for q: Array in level.get("censers", []): # x, y of the floor, how long, how far it swings, where it begins, is it the great one
		var long: float = q[2] if q.size() > 2 and q[2] > 0.0 else float(q[1]) - 34.0 - 26.0 # from the roof of the hall
		var base: float = q[3] if q.size() > 3 else 0.62
		var k := sqrt(PULL / long)
		var from: float = q[4] if q.size() > 4 else 0.0
		censers.append({"x": float(q[0]), "y": float(q[1]) - 34.0 - long, "long": long, "a": base * cos(from), "v": -base * k * sin(from), "base": base, "hot": 0, "mine": 0, "hit": [], "great": q.size() > 5, "dmg": IRON * level.get("pain", 1.0)})
	hymn = not roses.is_empty() and not level.get("mute", false)
	on = level.get("cathedral", false) or not (roses.is_empty() and chalices.is_empty() and censers.is_empty())

# --- what others do with it --------------------------------------------------------

## The Choir calls the chord itself.
func call_chord() -> void:
	if sung < 0:
		sung = NOTES[0] - 1

func verse(x: float, w: float, y: float, dmg: float, warn := 60, wait := 0) -> void:
	verses.append({"x": x, "w": w, "y": y, "t": -wait, "warn": warn, "dmg": dmg, "done": false})

func chalice_at(x: float, y: float) -> Dictionary:
	for c: Dictionary in chalices:
		if not c.used and absf(c.x - x) < 24.0 and absf(c.y - y) < 12.0:
			return c
	return {}

func drink(world, c: Dictionary) -> void:
	c.used = true
	blood = BLOOD
	var p = world.player
	p.hp = minf(p.gear.hp, p.hp + p.gear.hp * 0.12)
	world.emit("chalice", c.x, c.y - 34.0)

func power() -> float: return POWER if blood > 0 else 1.0
func frail() -> float: return FRAIL if blood > 0 else 1.0

## Somebody sings for this one. The singer herself has nobody.
func warded(world, e) -> bool:
	if e.role == "boss" or e.species == "votary":
		return false
	return world.enemies.any(func(q): return q.species == "votary" and q.alive() and q.state == "sing" and q.t > 20 and absf(q.x - e.x) < WARD and absf(q.y - e.y) < 130.0)

static func bob(c: Dictionary) -> Vector2:
	return Vector2(c.x + sin(c.a) * c.long, c.y + cos(c.a) * c.long)

static func box(c: Dictionary) -> Rect2:
	var r := BOB * (1.5 if c.great else 1.0)
	return Rect2(bob(c) - Vector2(r, r), Vector2(r, r) * 2.0)

func strike(world, area: Rect2) -> void:
	for c: Dictionary in censers:
		if c.mine == 0 and area.intersects(box(c)):
			var k: float = PULL / c.long
			c.v = world.player.facing * sqrt(2.0 * k * (1.0 - cos(1.22)))
			c.hot = HOT
			c.mine = 26
			c.hit = []
			world.emit("censer_hit", bob(c).x, bob(c).y)

func holy(p, dmg: float) -> float:
	return dmg * (1.0 - clampf(p.gear.get("holy", 0.0) / 100.0, 0.0, 0.6))

# --- time --------------------------------------------------------------------------

func tick(world) -> void:
	blood = maxi(0, blood - 1)
	if not on:
		return
	_song(world)
	_verses(world)
	_censers(world)

func _song(world) -> void:
	if hymn:
		at = world.ticks % ROUND
	elif sung >= 0:
		sung += 1
		at = sung
		if sung > CHORD + RINGS + 20:
			sung = -1
			at = 0
	else:
		at = 0
	if at in NOTES:
		world.emit("hymn_note", world.player.x, world.player.y - 100.0, float(NOTES.find(at)))
	elif at == CHORD:
		world.emit("hymn_chord", world.player.x, world.player.y - 100.0)
		for r: Dictionary in roses:
			r.done = false
			r.hit = []
	if at < CHORD or at >= CHORD + RINGS:
		return
	var p = world.player
	for r: Dictionary in roses:
		if absf(r.x + r.w * 0.5 - p.x) > 900.0:
			continue
		var light := Rect2(r.x, r.y - TALL, r.w, TALL + 2.0)
		if not r.done and light.intersects(p.rect()):
			r.done = p.take_hit(world, holy(p, LIGHT * world.pain), 1 if p.x > r.x + r.w * 0.5 else -1, null, "wave")
		for e in world.enemies.duplicate():
			if e.alive() and not e.id in r.hit and e.role != "boss" and not e.state in ["idle", "drop"] and light.has_point(Vector2(e.x, e.y - e.h * 0.5)):
				r.hit.append(e.id)
				world.emit("light_burns", e.x, e.y - e.h * 0.5)
				e.take_hit(world, roundf(e.max_hp * (SCORCH if e.role != "elite" else 0.09)), 1 if e.x > r.x + r.w * 0.5 else -1, 40.0, true)

func _verses(world) -> void:
	var p = world.player
	for q: Dictionary in verses:
		q.t += 1
		if q.t == 1:
			world.emit("verse", q.x + q.w * 0.5, q.y, q.w)
		elif q.t == q.warn:
			world.emit("verse_burns", q.x + q.w * 0.5, q.y, q.w)
		if q.t >= q.warn and q.t < q.warn + 12 and not q.done and Rect2(q.x, q.y - TALL, q.w, TALL + 2.0).intersects(p.rect()):
			q.done = p.take_hit(world, holy(p, q.dmg), 1 if p.x > q.x + q.w * 0.5 else -1, null, "wave")
	verses = verses.filter(func(q): return q.t < q.warn + 24)

func _censers(world) -> void:
	var p = world.player
	for c: Dictionary in censers:
		c.hot = maxi(0, c.hot - 1)
		c.mine = maxi(0, c.mine - 1)
		var k: float = PULL / c.long
		var was: float = c.v
		c.v -= k * sin(c.a) * Rules.DT
		c.a += c.v * Rules.DT
		var now: float = 0.5 * c.v * c.v + k * (1.0 - cos(c.a))
		var goal: float = k * (1.0 - cos(c.base))
		if now > goal * 1.02 and c.hot < HOT - 150:
			c.v *= 0.992
		elif now < goal * 0.98:
			c.v *= 1.004
		if was * c.v < 0.0:
			c.hit = []
			if absf(c.x - p.x) < 460.0 and not c.great:
				world.emit("censer_turns", bob(c).x, bob(c).y)
		var fast: float = absf(c.v) * c.long
		if fast < 70.0:
			continue
		var b := box(c)
		var dir := 1 if c.v > 0.0 else -1
		if c.mine == 0 and not 0 in c.hit and (not c.great or c.hot > 0) and b.intersects(p.rect()):
			if p.take_hit(world, c.dmg, dir, null, "heavy"):
				c.hit.append(0)
				world.emit("censer_strikes", b.get_center().x, b.get_center().y)
		if c.hot == 0:
			continue
		for e in world.enemies.duplicate():
			if e.alive() and not e.id in c.hit and not e.state in ["drop"] and b.grow(5.0).intersects(e.rect()):
				c.hit.append(e.id)
				world.emit("censer_strikes", e.x, e.y - e.h * 0.6)
				if e.has_method("censed"):
					e.censed(world)
				elif e.role != "boss":
					e.take_hit(world, roundf(e.max_hp * (0.5 if e.role != "elite" else 0.1)), dir, 80.0, true)

## Will it be dangerous here within these ticks? For the test player.
func danger(x: float, y: float, soon: int, wide := 9.0) -> bool:
	if (hymn or sung >= 0) and at + soon >= CHORD and at < CHORD + RINGS:
		for r: Dictionary in roses:
			if x > r.x - wide and x < r.x + r.w + wide and y <= r.y + 4.0 and y > r.y - TALL:
				return true
	for q: Dictionary in verses:
		if absf(q.y - y) < TALL and x > q.x - wide and x < q.x + q.w + wide and q.t + soon >= q.warn and q.t < q.warn + 12:
			return true
	return false

## Ticks until a censer is here, or -1.
func iron_in(x: float, y: float, soon: int) -> int:
	for c: Dictionary in censers:
		if c.great and c.hot == 0 or absf(c.x - x) > 260.0:
			continue
		var q: Dictionary = c.duplicate()
		for i in soon:
			q.v -= PULL / q.long * sin(q.a) * Rules.DT
			q.a += q.v * Rules.DT
			if absf(q.v) * q.long > 70.0 and box(q).intersects(Rect2(x - 8.0, y - 40.0, 16.0, 40.0)):
				return i
	return -1

func marks() -> Array: # what a server compares
	var a := [at, sung, blood, verses.size()]
	for c: Dictionary in chalices:
		a.append(c.used)
	for c: Dictionary in censers:
		a.append_array([c.a, c.v, c.hot])
	return a
