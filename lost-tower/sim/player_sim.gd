extends "res://sim/body.gd"
## The hero. Every action costs stamina and, once started, has to be finished.

const Rules := preload("res://sim/rules.gd")
const Items := preload("res://sim/items.gd")
const Hero := preload("res://sim/hero.gd")

enum { LEFT = 1, RIGHT = 2, DOWN = 4, JUMP = 8, ATTACK = 16, ROLL = 32, DRINK = 64, HEAVY = 128, BLOCK = 256, SPRINT = 512, SKILL1 = 1024, SKILL2 = 2048, SKILL3 = 4096, SKILL4 = 8192, UP = 16384 }
const SKILLS := [SKILL1, SKILL2, SKILL3, SKILL4]
const BUFFER := 12
const RUN := 134.0
const SPRINT_SPEED := 198.0
const GUARD_SPEED := 58.0
const ROLL_TICKS := 26
const DRINK_TICKS := 44
const HURT_TICKS := 16
const BROKEN_TICKS := 58
const PARRY_TICKS := 18
const CRIT_HIT := 15    # when the blade goes in
const CRIT_TICKS := 46
const WRAPPED := 120    # ticks in silk. Every key pressed takes PULL of them away
const PULL := 9
const CLIMB := 74.0     # pixels a second on a ladder
const SLIP := 190.0     # and down, with the sprint key
const SWAT := 20        # a short blow from the ladder
const BREATH := 900.0   # ticks under water
const PASSAGE := 34     # through a mirror
const REACH := 32       # his hands over the edge of the water

var gear: Dictionary = Items.stats(Items.start_gear()) # everything the worn items give
var hp: float = gear.hp
var stamina: float = gear.stamina
var mana: float = gear.mana
var skill := ""      # the skill at work
var slammed := false # Burial came down
var iron := 0        # ticks of Iron Will left
var barrier := 0     # ticks of the Soul Barrier left
var flasks := Rules.FLASKS
var weapon := {"type": "weapon", "id": "shovel", "plus": 0}
var facing := 1
var state := "move"
var t := 0
var safe := 0
var prev := 0
var held := 0        # the keys of the last tick
var buffer := {JUMP: 0, ATTACK: 0, ROLL: 0, DRINK: 0, HEAVY: 0, SKILL1: 0, SKILL2: 0, SKILL3: 0, SKILL4: 0}
var coyote := 0
var rest := 0
var hit_ids := []
var act: Dictionary = Rules.move("shovel", "slash") # the attack that is playing
var chain := 0       # ticks left to continue the light chain
var step := 0        # which light attack of the chain comes next
var charge := 0      # ticks a heavy attack was held back
var parry_wait := 0  # a new parry is not possible yet
var keen := false    # this guard was raised in time to parry
var jolt := 0        # ticks since a blow landed on the shield, counting down
var tired := false   # ran out of breath: no sprinting for a moment
var victim = null    # the enemy of a critical attack
var behind := false  # that critical attack is a backstab
var landed := 99     # ticks since touching the ground
var land_speed := 0.0
var scorch := 0      # ticks until fire bites again
var inky := false    # stands in ink, and it holds him
var greasy := false  # stands on grease and slides
var jaws = null       # who holds him: then he hangs in a hand
var stuck := {}      # the web he stands in
var silk := 0        # ticks until he is free of the silk around him
var ladder := {}     # the one he climbs
var flung := 0       # ticks since a cap threw him: no key makes this jump lower
var rot := 0.0       # dust in his lungs, up to 100
var sick := 0        # ticks until he is well again
var climbed := 0.0   # how far, for his hands
var swat := 0        # ticks of a blow from the ladder
var air := 1.0       # what is left of his breath
var gone := false    # nothing is left of him: he fell into the dark
var out := -1        # the mirror where he comes out

## Put on other gear. Only the numbers matter here.
func wear(p_stats: Dictionary) -> void:
	gear = p_stats
	swim = clampf(gear.get("wade", 0.0) / 100.0, 0.0, 1.0)
	hp = minf(hp, gear.hp)
	stamina = minf(stamina, gear.stamina)
	mana = minf(mana, gear.mana)

func heavy_load() -> bool:
	return gear.load > Items.HEAVY

func roll_ticks() -> int:
	return ROLL_TICKS + 9 if heavy_load() else ROLL_TICKS

func set_state(s: String) -> void:
	state = s
	t = 0

func remember(bits: int) -> void:
	var pressed := bits & ~prev
	prev = bits
	for k: int in buffer:
		buffer[k] = BUFFER if pressed & k else maxi(0, buffer[k] - 1)

