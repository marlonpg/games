extends RefCounted
## Height and depth: ladders, lifts, slabs that break, panes that come and go, wind, chimneys, mirrors that lead
## somewhere, deadly pits and fonts. Everything is counted in ticks, so a server gets the same.

const Rules := preload("res://sim/rules.gd")
const FREE := 150.0      # so deep a fall costs nothing
const DEADLY := 420.0    # nobody walks away from this one
const CRUMBLE := 34      # ticks a loose slab holds a foot
const GONE := 260        # and so long it is gone
const PALE := 40         # a pane of glass warns before it fades
const GLOW := 70         # ash and light before a chimney burns
const BLAZE := 60
const BURN := 14.0
const COLUMN := 128      # the level is cut into columns, so nobody asks for stones that are far away
const TEAR := 95         # a dry vine holds him so long
const HEAL := 300        # and then it is gone for a while
const THROW := 465.0     # a cap throws him so fast
const SLIDES := 26       # ticks a big book needs to come out of the wall
const TORN := 2.3        # so fast a banner tears with him on it
const LIT := 46         # ticks before and after the King's lantern in which its road is there
const SIP := 1           # flasks that a font fills, once

var ladders := []  # x, top, bottom. A vine also has w (he climbs to the sides too), dry (it tears), t (ticks he hangs there, or until it is back)
var movers := []   # kind, x, y, w, solid, dx, dy and what the kind needs
var winds := []    # x, w, top, bottom, push, period, on, offset
var flues := []    # x, w, top, bottom, period, offset
var portals := []  # x, y, to
var fonts := []    # x, y, used
var pits := []     # x, w, y
var tides := []    # basins that rise and fall by themselves

func setup(level: Dictionary) -> void:
	ladders = level.get("ladders", [])
	for l: Dictionary in ladders:
		if l.get("dry", false):
			l.t = 0
		if l.has("far"): # it rolls along the shelves
			l.x0 = l.x
		if l.has("cloth"):
			l.t = 0
			l.torn = l.top
		if l.has("heave"):
			l.sway = 0.0
	winds = level.get("winds", [])
	flues = level.get("flues", [])
	portals = level.get("portals", [])
	pits = level.get("pits", [])
	fonts = level.get("fonts", []).map(func(f): return {"x": f.x, "y": f.y, "used": false})
	for m: Dictionary in level.get("movers", []):
		var q := m.duplicate()
		q.merge({"solid": true, "dx": 0.0, "dy": 0.0, "t": -1, "x0": m.x, "y0": m.y})
		movers.append(q)
	level.movers = movers
	tides = level.get("basins", []).filter(func(b): return b.has("rise"))
	if level.has("wings"):
		_columns(level)

func empty() -> bool:
	return ladders.is_empty() and movers.is_empty() and winds.is_empty() and flues.is_empty() and portals.is_empty() and fonts.is_empty()

static func _columns(level: Dictionary) -> void:
	level.columns = []
	for i in int(level.width / COLUMN) + 1:
		var here := Rect2(i * COLUMN - 64.0, -9000.0, COLUMN + 128.0, 18000.0)
		level.columns.append({"solids": level.solids.filter(func(s): return s.intersects(here)), "planks": level.planks.filter(func(s): return s.intersects(here))})

## The stones near this place.
static func near(level: Dictionary, x: float) -> Dictionary:
	return level.columns[clampi(int(x / COLUMN), 0, level.columns.size() - 1)] if level.has("columns") else level

## Is there anything to land on, not too far below?
static func floor_below(level: Dictionary, x: float, y: float, deep := 70.0) -> bool:
	var q := near(level, x)
	for s: Rect2 in q.solids:
		if x > s.position.x and x < s.end.x and s.position.y > y - 3.0 and s.position.y < y + deep:
			return true
	for s: Rect2 in q.planks:
		if x > s.position.x and x < s.end.x and s.position.y > y - 3.0 and s.position.y < y + deep:
			return true
	for m: Dictionary in level.get("movers", []):
		if m.solid and x > m.x and x < m.x + m.w and m.y > y - 3.0 and m.y < y + deep:
			return true
	return false

