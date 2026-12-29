extends "res://sim/enemy_sim.gd"
## The Brood Widow, boss of floor 10. She owns the room: her webs hold your feet, her thread ties you up, and nobody is
## safe behind her. Three phases: legs and silk, then eggs and the ceiling, then fury. Make her run into the wall.

const SLEEP_RANGE := 230.0
const CEILING := 232.0   # her y when she hangs: her feet are 200 above it
const READY := 40        # before she runs
const RUSH := 330.0
const LUNGE := 27        # ticks of the kick to the back
const CLIMB := 300       # so long she stays on the ceiling
const SILK_AT := [70, 140, 210]
var lay_wait := 60
var phase := 1
var again := 0        # stabs that still follow this one
var other := false    # it is the turn of the other leg
var climb := false    # this jump ends on the ceiling
var climb_wait := 200
var web_wait := 60
var last := ""        # she does not repeat her tricks
var ran := 0.0
var jumped := false

func _body(_big: bool) -> void:
	species = "widow"
	w = 92.0
	h = 60.0
	max_hp = 900.0
	dmg = 23.0
	speed = 46.0
	windup = 38
	stagger = 70
	tough = 130.0
	open_ticks = 120

func title() -> String:
	return "The Brood Widow"

func awake() -> bool:
	return state != "sleep"

