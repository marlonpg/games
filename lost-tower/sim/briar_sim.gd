extends "res://sim/planted_sim.gd"
## Briar Knight: the man is long gone, thorns wear his armor. The lash of the left arm reaches far and pulls you into the
## sword. He calls thorns out of the earth. Near him the lash is useless.

const CALL := 40
var lash_wait := 60
var call_wait := 150

func _body(big: bool) -> void:
	species = "briar"
	spine = true
	w = 32.0 if big else 21.0
	h = 90.0 if big else 60.0
	max_hp = 560.0 if big else 288.0
	dmg = 82.0
	speed = 74.0 if big else 64.0
	tough = 27.0
	sight = 280.0
	call_sound = "briar"
	var k := 1.4 if big else 1.0
	attacks = {
		"cut": {"wind": 29, "hit": 5, "reach": 62.0 * k, "tall": 52.0 * k, "low": 6.0, "rest": 40, "push": 160.0, "next": ["back", 55]},
		"back": {"wind": 21, "hit": 5, "reach": 62.0 * k, "tall": 52.0 * k, "low": 6.0, "dmg": 0.95, "rest": 48, "push": 150.0},
		"lash": {"wind": 36, "hit": 6, "reach": 158.0 * k, "tall": 42.0 * k, "low": 12.0, "dmg": 0.6, "rest": 46, "push": 0.0},
	}

func _always(_world, _p) -> void:
	lash_wait = maxi(0, lash_wait - 1)
	call_wait = maxi(0, call_wait - 1)

func _hunt(world, p, dx: float, near: float) -> void:
	var many := busy(world, ["windup", "strike", "call"])
	follow(p, dx, near, 48.0 if many < 2 else 130.0, speed)
	if not level_with(p) or many >= 2:
		return
	if near < blow("cut").reach - 6.0:
		start(world, "cut")
	elif call_wait == 0 and near < 210.0:
		call_wait = 420
		set_state("call")
		world.emit("briar", x, y)
	elif lash_wait == 0 and near > 74.0 and near < blow("lash").reach - 10.0:
		lash_wait = 170
		start(world, "lash")

func strike(world, box: Rect2, scale := 1.0, kind := "") -> void:
	var was := struck
	super(world, box, scale, kind)
	if state == "strike" and act == "lash" and struck and not was and not world.player.state in ["dead", "parry"]:
		set_state("pull")

func _special(world, p, dx: float, near: float) -> void:
	vx = 0.0
	match state:
		"pull":
			if near > 46.0 and p.state in ["hurt", "guard", "broken"] and t < 34:
				p.x -= signf(dx) * minf(6.0, near - 44.0)
			else:
				face(dx)
				start(world, "cut")
				t = 8
		"call":
			if t < 20:
				face(dx)
			if t == CALL:
				world.emit("thorns_go", x + facing * 20.0, y)
				for i in (4 if role != "elite" else 6):
					world.garden.root(x + facing * (46.0 + 40.0 * i), y, dmg * 0.7, i * 7)
			if t >= CALL + 44:
				cooldown = 14
				set_state("chase")

func steady() -> bool:
	return state == "call" or super()
