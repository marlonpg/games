extends "res://sim/cook_sim.gd"
## Mother Gristle, boss of floor 30. A duel about the room. Phase 1: cleaver and ladle. Phase 2: she turns the cauldron
## over, the floor is grease, and she eats her own helpers to heal. Phase 3: the ovens breathe, she throws embers into the
## grease, pulls you with a hook, and breathes the fat out again as fire. All the time: a cleaver that flies and comes
## back, a jump that shakes the hams from the ceiling, and a hand that holds you while she eats.

const SLEEP_RANGE := 230.0
const TURN := 96       # she turns the cauldron over at POUR
const POUR := 56
const EAT := 100       # she has swallowed it
const MEAL := 0.07
const THROW := 32      # the cleaver leaves her hand
const JUMP := 30
const GRAB := 34
const GULP := 44       # she drinks, then the fire comes
const FLAME := 46

var phase := 1
var wary := 0          # after a riposte: only red attacks
var call_wait := 90
var eat_wait := 300
var coal_wait := 120
var hook_wait := 200
var throw_wait := 200
var jump_wait := 330
var grab_wait := 260
var fire_wait := 150
var hops := 0          # jumps that still follow
var bites := 0
var meal = null

func _body(_big: bool) -> void:
	species = "gristle"
	fireproof = true
	w = 34.0
	h = 112.0
	max_hp = 980.0
	lives = 1
	rebirth = 0.5
	dmg = 37.0
	speed = 56.0
	stagger = 60
	tough = 150.0
	open_ticks = 110
	call_sound = "hum"
	_moves()

func _moves() -> void:
	var i := mini(phase, 3) - 1
	attacks = {
		"slice": {"wind": [36, 32, 29][i], "hit": 6, "reach": 96.0, "tall": 90.0, "rest": 40, "push": 110.0, "steps": 14, "next": ["back", [45, 60, 75][i]]},
		"back": {"wind": [25, 24, 23][i], "hit": 6, "reach": 96.0, "tall": 90.0, "dmg": 0.9, "rest": 44, "push": 110.0, "steps": 14, "next": ["chop", 45] if phase >= 3 else []},
		"chop": {"wind": [52, 48, 46][i], "hit": 5, "reach": 88.0, "tall": 118.0, "dmg": 1.4, "kind": "heavy", "rest": 76, "push": 60.0, "steps": 12},
		"ladle": {"wind": [44, 40, 38][i], "hit": 8, "reach": 132.0, "tall": 32.0, "low": 0.0, "dmg": 0.8, "both": true, "rest": 50, "push": 0.0, "steps": 16},
		"kick": {"wind": 22, "hit": 5, "reach": 54.0, "tall": 60.0, "dmg": 0.5, "kind": "heavy", "rest": 34, "push": 30.0},
	}

func title() -> String:
	return "Mother Gristle, Well Done" if phase == 4 else "Mother Gristle"

func _always(world, _p) -> void:
	wary = maxi(0, wary - 1)
	call_wait = maxi(0, call_wait - 1)
	eat_wait = maxi(0, eat_wait - 1)
	coal_wait = maxi(0, coal_wait - 1)
	hook_wait = maxi(0, hook_wait - 1)
	throw_wait = maxi(0, throw_wait - 1)
	jump_wait = maxi(0, jump_wait - 1)
	grab_wait = maxi(0, grab_wait - 1)
	fire_wait = maxi(0, fire_wait - 1)
	if state != "eat" and meal != null:
		meal = null
	if state == "dead":
		world.heat.oven_on = false
	if phase == 4 and alive() and grounded and t % 44 == 0 and absf(vx) > 20.0: # she burns, and what drips from her burns too
		world.add_grease(x - facing * 26.0, 40.0, 150)
		world.light(x - facing * 26.0, y)

func _helpers(world) -> Array:
	return world.enemies.filter(func(e): return e.species == "scullion" and e.alive() and e.state != "drop")

