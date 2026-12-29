extends "res://sim/cook_sim.gd"
## A prisoner of the forge with a ball on his chain. He throws it far (red) and drags it home, so it passes you twice.
## Near him it is only heavy.

const OUT := 380.0
var ball := {}        # x, y, vx, back, done: while it is on its way
var throw_wait := 40

func _body(big: bool) -> void:
	species = "thrall"
	spine = true
	w = 30.0 if big else 20.0
	h = 86.0 if big else 57.0
	max_hp = 480.0 if big else 238.0
	dmg = 94.0
	speed = 66.0 if big else 56.0
	tough = 15.0
	sight = 300.0
	call_sound = "drags"
	var k := 1.4 if big else 1.0
	attacks = {
		"round": {"wind": 30, "hit": 9, "reach": 66.0 * k, "tall": 44.0 * k, "low": 8.0, "both": true, "rest": 44, "push": 20.0, "next": ["round", 45 if big else 25]},
		"butt": {"wind": 19, "hit": 5, "reach": 36.0 * k, "tall": 54.0 * k, "low": 14.0, "dmg": 0.7, "rest": 34, "push": 180.0},
	}

func _always(world, p) -> void:
	throw_wait = maxi(0, throw_wait - 1)
	if ball.is_empty():
		return
	if not alive() or state in ["hurt", "open", "held", "drop"]: # it only rolls home
		ball = {}
		return
	var b := ball
	b.x += b.vx * Rules.DT
	b.y = y
	b.t += 1
	if not b.back:
		b.vx = move_toward(b.vx, 0.0, 5.2)
		if absf(b.vx) < 60.0:
			b.back = true
			b.done = false
			world.emit("chain_pulls", b.x, y - 6.0)
	else:
		b.vx = move_toward(b.vx, signf(x - b.x) * 330.0, 13.0)
	if not b.done and absf(b.vx) > 90.0 and Rect2(b.x - 11.0, y - 22.0, 22.0, 22.0).intersects(p.rect()):
		b.done = p.take_hit(world, dmg * (1.15 if not b.back else 0.75), 1 if b.vx > 0.0 else -1, null, "heavy")
	if b.back and absf(b.x - x) < 26.0:
		ball = {}

func _hunt(world, p, dx: float, near: float) -> void:
	var many: int = world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state in ["windup", "strike", "throw"]).size()
	follow(p, dx, near, 40.0 if near < 90.0 and many < 2 else 128.0, speed)
	if not level_with(p) or many >= 2:
		return
	if near < 34.0 and world.rng.randi_range(0, 1) == 0:
		start(world, "butt")
	elif near < blow("round").reach - 8.0:
		start(world, "round")
	elif throw_wait == 0 and near > 76.0 and near < 210.0:
		throw_wait = 210 if role != "elite" else 150
		set_state("throw")
		world.emit("drags", x, y)

const WHIRLS := 40

func _special(world, _p, dx: float, _near: float) -> void:
	vx = 0.0
	if t < 28:
		face(dx)
	if t == WHIRLS:
		ball = {"x": x + facing * 20.0, "y": y, "vx": facing * OUT * (1.15 if role == "elite" else 1.0), "back": false, "done": false, "t": 0}
		world.emit("ball_flies", x + facing * 20.0, y - 20.0)
	if t > WHIRLS + 10 and ball.is_empty() or t > WHIRLS + 200:
		cooldown = 16
		rest = 26
		set_state("recover")

func danger_in(p) -> int:
	if state == "throw" and t <= WHIRLS:
		return WHIRLS - t + int(maxf(0.0, absf(p.x - x) - 40.0) / (OUT * 0.9 * Rules.DT))
	return super(p)

func steady() -> bool:
	return state == "throw" or super()

func marks() -> Array:
	return [ball.get("x", 0.0)]
