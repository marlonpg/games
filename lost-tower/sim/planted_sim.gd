extends "res://sim/cook_sim.gd"
## What everybody shares who was planted in the Plague Gardens. Dust does nothing to them, but they burn better than others.

var dry := 1.5 # how well it burns

func burn(world, amount: float) -> void:
	super(world, amount * dry)

func busy(world, many: Array) -> int:
	return world.enemies.filter(func(e): return e != self and e.species == species and e.alive() and e.state in many).size()