func _hunt(world, p, dx: float, near: float) -> void:
	if p.state == "roll" and p.t == 1 and near < 74.0 and cooldown == 0 and world.rng.randi_range(1, 100) <= 55: # she waits for the end of a roll
		cooldown = 14
	face(dx)
	vx = facing * speed * (1.0 + 0.12 * (mini(phase, 3) - 1)) if near > 70.0 else 0.0
	if grounded and blocked:
		vy = -230.0
	if cooldown > 0 or not grounded:
		return
	if phase in [2, 3]:
		var helpers := _helpers(world)
		if eat_wait == 0 and hp < max_hp * 0.9 and not helpers.is_empty():
			eat_wait = 620
			set_state("hungry")
			world.emit("hum", x, y)
			return
		if call_wait == 0 and helpers.size() < 2:
			call_wait = 760
			set_state("call")
			return
	var roll: int = world.rng.randi_range(1, 100)
	if phase >= 3 and coal_wait == 0:
		coal_wait = 540
		set_state("coal")
		return
	if phase >= 3 and fire_wait == 0 and near > 40.0 and near < 170.0:
		fire_wait = 620
		set_state("gulp")
		world.emit("hum", x, y)
		return
	if jump_wait == 0 and near > 70.0:
		jump_wait = 760 - phase * 90
		hops = 2 if phase == 4 else 0
		set_state("crouch")
		world.emit("hum", x, y)
		return
	if grab_wait == 0 and near < 92.0:
		grab_wait = 700 - phase * 60
		set_state("reach")
		world.emit("hum", x, y)
		return
	if throw_wait == 0 and near > 84.0:
		throw_wait = 560 - phase * 60
		set_state("throw")
		return
	if phase >= 3 and hook_wait == 0 and near > 110.0 and near < 230.0:
		hook_wait = 380
		set_state("hook")
		world.emit("chain", x, y)
	elif near < 46.0 and roll <= 40:
		start(world, "kick")
	elif near < 90.0 and wary > 0:
		start(world, "chop")
	elif near < 90.0:
		start(world, "chop" if roll <= 26 else ("ladle" if roll <= 52 else "slice"))
	elif near < 126.0 and roll <= 60:
		start(world, "ladle")
	else:
		cooldown = 6

func _lands(world, _p) -> void:
	if act == "chop":
		world.emit("slam", x + facing * 60.0, y)
	elif act == "ladle":
		world.emit("scrape", x, y)

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	var was := struck
	super(world, box, scale, kind)
	if phase == 4 and struck and not was and not world.player.covered() and world.player.state != "dead": # she eats with every blow
		hp = minf(max_hp, hp + roundf(max_hp * 0.02))
		world.emit("fed", x, y - 100.0, roundf(max_hp * 0.02))
	if act == "kick" and struck and not was and world.player.state != "dead":
		world.player.vx = facing * 300.0

