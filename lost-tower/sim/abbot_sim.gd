extends "res://sim/enemy_sim.gd"
## The Drowned Abbot, boss of floor 20. A duel about rhythm: he is alone, slow and always visible, and his censer is
## the only strong light. One parry opens him, but then he uses only blows that nobody can parry for a while.
## Lost souls circle him and then fly at the hero, who can strike them back. Phase 2: the water rises, his brothers
## reach out of it, and he sinks and comes up under the hero, unless the great bell sends the water away. Phase 3: it
## rises and falls by itself, and a ghost repeats each of his blows. Then he gets up again with the whole choir in his
## chest: the water stays, he counts to three, and at three it kills everybody who stands in it.

const SLEEP_RANGE := 230.0
const LOW := 8.0
const HIGH := 30.0
## wind: for the phases 1 to 3. kind: "" can be parried, "heavy" cannot. rest: how long you may hit him afterwards.
const ATTACKS := {
	"swing": {"wind": [40, 36, 32], "hit": 8, "reach": 104.0, "dmg": 1.0, "kind": "", "rest": 46},
	"back": {"wind": [24, 24, 24], "hit": 8, "reach": 104.0, "dmg": 0.9, "kind": "", "rest": 46},
	"chain": {"wind": [48, 44, 40], "hit": 4, "reach": 118.0, "dmg": 1.25, "kind": "heavy", "rest": 64},
	"push": {"wind": [26, 26, 26], "hit": 5, "reach": 48.0, "dmg": 0.5, "kind": "heavy", "rest": 40},
	"circle": {"wind": [44, 44, 44], "hit": 8, "reach": 126.0, "dmg": 0.8, "kind": "", "rest": 60},
}
const AGAIN := 28     # the second round of the circle comes so many ticks after the first
const HANDS := 44
const VERSE := 80     # he sings, then three waves, 45 ticks apart
const RING := 84
const SOULS := 48     # so long he calls them
const SINK := 40
const SURGE := 32     # the water boils over him before he comes up
const COUNT := [70, 125, 180] # one, two, three
const ECHO := 46      # the ghost strikes so many ticks after him

var act := "swing"
var phase := 1
var wary := 0         # after a riposte: only red attacks
var hands_wait := 200
var souls_wait := 150
var sink_wait := 200
var echoes := []      # blows a ghost will repeat: x, facing, act, t
var count_wait := 0
var walk_wait := 0
var drained := 0      # ticks the water stays low after the great bell
var verse := false    # he sang it
var turn := 0         # the tide of phase 3
var depth := LOW

func _body(_big: bool) -> void:
	species = "abbot"
	w = 30.0
	h = 100.0
	max_hp = 780.0
	lives = 1
	rebirth = 0.64
	dmg = 42.0
	speed = 42.0
	stagger = 60
	tough = 120.0
	open_ticks = 110
	swim = 1.0 # the water carries him

func title() -> String:
	return "The Abbot, Drowned Twice" if phase == 4 else "The Drowned Abbot"

func start(name: String) -> void:
	act = name
	windup = ATTACKS[name].wind[mini(phase, 3) - 1]
	if phase == 4 and name == "swing" and hash([id, cooldown, souls_wait]) % 3 == 0: # sometimes he holds it back
		windup += 16
	struck = false
	set_state("windup")