## Rock between two places? Only the walls of a wing count, not the steps on a floor.
static func hidden(level: Dictionary, a: Vector2, b: Vector2) -> bool:
	for r: Rect2 in level.get("rocks", []):
		if r.position.x < maxf(a.x, b.x) and r.end.x > minf(a.x, b.x) and r.position.y < maxf(a.y, b.y) and r.end.y > minf(a.y, b.y):
			if r.has_point(a) or r.has_point(b):
				continue
			for c: Array in [[r.position, Vector2(r.end.x, r.position.y)], [r.position, Vector2(r.position.x, r.end.y)], [r.end, Vector2(r.end.x, r.position.y)], [r.end, Vector2(r.position.x, r.end.y)]]:
				if Geometry2D.segment_intersects_segment(a, b, c[0], c[1]) != null:
					return true
	return false

## The ladder at these feet. down: he stands at its upper end and wants to go down.
func ladder_at(x: float, y: float, down := false) -> Dictionary:
	for l: Dictionary in ladders:
		if absf(l.x - x) < (l.w * 0.5 + 3.0 if l.has("w") else 13.0) and l.get("t", 0) >= 0 and (y >= l.top - 4.0 and y < l.bottom - 6.0 if down else y > l.top + 4.0 and y <= l.bottom + 12.0):
			return l
	return {}

## The vine that covers this place, but not the one he comes from.
func vine_at(x: float, y: float, not_this := {}) -> Dictionary:
	for l: Dictionary in ladders:
		if l.has("w") and not is_same(l, not_this) and l.get("t", 0) >= 0 and absf(l.x - x) <= l.w * 0.5 and y >= l.top and y <= l.bottom:
			return l
	return {}

func portal_at(x: float, y: float) -> int:
	for i in portals.size():
		if absf(portals[i].x - x) < 20.0 and absf(portals[i].y - y) < 12.0:
			return i
	return -1

func font_at(x: float, y: float) -> Dictionary:
	for f: Dictionary in fonts:
		if not f.used and absf(f.x - x) < 24.0 and absf(f.y - y) < 12.0:
			return f
	return {}

## How far a wind pushes here, and -1 to 1 for the view: how much of it blows now.
func gale(w: Dictionary, now: int) -> float:
	if w.period == 0:
		return 1.0
	var at: int = (now + w.offset) % w.period
	return clampf(minf(at / 24.0, (w.on - at) / 24.0), 0.0, 1.0) if at < w.on else 0.0

## Pages in the air: how fast they carry him up (negative) or let him down. 0: there are none.
func lift_at(x: float, y: float, now: int) -> float:
	for w: Dictionary in winds:
		if w.has("lift") and x > w.x and x < w.x + w.w and y > w.top and y < w.bottom:
			return w.lift if w.period == 0 or (now + w.offset) % w.period < w.on else 74.0
	return 0.0

func wind_at(x: float, y: float, now: int) -> float:
	for w: Dictionary in winds:
		if x > w.x and x < w.x + w.w and y > w.top and y < w.bottom:
			return w.push * gale(w, now)
	return 0.0

## Where the lantern is on its way, 0 to 1. It waits, goes, waits, and comes back.
static func along(m: Dictionary, now: int) -> float:
	var at: int = (now + m.offset) % (2 * (m.go + m.wait))
	if at < m.wait: return 0.0
	if at < m.wait + m.go: return (at - m.wait) / float(m.go)
	if at < 2 * m.wait + m.go: return 1.0
	return 1.0 - (at - 2 * m.wait - m.go) / float(m.go)

## How long this stone still has light. 0: it is dark.
static func light_left(m: Dictionary, now: int) -> int:
	var turn: int = 2 * (m.go + m.wait)
	var at: int = (now + m.offset) % turn
	var there: int = m.wait + int(m.at * m.go)               # it passes here on its way
	var back: int = 2 * m.wait + m.go + int((1.0 - m.at) * m.go) # and again when it comes back
	var from := [there - LIT, back - LIT]
	var to := [there + LIT, back + LIT]
	if m.at * m.go < LIT: # it waits beside this one
		from[0] = back - LIT - turn
		to[0] = there + LIT
		from[1] = back - LIT
		to[1] = there + LIT + turn
	elif (1.0 - m.at) * m.go < LIT:
		to[0] = back + LIT
	for i in 2:
		if at >= from[i] and at < to[i]:
			return to[i] - at
	return 0

