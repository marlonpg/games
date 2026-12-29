extends "res://sim/enemy_sim.gd"
## The dead soldier of the Flooded Crypts. The opposite of the Tower Guard: open in front, and its shield hangs on
## its back. Break it from behind with a heavy attack or a kick. It is gone for good then, and a backstab works.
## They march in step, and in a row only one attacks at a time. From 3x the Elite throws its shield.

## wind: ticks before the hit. hit: ticks in which it can hit. rest: ticks in which you can hit back.
const ATTACKS := {
	"cut": {"wind": 36, "hit": 7, "reach": 62.0, "rest": 44, "dmg": 1.0},
	"back": {"wind": 18, "hit": 6, "reach": 56.0, "rest": 44, "dmg": 0.8},
	"thrust": {"wind": 30, "hit": 8, "reach": 74.0, "rest": 48, "dmg": 0.9},
}
const BASH := 24   # the blow with the shield, for those who stay behind it
const THROW := 40
const FLIGHT := 65 # ticks until the thrown shield turns around

var act := "cut"
var rest := 44
var shield := 36.0
var shield_max := 36.0
var shield_rest := 0
var bare := false  # the shield is broken
var flying = null  # the shield while it is in the air
var throw_wait := 90
var bash_wait := 0

func _body(big: bool) -> void:
	species = "warrior"
	bones = true
	w = 28.0 if big else 18.0
	h = 74.0 if big else 48.0
	max_hp = 69.0
	dmg = 24.3
	speed = 40.0
	windup = ATTACKS.cut.wind
	tough = 18.0
	open_ticks = 85
	if big:
		shield_max = 60.0
		shield = shield_max
		speed = 82.0 if power >= 4 else 60.0

func reach(name: String) -> float:
	return ATTACKS[name].reach * (1.48 if role == "elite" else 1.0)

func covered() -> bool:
	return not bare and flying == null

func start(name: String) -> void:
	act = name
	windup = ATTACKS[name].wind - (10 if role == "elite" and power >= 4 and name != "back" else 0)
	set_state("windup")

func tick(world) -> void:
	clock()
	throw_wait = maxi(0, throw_wait - 1)
	bash_wait = maxi(0, bash_wait - 1)
	shield_rest = maxi(0, shield_rest - 1)
	if shield_rest == 0:
		shield = shield_max
	_fly(world)
	spine = not covered()
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if not common(world):
		match state:
			"idle":
				_march(world)
				var sees: float = 230.0 if dx * facing > 0.0 else (150.0 if p.sprinting() else 26.0)
				if near < sees and absf(p.y - y) < 120.0 and p.state != "dead":
					world.emit("rattle", x, y)
					set_state("chase")
			"chase":
				if p.state == "dead":
					set_state("idle")
				elif near > 8.0 and dx * facing < 0.0:
					if near < 44.0 and covered() and bash_wait == 0 and absf(p.y - y) < 40.0:
						vx = 0.0
						set_state("bash")
						world.emit("rattle", x, y)
					else:
						set_state("turn")
				else:
					_hunt(world, p, near, big)
			"rise": # its bones find each other
				vx = 0.0
				if t >= 44:
					set_state("chase")
			"turn":
				vx = 0.0
				if t >= (12 if big else 22):
					face(dx)
					set_state("chase")
			"windup":
				vx = facing * (22.0 if act == "cut" and t < 14 else 0.0) # one small step into the cut
				if t >= windup:
					struck = false
					vx = facing * (230.0 if act == "thrust" else 150.0) * (1.25 if big else 1.0)
					set_state("strike")
			"strike":
				vx *= 0.86
				var a: Dictionary = ATTACKS[act]
				if t <= a.hit:
					strike(world, ahead(reach(act), h * (0.75 if act == "thrust" else 0.95), 6.0), a.dmg)
				if t >= 12:
					if act == "cut" and world.rng.randi_range(1, 100) <= (55 if big else 40):
						face(dx)
						start("back")
					else:
						rest = a.rest - (14 if big and power >= 4 else 0)
						set_state("recover")
			"bash":
				vx = 0.0
				if t >= BASH and t < BASH + 5:
					if t == BASH:
						struck = false
						world.emit("bash", x - facing * 16.0, y - h * 0.5)
					var r := 54.0 if big else 38.0
					strike_back(world, Rect2(x - r if facing > 0 else x, y - h * 0.85, r, h * 0.7))
				if t >= BASH + 12:
					bash_wait = 190
					rest = 22
					set_state("recover")
			"throw":
				vx = 0.0
				if t >= THROW:
					throw_wait = 300 + world.rng.randi_range(0, 90)
					flying = {"kind": "shield", "x": x + facing * 20.0, "y": y - h * 0.38, "vx": facing * 480.0, "vy": 0.0, "dmg": dmg * 0.7, "fall": 0.0, "life": 400, "age": 0, "wait": 0}
					world.shots.append(flying)
					world.emit("throw", x, y - h * 0.5)
					rest = 26
					set_state("recover")
			"recover":
				vx *= 0.8
				if t >= rest:
					cooldown = world.rng.randi_range(16, 48)
					set_state("chase")
	move(world.level, Rules.DT)