func _special(world, p, dx: float, near: float) -> void:
	match state:
		"sleep": # she stirs the pot and has not turned round yet
			vx = 0.0
			if near < SLEEP_RANGE and p.state != "dead":
				set_state("wake")
		"wake":
			vx = 0.0
			if t == 44:
				face(dx)
				world.emit("roar", x, y - 80.0)
			if t >= 96:
				cooldown = 14
				set_state("chase")
		"ring": # between the phases
			vx = 0.0
			if t == POUR:
				if phase == 2:
					world.emit("pour", x, y)
					for g: Array in world.level.get("spill", []):
						world.add_grease(g[0] + g[1] * 0.5, g[1], -1)
				else:
					world.heat.oven_on = true
					world.emit("roar", x, y - 80.0)
			if t >= TURN:
				cooldown = 20
				call_wait = 0 if phase == 2 else 240
				set_state("chase")
		"call":
			vx = 0.0
			if t == 26:
				world.emit("ladle", x, y - 80.0)
				for i in phase:
					world.spawn("scullion", clampf(x + [-150.0, 150.0, 230.0][i], 60.0, world.level.width - 60.0), 70.0, "drop", "minion")
			if t >= 56:
				eat_wait = maxi(eat_wait, 200)
				set_state("chase")
		"hungry": # kill the little one first
			var list := _helpers(world)
			if list.is_empty() or t > 260:
				cooldown = 10
				set_state("chase")
				return
			list.sort_custom(func(a, b): return absf(a.x - x) < absf(b.x - x))
			var to: float = list[0].x - x
			face(to)
			vx = facing * 104.0 if absf(to) > 30.0 else 0.0
			if grounded and blocked:
				vy = -230.0
			if absf(to) < 40.0 and absf(list[0].y - y) < 60.0:
				meal = list[0]
				world.enemies.erase(meal)
				world.emit("snatch", x + facing * 20.0, y - 60.0)
				poise = tough * 0.35 # now a few hard blows open her
				poise_rest = 300
				set_state("eat")
		"eat":
			vx = 0.0
			if t in [30, 55, 80]:
				world.emit("chew", x, y - 90.0)
			if t >= EAT:
				hp = minf(max_hp, hp + roundf(max_hp * MEAL))
				world.emit("fed", x, y - 90.0, roundf(max_hp * MEAL))
				cooldown = 16
				set_state("chase")
		"coal":
			vx = 0.0
			if t < 26:
				face(dx)
			if t == 40:
				for i in 3:
					world.shoot("ember", x + facing * 24.0, y - 84.0, facing * (80.0 + 90.0 * i), -170.0, dmg * 0.5, 390.0, 160)
				world.emit("coal", x, y)
			if t >= 80:
				set_state("chase")
		"hook":
			vx = 0.0
			if t < 26:
				face(dx)
			if t == 40:
				world.shoot("hook", x + facing * 20.0, y - 26.0, facing * 400.0, 0.0, dmg * 0.4, 0.0, 38)
				world.shots[-1].by = self
				world.emit("hook", x, y)
			if t >= 88:
				set_state("chase")
		"throw": # it flies through the room and comes back to her hand
			vx = 0.0
			if t < 22:
				face(dx)
			if t == THROW:
				world.shoot("cleaver", x + facing * 40.0, y - 30.0, facing * 400.0, 0.0, dmg * 0.75, 0.0, 400)
				world.shots[-1].merge({"by": self, "way": facing, "wait": 0, "t": 0})
				world.emit("throw", x + facing * 40.0, y - 60.0)
			if t > THROW and not world.shots.any(func(s): return s.kind == "cleaver"):
				cooldown = 10
				set_state("chase")
		"crouch":
			vx = 0.0
			face(dx)
			if t >= JUMP:
				struck = false
				vy = -430.0
				vx = clampf(dx * 1.05, -300.0, 300.0)
				world.emit("lunge", x, y)
				set_state("flop")
		"flop":
			if grounded and t > 4:
				vx = 0.0
				strike(world, Rect2(x - 62.0, y - 46.0, 124.0, 46.0), 1.25, "heavy")
				world.emit("slam", x, y)
				world.emit("quake", x, y)
				if phase == 4: # three times, and each time the fire runs to both sides
					for side in [-1, 1]:
						world.shoot("wave", x + side * 50.0, y - 5.0, side * 200.0, 0.0, dmg * 0.6, 0.0, 110)
						world.shots[-1].fire = true
					if hops > 0:
						hops -= 1
						set_state("crouch")
						t = JUMP - 20
						return
					open_ticks = 125
					open(world) # it was too much for her legs
					return
				for i in 2 + phase: # the first one falls where the hero stands
					var at: float = p.x if i == 0 else world.rng.randi_range(50, int(world.level.width) - 50)
					world.shoot("ham", at, 40.0, 0.0, 0.0, dmg * 0.7, 0.0, 300)
					world.shots[-1].wait = 40 + i * 13
				set_state("flat")
		"flat":
			vx = 0.0
			if t >= 58:
				cooldown = 12
				set_state("chase")
		"reach":
			vx *= 0.7
			if t < 24:
				face(dx)
			if t == GRAB:
				vx = facing * 260.0
				struck = false
				world.emit("lunge", x, y)
			if t > GRAB and t <= GRAB + 9 and not struck and ahead(78.0, 74.0).intersects(p.rect()):
				if p.covered() and p.facing == -facing: # nobody can hold a shield like that
					struck = p.take_hit(world, dmg * 0.4, facing, null, "heavy")
				elif p.take_hit(world, dmg * 0.35, facing, null, "wave"):
					struck = true
					if p.state != "dead":
						p.caught(world, self)
						world.emit("grabbed", p.x, p.y - 24.0)
						bites = 0
						set_state("bite")
			if t >= GRAB + 46:
				cooldown = 10
				set_state("chase")
		"bite":
			vx = 0.0
			if t % 34 == 24:
				bites += 1
				p.bitten(world, dmg * 0.4)
				hp = minf(max_hp, hp + roundf(max_hp * 0.012))
				world.emit("chew", x, y - 90.0)
				world.emit("fed", x, y - 100.0, roundf(max_hp * 0.012))
			if p.state != "webbed" and state == "bite":
				cooldown = 20
				set_state("chase")
		"gulp":
			vx = 0.0
			if t < 30:
				face(dx)
			if t == 22:
				world.emit("chew", x, y - 90.0)
			if t >= GULP:
				world.emit("flames", x + facing * 40.0, y - 50.0)
				set_state("breathe")
		"breathe": # it runs along the floor. Close to her feet nothing burns
			vx = 0.0
			var tip := flame()
			if Rect2(minf(x + facing * 44.0, x + facing * tip), y - 34.0, tip - 44.0, 34.0).intersects(p.rect()):
				p.take_hit(world, dmg * 0.7, facing, null, "wave")
			if t % 6 == 0:
				world.light(x + facing * minf(tip, 60.0 + (t * 7) % 130), y)
			if t >= FLAME:
				open_ticks = 90 # she has no breath left
				open(world)
		"pull":
			vx = 0.0
			if near > 52.0 and p.state in ["hurt", "guard", "broken"] and t < 44:
				p.x -= signf(dx) * minf(6.5, near - 50.0)
			else:
				face(dx)
				start(world, "chop")
				t = 14