func spend(cost: float) -> void:
	stamina = maxf(0.0, stamina - cost)
	rest = 32
	if stamina <= 0.0:
		tired = true

func can_switch() -> bool:
	return state == "move"

func windup_ticks() -> int:
	return act.windup

## 0 to 1 through the recovery, negative before it.
func recovery() -> float:
	return (t - act.windup - act.active) / float(act.recover)

func sprinting() -> bool:
	return state == "move" and absf(vx) > RUN + 20.0

## How far away sleepers under water hear the hero. Nobody hears dry feet.
func noise() -> float:
	if wet <= 0.0:
		return 24.0
	if state == "roll" or landed < 3 or sprinting():
		return 180.0
	return 120.0 if absf(vx) > 70.0 or state == "attack" else 40.0

## The shield is up.
var pierced := 0     # ticks until the next bolt of a volley can find him

func covered() -> bool:
	return state == "guard" or (state == "attack" and act.name == "poke")

func tick(world, bits: int) -> void:
	t += 1
	safe = maxi(0, safe - 1)
	chain = maxi(0, chain - 1)
	rest = maxi(0, rest - 1)
	jolt = maxi(0, jolt - 1)
	parry_wait = maxi(0, parry_wait - 1)
	landed += 1
	iron = maxi(0, iron - 1)
	barrier = maxi(0, barrier - 1)
	flung = maxi(0, flung - 1)
	_ail(world)
	if state != "dead":
		mana = minf(gear.mana, mana + Rules.MANA + gear.mana * Rules.MANA_PART)
	if rest == 0:
		stamina = minf(gear.stamina, stamina + (Rules.REGEN_GUARD if covered() else Rules.REGEN) * (1.0 + gear.regen / 100.0) * (0.8 if heavy_load() else 1.0) * (0.55 if sick > 0 else 1.0))
	if stamina > 28.0:
		tired = false
	var dir := (1 if bits & RIGHT else 0) - (1 if bits & LEFT else 0)
	var slide := vx
	greasy = grounded and world.heat.slippery(x, y)
	stuck = world.webs.at(x, y) if grounded else {}
	inky = grounded and world.library.on and world.library.ink_at(x, y)
	match state:
		"move":
			if sunk:
				_swim(dir, bits)
			else:
				_walk(dir, bits)
			if _try_up(world, bits):
				pass
			elif _try_roll(world, dir) or _try_skill(world, dir) or _try_attack(world, dir) or _try_guard(bits):
				pass
			elif buffer[DRINK] > 0 and flasks > 0 and (hp < gear.hp or mana < gear.mana * 0.7) and grounded:
				buffer[DRINK] = 0
				set_state("drink")
		"attack":
			_attack(world, dir, bits)
		"skill":
			_skill(world, dir)
		"guard":
			_guard(world, dir, bits)
		"parry":
			vx *= 0.8
			if t >= 4 and (_try_attack(world, dir) or _try_roll(world, dir)):
				pass
			elif t >= PARRY_TICKS:
				set_state("move")
		"crit":
			_critical(world)
		"climb":
			_climb(world, dir, bits)
		"passage": # into one mirror and out of another
			vx = 0.0
			safe = maxi(safe, 2)
			if t == PASSAGE / 2:
				x = world.terrain.portals[out].x
				y = world.terrain.portals[out].y
				peak = y
				world.emit("passage_out", x, y - 30.0)
			if t >= PASSAGE:
				set_state("move")
		"roll":
			# fast at the start, easing out into a run
			var k := t / float(roll_ticks())
			vx = facing * lerpf(172.0 if heavy_load() else 262.0, 60.0 if heavy_load() else 105.0, k * k)
			if t >= roll_ticks() - 6 and _try_attack(world, dir):
				pass
			elif t >= roll_ticks():
				set_state("move")
		"drink":
			vx = move_toward(vx, dir * 38.0, 10.0)
			if t == 26:
				flasks -= 1
				_wash()
				hp = minf(gear.hp, hp + Rules.FLASK_HEAL)
				mana = minf(gear.mana, mana + Rules.FLASK_MANA)
				world.emit("heal", x, y - 40.0)
			if t >= DRINK_TICKS:
				set_state("move")
		"hurt":
			vx *= 0.92
			if t >= HURT_TICKS:
				set_state("move")
		"webbed": # every new key pulls at the silk
			vx = 0.0
			if jaws != null:
				if not jaws.holds():
					silk = 0
				else: # he hangs in her hand
					var at: Vector2 = jaws.hand()
					x = at.x
					y = at.y
					vy = 0.0
			for k: int in [LEFT, RIGHT, DOWN, JUMP, ATTACK, ROLL, HEAVY, BLOCK]:
				if bits & k and not held & k:
					silk -= PULL
					world.emit("web_pull", x, y - 24.0)
			silk -= 1
			if silk <= 0:
				safe = 24
				if jaws != null:
					safe = 40
					vy = -60.0
					vx = -facing * 120.0
					jaws.lets_go(world)
					jaws = null
					world.emit("broke_free", x, y - 24.0)
				else:
					world.emit("web_cut", x, y - 24.0)
				set_state("move")
		"broken":
			vx *= 0.88
			if t >= BROKEN_TICKS:
				set_state("move")
		"dead":
			vx *= 0.88
	held = bits
	if not stuck.is_empty(): # the web holds his feet
		if state == "roll":
			vx *= 0.55
		elif state != "hurt":
			vx = clampf(vx, -world.webs.SLOW, world.webs.SLOW)
		if state == "roll" and t == 12:
			world.webs.tear(world, stuck)
	if inky:
		if state == "roll":
			vx *= 0.55
		elif state != "hurt":
			vx = clampf(vx, -world.library.WADE, world.library.WADE)
	if greasy and not state in ["roll", "crit"] and not (state == "attack" and t == act.windup):
		vx = slide + (vx - slide) * lerpf(0.13, 1.0, clampf(gear.get("grip", 0.0) / 100.0, 0.0, 1.0)) # the feet do not hold
	# floaty at the top of a held jump, heavier on the way down
	weight = 1.0
	if not grounded:
		if absf(vy) < 60.0 and bits & JUMP:
			weight = 0.62
		elif vy > 0.0:
			weight = 1.28
		var lift: float = world.terrain.lift_at(x, y, world.ticks)
		if lift != 0.0 and state != "climb" and not sunk: # the pages carry him
			weight = 0.0
			lift += 70.0 if bits & DOWN else (-20.0 if bits & JUMP and lift < 0.0 else 0.0)
			vy = move_toward(vy, lift, 17.0)
	var was := grounded
	var speed := vy
	gust = world.terrain.wind_at(x, y, world.ticks) * (0.0 if state in ["dead", "climb", "passage"] else (0.35 if covered() else (0.6 if grounded else 1.0)))
	if grounded and state != "climb":
		gust += world.forge.belt_at(x, y)
	var steps: bool = state in ["roll", "hurt", "broken"] or state == "move" and bool(bits & (RIGHT if vx + gust > 0.0 else LEFT))
	careful = not steps and world.terrain.over_pit(x + signf(vx + gust) * 14.0) # no blow and no wind takes him into the dark
	if state == "climb":
		return
	if gone:
		return
	if not state in ["move", "attack"] or not sunk:
		sink = 26.0
	move(world.level, Rules.DT)
	_breathe(world)
	if ride != null:
		world.terrain.press(world, ride)
	if world.terrain.in_pit(x, y):
		_lost(world)
		return
	if tumble > world.terrain.FREE and state != "dead" and not (state == "skill" and skill == "burial"):
		_crash(world)
	if grounded and not was and speed > 60.0:
		landed = 0
		land_speed = speed
		world.emit("player_land", x, y, speed)