func tick(world) -> void:
	clock()
	lay_wait = maxi(0, lay_wait - 1)
	climb_wait = maxi(0, climb_wait - 1)
	web_wait = maxi(0, web_wait - 1)
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	match state:
		"sleep":
			vx = 0.0
			if near < SLEEP_RANGE and p.state != "dead":
				face(dx)
				set_state("wake")
		"wake":
			vx = 0.0
			if t == 26:
				world.emit("roar", x, y - 50.0)
				if phase > 1: # her scream shakes silk out of the ceiling
					for i in 2 + phase:
						world.shoot("web", clampf(p.x + (i - 1.5) * 130.0, 40.0, world.level.width - 40.0), 50.0 - i * 14.0, 0.0, 30.0, dmg * 0.3)
			if t >= 84:
				cooldown = 10
				set_state("chase")
		"chase":
			if near > 30.0:
				face(dx)
			vx = facing * (speed + phase * 10.0) if near > 66.0 else 0.0
			if p.state == "dead":
				vx = 0.0
			elif cooldown == 0:
				_choose(world, near)
		"windup":
			vx = 0.0
			if t >= windup - phase * 3:
				struck = false
				vx = facing * 150.0
				world.emit("lunge", x, y)
				set_state("strike")
		"strike":
			vx *= 0.85
			if t <= 7:
				strike(world, ahead(112.0, 56.0))
			if t >= 14:
				if again > 0:
					again -= 1
					other = not other
					if near > 20.0:
						face(dx)
					set_state("windup")
					t = windup - phase * 3 - 21
				else:
					set_state("recover")
		"web": # the abdomen comes up, then silk rains around you
			vx = 0.0
			if t < 20:
				face(dx)
			if t == 34:
				for i in 2 + mini(phase, 2):
					var to: float = p.x + [0.0, 95.0, -95.0, 190.0][i] * facing
					world.shoot("web", x - facing * 12.0, y - 128.0, (to - x) / 0.95, -118.0, dmg * 0.35)
				world.emit("web_shot", x, y - 120.0)
			if t >= 62:
				set_state("recover")
				t = 20
		"snare": # one straight thread. Whoever it catches is tied up
			vx = 0.0
			if t < 24:
				face(dx)
			if t == 36:
				world.shoot("snare", x + facing * 56.0, y - 24.0, facing * 380.0, 0.0, dmg * 0.3, 0.0, 70)
				world.shots[-1].by = self
				world.emit("web_shot", x + facing * 50.0, y - 30.0)
			if t >= 74:
				set_state("recover")
				t = 14
		"fetch": # he is tied up: she comes and bites
			face(dx)
			vx = facing * 118.0 if near > 62.0 else 0.0
			if p.state != "webbed":
				cooldown = 8
				set_state("chase")
			elif near <= 66.0:
				again = 0
				set_state("windup")
				t = maxi(0, windup - 26)
		"ready":
			vx = 0.0
			if t < 26:
				face(dx)
			if t % 9 == 4:
				world.emit("scratch", x - facing * 40.0, y)
			if t >= READY:
				struck = false
				ran = 0.0
				world.emit("hiss", x, y)
				set_state("rush")
		"rush":
			vx = facing * (RUSH + phase * 14.0)
			ran += absf(vx) * Rules.DT
			if not struck:
				strike(world, ahead(70.0, 46.0), 1.2, "heavy")
				if struck:
					ran = 0.0
			var wall: bool = x < 74.0 and facing < 0 or x > world.level.width - 74.0 and facing > 0
			if wall and not struck: # nobody was there
				world.emit("slam", x + facing * 60.0, y)
				world.emit("crash", x + facing * 60.0, y - 40.0)
				open_ticks = 100
				open(world)
				return
			if wall or struck and ran > 90.0:
				set_state("recover")
		"kick": # the silk glands are behind her, and so are her last legs
			vx = facing * 70.0 if t > LUNGE and t < LUNGE + 6 else 0.0
			if t == LUNGE:
				struck = false
				world.emit("web_shot", x - facing * 60.0, y - 40.0)
				world.webs.add(world, x - facing * 96.0, 78.0, Rules.GROUND)
			if t >= LUNGE and t <= LUNGE + 6 and not struck:
				var box := Rect2(x - 118.0 if facing > 0 else x + 6.0, y - 56.0, 112.0, 54.0)
				if box.intersects(p.rect()):
					struck = p.take_hit(world, dmg * 0.85, -facing, self, "")
			if t >= LUNGE + 24:
				cooldown = 14
				set_state("chase")
		"spit":
			vx = 0.0
			if t == 34:
				for i in 3 + phase:
					world.shoot("venom", x + facing * 50.0, y - 40.0, facing * (90.0 + i * 62.0), -150.0 + i * 12.0, dmg * 0.65)
				world.emit("spit", x + facing * 50.0, y - 40.0)
			if t >= 60:
				set_state("recover")
				t = 22
		"lay":
			vx = 0.0
			if t == 30:
				for side in ([-1, 1] if phase == 3 else [-facing]):
					world.spawn("egg", clampf(x + side * 74.0, 50.0, world.level.width - 50.0), y, "egg", "minion")
				world.emit("lay", x, y)
			if t >= 56:
				set_state("chase")
				cooldown = 24
		"crouch":
			vx = 0.0
			if t >= 32:
				world.emit("slam", x, y)
				set_state("up")
		"up":
			y -= 11.0
			if climb and t >= 26:
				climb = false
				y = CEILING - 130.0
				set_state("ceiling")
			elif t >= 34:
				set_state("gone")
			return
		"ceiling": # she walks over your head. A jump attack can bring her down
			y = move_toward(y, CEILING, 6.0)
			var gap := absf(dx)
			var still := SILK_AT.any(func(s): return t > s - 16 and t < s + 14)
			if not still and gap > 12.0:
				facing = 1 if dx > 0.0 else -1
				x = clampf(x + facing * minf(gap, 1.6 + phase * 0.35), 70.0, world.level.width - 70.0)
				vx = facing * 100.0
			else:
				vx = 0.0
			if t in SILK_AT:
				for i in (1 if phase == 2 else 3):
					world.shoot("web", x - facing * 40.0 + [0.0, 90.0, -90.0][i], 74.0, 0.0, 40.0, dmg * 0.35)
				world.emit("web_shot", x, 80.0)
			if t >= CLIMB:
				set_state("gone")
				t = 34
			return
		"drop": # knocked off the ceiling
			y += 9.0
			if y >= Rules.GROUND:
				y = Rules.GROUND
				vy = 0.0
				world.emit("slam", x, y)
				world.emit("land", x, y)
				open_ticks = 110
				open(world)
			return
		"gone": # only her shadow is on the floor
			if t < 56:
				x = clampf(move_toward(x, p.x, 4.0), 70.0, world.level.width - 70.0)
			if t >= 74:
				struck = false
				y = -40.0
				set_state("fall")
			return
		"fall":
			y += 15.0
			if y >= Rules.GROUND:
				y = Rules.GROUND
				vy = 0.0
				facing = 1 if dx > 0.0 else -1
				strike(world, Rect2(x - 58.0, y - 60.0, 116.0, 58.0), 1.25, "heavy")
				for side in [-1, 1]:
					world.shoot("wave", x + side * 60.0, y - 5.0, side * 180.0, 0.0, dmg * 0.7, 0.0, 100)
				world.emit("slam", x, y)
				world.emit("land", x, y)
				world.webs.strike(world, Rect2(x - 70.0, y - 10.0, 140.0, 12.0))
				if phase == 3 and not jumped:
					jumped = true
					set_state("crouch")
				else:
					jumped = false
					set_state("recover")
			return
		"recover":
			vx *= 0.8
			if t >= 56 - phase * 7:
				open_ticks = 120
				if dx * facing < 0.0 and near < 104.0 and p.y > y - 30.0 and last != "kick" and world.rng.randi_range(1, 100) <= 45 + phase * 10:
					last = "kick"
					world.emit("hiss", x, y)
					set_state("kick")
					return
				cooldown = world.rng.randi_range(8, 34 - phase * 5)
				set_state("chase")
		"open", "held":
			common(world)
		"hurt":
			vx *= 0.88
			if t >= hurt_ticks:
				set_state("chase")
				cooldown = 6
		"dead":
			vx *= 0.9
	move(world.level, Rules.DT)

