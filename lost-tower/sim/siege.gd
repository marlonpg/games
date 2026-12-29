extends RefCounted
## The war that nobody stopped, floors 31 to 40: volleys of bolts from the dark above, and kegs of black powder.
## Everything is counted in ticks, so a server gets the same.

const Rules := preload("res://sim/rules.gd")
const WARN := 78        # the horn, and the marks on the floor
const RAIN := 40        # so long they fall
const BEAT := 13
const BOLT := 52.0      # damage of one that finds you
const FUSE := 56
const BLAST := 84.0     # how far a keg reaches
const BOOM := 64.0      # what it does to the hero
const SHATTER := 240.0  # and to everybody else

var volleys := []       # x, w, period, offset
var orders := []        # volleys of the Captain: x, w, t
var kegs := []          # x, y, vx, vy, fuse (-1: nobody lit it), id
var coming := []        # new kegs on their way: where, ticks
var volley_on := true
var next := 1

func setup(level: Dictionary) -> void:
	for v: Array in level.get("volleys", []):
		volleys.append({"x": float(v[0]), "w": float(v[1]), "period": int(v[2]), "offset": int(v[3])})
	for k: Array in level.get("kegs", []):
		add_keg(float(k[0]), float(k[1]) if k.size() > 1 else Rules.GROUND)
		if k.size() > 2: # it comes back after so many ticks
			kegs[-1].merge({"home": float(k[0]), "back": int(k[2])})

func empty() -> bool:
	return volleys.is_empty() and orders.is_empty() and kegs.is_empty() and coming.is_empty()

func add_keg(x: float, y: float, fuse := -1, vx := 0.0, vy := 0.0) -> Dictionary:
	kegs.append({"x": x, "y": y, "vx": vx, "vy": vy, "fuse": fuse, "id": next})
	next += 1
	return kegs[-1]

## An order of the Captain: it falls once.
func order(x: float, w: float, wait := 0) -> void:
	orders.append({"x": x, "w": w, "t": -wait})

## -1: rests. 0 to WARN: warning. Up to WARN + RAIN: they fall.
func at(world, v: Dictionary) -> int:
	if not volley_on:
		return -1
	var n: int = (world.ticks + v.offset) % v.period
	return n if n < WARN + RAIN else -1

## Every place with a warning or bolts now, as [x, w, ticks].
func now(world) -> Array:
	var list := []
	for v: Dictionary in volleys:
		if at(world, v) >= 0:
			list.append([v.x, v.w, at(world, v)])
	for o: Dictionary in orders:
		if o.t >= 0:
			list.append([o.x, o.w, o.t])
	return list

## Where a bolt that falls at this x stops: a ledge, a step or the floor.
static func roof(level: Dictionary, x: float) -> float:
	var y := Rules.GROUND
	for s: Rect2 in level.solids + level.planks:
		if s.position.y > 40.0 and x > s.position.x - 3.0 and x < s.end.x + 3.0:
			y = minf(y, s.position.y)
	return y

## Is there nothing over this head?
static func bare(level: Dictionary, x: float, y: float) -> bool:
	return roof(level, x) >= y - 6.0

func danger(world, x: float, y: float, soon := 26) -> bool:
	for n: Array in now(world):
		if x > n[0] - 6.0 and x < n[0] + n[1] + 6.0 and n[2] > WARN - soon and n[2] < WARN + RAIN and bare(world.level, x, y):
			return true
	return false

func lit(x: float, y: float) -> bool:
	return kegs.any(func(k): return k.fuse >= 0 and absf(k.x - x) < BLAST + 12.0 and absf(k.y - y) < 70.0)

static func box(k: Dictionary) -> Rect2:
	return Rect2(k.x - 11.0, k.y - 26.0, 22.0, 26.0)

func light(world, k: Dictionary, fuse := FUSE) -> void:
	if k.fuse < 0:
		k.fuse = fuse
		world.emit("fuse", k.x, k.y - 26.0)

## A blow lights a keg. One that burns already flies away.
func strike(world, where: Rect2, dir: int) -> void:
	for k: Dictionary in kegs:
		if where.intersects(box(k)) and k.get("still", 0) == 0:
			k.still = 14
			if k.fuse >= 0 or absf(k.vx) > 30.0:
				k.vx = dir * 330.0
				k.vy = -150.0
			else:
				k.vx = dir * 40.0
			light(world, k)
			world.emit("keg_hit", k.x, k.y - 14.0)