# --- rot ---------------------------------------------------------------------------

## Dust. A mask keeps most of it away.
func spoil(world, much: float) -> void:
	if sick > 0 or state == "dead":
		return
	var was := rot
	rot += much * (1.0 - minf(0.75, gear.get("mask", 0.0) / 100.0))
	if was < 50.0 and rot >= 50.0:
		world.emit("coughs", x, y - 40.0)
	if rot >= 100.0:
		rot = 100.0
		sick = world.garden.SICK
		world.emit("rotten", x, y - 40.0)

func _ail(world) -> void:
	if sick == 0 or state == "dead":
		return
	sick -= 1
	rot = 100.0 * sick / float(world.garden.SICK)
	if sick % 40 == 0:
		cut(world, gear.hp * world.garden.TOLL * 40.0 / world.garden.SICK)

func _wash() -> void:
	rot = 0.0
	sick = 0

# --- height and depth -------------------------------------------------------------

## The key that means "up" or "go in": a mirror, a font, a ladder.
func _try_up(world, bits: int) -> bool:
	if bits & UP and not held & UP and grounded:
		var i: int = world.terrain.portal_at(x, y)
		if i >= 0:
			out = world.terrain.portals[i].to
			vx = 0.0
			set_state("passage")
			world.emit("passage_in", x, y - 30.0)
			return true
		var font: Dictionary = world.terrain.font_at(x, y)
		if not font.is_empty():
			font.used = true
			flasks = maxi(flasks, mini(Rules.FLASK_MAX, flasks + world.terrain.SIP))
			hp = minf(gear.hp, hp + gear.hp * 0.25)
			_wash()
			mana = minf(gear.mana, mana + gear.mana * 0.5)
			world.emit("font", font.x, font.y - 34.0)
			return true
		var cup: Dictionary = world.cathedral.chalice_at(x, y)
		if not cup.is_empty():
			world.cathedral.drink(world, cup)
			return true
	var l := {}
	if bits & UP:
		l = world.terrain.ladder_at(x, y)
	elif bits & DOWN and not bits & JUMP and grounded:
		l = world.terrain.ladder_at(x, y, true)
	if l.is_empty():
		return false
	ladder = l
	vx = 0.0
	vy = 0.0
	swat = 0
	grounded = false
	set_state("climb")
	world.emit("rung", x, y)
	return true