func _hunt(world, p, near: float, big: bool) -> void:
	var free := _my_turn(world)
	var stop := reach("cut") - 14.0 if free else reach("thrust") + 26.0 # the others wait behind the one who fights
	vx = facing * speed if near > stop else 0.0
	if grounded and blocked:
		vy = -290.0
	elif grounded and p.y > y + 30.0 and p.grounded:
		drop = 8
	if not free or not grounded or cooldown > 0 or absf(p.y - y) >= 50.0:
		return
	if near < reach("cut") - 4.0:
		start("cut")
		world.emit("rattle", x, y)
	elif near < reach("thrust") + 20.0 and world.rng.randi_range(1, 100) <= 4:
		start("thrust")
		world.emit("rattle", x, y)
	elif big and power >= 3 and covered() and throw_wait == 0 and near > 110.0 and near < 270.0:
		set_state("throw")
		world.emit("rattle", x, y)

## Only one of a row attacks at a time.
func _my_turn(world) -> bool:
	for e in world.enemies:
		if e != self and e.species == species and e.alive() and absf(e.x - x) < 150.0 and absf(e.y - y) < 60.0:
			if e.state in ["windup", "strike"] or (e.state == "chase" and e.id < id and absf(e.x - world.player.x) <= absf(x - world.player.x) and e.cooldown == 0):
				return false
	return true

## All of them step and turn at the same moment.
func _march(world) -> void:
	var beat: int = world.ticks % 600
	vx = facing * 26.0 if beat < 260 or (beat >= 300 and beat < 560) else 0.0
	if not ground_at(world.level, x + facing * 16.0) or blocked:
		vx = 0.0
	if beat == 285 or beat == 585:
		facing = -facing

func _fly(world) -> void:
	if flying == null:
		return
	flying.age += 1
	if flying.age < FLIGHT:
		flying.vx *= 0.965
	else: # and back to its hand
		var dx: float = x - flying.x
		flying.vx = move_toward(flying.vx, signf(dx) * 480.0, 22.0)
		if absf(dx) < 20.0 or flying.life <= 1:
			flying.life = 0
			flying = null
			world.emit("catch", x, y - h * 0.5)
	if flying != null and not alive():
		flying.life = 0
		flying = null

func strike_back(world, box: Rect2) -> void:
	if not struck and box.intersects(world.player.rect()):
		struck = world.player.take_hit(world, dmg * 0.6, -facing, self, "heavy")

func danger_in(p) -> int:
	if state == "bash" and t < BASH and (p.x - x) * facing < 0.0:
		return BASH - t
	if state == "throw":
		return THROW - t # the moment it leaves the hand: from then on you can see it
	return -1

## Does the shield stop a blow in this direction? It comes from behind when it goes where the warrior looks.
func guarding(dir: int) -> bool:
	return covered() and dir == facing and not state in ["open", "held", "dead", "drop"]

func steady() -> bool:
	return state == "strike" or super()

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if guarding(dir) and not immune():
		var breaks := heavy or kick
		if role == "elite" and breaks:
			breaks = false
			force = maxf(force, 32.0)
		shield -= force
		shield_rest = 260
		if state == "idle":
			set_state("chase")
		if breaks or shield <= 0.0:
			bare = true
			vx = dir * 90.0
			world.emit("break", x - facing * 10.0, y - h * 0.6)
			open(world)
			if not heavy:
				return
		else:
			vx = dir * 40.0
			world.player.vx = -dir * 80.0
			world.emit("block", x - facing * 10.0, y - h * 0.6, 0.0, self)
			world.freeze = 2
			return
	super(world, amount, dir, force, heavy, kick)
