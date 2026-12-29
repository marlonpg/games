extends "res://sim/enemy_sim.gd"
## What bats, ravens and lampreys share: they need no ground. They circle, cry, and come at you in one straight line.
## Strike them when they come, or raise the shield: a parried one falls out of the air.

var act := "swoop"
var fast := 290.0      # of the attack
var calm := 90.0       # around him
var sight := 210.0
var long := 34         # ticks of the attack
var rest := 54
var high := 64.0       # how far over him it circles
var wide := 74.0
var many := 2          # so many of a kind attack at once
var cry := "screech"
var nest := Vector2.INF

func tick(world) -> void:
	clock()
	flies = true
	if nest == Vector2.INF:
		nest = Vector2(x, y)
	var p = world.player
	var to := Vector2(p.x - x, p.y - 16.0 - y)
	weight = 1.0 if state in ["open", "held", "dead", "drop"] else 0.0
	if not common(world):
		match state:
			"idle":
				vx = 0.0
				vy = 0.0
				if to.length() < sight and p.state != "dead":
					set_state("chase")
					cooldown = world.rng.randi_range(20, 60)
					world.emit(cry, x, y)
			"chase":
				_circle(world, p, to)
			"windup":
				vx *= 0.8
				vy = lerpf(vy, -26.0, 0.1)
				face(to.x)
				if t >= windup:
					struck = false
					var way := to.normalized()
					vx = way.x * fast
					vy = way.y * fast
					set_state("leap")
					world.emit("flap", x, y)
			"leap":
				strike(world, rect().grow(5.0), 1.0, _kind())
				if struck and t > 2:
					_bites(world, p)
				if t >= long or blocked or grounded and t > 6:
					set_state("recover")
			"recover": # up again: now it can be hit
				vx = move_toward(vx, 0.0, 9.0)
				vy = lerpf(vy, -46.0, 0.08)
				if t >= rest:
					cooldown = world.rng.randi_range(30, 90)
					set_state("chase")
	elif state == "hurt":
		vy *= 0.88
	if state == "leap":
		grounded = false
	if weight == 0.0: # a ledge does not stop what flies
		drop = 2
	move(world.level, Rules.DT)

func _kind() -> String:
	return ""

func _bites(_world, _p) -> void:
	t = maxi(t, long - 6)

func _circle(world, p, to: Vector2) -> void:
	face(to.x)
	if p.state == "dead":
		to = nest - Vector2(x, y)
	var turn: float = world.ticks * 0.035 + id * 2.1
	var goal := Vector2(p.x + cos(turn) * wide, p.y - 16.0 - high + sin(turn * 1.7) * 18.0) - Vector2(x, y)
	if p.state == "dead":
		goal = to
	var way := goal.limit_length(calm)
	vx = move_toward(vx, way.x, 9.0)
	vy = move_toward(vy, way.y, 9.0)
	if cooldown > 0 or p.state == "dead" or to.length() > 170.0 or to.length() < 34.0 or world.terrain.over_pit(p.x): # one danger at a time
		return
	var busy: int = world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state in ["windup", "leap"]).size()
	if busy >= many:
		cooldown = 14
		return
	_attack(world, p)

func _attack(world, _p) -> void:
	leap_speed = fast
	set_state("windup")
	world.emit(cry, x, y)

func contact_in(p) -> int:
	if _kind() != "" or not state in ["windup", "leap"] or state == "leap" and struck:
		return -1
	return maxi(0, windup - t if state == "windup" else 0) + int(maxf(0.0, Vector2(p.x - x, p.y - 16.0 - y).length() - 16.0) / (fast * Rules.DT))

func danger_in(p) -> int:
	if _kind() == "" or not state in ["windup", "leap"] or state == "leap" and struck:
		return -1
	return maxi(0, windup - t if state == "windup" else 0) + int(maxf(0.0, Vector2(p.x - x, p.y - 16.0 - y).length() - 16.0) / (fast * Rules.DT))

func parried(world) -> void:
	vx = -facing * 60.0
	vy = -40.0
	open(world)

func call_help(_world) -> void:
	pass
