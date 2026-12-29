extends "res://sim/iron_sim.gd"
## Hollow Plate: an armor for a king, full of molten iron. Cold it is slow and very hard. At half of its health it breaks
## open: from then on it glows for ever, and it is quick. When it dies, it pours out.

var broken := false
var spilt := false

func _body(big: bool) -> void:
	species = "hollow"
	w = 34.0 if big else 23.0
	h = 94.0 if big else 62.0
	max_hp = 700.0 if big else 350.0
	dmg = 104.0
	speed = 64.0 if big else 52.0
	tough = 34.0
	sight = 290.0
	call_sound = "hollow"
	_moves(big)

func _moves(big: bool) -> void:
	var k := 1.4 if big else 1.0
	var q := 0.8 if broken else 1.0 # quicker
	attacks = {
		"cut": {"wind": roundi(33 * q), "hit": 5, "reach": 64.0 * k, "tall": 54.0 * k, "low": 6.0, "rest": roundi(38 * q), "push": 160.0, "next": ["back", 65]},
		"back": {"wind": roundi(25 * q), "hit": 5, "reach": 64.0 * k, "tall": 54.0 * k, "low": 6.0, "dmg": 0.95, "rest": roundi(44 * q), "push": 150.0, "next": ["cleave", 50 if broken else 30]},
		"cleave": {"wind": 44, "hit": 6, "reach": 70.0 * k, "tall": 66.0 * k, "low": 0.0, "dmg": 1.55, "kind": "heavy", "rest": 66, "push": 190.0},
		"bash": {"wind": 22, "hit": 5, "reach": 38.0 * k, "tall": 50.0 * k, "low": 8.0, "dmg": 0.6, "rest": 30, "push": 230.0, "next": ["cut", 60]},
	}

func _always(world, _p) -> void:
	_cool(world)
	if broken and alive() and cracked == 0:
		glow = maxi(glow, 30)
	if state == "dead" and not spilt and t >= 24:
		spilt = true
		world.forge.on = true
		world.add_fire(x, 96.0 if role == "elite" else 64.0, 170, y)
		world.emit("spills", x, y)

func _hunt(world, p, dx: float, near: float) -> void:
	var many := busy(world, ["windup", "strike"])
	follow(p, dx, near, 50.0 if many < 2 else 124.0, speed * (1.45 if broken else 1.0))
	if not level_with(p) or many >= 2:
		return
	if near < 36.0 and world.rng.randi_range(1, 100) <= 50:
		start(world, "bash")
	elif near < blow("cut").reach - 6.0:
		start(world, "cleave" if world.rng.randi_range(1, 100) <= 24 else "cut")

func _lands(world, _p) -> void:
	if act == "cleave":
		ignite(world)
		world.emit("anvil", x + facing * 46.0, y)

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	if state == "stand" and near < 82.0 and absf(p.y - y) < 60.0 and p.state != "dead": # between all the empty ones
		face(dx)
		world.emit("hollow", x, y - 40.0)
		start(world, "cut")

## Somebody listened at the armor, and struck first.
func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if state == "stand":
		set_state("chase")
		amount *= 1.6
		force = tough
	super(world, amount, dir, force, heavy, kick)

func _wounded(world) -> void:
	super(world)
	if not broken and hp < max_hp * 0.5:
		broken = true
		_moves(role == "elite")
		ignite(world)
		world.emit("breaks_open", x, y - h * 0.6, 0.0, self)
