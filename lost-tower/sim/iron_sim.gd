extends "res://sim/cook_sim.gd"
## What everybody of iron shares: black iron is hard, glowing iron is soft. Their own great blows make them glow, and so do
## fire, a pour and a great hammer. Glowing iron in water cracks.

const COLD := 0.75
const SOFT := 1.5
const GLOWS := 200
const CRACK := 0.25   # of all its health

var glow := 0         # ticks it is still hot
var cracked := 0      # ticks until water can crack it again

func hot() -> bool:
	return glow > 0

func ignite(world) -> void:
	if glow < 20:
		world.emit("glows", x, y - h * 0.6, 0.0, self)
	glow = maxi(glow, GLOWS)

func _always(world, _p) -> void:
	_cool(world)

func _cool(world) -> void:
	cracked = maxi(0, cracked - 1)
	if glow > 0:
		glow -= 1
		if wet > 3.0 and alive() and cracked == 0 and not immune() and state != "open":
			quench(world)

func quench(world) -> void:
	glow = 0
	cracked = 240
	world.emit("quenched", x, y - 10.0, 0.0, self)
	hp -= roundf(max_hp * (CRACK if role in ["normal", "minion"] else 0.1))
	if hp <= 0.0:
		die(world, -facing, true)
	else:
		open(world)

func take_hit(world, amount: float, dir: int, force := 10.0, heavy := false, kick := false) -> void:
	if not immune() and state != "open":
		if glow == 0:
			world.emit("clank", x, y - h * 0.6)
		amount = roundf(amount * (SOFT if glow > 0 else COLD))
	super(world, amount, dir, force, heavy, kick)

func busy(world, many: Array) -> int:
	return world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state in many).size()

func marks() -> Array:
	return [glow]
