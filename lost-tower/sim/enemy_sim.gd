extends "res://sim/body.gd"
## What every enemy shares: health, staggering, death and calling for help.

const Rules := preload("res://sim/rules.gd")

var id := 0
var species := "spider"
var role := "normal" # normal, minion, robber, elite, boss
var power := 1
var hp := 1.0
var max_hp := 1.0
var dmg := 1.0
var speed := 50.0
var windup := 30
var facing := -1
var state := "idle"
var t := 0
var cooldown := 0
var poise := 0.0     # force taken lately
var poise_rest := 0
var tough := 8.0     # force that breaks its poise
var stagger := 16
var hurt_ticks := 16
var open_ticks := 105
var downed := false  # knocked down by a critical attack, cannot be hit again yet
var leap_speed := 0.0 # it jumps at you, so its hit comes later than its warning
var bones := false   # a blunt weapon breaks it, a point goes between the ribs
var spine := false   # can be stabbed in the back
var summons := 0
var struck := false
var flash := 0
var raised := false  # a Cantor sang it awake
var scorch := 0      # ticks until fire bites again
var fireproof := false
var flies := false   # wings or fins: it needs no ground
var choke := 0       # ticks in deep water, for who cannot swim
var nibble := false # its bite hurts, but does not throw anybody back
var behind := 0     # ticks since he left it behind
var ghost := false   # it died long ago
var rested := false  # nothing calls it back a second time
var frozen := 0      # ticks in the ice: it does not move

## The same monster is as strong on every floor: a floor gets harder through more of them, or through a new kind.
func setup(p_role: String, p_power: int) -> void:
	role = p_role
	power = p_power
	_body(role == "elite")
	var scale: Dictionary = Rules.ELITE[power]
	var level: int = Rules.MONSTER_LEVEL.get(species, 1) - 1
	max_hp = roundf(max_hp * scale.hp * (1.0 + level * Rules.GROW_HP))
	if role == "minion" and species != "spider":
		max_hp = roundf(max_hp * 0.5)
		dmg *= 0.7 # whoever is called by a boss
	hp = max_hp
	hurt_ticks = stagger
	if role == "elite":
		tough = 52.0 + power * 6.0
		open_ticks = 85
	dmg *= scale.dmg * (1.0 + level * Rules.GROW_DMG)

## Against a hero below its level.
func outrank(hero_level: int, at := 0) -> void:
	var above := maxi(0, (Rules.MONSTER_LEVEL.get(species, 1) if at == 0 else at) - hero_level - Rules.ABOVE_FREE)
	max_hp = roundf(max_hp * (1.0 + above * Rules.ABOVE_HP))
	hp = max_hp
	dmg *= 1.0 + above * Rules.ABOVE_DMG

## Dead, and called back to the last floors: the same moves with other numbers. much: health and damage, times so much.
func haunt(much: Array) -> void:
	ghost = true
	max_hp = roundf(max_hp * much[0])
	hp = max_hp
	dmg *= much[1]

## Size and base numbers. Each species fills this in.
func _body(_big: bool) -> void:
	pass

func title() -> String:
	return "Elite %s  %dx" % [Rules.SPECIES[species], power]

func set_state(s: String) -> void:
	if state == "hurt":
		hurt_ticks = stagger
		downed = false
	state = s
	t = 0

func alive() -> bool:
	return state != "dead"

func clock() -> void:
	t += 1
	flash = maxi(0, flash - 1)
	cooldown = maxi(0, cooldown - 1)
	poise_rest = maxi(0, poise_rest - 1)
	if poise_rest == 0:
		poise = 0.0

func tick(_world) -> void:
	pass

# --- some bosses get up again, as something else --------------------------------
const FALLEN := 150  # ticks he believes that it is over
const RISE := 120
var lives := 0       # how often it gets up again
var rebirth := 0.6   # the health it has then, as a share of the first

func lying() -> bool:
	return state in ["fallen", "rises"]

## Called first when it dies. True: not yet.
func _not_yet(world) -> bool:
	if lives <= 0:
		return false
	lives -= 1
	hp = 0.0
	vx = 0.0
	set_state("fallen")
	world.player.flasks = maxi(world.player.flasks, mini(Rules.FLASK_MAX, world.player.flasks + 1)) # there is time to breathe
	world.emit("falls", x, y - h * 0.5, 0.0, self)
	return true

## True while it lies there or gets up.
func _again(world) -> bool:
	if not lying():
		return false
	vx = 0.0
	if state == "fallen" and t >= FALLEN:
		max_hp = roundf(max_hp * rebirth)
		_second_life(world)
		set_state("rises")
		world.emit("gets_up", x, y - h * 0.5, 0.0, self)
	elif state == "rises":
		face(world.player.x - x)
		hp = maxf(1.0, roundf(max_hp * minf(1.0, t / 90.0)))
		if t == 60:
			world.emit("roar", x, y - 80.0)
		if t >= RISE:
			hp = max_hp
			cooldown = 16
			set_state("chase")
	return true

