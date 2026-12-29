extends "res://sim/flyer_sim.gd"
## A bat of the old shafts. It hangs under a ledge until you climb past it.

func _body(_big: bool) -> void:
	species = "bat"
	w = 20.0
	h = 16.0
	max_hp = 34.0
	dmg = 11.0
	many = 1
	windup = 26
	tough = 4.0
	stagger = 22
	open_ticks = 90
	sight = 185.0
	nibble = true
