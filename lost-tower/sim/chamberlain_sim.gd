extends "res://sim/cook_sim.gd"
## The Chamberlain still lights the candles for guests who died. He throws their flames, wakes the mirrors for you, and when
## you come near he goes in by one mirror and out by another. Break them, and he has nowhere to go.

const FLARE := 32
const FADE := 24
var cast_wait := 40
var fade_wait := 0
var call_wait := 160
var gate = null

func _body(big: bool) -> void:
	species = "chamberlain"
	spine = true
	w = 26.0 if big else 17.0
	h = 88.0 if big else 59.0
	max_hp = 300.0 if big else 122.0
	dmg = 34.0
	speed = 72.0 if big else 62.0
	tough = 13.0
	sight = 320.0
	call_sound = "whisper"
	var k := 1.4 if big else 1.0
	attacks = {
		"swing": {"wind": 26, "hit": 6, "reach": 56.0 * k, "rest": 36, "push": 130.0, "next": ["again", 40]},
		"again": {"wind": 18, "hit": 6, "reach": 56.0 * k, "dmg": 0.85, "rest": 42, "push": 130.0},
	}

func _always(_world, _p) -> void:
	cast_wait = maxi(0, cast_wait - 1)
	fade_wait = maxi(0, fade_wait - 1)
	call_wait = maxi(0, call_wait - 1)

## The best mirror to leave by: far from the hero, but not lost.
func _way_out(world, p):
	var best = null
	for m: Dictionary in world.glass.standing():
		var far := absf(m.x - p.x)
		if far > 110.0 and far < 420.0 and m.stir < 0 and (best == null or far < absf(best.x - p.x)):
			best = m
	return best

func _hunt(world, p, dx: float, near: float) -> void:
	face(dx)
	if near < 72.0 and fade_wait == 0 and grounded:
		gate = _way_out(world, p)
		if gate != null:
			fade_wait = 330
			set_state("fade")
			world.emit("fades", x, y - h * 0.5)
			return
	if near < 50.0 * (1.4 if role == "elite" else 1.0) and level_with(p):
		start(world, "swing")
	elif cast_wait == 0 and grounded and near < 330.0 and absf(p.y - y) < 130.0 and world.knife_wait == 0:
		world.knife_wait = 50
		set_state("cast")
		world.emit("whisper", x, y - h)
	elif call_wait == 0 and near < 320.0 and grounded and _near_mirror(world, p) != null:
		call_wait = 900
		set_state("beckon")
		world.emit("whisper", x, y - h)
	else:
		follow(p, dx, near, 180.0, speed)
		if near < 130.0 and grounded and not blocked:
			vx = -facing * speed

func _near_mirror(world, p):
	if world.enemies.filter(func(e): return e.species == "reflection" and e.alive()).size() >= 2:
		return null
	for m: Dictionary in world.glass.standing():
		if absf(m.x - p.x) < 230.0 and m.stir < 0:
			return m
	return null

func tip() -> Vector2:
	return Vector2(x + facing * h * 0.22, y - h * 1.18)

func _special(world, p, dx: float, _near: float) -> void:
	vx = 0.0
	match state:
		"cast":
			var n := 3 if role != "elite" else 3 + mini(2, power - 2)
			if t < FLARE:
				face(dx)
			if t >= FLARE and (t - FLARE) % 11 == 0 and (t - FLARE) / 11 < n:
				var from := tip()
				var way := (Vector2(p.x, p.y - 24.0) - from).normalized() * 255.0
				world.shoot("flare", from.x, from.y, way.x, way.y, dmg, 0.0, 110)
				world.shots[-1].hot = role == "elite" and power >= 4
				world.emit("flare", from.x, from.y)
			if t >= FLARE + n * 11 + 26:
				cast_wait = world.rng.randi_range(110, 190)
				set_state("chase")
		"beckon":
			if t == 30:
				var m = _near_mirror(world, p)
				if m != null:
					world.glass.stir(world, m)
			if t >= 58:
				set_state("chase")
		"fade":
			if t >= FADE:
				if gate == null or gate.broken:
					open_ticks = 100
					open(world)
					return
				x = gate.x
				y = gate.y
				face(p.x - x)
				set_state("emerge")
				world.emit("fades", x, y - h * 0.5)
		"emerge":
			if t >= FADE:
				cast_wait = mini(cast_wait, 20)
				set_state("chase")

func immune() -> bool:
	return super() or state == "fade" and t > 12 or state == "emerge" and t < 10

func steady() -> bool:
	return super() or state == "fade"

func danger_in(p) -> int:
	if state == "cast" and t <= FLARE:
		return FLARE - t + int(absf(p.x - x) / 4.3)
	return super(p)

func call_help(world) -> void:
	help(world, "porcelain", [-1, 1])