## What he held on to is gone.
func let_go() -> void:
	vy = 20.0
	set_state("move")

func _climb(world, dir: int, bits: int) -> void:
	var way := (1 if bits & DOWN else 0) - (1 if bits & UP else 0)
	if ladder.has("w"):
		if swat == 0 and dir != 0:
			var to := x + dir * CLIMB * 0.9 * Rules.DT
			if (to - ladder.x) * dir > ladder.w * 0.5 - 4.0:
				var other: Dictionary = world.terrain.vine_at(to + dir * 5.0, y - 2.0, ladder)
				if not other.is_empty():
					ladder = other
				else:
					to = x
			climbed += absf(to - x)
			x = to
	else:
		x = move_toward(x, ladder.x, 3.5)
	if dir != 0:
		facing = dir
	swat = maxi(0, swat - 1)
	var fast := CLIMB if way < 0 or not bits & (SPRINT | ROLL) else SLIP
	if swat > 0:
		way = 0
	vx = 0.0
	vy = way * fast
	y += vy * Rules.DT
	climbed += absf(vy) * Rules.DT
	peak = y
	wet = soak(world.level)
	_breathe(world)
	if swat == 0 and buffer[ATTACK] > 0 and not _out_of_breath(world, ATTACK):
		buffer[ATTACK] = 0
		swat = SWAT
		hit_ids = []
		spend(13.0)
		world.emit("swing", x, y)
	if swat > 5 and swat < 13:
		world.player_strike(Rect2(x - 40.0, y - 64.0, 80.0, 70.0), 0.8, 8.0)
	if buffer[JUMP] > 0:
		buffer[JUMP] = 0
		buffer[ATTACK] = 0
		vy = -225.0
		vx = dir * 128.0
		coyote = 0
		set_state("move")
	elif ladder.has("w") and (y <= ladder.top and not ladder.get("ledge", false) or y >= ladder.bottom and ladder.get("hangs", false)): # the end of this one: is there another?
		var next: Dictionary = world.terrain.vine_at(x, y + (-3.0 if y <= ladder.top else 3.0), ladder)
		if not next.is_empty():
			ladder = next
		else:
			y = clampf(y, ladder.top, ladder.bottom)
			vy = 0.0
	elif ladder.has("far") and (y <= ladder.top or y >= ladder.bottom) and not world.terrain.floor_below(world.level, x, clampf(y, ladder.top, ladder.bottom), 5.0): # it is not there yet: he holds on
		y = clampf(y, ladder.top, ladder.bottom)
		vy = 0.0
	elif y <= ladder.top:
		y = ladder.top
		vy = 0.0
		firm = Vector2(x, y)
		set_state("move")
	elif y >= ladder.bottom:
		y = ladder.bottom
		vy = 0.0
		set_state("move")

func _swim(dir: int, bits: int) -> void:
	vx = move_toward(vx, dir * lerpf(98.0, 132.0, swim), 9.0)
	if dir != 0:
		facing = dir
	coyote = 0
	var head := wet - h
	if bits & (JUMP | UP):
		sink = -98.0
	elif bits & DOWN:
		sink = 104.0
	else:
		sink = -26.0 if head < 8.0 else 14.0 # near the surface the water carries him
	if head < 4.0 and buffer[JUMP] > 0: # out of the water, on the edge
		buffer[JUMP] = 0
		vy = -296.0