## Fire of any kind near a keg.
func spark(world, x: float, y: float, r := 24.0) -> void:
	for k: Dictionary in kegs:
		if k.fuse < 0 and absf(k.x - x) < r and absf(k.y - 12.0 - y) < r:
			light(world, k)

func tick(world) -> void:
	if empty():
		return
	var p = world.player
	p.pierced = maxi(0, p.pierced - 1)
	for o: Dictionary in orders:
		o.t += 1
	for n: Array in now(world):
		if n[2] == 1:
			world.emit("volley", n[0] + n[1] * 0.5, 60.0, n[1])
		elif n[2] == WARN:
			world.emit("volley_falls", n[0] + n[1] * 0.5, 60.0, n[1])
		if n[2] < WARN + 4:
			continue
		if p.pierced == 0 and p.x > n[0] and p.x < n[0] + n[1] and bare(world.level, p.x, p.y):
			if p.take_hit(world, BOLT * world.pain * (1.0 - minf(0.8, p.gear.get("bolt", 0.0) / 100.0)), -p.facing, null, "shot"): # from above: any raised shield helps
				p.pierced = 40
		if n[2] % BEAT == 0:
			for e in world.enemies: # they do not ask who stands there
				if e.alive() and e.role in ["normal", "minion"] and e.x > n[0] and e.x < n[0] + n[1] and not e.state in ["idle", "drop"] and not e.shelter() and bare(world.level, e.x, e.y):
					e.take_hit(world, roundf(e.max_hp * 0.09), e.facing, 5.0)
	orders = orders.filter(func(o): return o.t < WARN + RAIN)
	for k: Dictionary in kegs.duplicate():
		_keg(world, k)
	for c: Array in coming:
		c[1] -= 1
		if c[1] == 0:
			add_keg(c[0], 60.0).merge({"home": c[0], "back": 1500})
	coming = coming.filter(func(c): return c[1] > 0)

func _keg(world, k: Dictionary) -> void:
	k.still = maxi(0, k.get("still", 0) - 1)
	k.vy += 700.0 * Rules.DT
	var x: float = k.x + k.vx * Rules.DT
	var y: float = k.y + k.vy * Rules.DT
	var stands := false
	for s: Rect2 in world.level.solids:
		if x > s.position.x - 9.0 and x < s.end.x + 9.0 and k.y > s.position.y + 4.0 and k.y - 24.0 < s.end.y and s.position.y > 40.0:
			x = k.x # a wall or a step
			k.vx *= -0.3
	for s: Rect2 in world.level.solids + world.level.planks:
		if x > s.position.x - 6.0 and x < s.end.x + 6.0 and k.vy >= 0.0 and k.y <= s.position.y + 1.0 and y >= s.position.y:
			y = s.position.y
			stands = true
	if stands:
		if k.vy > 120.0:
			world.emit("keg_lands", x, y)
		k.vy = 0.0
		k.vx *= 0.93
	k.x = clampf(x, 14.0, world.level.width - 14.0)
	k.y = y
	if k.fuse < 0 and not world.heat.fires.is_empty() and world.heat.fire_at(world, x, y - 2.0):
		light(world, k)
	if k.fuse > 0:
		k.fuse -= 1
	if k.fuse == 0:
		blast(world, k)

func blast(world, k: Dictionary) -> void:
	kegs.erase(k)
	world.emit("boom", k.x, k.y - 12.0)
	var p = world.player
	if Vector2(p.x - k.x, p.y - k.y).length() < BLAST:
		p.take_hit(world, BOOM * world.pain, 1 if p.x > k.x else -1, null, "wave")
	for e in world.enemies.duplicate():
		if e.alive() and absf(e.x - k.x) < BLAST + e.w * 0.5 and absf(e.y - k.y) < 80.0:
			if e.has_method("blasted"):
				e.blasted(world, k)
			else:
				e.take_hit(world, (SHATTER if e.role in ["normal", "minion"] else SHATTER * 0.8) if not e.ghost else roundf(e.max_hp * (0.8 if e.role in ["normal", "minion"] else 0.05)), 1 if e.x > k.x else -1, 40.0, true)
	world.light(k.x, k.y)
	for o: Dictionary in kegs:
		if absf(o.x - k.x) < BLAST and absf(o.y - k.y) < 70.0:
			light(world, o, 14)
	if k.get("back", 0) > 0: # somebody brings a new one
		coming.append([k.home, k.back])

func marks() -> Array: # what a server compares
	var a := [kegs.size(), orders.size()]
	for k: Dictionary in kegs:
		a.append_array([k.x, k.y, k.fuse])
	return a