## How far the fire reaches now.
func flame() -> float:
	return 52.0 + minf(t * 9.0, 130.0) if state == "breathe" else 0.0

func hand() -> Vector2:
	return Vector2(x + facing * 47.0, y - 52.0)

func holds() -> bool:
	return state == "bite" and alive()

## He pulled himself out of her hand.
func lets_go(world) -> void:
	if state == "bite":
		poise = tough * 0.5
		poise_rest = 300
		open_ticks = 70
		open(world)

func hooked() -> void:
	if state == "hook":
		set_state("pull")

func immune() -> bool:
	return lying() or state in ["sleep", "wake", "ring", "held", "flop"] or downed

func danger_in(p) -> int:
	match state:
		"crouch": return JUMP - t + 30
		"reach": return GRAB - t if t <= GRAB else -1
		"gulp": return GULP - t
		"throw": return THROW - t + int(maxf(0.0, absf(p.x - x) - 50.0) / 6.6) if t <= THROW else -1
	if state == "hook" and t <= 40:
		return 40 - t + int(maxf(0.0, absf(p.x - x) - 28.0) / 6.6)
	return super(p)

func parried(world) -> void:
	open_ticks = 80
	poise = maxf(poise, tough * 0.5) # the first one only shakes her
	if poise >= tough * 0.95 or act == "back" or state == "eat":
		open(world)
		return
	poise += tough * 0.5
	poise_rest = 480
	rest = 58
	vx = -facing * 60.0
	set_state("recover")

func take_critical(world, amount: float, dir: int) -> void:
	super(world, amount, dir)
	vx = 0.0
	wary = 240
	open_ticks = 110
	if alive() and state == "hurt":
		_next_phase()

func _second_life(world) -> void:
	phase = 4
	_moves()
	poise = 0.0
	throw_wait = 420
	jump_wait = 120
	fire_wait = 300
	grab_wait = 520
	coal_wait = 460
	hook_wait = 400
	world.heat.oven_on = true
	world.emit("flames", x, y - 50.0)

func _clear(world) -> void:
	world.heat.oven_on = false
	world.shots = world.shots.filter(func(s): return not s.kind in ["cleaver", "ham"])
	for e in world.enemies:
		if e != self and e.alive():
			e.die(world, 1, false)

func _next_phase() -> bool:
	var now := 3 if hp < max_hp * 0.33 else (2 if hp < max_hp * 0.66 else 1)
	if now <= phase:
		return false
	phase += 1
	_moves()
	poise = 0.0
	throw_wait = 160
	jump_wait = 260
	fire_wait = 120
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
	if _next_phase() or state == "open":
		return
	if state in ["gulp", "breathe"]:
		return
	poise += force
	poise_rest = 480
	if poise >= tough:
		open_ticks = 110
		open(world)

func call_help(_world) -> void:
	pass

func die(world, _dir: int, _heavy: bool) -> void:
	if _not_yet(world):
		_clear(world)
		return
	hp = 0.0
	vx = 0.0
	set_state("dead")
	world.shots = world.shots.filter(func(s): return not s.kind in ["cleaver", "ham"])
	world.emit("kill", x, y - h, 0.0, self)
	for e in world.enemies: # nobody left to cook for
		if e != self and e.alive():
			e.die(world, 1, false)