func _breathe(world) -> void:
	if state == "dead":
		return
	if wet > h - 2.0:
		var was := air
		air = maxf(0.0, air - (1.0 - 0.4 * swim) / BREATH)
		if air == 0.0 and world.ticks % 30 == 0:
			hp = maxf(0.0, hp - roundf(gear.hp * 0.08))
			world.emit("player_burn", x, y - 26.0, roundf(gear.hp * 0.08))
			if hp <= 0.0:
				set_state("dead")
				world.emit("player_dead", x, y)
		elif was > 0.3 and air <= 0.3:
			world.emit("no_air", x, y - 40.0)
	else:
		if air < 0.5 and wet > 0.0 and world.ticks % 32 == 0:
			world.emit("gasp", x, y - 40.0)
		air = minf(1.0, air + 1.0 / 60.0)

## The ground was far away. Who rolls as he lands keeps half of it.
func _crash(world) -> void:
	var part: float = world.terrain.hurt_of(tumble)
	var rolls: bool = buffer[ROLL] > 0 and part < 1.0
	if rolls:
		part *= 0.5
	var dmg := maxf(1.0, roundf(gear.hp * part))
	hp = maxf(0.0, hp - dmg)
	world.emit("crash", x, y, dmg)
	if hp <= 0.0:
		set_state("dead")
		world.emit("player_dead", x, y)
	elif not rolls:
		vx = 0.0
		set_state("hurt")

## Nobody finds him there. His grave is where he stood last.
func _lost(world) -> void:
	gone = true
	hp = 0.0
	vx = 0.0
	vy = 0.0
	if firm != Vector2.INF:
		x = firm.x
		y = firm.y
	set_state("dead")
	world.emit("lost", x, y)
	world.emit("player_dead", x, y)

func _walk(dir: int, bits: int) -> void:
	# the roll button also sprints while it stays pressed
	var fast: bool = dir != 0 and bits & (SPRINT | ROLL) and not tired and wade == 1.0 and gear.load <= 1.0 and (grounded or absf(vx) > RUN + 5.0)
	var goal := dir * (SPRINT_SPEED if fast else RUN) * (0.92 if heavy_load() else 1.0)
	var push := 17.0
	if dir == 0:
		push = 15.0 if grounded else 6.0
	elif vx * dir < 0.0:
		push = 26.0 # turning around is quick
	elif not grounded:
		push = 11.0
	elif absf(vx) >= RUN - 1.0:
		push = 7.0
	vx = move_toward(vx, goal, push)
	if fast and grounded:
		stamina = maxf(0.0, stamina - Rules.SPRINT_COST * Rules.DT)
		rest = maxi(rest, 12)
		if stamina <= 0.0:
			tired = true
	if dir != 0:
		facing = dir
	coyote = 7 if grounded else maxi(0, coyote - 1)
	if buffer[JUMP] > 0 and bits & DOWN and grounded:
		buffer[JUMP] = 0
		drop = 8
	elif buffer[JUMP] > 0 and coyote > 0:
		buffer[JUMP] = 0
		coyote = 0
		vy = -318.0 if stuck.is_empty() and not inky else (-215.0 if not inky else -262.0)
	if vy < -110.0 and not bits & JUMP and flung == 0:
		vy = lerpf(vy, -90.0, 0.35)

func _out_of_breath(world, key: int) -> bool:
	if stamina > 0.0:
		return false
	if buffer[key] == BUFFER:
		world.emit("tired", x, y - 50.0)
	return true

func _try_roll(world, dir: int) -> bool:
	if buffer[ROLL] == 0 or not (grounded or sunk) or _out_of_breath(world, ROLL):
		return false
	buffer[ROLL] = 0
	if dir != 0:
		facing = dir
	spend(Rules.ROLL_COST)
	chain = 0
	set_state("roll")
	return true

func _try_attack(world, dir: int) -> bool:
	if buffer[HEAVY] > 0 and not _out_of_breath(world, HEAVY):
		if dir != 0:
			facing = dir
		_begin(world, Rules.WEAPONS[weapon.id].heavy if grounded or sunk else "jump")
		return true
	if buffer[ATTACK] == 0 or _out_of_breath(world, ATTACK):
		return false
	var running := sprinting() and grounded
	if dir != 0:
		facing = dir
	if grounded and _try_critical(world):
		return true
	var light: Array = Rules.WEAPONS[weapon.id].light
	if running:
		_begin(world, Rules.WEAPONS[weapon.id].run)
	else:
		step = (step + 1) % light.size() if chain > 0 else 0
		_begin(world, light[step])
	return true

