extends "res://sim/cook_sim.gd"
## What the soldiers of the Broken Barracks share: while a drum beats near them they walk faster, rest less, and nothing
## stops their blows. When the drum falls silent they stand and listen, and that is the moment.

const DRUM := 300.0
var beat := 0 # ticks the last stroke of the drum still drives him

func blow(name := "") -> Dictionary:
	var a := super(name)
	if beat > 0:
		a.rest = int(a.rest * 0.62)
	return a

func pace() -> float:
	return speed * (1.3 if beat > 0 else 1.0)

func drummed() -> void:
	beat = 70
	cooldown = mini(cooldown, 6)

func silence(world) -> void:
	if beat > 0 and alive() and state in ["chase", "windup", "recover", "idle"]:
		beat = 0
		set_state("hurt")
		hurt_ticks = 70
		world.emit("open", x, y - h, 0.0, self)

func _always(_world, _p) -> void:
	beat = maxi(0, beat - 1)

func steady() -> bool:
	return beat > 0 and state in ["windup", "strike"] or super()

func others(world, kinds: Array, states: Array) -> int:
	return world.enemies.filter(func(e): return e != self and e.species in kinds and e.alive() and e.state in states).size()