func _choose(world, near: float) -> void:
	var roll: int = world.rng.randi_range(1, 100)
	var eggs: int = world.enemies.filter(func(e): return e.alive() and e.role == "minion").size()
	if phase >= 2 and climb_wait == 0:
		climb_wait = 1300 - phase * 150
		climb = true
		_do(world, "crouch")
	elif phase >= 2 and lay_wait == 0 and eggs == 0:
		lay_wait = 900
		_do(world, "lay")
	elif not world.player.stuck.is_empty() and near > 118.0 and last != "ready": # his feet are held: now
		_do(world, "ready")
	elif near < 118.0 and roll <= 64:
		again = 0
		if phase == 2: again = 1 if roll % 2 == 0 else 0
		if phase == 3: again = 1 + roll % 3
		other = false
		_do(world, "windup")
	else:
		var tricks := ["web", "crouch"] if near < 118.0 else ["snare", "web", "spit", "ready", "ready", "crouch"]
		tricks = tricks.filter(func(s): return s != last and (s != "web" or web_wait == 0))
		_do(world, "windup" if tricks.is_empty() else tricks[world.rng.randi_range(0, tricks.size() - 1)])
		if state == "web":
			web_wait = 420

func _do(world, what: String) -> void:
	last = what
	set_state(what)
	if what != "lay":
		world.emit("hiss", x, y)

## The thread caught him.
func snared() -> void:
	if alive() and state in ["snare", "recover", "chase"]:
		set_state("fetch")

func immune() -> bool:
	return state in ["up", "gone", "fall", "drop", "sleep", "wake", "held"] or downed

## On the ceiling only the mourner hangs low enough.
func rect() -> Rect2:
	return Rect2(x - 26.0, 60.0, 72.0, 152.0) if state == "ceiling" else super()

## The moment she leaves the ground, or lets go. After that her shadow shows where she lands.
func danger_in(p) -> int:
	match state:
		"crouch": return 32 - t
		"ready": return charge_in(p, READY - t, RUSH, 40.0)
		"rush": return charge_in(p, 0, RUSH, 40.0) if not struck and (p.x - x) * facing > 0.0 else -1
		"snare": return 36 - t + int(maxf(0.0, absf(p.x - x) - 62.0) / 6.3) if t <= 36 else -1
	return -1

func contact_in(p) -> int:
	if state == "kick":
		return LUNGE - t
	return super(p) - phase * 3 if state == "windup" else -1

## A parry does not open her at once, but it costs her a lot of poise.
func parried(world) -> void:
	poise += 50.0
	poise_rest = 480
	again = 0
	if poise >= tough:
		open(world)
	else:
		set_state("recover")

func take_critical(world, amount: float, dir: int) -> void:
	super(world, amount, dir)
	vx = 0.0
	if alive() and state == "hurt":
		_next_phase()

func _next_phase() -> bool:
	var now := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if now <= phase:
		return false
	phase = now # she screams between phases
	poise = 0.0
	lay_wait = 200
	climb_wait = 60
	set_state("wake")
	return true

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, _kick := false) -> void:
	if immune():
		return
	hp -= amount
	flash = 6
	world.emit("hit", x + dir * -30.0, y - h * 0.6, amount, self)
	world.freeze = 6 if heavy else 3
	if hp <= 0.0:
		die(world, dir, heavy)
		return
	if state == "ceiling": # one good blow, and she loses her hold
		poise += force * 2.6
		poise_rest = 480
		if poise >= tough * 0.5:
			poise = 0.0
			set_state("drop")
		return
	if state in ["rush", "ready"]:
		return # nothing stops her now
	if _next_phase() or state == "open":
		return
	poise += force
	poise_rest = 480
	if poise >= tough and state in ["chase", "recover", "windup", "spit", "strike", "web", "snare", "kick", "fetch"]:
		open(world)

func die(world, _dir: int, _heavy: bool) -> void:
	hp = 0.0
	vx = 0.0
	vy = 0.0
	world.webs.list.clear()
	world.shots = world.shots.filter(func(s): return not s.kind in ["web", "snare"])
	if world.player.state == "webbed":
		world.player.silk = 0
	set_state("dead")
	world.emit("kill", x, y - h, 0.0, self)
	for e in world.enemies: # her brood dies with her
		if e.role == "minion" and e.alive():
			e.hp = 0.0
			e.set_state("dead")
