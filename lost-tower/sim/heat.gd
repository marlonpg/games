extends RefCounted
## Grease, fire, ovens and the meat rail of the Bone Kitchens. Everything is counted in ticks, so a server gets the same.

const Rules := preload("res://sim/rules.gd")
const BURN := 9.45       # for one bite of the fire
const BEAT := 20         # ticks between two bites
const LONG := 210        # so long burns one place
const SPREAD := 3.5      # how fast fire runs along grease, in pixels a tick
const DRY := 900         # burnt grease of the level comes back after this
const GLOW := 50         # the warning of an oven
const TONGUE := 70       # then its fire
const TALL := 48.0
const MEAT := 20.0       # damage of a carcass
const HALT := 150

var grease := []   # x, w, y, left (-1: always there), lit (-1: not), at, dry
var fires := []    # x, w, y, left
var ovens := []    # x, w, period, offset
var rails := []    # from, to, gap, speed, y (the lower end of the meat), t
var oven_on := true
var flues := false
var stop := 0      # ticks the rails stand still
var bumped := {}   # who was just hit by a carcass

func setup(level: Dictionary) -> void:
	for g: Array in level.get("grease", []):
		grease.append({"x": float(g[0]), "w": float(g[1]), "y": float(g[2]) if g.size() > 2 else Rules.GROUND, "left": -1, "lit": -1, "at": 0.0, "dry": 0})
	for o: Array in level.get("ovens", []):
		ovens.append({"x": float(o[0]), "w": float(o[1]), "period": int(o[2]), "offset": int(o[3]), "y": float(o[4]) if o.size() > 4 else Rules.GROUND})
	flues = not level.get("flues", []).is_empty()
	for r: Array in level.get("rails", []):
		rails.append({"from": float(r[0]), "to": float(r[1]), "gap": float(r[2]), "speed": float(r[3]), "y": Rules.GROUND - 10.0, "t": 0.0})
	oven_on = level.get("oven_on", true)

func empty() -> bool:
	return grease.is_empty() and fires.is_empty() and ovens.is_empty() and rails.is_empty() and not flues

## The piece of floor at this place, cut to the stone it lies on.
func _piece(level: Dictionary, x: float, w: float, y: float) -> Array:
	for s: Rect2 in level.solids + level.planks:
		if x >= s.position.x and x <= s.end.x and absf(s.position.y - y) < 4.0:
			var a := maxf(s.position.x, x - w * 0.5)
			return [a, minf(s.end.x, x + w * 0.5) - a, s.position.y]
	return []

func add_grease(level: Dictionary, x: float, w: float, y: float, left: int) -> void:
	var p := _piece(level, x, w, y)
	if p.is_empty():
		return
	for g: Dictionary in grease: # already greasy here
		if g.y == p[2] and g.lit < 0 and g.dry == 0 and g.x <= p[0] + 8.0 and g.x + g.w >= p[0] + p[1] - 8.0:
			g.left = maxi(g.left, left) if g.left >= 0 else -1
			return
	grease.append({"x": p[0], "w": p[1], "y": p[2], "left": left, "lit": -1, "at": 0.0, "dry": 0})
	var short := grease.filter(func(g): return g.left >= 0)
	if short.size() > 24:
		grease.erase(short[0])

func add_fire(level: Dictionary, x: float, w: float, y: float, left: int) -> void:
	var p := _piece(level, x, w, y)
	if not p.is_empty():
		fires.append({"x": p[0], "w": p[1], "y": p[2], "left": left})

func light(world, x: float, y: float) -> void:
	for g: Dictionary in grease:
		if g.lit < 0 and g.dry == 0 and x >= g.x - 4.0 and x <= g.x + g.w + 4.0 and absf(y - g.y) < 14.0:
			g.lit = 0
			g.at = clampf(x, g.x, g.x + g.w)
			world.emit("lit", g.at, g.y)

## The burning part of a patch as [from, to].
func burning(g: Dictionary) -> Vector2:
	return Vector2(maxf(g.x, g.at - g.lit * SPREAD), minf(g.x + g.w, g.at + g.lit * SPREAD))

## -1: rests. 0 to GLOW: warning. Up to GLOW + TONGUE: fire.
func breath(world, o: Dictionary) -> int:
	if not oven_on:
		return -1
	var at: int = (world.ticks + o.offset) % o.period
	return at if at < GLOW + TONGUE else -1

func fire_at(world, x: float, y: float) -> bool:
	if world.terrain.flame_at(x, y, world.ticks) or world.forge.molten_at(x, y, world.ticks):
		return true
	for f: Dictionary in fires:
		if x > f.x and x < f.x + f.w and y > f.y - 14.0 and y < f.y + 4.0:
			return true
	for g: Dictionary in grease:
		if g.lit > 0 and y > g.y - 14.0 and y < g.y + 4.0:
			var b := burning(g)
			if x > b.x and x < b.y:
				return true
	for o: Dictionary in ovens:
		if x > o.x and x < o.x + o.w and y > o.y - TALL and y < o.y + 4.0 and breath(world, o) >= GLOW:
			return true
	return false

