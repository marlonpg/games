extends RefCounted
## The Plague Gardens of floors 51 to 60: puffballs that burst, dust that rots and burns, hedges of thorns, beds that the
## Gardener sows, and roots that come out of the earth.

const Rules := preload("res://sim/rules.gd")
const Terrain := preload("res://sim/terrain.gd")
const NEAR := 32.0      # quick feet wake a puffball from here
const QUIET := 76.0     # slower feet do not
const SWELL := 38       # so long it warns
const REGROW := 900
const REACH := 56.0     # of the dust
const HANG := 250       # how long it stays
const FILL := 1.15      # rot for each tick in the dust
const DRY := 0.14       # and what goes away outside of it
const SICK := 480
const TOLL := 0.24      # of all his health, while he is sick
const BLAST := 34.0
const HEDGE := 24.0     # how wide a hedge is
const PRICK := 24.0
const BLOOM := 200      # a bed needs so long
const WARN := 40        # the earth cracks before a root comes
const OUT := 22

var pods := []     # x, y, swell (-1: quiet), wait, once (it does not grow again)
var clouds := []   # x, y, r, left, age
var hedges := []   # x (middle), y, tall, hp, left (-1: always), still, age
var beds := []     # x, y, kind, t, still
var roots := []    # x, y, t, dmg, done
var prick_wait := 0

func setup(level: Dictionary) -> void:
	for q: Array in level.get("pods", []):
		plant(float(q[0]), float(q[1]) if q.size() > 1 else Rules.GROUND, false)
	for q: Array in level.get("hedges", []):
		hedge(float(q[0]), float(q[1]), float(q[2]) if q.size() > 2 else Rules.GROUND, -1)

func empty() -> bool:
	return pods.is_empty() and clouds.is_empty() and hedges.is_empty() and beds.is_empty() and roots.is_empty()

func plant(x: float, y: float, once := true) -> void:
	if not pods.any(func(q): return absf(q.x - x) < 14.0 and absf(q.y - y) < 10.0):
		pods.append({"x": x, "y": y, "swell": -1, "wait": 0, "once": once, "age": 0 if once else 99})

func hedge(x: float, tall: float, y: float, left: int) -> void:
	hedges.append({"x": x, "y": y, "tall": tall, "hp": 3, "left": left, "still": 0, "age": 0 if left >= 0 else 99})

func sow(x: float, y: float, kind: String) -> void:
	beds.append({"x": x, "y": y, "kind": kind, "t": 0, "still": 0})

## A root that comes out of the earth after "wait" and the warning.
func root(x: float, y: float, dmg: float, wait := 0) -> void:
	roots.append({"x": x, "y": y, "t": -wait, "dmg": dmg, "done": false})

func puff(world, x: float, y: float, r := REACH, left := HANG) -> void:
	clouds.append({"x": x, "y": y, "r": r, "left": left, "age": 0})
	world.emit("puff", x, y - 14.0, r)

static func in_cloud(c: Dictionary, x: float, y: float) -> bool: # flat: it lies on the ground
	return Vector2(x - c.x, (y - c.y) * 1.25).length() < c.r * minf(1.0, 0.45 + c.age / 30.0)

func dusty(x: float, y: float) -> bool:
	return clouds.any(func(c): return in_cloud(c, x, y))

## Fire: the dust explodes.
func spark(world, x: float, y: float, r := 12.0) -> void:
	for c: Dictionary in clouds:
		if c.left > 0 and Vector2(x - c.x, (y - c.y) * 1.25).length() < c.r + r:
			c.left = 0
			world.emit("dust_burns", c.x, c.y - 20.0, c.r)
			var wide: float = c.r + 14.0
			var box := Rect2(c.x - wide, c.y - wide, wide * 2.0, wide + 8.0)
			for e in world.enemies.duplicate():
				if e.alive() and e.state != "drop" and box.intersects(e.rect()):
					if e.has_method("ignite"):
						e.ignite(world)
					e.burn(world, e.max_hp * (0.3 if e.role in ["normal", "minion"] else 0.05))
			if box.intersects(world.player.rect()):
				world.player.take_hit(world, BLAST * world.pain, 1 if world.player.x > c.x else -1, null, "heavy")
			for p: Dictionary in pods: # and the next ones go with it
				if p.wait == 0 and p.swell < 0 and absf(p.x - c.x) < wide and absf(p.y - c.y) < 40.0:
					p.swell = SWELL - 10

func strike(world, box: Rect2, heavy := false) -> void:
	for p: Dictionary in pods:
		if p.wait == 0 and p.swell < SWELL - 14 and box.intersects(Rect2(p.x - 9.0, p.y - 18.0, 18.0, 18.0)):
			p.swell = SWELL - 14
			world.emit("swells", p.x, p.y - 10.0)
	for q: Dictionary in hedges:
		if q.still == 0 and box.intersects(Rect2(q.x - HEDGE * 0.5, q.y - q.tall, HEDGE, q.tall)):
			q.still = 10
			q.hp -= 2 if heavy else 1
			world.emit("hedge_cut" if q.hp > 0 else "hedge_falls", q.x, q.y - q.tall * 0.5)
	for b: Dictionary in beds:
		if b.still == 0 and b.t > 20 and box.intersects(Rect2(b.x - 22.0, b.y - 22.0, 44.0, 22.0)):
			b.t = BLOOM + 1
			world.emit("bed_dies", b.x, b.y - 10.0)