func _begin(world, name: String) -> void:
	buffer[ATTACK] = 0
	buffer[HEAVY] = 0
	act = Rules.move(weapon.id, name)
	if gear.speed > 0.0: # quick hands
		act = act.duplicate()
		act.windup = maxi(3, roundi(act.windup / (1.0 + gear.speed / 100.0)))
		act.recover = maxi(5, roundi(act.recover / (1.0 + gear.speed / 100.0)))
	chain = 0
	charge = 0
	hit_ids = []
	spend(act.cost)
	set_state("attack")
	if name == "jump":
		vy = minf(vy, -110.0) # a short hang before coming down
	world.emit("swing", x, y)

func _attack(world, dir: int, bits: int) -> void:
	var wind: int = act.windup
	if act.name == "jump":
		if t >= wind and not grounded: # stays dangerous until it lands
			t = wind
			vy = maxf(vy, 340.0)
		elif t == wind or (t > wind and landed == 1):
			world.emit("plunge", x + facing * 20.0, y)
		if grounded:
			vx = move_toward(vx, 0.0, 12.0)
	elif t < wind:
		vx = move_toward(vx, facing * 60.0 if act.name == Rules.WEAPONS[weapon.id].run else dir * 30.0, 9.0 if grounded else 2.0)
	elif t == wind and act.charge and bits & HEAVY and charge < Rules.CHARGE_TICKS + 24:
		charge += 1
		t -= 1
		vx = move_toward(vx, 0.0, 12.0)
		rest = 34
		if charge == Rules.CHARGE_TICKS:
			world.emit("charged", x, y - 60.0)
	elif t == wind:
		vx = facing * act.lunge
		if act.spell != "":
			world.cast(act.spell, act.dmg, act.force, clampf(charge / float(Rules.CHARGE_TICKS), 0.0, 1.0))
	else:
		vx = move_toward(vx, 0.0, 8.5 if grounded else 2.0)
	if t >= wind and t < wind + act.active and act.spell == "":
		var full := clampf(charge / float(Rules.CHARGE_TICKS), 0.0, 1.0)
		var top: float = act.top
		world.player_strike(Rect2(x - 6.0 if facing > 0 else x - act.reach, y - top, act.reach + 6.0, act.tall),
			act.dmg * (1.0 + full * Rules.CHARGE_DMG), act.force * (1.0 + full * Rules.CHARGE_FORCE), act.heavy, act.name == "kick")
	var r := recovery()
	if r < 0.0:
		return
	chain = 16 if not act.heavy else 0
	if act.name == "poke" and bits & BLOCK:
		if r >= act.next and buffer[ATTACK] > 0 and not _out_of_breath(world, ATTACK):
			_begin(world, "poke")
		elif r >= 1.0:
			set_state("guard")
			keen = false
		return
	if r >= act.free and (_try_roll(world, dir) or _try_skill(world, dir) or _try_guard(bits)):
		return
	if r >= act.next and _try_attack(world, dir):
		return
	if r >= 1.0 or (r >= Rules.CANCEL_MOVE and (dir != 0 or buffer[JUMP] > 0)):
		set_state("move")
		_walk(dir, bits)

# --- skills ---------------------------------------------------------------------

## Can he cast it now? "" when he can, or why not.
func skill_block(name: String) -> String:
	if name == "" or gear.level < Hero.SKILLS[name].level:
		return "level"
	return "mana" if mana < Hero.SKILLS[name].mana else ""

func _try_skill(world, dir: int) -> bool:
	for i in SKILLS.size():
		var key: int = SKILLS[i]
		if buffer[key] == 0:
			continue
		var fresh: bool = buffer[key] == BUFFER
		var name := Hero.skill_of(gear.cls, i + 1)
		var why := skill_block(name)
		if why != "":
			if fresh:
				world.emit("no_" + why, x, y - 50.0)
			buffer[key] = 0
			continue
		if not (grounded or sunk and name != "burial") and name != "blink":
			continue
		buffer[key] = 0
		if dir != 0:
			facing = dir
		mana -= Hero.SKILLS[name].mana
		skill = name
		chain = 0
		hit_ids = []
		set_state("skill")
		world.emit("skill_" + name, x, y)
		return true
	return false