func slippery(x: float, y: float) -> bool:
	return grease.any(func(g): return g.lit < 0 and g.dry == 0 and x > g.x and x < g.x + g.w and absf(y - g.y) < 3.0)

## The x of every carcass of a rail. They move to the left.
func meat(r: Dictionary) -> Array:
	var long: float = r.to - r.from
	var n := int(long / r.gap)
	var list := []
	for i in n:
		list.append(r.to - fposmod(r.t * r.speed / 60.0 + i * long / n, long))
	return list

func meat_box(r: Dictionary, x: float) -> Rect2:
	return Rect2(x - 12.0, r.y - 56.0, 24.0, 56.0)

## The hero hit the meat: everything stands still for a moment.
func strike(world, box: Rect2) -> void:
	for r: Dictionary in rails:
		for x: float in meat(r):
			if stop < HALT - 20 and box.intersects(meat_box(r, x)):
				stop = HALT
				world.emit("meat", x, r.y - 30.0)

func tick(world) -> void:
	if empty():
		return
	for g: Dictionary in grease:
		if g.left > 0:
			g.left -= 1
		if g.dry > 0:
			g.dry -= 1
		elif g.lit >= 0:
			g.lit += 1
			var b := burning(g)
			for o: Dictionary in grease: # it runs on into the next patch
				if o.lit < 0 and o.dry == 0 and o.y == g.y and o.x < b.y + 6.0 and o.x + o.w > b.x - 6.0:
					o.lit = 0
					o.at = clampf(b.x if o.x < b.x else b.y, o.x, o.x + o.w)
			if g.lit > LONG + g.w / SPREAD:
				g.lit = -1
				if g.left < 0:
					g.dry = DRY
				else:
					g.left = 0
	grease = grease.filter(func(g): return g.left != 0 or g.lit >= 0)
	for f: Dictionary in fires:
		f.left -= 1
		if f.left % 10 == 0:
			for g: Dictionary in grease:
				if g.lit < 0 and g.dry == 0 and g.y == f.y and g.x < f.x + f.w and g.x + g.w > f.x:
					light(world, clampf(f.x + f.w * 0.5, g.x, g.x + g.w), g.y)
	fires = fires.filter(func(f): return f.left > 0)
	for o: Dictionary in ovens:
		var at := breath(world, o)
		if at == 0:
			world.emit("glow_red", o.x + o.w * 0.5, o.y - 20.0)
		elif at == GLOW:
			world.emit("tongue", o.x + o.w * 0.5, o.y - 20.0)
			light(world, o.x + 4.0, o.y)
			light(world, o.x + o.w - 4.0, o.y)
	_burn(world)
	_rails(world)

func _burn(world) -> void:
	var p = world.player
	p.scorch = maxi(0, p.scorch - 1)
	if p.scorch == 0 and p.burns() and fire_at(world, p.x, p.y):
		p.scorch = BEAT
		p.burn(world, BURN * world.heat_pain)
	for e in world.enemies:
		e.scorch = maxi(0, e.scorch - 1)
		if e.scorch == 0 and e.alive() and e.state != "drop" and fire_at(world, e.x, e.y):
			e.scorch = BEAT
			if e.has_method("ignite"):
				e.ignite(world)
			if not e.fireproof:
				e.burn(world, e.max_hp * (0.012 if e.role == "elite" else 0.055))

func _rails(world) -> void:
	stop = maxi(0, stop - 1)
	for k in bumped.keys():
		bumped[k] -= 1
		if bumped[k] <= 0:
			bumped.erase(k)
	for r: Dictionary in rails:
		if stop > 0:
			continue
		r.t += 1.0
		var p = world.player
		for x: float in meat(r):
			var box := meat_box(r, x)
			if not bumped.has(0) and box.intersects(p.rect()) and p.take_hit(world, MEAT * world.pain, -1, null, "heavy"):
				bumped[0] = 46
				world.emit("meat", x, r.y - 30.0)
			for e in world.enemies:
				if e.alive() and e.role in ["normal", "minion"] and e.state in ["chase", "windup", "strike", "recover", "flee", "hook", "open"] and not bumped.has(e.id) and box.intersects(e.rect()):
					bumped[e.id] = 60
					e.take_hit(world, roundf(e.max_hp * 0.12), -1, 60.0, true)
					world.emit("meat", x, r.y - 30.0)

func marks() -> Array: # what a server compares
	var a := [stop, grease.size(), fires.size()]
	for g: Dictionary in grease:
		a.append_array([g.x, g.lit, g.dry, g.left])
	for r: Dictionary in rails:
		a.append(r.t)
	return a