func _pods(world) -> void:
	var p = world.player
	for q: Dictionary in pods:
		q.age += 1
		if q.wait > 0:
			q.wait -= 1
			continue
		if q.swell >= 0:
			q.swell += 1
			if q.swell >= SWELL:
				q.swell = -1
				q.wait = REGROW
				if q.once:
					q.wait = -1
				puff(world, q.x, q.y)
		elif q.age > 30 and absf(p.x - q.x) < NEAR and p.y > q.y - 44.0 and p.y < q.y + 6.0 and p.state != "dead" and (absf(p.vx) > QUIET or p.landed < 3 and p.grounded):
			q.swell = 0
			world.emit("swells", q.x, q.y - 10.0)
	pods = pods.filter(func(q): return q.wait >= 0)

func _clouds(world) -> void:
	for c: Dictionary in clouds:
		c.age += 1
		c.left -= 1
		if c.left > 0 and c.age % 6 == 0:
			for d: float in [-0.7, 0.0, 0.7]:
				if c.left > 0 and world.heat.fire_at(world, c.x + c.r * d, c.y):
					spark(world, c.x, c.y)
	clouds = clouds.filter(func(c): return c.left > 0)
	var p = world.player
	if p.state != "dead" and p.barrier == 0 and dusty(p.x, p.y - 12.0):
		p.spoil(world, FILL)
	elif world.ticks % 2 == 0:
		p.rot = maxf(0.0, p.rot - DRY * 2.0)

func _hedges(world) -> void:
	prick_wait = maxi(0, prick_wait - 1)
	var p = world.player
	for q: Dictionary in hedges:
		q.age += 1
		q.still = maxi(0, q.still - 1)
		if q.left > 0:
			q.left -= 1
		if q.hp <= 0:
			q.left = 0
		if q.age < 24 or prick_wait > 0 or p.state in ["dead", "crit", "climb"] or p.safe > 0:
			continue
		if Rect2(q.x - HEDGE * 0.5, q.y - q.tall, HEDGE, q.tall).grow(-3.0).intersects(p.rect()):
			prick_wait = 40
			var way := 1 if p.x > q.x else -1
			if p.state == "roll": # he goes through, and pays
				way = p.facing
			p.cut(world, PRICK)
			world.emit("pricked", p.x, p.y - 16.0)
			if p.state != "roll":
				p.vx = way * 180.0
				p.vy = -90.0
	hedges = hedges.filter(func(q): return q.left != 0)

func _beds(world) -> void:
	for b: Dictionary in beds:
		b.t += 1
		if b.t != BLOOM:
			continue
		world.emit("blooms", b.x, b.y - 8.0)
		match b.kind:
			"thorns":
				hedge(b.x, 40.0, b.y, 1100)
			"pods":
				for d: float in [-30.0, 0.0, 30.0]:
					plant(b.x + d, b.y)
			"grafts":
				for d: float in [-16.0, 16.0]:
					world.spawn("graft", b.x + d, b.y, "rise", "minion")
	beds = beds.filter(func(b): return b.t < BLOOM)

func _roots(world) -> void:
	for r: Dictionary in roots:
		r.t += 1
		if r.t == 0 and not Terrain.floor_below(world.level, r.x, r.y, 8.0): # nothing grows in the air
			r.t = 999
			continue
		if r.t == 0:
			world.emit("root_cracks", r.x, r.y)
		elif r.t == WARN:
			world.emit("root_out", r.x, r.y - 20.0)
		if r.t >= WARN and r.t < WARN + 9 and not r.done and Rect2(r.x - 15.0, r.y - 46.0, 30.0, 46.0).intersects(world.player.rect()):
			r.done = world.player.take_hit(world, r.dmg, 1 if world.player.x > r.x else -1, null, "wave")
	roots = roots.filter(func(r): return r.t < WARN + OUT)

func tick(world) -> void:
	if empty() and world.player.rot == 0.0 and world.player.sick == 0:
		return
	_pods(world)
	_clouds(world)
	_hedges(world)
	_beds(world)
	_roots(world)
	for s: Dictionary in world.spells: # magic wakes them from afar
		if s.kind in ["bolt", "orb"]:
			strike(world, Rect2(s.x - 5.0, s.y - 5.0, 10.0, 10.0), s.kind == "orb")

func marks() -> Array: # what a server compares
	var a := [clouds.size(), hedges.size(), beds.size(), roots.size()]
	for q: Dictionary in pods:
		a.append_array([q.swell, q.wait])
	return a
