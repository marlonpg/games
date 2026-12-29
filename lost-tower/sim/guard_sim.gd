extends "res://sim/enemy_sim.gd"
## Its shield stops light hits from the front. Break it with a heavy attack, a kick or many light ones,
## parry its sword, or get behind it. From 3x the Elite dashes.

var again := false
var dash_wait := 130
var shield := 36.0  # force the shield can still take
var shield_max := 36.0
var shield_rest := 0
var post := 0.0      # it walks up and down here until it sees you

func _body(big: bool) -> void:
	species = "guard"
	w = 30.0 if big else 18.0
	h = 76.0 if big else 48.0
	max_hp = 62.0
	dmg = 20.0
	speed = 44.0
	windup = 28
	tough = 18.0
	open_ticks = 80
	spine = true
	if big:
		shield_max = 60.0
		shield = 60.0
		speed = 62.0
		windup = 30
		if power >= 4:
			speed = 82.0
			windup = 24

func tick(world) -> void:
	clock()
	dash_wait = maxi(0, dash_wait - 1)
	shield_rest = maxi(0, shield_rest - 1)
	if shield_rest == 0:
		shield = shield_max
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if not common(world):
		match state:
			"idle":
				_patrol(world)
				# it hears you behind it only when you are close, or run
				var sees: float = 220.0 if dx * facing > 0.0 else (150.0 if p.sprinting() else 30.0)
				if near < sees and absf(p.y - y) < 120.0 and p.state != "dead":
					world.emit("clank", x, y)
					set_state("chase")
			"chase":
				if p.state == "dead":
					set_state("idle")
				elif near > 8.0 and dx * facing < 0.0:
					set_state("turn")
				else:
					vx = facing * speed if near > 40.0 else 0.0
					if grounded and blocked:
						vy = -290.0
					elif grounded and p.y > y + 30.0 and p.grounded:
						drop = 8
					if grounded and cooldown == 0 and absf(p.y - y) < 50.0:
						if near < (88.0 if big else 58.0):
							again = world.rng.randi_range(1, 100) <= (55 if big else 40)
							set_state("windup")
							world.emit("clank", x, y)
						elif big and power >= 3 and dash_wait == 0 and near > 110.0:
							set_state("aim")
							world.emit("clank", x, y)
			"turn": # slow to turn: roll behind it
				vx = 0.0
				if t >= (10 if big else 18):
					face(dx)
					set_state("chase")
			"windup":
				vx = 0.0
				if t >= windup:
					struck = false
					vx = facing * (200.0 if big else 150.0)
					set_state("strike")
			"strike":
				vx *= 0.86
				if t <= 6:
					strike(world, ahead(88.0 if big else 58.0, h * 0.95, 6.0))
				if t >= 12:
					if again:
						again = false
						face(dx)
						set_state("windup")
						t = windup - 17 # the second swing comes quickly
					else:
						set_state("recover")
			"aim":
				vx = -facing * 10.0
				if t >= aim_ticks():
					struck = false
					set_state("dash")
			"dash":
				vx = facing * 350.0
				strike(world, ahead(70.0, h * 0.8, 6.0), 1.1, "heavy")
				if state == "dash" and (blocked or t >= 26):
					dash_wait = 190 + world.rng.randi_range(0, 80)
					set_state("recover")
			"recover":
				vx *= 0.8
				if t >= ((26 if power >= 4 else 40) if big else 42):
					cooldown = world.rng.randi_range(14, 46)
					set_state("chase")
	move(world.level, Rules.DT)

func aim_ticks() -> int:
	return 30 if power >= 4 else 38

func danger_in(p) -> int:
	if state == "aim":
		return charge_in(p, aim_ticks() - t, 350.0, 70.0 - w * 0.5)
	return charge_in(p, 0, 350.0, 70.0 - w * 0.5) if state == "dash" and not struck and (p.x - x) * facing > 0.0 else -1

func guarding(dir: int) -> bool:
	return state in ["idle", "chase", "turn"] and dir == -facing

func steady() -> bool:
	return state in ["strike", "dash"] or super()

func _patrol(world) -> void:
	if post == 0.0:
		post = x
	var beat := (t + id * 97) % 420
	vx = facing * 24.0 if beat < 150 or (beat >= 210 and beat < 360) else 0.0
	if not ground_at(world.level, x + facing * 16.0): # never off a ledge
		vx = 0.0
	if beat == 180 or beat == 390:
		facing = -facing

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if guarding(dir) and not immune():
		var breaks := heavy or kick
		if role == "elite" and breaks: # a big shield holds one more blow
			breaks = false
			force = maxf(force, 32.0)
		shield -= force
		shield_rest = 200
		if breaks or shield <= 0.0:
			shield = shield_max
			vx = dir * 90.0
			world.emit("break", x + facing * 12.0, y - h * 0.6)
			open(world)
			if not heavy:
				return
		else:
			vx = dir * 60.0
			cooldown = mini(cooldown, 10)
			if absf(world.player.x - x) < 90.0:
				world.player.vx = -dir * 80.0 # the weapon bounces off
			world.emit("block", x + facing * 12.0, y - h * 0.6, 0.0, self)
			world.freeze = 2
			return
	super(world, amount, dir, force, heavy, kick)