## -1: quiet. 0 to GLOW: warning. Up to GLOW + BLAZE: fire.
func draught(f: Dictionary, now: int) -> int:
	var at: int = (now + f.offset) % f.period
	return at if at < GLOW + BLAZE else -1

func flame_at(x: float, y: float, now: int) -> bool:
	for f: Dictionary in flues:
		if x > f.x - 4.0 and x < f.x + f.w + 4.0 and y > f.top and y - 40.0 < f.bottom and draught(f, now) >= GLOW:
			return true
	return false

func tick(world) -> void:
	var now: int = world.ticks
	for m: Dictionary in movers:
		var was := Vector2(m.x, m.y)
		match m.kind:
			"lift": # swings between two places and waits a moment at both ends
				var k: float = clampf(0.5 - 0.5 * cos(TAU * (now + m.offset) / m.period) * 1.25, 0.0, 1.0)
				m.x = m.x0 + m.far * k
				m.y = m.y0 + m.high * k
			"chain": # a plate on an endless chain: up on one side, down on the other
				var at: float = fposmod(now * m.speed + m.offset, m.high * 2.0)
				var up: bool = at < m.high
				m.x = m.x0 if up else m.x0 + m.far
				m.y = m.y0 - (at if up else m.high * 2.0 - at)
				m.solid = m.y > m.y0 - m.high + 5.0 and m.y <= m.y0 - 14.0 # never below the floor
				m.t = 1 if up else 0
			"spoke": # a ledge on a great wheel
				var turn: float = TAU * (now + m.offset) / m.turn
				m.x = m.cx + m.r * cos(turn) - m.w * 0.5
				m.y = m.cy + m.r * sin(turn)
			"loose":
				if m.t >= 0:
					m.t += 1
					if m.t == CRUMBLE:
						m.solid = false
						world.emit("crumble", m.x + m.w * 0.5, m.y)
					elif m.t >= CRUMBLE + GONE:
						m.t = -1
						m.solid = true
			"cap":
				if m.t >= 0:
					m.t = m.t + 1 if m.t < 24 else -1
			"book": # comes out of the wall, waits, and goes back
				var at: int = (now + m.offset) % m.period
				var k: float = clampf(minf(at / float(SLIDES), (m.on - at) / float(SLIDES)), 0.0, 1.0)
				m.x = m.x0 + m.side * m.w * (1.0 - k)
				m.solid = k > 0.35
				m.t = at
				if at == 1:
					world.emit("book_out", m.x0 + m.w * 0.5, m.y)
			"wave": # a book that opens over the dark, and shuts again
				var at: int = posmod(now + m.offset, m.period)
				m.t = at
				m.solid = at < m.on
				if at == 0:
					world.emit("book_opens", m.x + m.w * 0.5, m.y)
			"lantern": # the King's lantern. It goes over the dark, waits, and comes back
				var k := along(m, now)
				m.x = m.x0 + m.far * k
				m.y = m.y0 + m.high * k
				m.solid = false
				if (now + m.offset) % (2 * (m.go + m.wait)) == m.wait - 60:
					world.emit("lantern_calls", m.x, m.y)
			"road": # a stone that is only there in its light
				m.t = 0
				m.on = light_left(m, now)
				if m.solid and m.on <= 0:
					world.emit("road_fades", m.x + m.w * 0.5, m.y)
				m.solid = m.on > 0
			"pane":
				var at: int = (now + m.offset) % m.period
				m.t = at
				m.solid = at < m.on
				if at == m.on:
					world.emit("pane_fades", m.x + m.w * 0.5, m.y)
		m.dx = m.x - was.x
		m.dy = m.y - was.y
	for l: Dictionary in ladders:
		if l.has("far"):
			l.x = l.x0 + l.far * clampf(0.5 - 0.5 * cos(TAU * (now + l.offset) / l.period) * 1.3, 0.0, 1.0)
		var mine: bool = world.player.state == "climb" and is_same(world.player.ladder, l)
		if l.has("heave"): # a bell rope: somebody above pulls it, too
			var was: float = l.sway
			l.sway = l.heave * sin(TAU * (now + l.offset) / l.period)
			if mine:
				world.player.y = clampf(world.player.y + l.sway - was, l.top + 0.5, l.bottom - 0.5)
			if (now + l.offset) % int(l.period) == 0 and absf(l.x - world.player.x) < 420.0 and absf(l.top - world.player.y) < 420.0:
				world.emit("rope_bell", l.x, l.top)
		if l.has("cloth"): # it tears, and lets him down
			if mine:
				if l.t == 0:
					world.emit("cloth_tears", l.x, l.top)
				l.t += 1
				world.player.y = minf(world.player.y + TORN, l.bottom)
				l.torn = maxf(l.torn, world.player.y - 44.0)
			elif l.t > 0:
				l.t = -HEAL
			elif l.t < 0:
				l.t += 1
				if l.t == 0:
					l.torn = l.top
		if not l.get("dry", false):
			continue
		if l.t < 0:
			l.t += 1
		elif world.player.state == "climb" and is_same(world.player.ladder, l):
			l.t += 1
			if l.t == TEAR - 45:
				world.emit("vine_creaks", l.x, world.player.y - 40.0)
			if l.t >= TEAR:
				l.t = -HEAL
				world.emit("vine_tears", l.x, world.player.y - 40.0, l.w)
				world.player.let_go()
		elif l.t > 0 and now % 2 == 0:
			l.t -= 1
	for b: Dictionary in tides:
		var r: Dictionary = b.rise
		var at: int = now % (r.wait * 2 + r.up + r.down)
		if at == r.wait - 60:
			world.emit("water_wakes", b.x + b.w * 0.5, b.y)
		if at < r.wait: b.y = r.low
		elif at < r.wait + r.up: b.y = lerpf(r.low, r.high, (at - r.wait) / float(r.up))
		elif at < r.wait * 2 + r.up: b.y = r.high
		else: b.y = lerpf(r.high, r.low, (at - r.wait * 2 - r.up) / float(r.down))
	for f: Dictionary in flues:
		var at := draught(f, now)
		if at == 0:
			world.emit("flue_glows", f.x + f.w * 0.5, world.player.y)
		elif at == GLOW:
			world.emit("flue_burns", f.x + f.w * 0.5, world.player.y)