func tick(world) -> void:
	clock()
	wary = maxi(0, wary - 1)
	hands_wait = maxi(0, hands_wait - 1)
	souls_wait = maxi(0, souls_wait - 1)
	sink_wait = maxi(0, sink_wait - 1)
	count_wait = maxi(0, count_wait - 1)
	walk_wait = maxi(0, walk_wait - 1)
	_tide(world)
	if _again(world):
		move(world.level, Rules.DT)
		return
	_echo(world)
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	match state:
		"sleep":
			vx = 0.0
			if near < SLEEP_RANGE and p.state != "dead":
				set_state("wake")
		"wake":
			vx = 0.0
			if t == 40:
				face(dx)
				world.emit("roar", x, y - 80.0)
			if t >= 90:
				cooldown = 14
				set_state("chase")
		"ring": # between the phases he rings the evening bell
			vx = 0.0
			if t == 40:
				world.emit("vespers", x, y - 80.0, phase)
			if t >= RING:
				cooldown = 20
				set_state("chase")
		"chase":
			face(dx)
			var fast := 68.0 if wet > DEEP else (20.0 if phase > 1 else speed)
			if p.state == "roll" and p.t == 1 and near < 70.0 and cooldown == 0 and world.rng.randi_range(1, 100) <= 60: # he waits for the end of a roll
				cooldown = 14
			vx = facing * fast if near > 74.0 else 0.0
			if grounded and blocked:
				vy = -215.0
			if p.state == "dead":
				vx = 0.0
			elif cooldown == 0 and grounded:
				_choose(world, near)
		"windup":
			vx *= 0.8
			if t >= windup:
				if act in ["swing", "back"]:
					vx = facing * 90.0
				set_state("strike")
				if phase >= 3 and act in ["swing", "back", "chain"]:
					echoes.append({"x": x, "facing": facing, "act": act, "t": 0, "struck": false})
		"strike":
			vx *= 0.88
			_blow(world, p)
		"hands":
			vx = 0.0
			if t == 8:
				world.emit("bell_low", x, y - 60.0)
			if t == HANDS:
				_reach_out(world, p)
			if t >= HANDS + 50:
				_rest(world)
		"souls": # they come out of his light
			vx = 0.0
			if t == SOULS - 16:
				for i in 2 + mini(phase, 3):
					world.shoot("soul", x, y - 90.0, 0.0, 0.0, dmg * 0.45, 0.0, 900)
					world.shots[-1].merge({"by": self, "a": TAU * i / (2 + mini(phase, 3)), "wait": 90 + i * (44 - mini(phase, 3) * 4), "back": false})
				world.emit("souls", x + facing * 40.0, y - 120.0)
			if t >= SOULS + 6:
				cooldown = 6
				set_state("chase")
		"sink": # only his light stays
			vx = 0.0
			if t == 14:
				world.emit("surge", x, y)
			if t >= SINK and not _stranded(world):
				set_state("under")
		"under": # he comes from behind
			var goal: float = clampf(p.x - p.facing * 16.0, 40.0, world.level.width - 40.0)
			vx = clampf((goal - x) * 6.0, -170.0, 170.0)
			if t % 9 == 0:
				world.emit("bubbles", x, y, 0.6)
			if _stranded(world):
				pass
			elif t > 60 and absf(goal - x) < 14.0 or t > 190:
				world.emit("bubbles", x, y, 1.0)
				world.emit("bell_low", x, y - 20.0)
				set_state("surge")
		"surge":
			vx = 0.0
			if t % 5 == 0:
				world.emit("bubbles", x, y, 1.0)
			if t >= SURGE and not _stranded(world):
				struck = false
				face(dx)
				world.emit("surge", x, y)
				world.emit("chain", x, y - 50.0)
				set_state("rise")
		"rise":
			vx = 0.0
			if t <= 9:
				strike(world, Rect2(x - 40.0, y - 130.0, 80.0, 128.0), 1.2, "heavy")
			if t >= 48:
				_rest(world)
		"count": # one, two, three. At three the water is full of light
			vx = 0.0
			if t in COUNT:
				var n: int = COUNT.find(t) + 1
				world.emit("counts", x, y - 120.0, n)
				if n == 3:
					world.emit("lightning", x, Rules.GROUND - depth)
					if p.wet > 5.0:
						p.take_hit(world, dmg * 1.5, 1 if dx > 0.0 else -1, null, "wave")
			if t >= COUNT[2] + 14: # there is nothing left in him for a while
				open_ticks = 120
				open(world)
		"walk": # the whole procession comes, one after the other
			vx = 0.0
			if t == 34:
				for i in 4:
					var side := 1 if i % 2 == 0 else -1
					echoes.append({"x": clampf(p.x - side * 84.0, 30.0, world.level.width - 30.0), "facing": side, "act": "swing" if i < 3 else "chain", "t": -i * 40, "struck": false})
				world.emit("souls", x, y - 110.0)
			if t in [74, 114, 154]: # they find him where he is now
				var g = echoes.filter(func(q): return q.t <= 0)
				if not g.is_empty():
					g[0].x = clampf(p.x - g[0].facing * 84.0, 30.0, world.level.width - 30.0)
			if t >= 120:
				_rest(world)
		"verse":
			vx = 0.0
			if t in [VERSE, VERSE + 45, VERSE + 90]:
				for side in [-1, 1]:
					world.shoot("wave", x + side * 24.0, y - 5.0, side * 190.0, 0.0, dmg * 0.7, 0.0, 200)
				world.emit("slam", x, y)
			if t >= VERSE + 100: # he coughs up the lake
				open_ticks = 120
				open(world)
		"recover":
			vx *= 0.8
			if t >= ATTACKS[act].rest + (16 if phase > 1 and wet <= DEEP else 0):
				_rest(world)
		"open", "held":
			common(world)
			if state == "chase":
				open_ticks = 110
		"hurt":
			vx *= 0.88
			if t >= hurt_ticks:
				set_state("chase")
				cooldown = 10
		"dead":
			vx *= 0.9
	move(world.level, Rules.DT)

