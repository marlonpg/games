extends "res://sim/enemy_sim.gd"
## A drowned monk. It sleeps under water and wakes up from noise. Below the surface nothing hurts it, except a jump
## attack on its dark shape. On dry stone it is slow and easy to stagger. From 3x the Elite pulls you to it.

## kind: what take_hit gets. "" can be parried, "heavy" cannot. both: it hits on both sides.
const ATTACKS := {
	"arm": {"wind": 40, "hit": 8, "reach": 70.0, "rest": 50, "dmg": 1.0, "kind": "", "push": 60.0},
	"topple": {"wind": 34, "hit": 8, "reach": 44.0, "rest": 70, "dmg": 1.2, "kind": "heavy", "push": 170.0},
	"up": {"wind": 45, "hit": 6, "reach": 44.0, "rest": 40, "dmg": 1.0, "kind": "heavy", "push": 0.0, "both": true},
	"pull": {"wind": 46, "hit": 0, "reach": 0.0, "rest": 0, "dmg": 0.0, "kind": "heavy", "push": 0.0},
}
const PULL := 50

var act := "arm"
var rest := 50
var awake := false
var below := 0      # ticks since it went down
var bubble := 0
var pull_wait := 120
var home := {}      # its basin

func _body(big: bool) -> void:
	species = "drowned"
	spine = true
	w = 26.0 if big else 18.0
	h = 72.0 if big else 46.0
	max_hp = 96.0 if big else 75.0
	dmg = 22.95 if big else 25.65
	speed = 44.0 if big else 30.0
	tough = 22.0
	windup = ATTACKS.arm.wind

func reach(name: String) -> float:
	return ATTACKS[name].reach * (1.4 if role == "elite" else 1.0)

func start(name: String) -> void:
	act = name
	windup = ATTACKS[name].wind
	set_state("windup")

func hidden() -> bool:
	return state == "under" or (state == "windup" and act == "up")

func tick(world) -> void:
	clock()
	pull_wait = maxi(0, pull_wait - 1)
	var p = world.player
	var dx: float = p.x - x
	var near: float = absf(dx)
	var big := role == "elite"
	if role != "elite":
		tough = 22.0 if wet > DEEP else 12.0
	if home.is_empty():
		home = world.basin_at(x)
	if not common(world):
		match state:
			"idle":
				if wet > 10.0 or not awake and not home.is_empty():
					set_state("under")
				elif near < 200.0 and absf(p.y - y) < 120.0 and p.state != "dead":
					awake = true
					world.emit("gurgle", x, y)
					set_state("chase")
				vx = 0.0
			"under":
				_under(world, p, dx, near)
			"rise": # comes up without a blow
				vx = 0.0
				if t >= 36:
					set_state("chase")
			"chase":
				awake = true
				if p.state == "dead":
					vx = 0.0
				else:
					_hunt(world, p, dx, near, big)
			"windup":
				vx = 0.0
				if t >= windup:
					struck = false
					var a: Dictionary = ATTACKS[act]
					vx = facing * a.push
					if act == "up":
						world.emit("surge", x, y)
					set_state("pull" if act == "pull" else "strike")
			"strike":
				vx *= 0.86
				var a: Dictionary = ATTACKS[act]
				if t <= a.hit:
					var r := reach(act)
					strike(world, Rect2(x - r, y - h, r * 2.0, h) if a.get("both", false) else ahead(r, h * 0.95, 4.0), a.dmg, a.kind)
				if t >= 12:
					rest = a.rest
					set_state("recover")
			"pull": # the water carries you to it. A stone or a jump saves you
				vx = 0.0
				if p.wet > 0.0 and near > 34.0 and p.state != "roll":
					p.x -= signf(dx) * 60.0 * Rules.DT
				if t >= PULL:
					pull_wait = 340
					face(dx)
					start("topple")
					t = 18
			"dive":
				vx = 0.0
				if t >= 26:
					below = 0
					set_state("under")
			"recover":
				vx *= 0.8
				if t >= rest:
					cooldown = world.rng.randi_range(14, 44)
					if wet > DEEP and world.rng.randi_range(1, 100) <= 40:
						world.emit("dive", x, y)
						set_state("dive")
					else:
						set_state("chase")
	move(world.level, Rules.DT)
	if hidden() and not home.is_empty():
		x = clampf(x, home.x + 16.0, home.x + home.w - 16.0)

func _under(world, p, dx: float, near: float) -> void:
	vx = 0.0
	below += 1
	if not awake:
		bubble += 1
		if bubble % 90 == 0:
			world.emit("bubbles", x, y)
		if (near < p.noise() and world.basin_at(p.x) == home or world.only_sleepers()) and world.swimmers() < 2:
			awake = true
			below = 40
			world.emit("bubbles", x, y, 1.0)
		return
	if wet <= 10.0: # the water left it
		set_state("rise")
		return
	face(dx)
	var here: bool = world.basin_at(p.x) == home and p.y > home.y
	if near > 14.0:
		vx = signf(dx) * 100.0
	if below < (50 if role == "elite" and power >= 4 else 90) or p.state == "dead":
		return
	if here and near < 20.0:
		start("up")
		world.emit("bubbles", x, y, 1.0)
	elif not here and (near < 60.0 or x < home.x + 22.0 or x > home.x + home.w - 22.0):
		set_state("rise") # you are on the stones: it climbs after you
		world.emit("surge", x, y)

func _hunt(world, p, dx: float, near: float, big: bool) -> void:
	face(dx)
	var fast := (100.0 if wet > DEEP else speed)
	vx = facing * fast if near > 30.0 else 0.0
	if grounded and blocked:
		vy = -290.0
	elif grounded and p.y > y + 30.0 and p.grounded:
		drop = 8
	if not grounded or cooldown > 0 or absf(p.y - y) >= 54.0:
		return
	if big and power >= 3 and pull_wait == 0 and wet > DEEP and near < 260.0:
		start("pull")
		world.emit("gurgle", x, y)
	elif near < 40.0 * (1.3 if big else 1.0) and world.rng.randi_range(1, 100) <= 40:
		start("topple")
		world.emit("gurgle", x, y)
	elif near < reach("arm") - 6.0:
		start("arm")
		world.emit("gurgle", x, y)

func contact_in(p) -> int:
	return super(p) if ATTACKS[act].kind == "" else -1

func danger_in(p) -> int:
	if state == "pull":
		return PULL - t + ATTACKS.topple.wind - 18
	return windup - t if state == "windup" and act != "arm" and (act != "pull" or p.wet > 0.0) else -1

func immune() -> bool:
	return super() or hidden() or (state == "dive" and t > 12)

func back_open(dir: int) -> bool:
	return super(dir) and not hidden() and not (state == "recover" and act == "topple")

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if hidden() and world.player.act.name == "jump": # a blow from above on the dark shape
		awake = true
		hp -= amount * 0.5
		if hp <= 0.0:
			die(world, dir, heavy)
			return
		world.emit("surge", x, y)
		open(world)
		return
	awake = true
	super(world, amount, dir, force, heavy, kick)

func call_help(world) -> void:
	for side in [-facing]:
		world.spawn("drowned", clampf(x + side * 90.0, 40.0, world.level.width - 40.0), Rules.GROUND, "rise", "minion")
