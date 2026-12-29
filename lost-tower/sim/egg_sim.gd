extends "res://sim/enemy_sim.gd"
## Hatches into a spider if you leave it alone.

const HATCH := 300

func _body(_big: bool) -> void:
	species = "egg"
	w = 24.0
	h = 26.0
	max_hp = 20.0

func tick(world) -> void:
	clock()
	vx = 0.0
	if state == "egg" and t >= HATCH:
		set_state("dead")
		world.emit("hatch", x, y)
		world.spawn("spider", x, y, "recover", "minion")
	move(world.level, Rules.DT)

func take_hit(world, amount: float, _dir: int, _force := 10.0, _heavy := false, _kick := false) -> void:
	flash = 6
	hp -= amount
	world.emit("hit", x, y - 14.0, amount, self)
	if hp <= 0.0:
		set_state("dead")
		world.emit("hatch", x, y)