## The water is gone, and he lies on the stones like a fish.
func _stranded(world) -> bool:
	if depth > 13.0:
		return false
	open_ticks = 130
	open(world)
	return true

## The ghost is not him: its blow can be blocked, and there is nobody to parry.
func _echo(world) -> void:
	for g: Dictionary in echoes:
		g.t += 1
		if g.t == ECHO - 2:
			world.emit("echo", g.x + g.facing * 50.0, y - 50.0)
		if alive() and g.t >= ECHO and g.t <= ECHO + 8 and not g.struck:
			var reach: float = ATTACKS[g.act].reach
			var box := Rect2(g.x - 6.0 if g.facing > 0 else g.x - reach, y - 84.0, reach + 6.0, 82.0)
			if box.intersects(world.player.rect()):
				g.struck = world.player.take_hit(world, dmg * 0.6, g.facing, null, "shot")
	echoes = echoes.filter(func(g): return g.t < ECHO + 22)

func _rest(world) -> void:
	cooldown = world.rng.randi_range(4, 30 - mini(phase, 3) * 6)
	set_state("chase")

func _choose(world, near: float) -> void:
	var roll: int = world.rng.randi_range(1, 100)
	if phase == 3 and not verse and hp < max_hp * 0.15:
		verse = true
		set_state("verse")
		world.emit("sing", x, y)
		return
	if phase == 4 and count_wait == 0 and drained == 0:
		count_wait = 820
		set_state("count")
		world.emit("sing", x, y)
		return
	if phase == 4 and walk_wait == 0:
		walk_wait = 700
		set_state("walk")
		world.emit("bell_low", x, y - 60.0)
		return
	if phase >= 2 and sink_wait == 0 and depth > 24.0 and drained == 0:
		sink_wait = 1000 - mini(phase, 3) * 100
		set_state("sink")
		world.emit("sing", x, y)
		return
	if souls_wait == 0:
		souls_wait = 960 - mini(phase, 3) * 100
		set_state("souls")
		world.emit("bell_low", x, y - 60.0)
		return
	if near < 46.0 and roll <= 45:
		start("push")
	elif phase >= 2 and hands_wait == 0 and near > 60.0 and world.player.wet > 14.0:
		hands_wait = 420
		set_state("hands")
	elif near < 96.0 and wary > 0:
		start("chain")
	elif near < 96.0:
		if phase >= 2 and roll > 76:
			start("circle")
		else:
			start("chain" if roll <= 30 else "swing")
	elif near < 116.0 and roll <= 50:
		start("chain")
	else:
		cooldown = 6
		return
	world.emit("chain", x, y - 50.0)

func _blow(world, p) -> void:
	var a: Dictionary = ATTACKS[act]
	if act == "circle":
		if t == AGAIN:
			struck = false
			world.emit("chain", x, y - 50.0)
		if t <= a.hit or t >= AGAIN and t <= AGAIN + a.hit:
			strike(world, Rect2(x - a.reach, y - 66.0, a.reach * 2.0, 60.0), a.dmg)
		if t >= AGAIN + 14:
			set_state("recover")
		return
	if t <= a.hit and not struck:
		strike(world, ahead(a.reach, 84.0 if act != "chain" else 100.0), a.dmg, a.kind)
		if struck and act == "push" and p.state != "dead":
			p.vx = facing * 290.0
	if act == "chain" and t == 2:
		world.shoot("wave", x + facing * 96.0, y - 5.0, facing * 175.0, 0.0, dmg * 0.6, 0.0, 70)
		world.emit("slam", x + facing * 96.0, y)
	if t >= 14:
		if act == "swing" and wary == 0 and world.rng.randi_range(1, 100) <= [40, 55, 70, 70][phase - 1]:
			start("back")
			face(p.x - x)
		else:
			set_state("recover")