func _skill(world, dir: int) -> void:
	var s: Dictionary = Hero.SKILLS[skill]
	vx *= 0.8
	match skill:
		"whirl":
			vx = dir * 70.0
			if t >= s.at and t < s.at + 9:
				var far: float = Rules.WEAPONS[weapon.id].reach + 12.0
				world.skill_strike(Rect2(x - far, y - 56.0, far * 2.0, 54.0), s.power, 22.0, true)
		"wave":
			if t == s.at:
				world.cast("stones", s.power, 34.0)
				world.emit("slam", x + facing * 24.0, y)
		"iron":
			if t == s.at: iron = s.lasts
		"barrier":
			if t == s.at: barrier = s.lasts
		"burial":
			if t == 5:
				vy = -345.0
				slammed = false
			if t > 5 and not slammed:
				vx = facing * 135.0
				safe = maxi(safe, 2)
				if t >= s.at:
					vy = maxf(vy, 460.0)
				if t > 8 and grounded:
					slammed = true
					t = s.at
					world.skill_strike(Rect2(x - 78.0, y - 60.0, 156.0, 62.0), s.power, 60.0, true)
					world.emit("slam", x, y)
					world.emit("burial", x, y)
			if slammed and t >= s.at + 22 or t > 240:
				set_state("move")
			return
		"pillar":
			if t == s.at:
				world.cast("pillar", s.power, 18.0)
		"blink":
			safe = maxi(safe, 6)
			vx = 0.0
			vy = 0.0
			if t == s.at:
				var way := dir if dir != 0 else facing
				world.emit("blink_out", x, y - 24.0)
				var firm_x := x if world.terrain.over_pit(x) == false else INF # he does not come out over the dark, when there is a stone on the way
				for i in 30:
					var next := Rect2(x + way * 4.0 - w * 0.5, y - h, w, h - 2.0)
					if next.position.x < 6.0 or next.end.x > world.level.width - 6.0 or world.level.solids.any(func(q): return q.intersects(next)):
						break
					x += way * 4.0
					if not world.terrain.over_pit(x) or Terrain.floor_below(world.level, x, y, 60.0) and Terrain.floor_below(world.level, x + way * 10.0, y, 60.0):
						firm_x = x
				if firm_x != INF:
					x = firm_x
				world.emit("blink_in", x, y - 24.0)
		"frost":
			if t == s.at:
				world.frost(s.power)
	if t >= s.at + 5 and buffer[ROLL] > 0 and _try_roll(world, dir):
		return
	if t >= s.ticks:
		set_state("move")

## What is left of a blow after his spells. The rest was taken by his mana.
func _soak(dmg: float) -> float:
	if iron > 0:
		dmg *= 0.67
	if barrier > 0:
		var part := minf(mana, dmg * 0.5)
		mana -= part
		dmg -= part
		if mana <= 0.0:
			barrier = 0
	return maxf(1.0, roundf(dmg))

# --- the shield ---------------------------------------------------------------

func _try_guard(bits: int) -> bool:
	if not bits & BLOCK or not grounded:
		return false
	keen = parry_wait == 0
	parry_wait = Rules.PARRY_WAIT
	set_state("guard")
	return true

## Keeps facing the enemy, so you can step back behind the shield.
func _guard(world, dir: int, bits: int) -> void:
	vx = move_toward(vx, dir * GUARD_SPEED, 14.0)
	if _try_roll(world, dir):
		return
	if buffer[HEAVY] > 0 and _try_attack(world, 0):
		return
	if buffer[ATTACK] > 0:
		if _try_critical(world):
			return
		if not _out_of_breath(world, ATTACK):
			_begin(world, "poke" if Rules.WEAPONS[weapon.id].get("poke", false) else "kick")
			return
	if not bits & BLOCK and t >= 8 or not grounded or buffer[JUMP] > 0:
		set_state("move")

# --- critical attacks ---------------------------------------------------------

## Close enough to an enemy that is open, or right behind one.
func can_critical(e) -> bool:
	var dx: float = e.x - x
	return e.alive() and dx * facing > -4.0 and absf(e.y - y) < 26.0 and absf(dx) < 44.0 + e.w * 0.5 and (e.state == "open" or e.back_open(facing))

## A backstab, or a riposte on an enemy that was opened.
func _try_critical(world) -> bool:
	for e in world.enemies:
		if not can_critical(e):
			continue
		behind = e.state != "open"
		victim = e
		buffer[ATTACK] = 0
		buffer[HEAVY] = 0
		chain = 0
		act = Rules.move(weapon.id, "slash")
		spend(act.cost)
		e.hold()
		set_state("crit")
		return true
	return false

