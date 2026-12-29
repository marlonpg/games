extends "res://sim/enemy_sim.gd"
## What the monsters of the Bone Kitchens share: one table with all their attacks, read by the simulation, the flash and
## the bot. wind, hit: ticks. kind: "" can be parried, "heavy" cannot. leap, up: it jumps. next: [attack, chance in 100].

const BLOW := {"wind": 30, "hit": 6, "reach": 50.0, "tall": 0.0, "low": 4.0, "dmg": 1.0, "kind": "", "rest": 40, "push": 110.0, "both": false, "leap": 0.0, "up": 0.0, "next": [], "steps": 12}
var attacks := {}
var act := ""
var rest := 40
var sight := 240.0
var call_sound := ""

func blow(name := "") -> Dictionary:
	return BLOW.merged(attacks.get(act if name == "" else name, {}), true)

func start(world, name: String) -> void:
	act = name
	var a := blow()
	windup = a.wind
	leap_speed = a.leap
	struck = false
	set_state("windup")
	if call_sound != "":
		world.emit(call_sound, x, y)

func tick(world) -> void:
	clock()
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	if _again(world):
		move(world.level, Rules.DT)
		return
	_always(world, p)
	if not common(world):
		match state:
			"idle":
				vx = 0.0
				if near < sight and absf(p.y - y) < 130.0 and p.state != "dead":
					if call_sound != "":
						world.emit(call_sound, x, y)
					set_state("chase")
			"chase":
				if p.state == "dead":
					vx = 0.0
				else:
					_hunt(world, p, dx, near)
			"windup":
				vx *= 0.7
				if t >= windup:
					var a := blow()
					struck = false
					if a.leap > 0.0:
						vx = facing * a.leap
						vy = a.up
						set_state("leap")
					else:
						vx = facing * a.push
						set_state("strike")
					_lands(world, p)
			"strike":
				var a := blow()
				vx *= 0.86 if a.hit < 12 else 0.985
				if t <= a.hit and near >= a.get("hollow", 0.0): # who stands under the chain is not hit
					var tall: float = a.tall if a.tall > 0.0 else h * 0.95
					strike(world, Rect2(x - a.reach, y - tall, a.reach * 2.0, tall - a.low) if a.both else ahead(a.reach, tall, a.low), a.dmg, a.kind)
				if t >= maxi(a.steps, a.hit + 2):
					if not a.next.is_empty() and world.rng.randi_range(1, 100) <= a.next[1]:
						face(dx)
						start(world, a.next[0])
					else:
						rest = a.rest
						set_state("recover")
			"leap":
				var a := blow()
				strike(world, rect().grow(4.0), a.dmg, a.kind)
				if grounded and t > 4:
					rest = a.rest
					if a.next.is_empty() or world.rng.randi_range(1, 100) > a.next[1]:
						set_state("recover")
					else:
						face(dx)
						start(world, a.next[0])
			"recover":
				vx *= 0.82
				if t >= rest:
					cooldown = world.rng.randi_range(10, 40)
					set_state("chase")
			_:
				_special(world, p, dx, near)
	move(world.level, Rules.DT)

func _always(_world, _p) -> void: pass
func _hunt(_world, _p, _dx: float, _near: float) -> void: pass
func _special(_world, _p, _dx: float, _near: float) -> void: pass
## The moment a blow comes out.
func _lands(_world, _p) -> void: pass

## Walks to the hero, climbs steps and jumps up to him. stop: how close it wants to be.
func follow(p, dx: float, near: float, stop: float, fast: float) -> void:
	face(dx)
	vx = move_toward(vx, facing * fast if near > stop else 0.0, 16.0)
	if not grounded:
		return
	if blocked:
		vy = -300.0
	elif p.y < y - 36.0 and near < 80.0 and t % 46 == 0:
		vy = -310.0
	elif p.y > y + 30.0 and p.grounded:
		drop = 8

func level_with(p) -> bool:
	return grounded and cooldown == 0 and absf(p.y - y) < 48.0

func contact_in(p) -> int:
	return super(p) if blow().kind == "" and state in ["windup", "leap"] else -1

func danger_in(p) -> int:
	if state != "windup" or blow().kind == "":
		return -1
	return charge_in(p, windup - t, blow().push, blow().reach) if blow().hit >= 12 else windup - t

func steady() -> bool:
	return state == "leap" or super()

func help(world, kind: String, sides: Array) -> void:
	for side in sides:
		world.spawn(kind, clampf(x + side * 90.0, 40.0, world.level.width - 40.0), 70.0, "drop", "minion")

func call_help(world) -> void:
	help(world, species, [-1, 1])
