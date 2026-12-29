extends RefCounted
## The mirrors of floors 41 to 50. Pass in front of one, and what you see in it steps out. A heavy blow or two light ones
## break it, for ever, but then its splinters lie on the floor and cut whoever runs over them.

const Rules := preload("res://sim/rules.gd")
const TALL := 92.0
const STIR := 66       # so long the glass moves before somebody steps out
const REST := 1150     # and then it is quiet
const CUT := 17.0
const SLOW := 60.0     # slower feet than this find a place between the splinters
const MEMORY := 600

var mirrors := []      # x, y, crack, broken, stir (-1: quiet), wait, id
var shards := []       # x, w, y, left (-1: for ever)
var deeds := []        # what the hero did: [tick, "slash", "heavy", "roll", "guard"]
var watched := false   # no glass, no memory
var cut_wait := 0
var was := "move"
var was_t := 0

func setup(level: Dictionary) -> void:
	for m: Array in level.get("mirrors", []):
		mirrors.append({"x": float(m[0]), "y": float(m[1]) if m.size() > 1 else Rules.GROUND, "crack": 0, "broken": false, "stir": -1, "wait": 0, "id": mirrors.size(), "still": 0})
	for s: Array in level.get("shards", []):
		shards.append({"x": float(s[0]), "w": float(s[1]), "y": float(s[2]) if s.size() > 2 else Rules.GROUND, "left": -1})
	watched = level.get("id", 0) > 40 or not mirrors.is_empty()

func scatter(x: float, wide: float, y: float, left: int) -> void:
	shards.append({"x": x - wide * 0.5, "w": wide, "y": y, "left": left})
	if shards.size() > 24:
		for s: Dictionary in shards:
			if s.left >= 0:
				shards.erase(s)
				break

func standing() -> Array:
	return mirrors.filter(func(m): return not m.broken)

func sharp(x: float, y: float) -> bool:
	return shards.any(func(s): return x > s.x and x < s.x + s.w and absf(s.y - y) < 5.0)

## How often he did it in the last ten seconds.
func habit(world, name: String) -> int:
	return deeds.filter(func(d): return d[1] == name and d[0] > world.ticks - MEMORY).size()

static func box(m: Dictionary) -> Rect2:
	return Rect2(m.x - 17.0, m.y - TALL, 34.0, TALL)

func strike(world, where: Rect2, heavy: bool) -> void:
	for m: Dictionary in mirrors:
		if not m.broken and m.still == 0 and where.intersects(box(m)):
			m.still = 9
			m.crack += 2 if heavy else 1
			if m.crack >= 2:
				smash(world, m)
			else:
				world.emit("mirror_cracks", m.x, m.y - 50.0)

func smash(world, m: Dictionary) -> void:
	m.broken = true
	m.stir = -1
	scatter(m.x, 84.0, m.y, 780)
	world.emit("mirror_breaks", m.x, m.y - 50.0)

func mend(world) -> void:
	for m: Dictionary in mirrors:
		if m.broken:
			world.emit("mirror_mends", m.x, m.y - 50.0)
		m.broken = false
		m.crack = 0
		m.wait = 0

func stir(world, m: Dictionary) -> void:
	if m.broken or m.stir >= 0:
		return
	m.stir = STIR
	m.wait = REST
	world.emit("mirror_stirs", m.x, m.y - 50.0)

func _remember(world) -> void:
	var p = world.player
	if p.state != was or p.t < was_t:
		var name := ""
		match p.state:
			"attack": name = "heavy" if p.act.heavy else "slash"
			"skill": name = "heavy"
			"roll": name = "roll"
			"guard": name = "guard"
		if name != "":
			deeds.append([world.ticks, name])
			if deeds.size() > 60:
				deeds.pop_front()
	was = p.state
	was_t = p.t

func tick(world) -> void:
	cut_wait = maxi(0, cut_wait - 1)
	if watched:
		_remember(world)
	var p = world.player
	for m: Dictionary in mirrors:
		m.still = maxi(0, m.still - 1)
		m.wait = maxi(0, m.wait - 1)
		if m.broken:
			continue
		for s: Dictionary in world.spells: # magic breaks glass too
			if s.kind in ["bolt", "orb"] and m.still == 0 and box(m).has_point(Vector2(s.x, s.y)):
				strike(world, Rect2(s.x - 2.0, s.y - 2.0, 4.0, 4.0), s.kind == "orb")
		if m.broken:
			continue
		if m.stir > 0:
			m.stir -= 1
			if m.stir == 0:
				m.stir = -1
				var e = world.spawn("reflection", m.x, m.y, "born", "minion")
				e.facing = 1 if p.x > m.x else -1
				world.emit("steps_out", m.x, m.y - 40.0)
		elif m.wait == 0 and world.level.get("alive", true) and absf(p.x - m.x) < 44.0 and absf(p.y - m.y) < 40.0 and p.state != "dead":
			var copies := 0
			var others := 0
			for e in world.enemies:
				if e.alive():
					if e.species == "reflection": copies += 1
					else: others += 1
			copies += mirrors.filter(func(q): return q.stir > 0).size()
			if copies < 2 and others > 0:
				stir(world, m)
	for s: Dictionary in shards:
		if s.left > 0:
			s.left -= 1
	shards = shards.filter(func(s): return s.left != 0)
	if cut_wait == 0 and not shards.is_empty() and p.grounded and p.safe == 0 and not p.state in ["roll", "dead", "crit"] and (absf(p.vx) > SLOW or p.landed == 1) and sharp(p.x, p.y):
		cut_wait = 34
		p.cut(world, CUT)

func marks() -> Array: # what a server compares
	var a := [shards.size(), deeds.size()]
	for m: Dictionary in mirrors:
		a.append_array([m.crack, m.stir, m.wait])
	return a