func _critical(world) -> void:
	var there: bool = victim != null and victim.state == "held"
	if t < CRIT_HIT and there:
		vx = clampf((victim.x - facing * (18.0 + victim.w * 0.5) - x) * 9.0, -130.0, 130.0)
	else:
		vx = 0.0
	if t == CRIT_HIT and there:
		var times: float = Rules.WEAPONS[weapon.id].crit * (Rules.BACKSTAB if behind else 1.0) * (1.0 + gear.dmg / 100.0) * (1.0 + gear.crit / 100.0) * world.cathedral.power()
		victim.take_critical(world, roundf(Rules.damage_of(weapon) * times), facing)
	if t >= CRIT_TICKS:
		victim = null
		safe = maxi(safe, 12)
		set_state("move")

# --- being hit ----------------------------------------------------------------

## Silk all around him.
func tie_up(world) -> void:
	vx = 0.0
	vy = 0.0
	safe = 0
	silk = WRAPPED
	set_state("webbed")
	world.emit("wrapped", x, y - 24.0)

## A hand has him.
func caught(world, by) -> void:
	tie_up(world)
	jaws = by

## Teeth. He cannot roll out of them.
func bitten(world, dmg: float) -> void:
	dmg = _soak(roundf(dmg * Items.armor_cut(gear.armor)))
	hp = maxf(0.0, hp - dmg)
	world.emit("player_hit", x, y - 26.0, dmg)
	if hp <= 0.0:
		jaws = null
		set_state("dead")
		world.emit("player_dead", x, y)

func burns() -> bool:
	return not state in ["dead", "crit"] and not (state == "roll" and t >= 2 and t <= 19)

## Fire bites through every shield, but it does not push.
func burn(world, dmg: float) -> void:
	dmg = _soak(roundf(dmg * (1.0 - clampf(gear.get("fire", 0.0) / 100.0, 0.0, 0.75))))
	hp = maxf(0.0, hp - dmg)
	world.emit("player_burn", x, y - 26.0, dmg)
	if hp <= 0.0:
		set_state("dead")
		world.emit("player_dead", x, y)

## Splinters under his feet, or his own blow that came back. It never kills.
func cut(world, dmg: float) -> void:
	dmg = minf(hp - 1.0, _soak(dmg))
	if dmg >= 1.0:
		hp -= dmg
		world.emit("player_cut", x, y - 6.0, dmg)

## Returns true if the attack reached the hero, even if it was blocked or parried.
## kind: "" can be blocked and parried, "heavy" only blocked, "shot" flies, "wave" runs under a shield.
func take_hit(world, dmg: float, dir: int, by = null, kind := "") -> bool:
	if state in ["dead", "crit", "parry"] or safe > 0 or (state == "roll" and t >= 2 and t <= 19):
		return false
	dmg = roundf(dmg * Items.armor_cut(gear.armor) * world.cathedral.frail())
	if by != null and (by.ghost or by.species == "king"):
		dmg = roundf(dmg * (1.0 - clampf(gear.get("dead", 0.0) / 100.0, 0.0, 0.6)))
	if covered() and dir == -facing and kind != "wave":
		if state == "guard" and keen and t <= gear.parry and kind != "heavy":
			set_state("parry")
			rest = 0
			world.freeze = 7
			world.emit("parry", x + facing * 18.0, y - 32.0)
			if by != null:
				by.parried(world)
			return true
		spend((Rules.BLOCK_COST + dmg * Rules.BLOCK_COST_DMG) * gear.guard)
		hp = maxf(1.0, hp - roundf(dmg * (1.0 - gear.block)))
		vx = dir * (70.0 + dmg * 3.0)
		jolt = 10
		world.freeze = 4
		world.emit("guarded", x + facing * 14.0, y - 30.0, roundf(dmg * (1.0 - gear.block)))
		if stamina <= 0.0:
			set_state("broken")
			world.emit("guard_broken", x, y - 40.0)
		return true
	dmg = _soak(dmg)
	hp -= dmg
	world.emit("player_hit", x, y - 26.0, dmg)
	if hp > 0.0 and by != null and by.nibble:
		safe = 24
		return true
	world.freeze = 4
	if hp > 0.0 and (iron > 0 or state == "skill" and skill in ["whirl", "burial"] or state == "attack" and act.armor and t >= act.windup / 3 and recovery() < 0.0):
		safe = 20 # a heavy weapon keeps swinging
		return true
	safe = 42
	chain = 0
	vx = dir * 165.0
	vy = -95.0
	if hp <= 0.0:
		hp = 0.0
		set_state("dead")
		world.emit("player_dead", x, y)
	else:
		set_state("hurt")
	return true