## Somebody stands on it.
func press(world, m: Dictionary) -> void:
	if m.kind == "cap" and world.player.ride == m and world.player.state != "dead": # it throws him up, and nobody breaks a leg on it
		var p = world.player
		p.tumble = 0.0
		p.vy = -THROW * m.get("strong", 1.0)
		p.grounded = false
		p.coyote = 0
		p.ride = null
		p.flung = 40
		m.t = 0
		if p.state in ["roll", "attack", "guard", "drink"]:
			p.set_state("move")
		world.emit("cap", m.x + m.w * 0.5, m.y)
	if m.kind == "loose" and m.t < 0:
		m.t = 0
		world.emit("cracks", m.x + m.w * 0.5, m.y)

## What a fall takes, as a part of the whole health.
static func hurt_of(deep: float) -> float:
	return 0.0 if deep <= FREE else (1.0 if deep >= DEADLY else 0.08 + 0.72 * pow((deep - FREE) / (DEADLY - FREE), 1.3))

func over_pit(x: float) -> bool:
	return pits.any(func(p): return x > p.x and x < p.x + p.w)

func in_pit(x: float, y: float) -> bool:
	return pits.any(func(p): return x > p.x and x < p.x + p.w and y > p.y)

func marks() -> Array:
	var a := []
	for m: Dictionary in movers:
		a.append_array([m.x, m.y, m.solid, m.t])
	for l: Dictionary in ladders:
		if l.get("dry", false) or l.has("cloth"):
			a.append(l.t)
	for f: Dictionary in fonts:
		a.append(f.used)
	for b: Dictionary in tides:
		a.append(b.y)
	return a