## What changes: its phase, its blows.
func _second_life(_world) -> void:
	pass

func face(dx: float) -> void:
	if absf(dx) > 4.0:
		facing = 1 if dx > 0.0 else -1

## A hit box in front of the enemy, from its center.
func ahead(reach: float, top: float, bottom := 2.0) -> Rect2:
	return Rect2(x - 6.0 if facing > 0 else x - reach, y - top, reach + 6.0, top - bottom)

## kind: see take_hit in player_sim.gd
func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	if not struck and box.intersects(world.player.rect()):
		struck = world.player.take_hit(world, dmg * scale, facing, self, kind)

## States that work the same for everyone. Returns true if it handled the state.
func common(world) -> bool:
	match state:
		"drop":
			vx = 0.0
			if grounded:
				set_state("recover")
				world.emit("land", x, y)
		"hurt":
			vx *= 0.88
			if t >= hurt_ticks:
				set_state("chase")
		"open": # defenceless: a light attack is a critical one
			vx *= 0.86
			if t >= open_ticks:
				cooldown = 12
				set_state("chase")
		"held":
			vx = 0.0
			if t >= 60:
				set_state("chase")
		"dead":
			vx *= 0.9
		_:
			return false
	return true

## Is he safe from bolts that fall from above?
func shelter() -> bool:
	return false

func immune() -> bool:
	return state == "held" or downed or (role == "elite" and state == "drop")

## Moments in which hits take only half the poise. Big ones hold on while they attack.
func steady() -> bool:
	return role == "elite" and not state in ["idle", "chase", "turn", "recover", "hurt", "open"]

## Its guard, poise or attack was broken.
func open(world) -> void:
	poise = 0.0
	set_state("open")
	world.emit("open", x, y - h, 0.0, self)

func parried(world) -> void:
	vx = -facing * 110.0
	if grounded:
		vy = -50.0
	open(world)

## Is the hero, who looks towards dir, standing at its back?
func back_open(dir: int) -> bool:
	return spine and facing == dir and grounded and state in ["idle", "chase", "turn", "windup", "strike", "recover"]

## Ticks until its attack reaches the hero, or -1 if no attack is coming. The warning flash follows it.
func contact_in(p) -> int:
	if not state in ["windup", "leap"] or (state == "leap" and struck):
		return -1
	var left := windup - t if state == "windup" else 0
	if leap_speed > 0.0:
		left += int(maxf(0.0, absf(p.x - x) - (w + p.w) * 0.5 - 3.0) / (leap_speed * wade * Rules.DT))
	return left

## Ticks until an attack that cannot be parried reaches the hero, or -1. The red flash follows it.
func danger_in(_p) -> int:
	return -1

## The same for a charge that starts in some ticks and then runs at him.
func charge_in(p, wait: int, fast: float, reach := 3.0) -> int:
	return wait + 2 + int(maxf(0.0, absf(p.x - x) - (w + p.w) * 0.5 - reach) / (fast * wade * Rules.DT))

func hold() -> void:
	vx = 0.0
	set_state("held")

func take_critical(world, amount: float, dir: int) -> void:
	hp -= amount
	flash = 8
	world.freeze = 9
	world.emit("crit", x, y - h * 0.6, amount, self)
	if hp <= 0.0:
		die(world, dir, true)
		return
	vx = dir * 150.0
	set_state("hurt")
	hurt_ticks = 48
	downed = true
	_wounded(world)

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if immune():
		return
	hp -= amount
	flash = 6
	world.emit("hit", x, y - h * 0.6, amount, self)
	world.freeze = 6 if heavy else 3
	if hp <= 0.0:
		die(world, dir, heavy)
		return
	_wounded(world)
	if state == "open":
		return
	poise += force * (0.5 if steady() else 1.0)
	poise_rest = 150
	if poise >= tough:
		if role == "elite":
			open(world)
			return
		poise = 0.0
		vx = dir * (190.0 if heavy or kick else 130.0)
		set_state("hurt")
		hurt_ticks = roundi(stagger * 1.6) if heavy else stagger

## Fire does not push and does not stagger.
func burn(world, amount: float) -> void:
	if immune():
		return
	hp -= maxf(1.0, roundf(amount))
	flash = 4
	world.emit("singe", x, y - h * 0.4, amount, self)
	if hp <= 0.0:
		die(world, -facing, false)

func _wounded(world) -> void:
	if role == "elite" and power >= 5 and ((summons == 0 and hp < max_hp * 0.65) or (summons == 1 and hp < max_hp * 0.3)):
		summons += 1
		call_help(world)
		world.emit("summon", x, y)

func die(world, dir: int, _heavy: bool) -> void:
	hp = 0.0
	vx = dir * 90.0
	vy = -120.0
	set_state("dead")
	world.emit("kill", x, y - h, 0.0, self)

func call_help(world) -> void:
	world.spawn(species, clampf(x - facing * 90.0, 40.0, world.level.width - 40.0), 70.0, "drop", "minion")