## Five places in the water, from the hero away from him. The stones are safe.
func _reach_out(world, p) -> void:
	var way := 1.0 if p.x > x else -1.0
	for i in 5:
		var at: float = p.x + way * (i - 1) * 60.0
		if at < 20.0 or at > world.level.width - 20.0 or world.level.solids.any(func(s): return s.position.y < Rules.GROUND and at > s.position.x - 8.0 and at < s.end.x + 8.0):
			continue
		world.shoot("hands", at, Rules.GROUND - 6.0, way * 0.01, 0.0, dmg * 0.8, 0.0, 45 + 10 + 24)
		world.emit("bubbles", at, y, 1.0)

## He carries the water with him: low, high, then up and down. The great bell sends it away for a while.
func _tide(world) -> void:
	drained = maxi(0, drained - 1)
	var goal := LOW
	var fast := 0.1
	if state == "dead":
		goal = 0.0
		fast = 0.16
	elif drained > 0:
		goal = 4.0
		fast = 0.3
	elif phase == 4 or phase == 2 and not (state == "ring" and t < 40):
		goal = HIGH
	elif phase == 3:
		turn += 1
		var at := turn % 880 # 360 high, 110 down, 300 low, 110 up
		if at == 180 or at == 590:
			world.emit("tide", x, 200.0, 2.0 if at == 180 else 1.0)
		goal = HIGH if at < 360 or at >= 770 else LOW
		fast = 0.2
	depth = move_toward(depth, goal, fast)
	for b: Dictionary in world.level.get("basins", []):
		b.y = Rules.GROUND - depth

func rung() -> void:
	if phase > 1:
		drained = 400

func immune() -> bool:
	return lying() or state in ["sleep", "wake", "ring", "held", "under", "surge"] or state == "sink" and t > 20 or downed

func contact_in(p) -> int:
	if state == "windup" and ATTACKS[act].kind == "":
		return super(p)
	if state == "strike" and act == "circle" and t < AGAIN:
		return AGAIN - t
	return -1

func danger_in(_p) -> int:
	if state == "surge":
		return SURGE - t
	return windup - t if state == "windup" and ATTACKS[act].kind != "" else -1

func parried(world) -> void:
	open_ticks = 80
	open(world)

func take_critical(world, amount: float, dir: int) -> void:
	super(world, amount, dir)
	vx = 0.0
	wary = 240
	open_ticks = 110
	if alive() and state == "hurt":
		_next_phase()

func _second_life(_world) -> void:
	phase = 4
	poise = 0.0
	drained = 0
	wary = 0
	count_wait = 200
	walk_wait = 420
	souls_wait = 700
	sink_wait = 560

func _clear(world) -> void:
	echoes.clear()
	world.shots = world.shots.filter(func(s): return s.kind != "soul")

func _next_phase() -> bool:
	var now := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if now <= phase:
		return false
	phase = now
	poise = 0.0
	drained = 0
	hands_wait = 120
	sink_wait = 260
	souls_wait = mini(souls_wait, 120)
	set_state("ring")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, _kick := false) -> void:
	if immune():
		return
	hp -= amount
	flash = 6
	world.emit("hit", x, y - h * 0.55, amount, self)
	world.freeze = 6 if heavy else 3
	if hp <= 0.0:
		die(world, dir, heavy)
		return
	if state in ["verse", "sink", "rise", "count"] or _next_phase() or state == "open":
		return
	poise += force
	poise_rest = 480
	if poise >= tough and state in ["chase", "recover", "windup", "hands", "strike"]:
		open_ticks = 110
		open(world)

func die(world, _dir: int, _heavy: bool) -> void:
	if _not_yet(world):
		_clear(world)
		return
	hp = 0.0
	vx = 0.0
	echoes.clear()
	world.shots = world.shots.filter(func(s): return s.kind != "soul")
	set_state("dead")
	world.emit("kill", x, y - h, 0.0, self)
