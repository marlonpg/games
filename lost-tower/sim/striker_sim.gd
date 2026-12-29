extends "res://sim/iron_sim.gd"
## A forge hand with a long hammer. He has struck the same three blows for so long that he does not need his eyes. After
## the great one (red) hammer and man glow, and glowing iron is soft.

func _body(big: bool) -> void:
	species = "striker"
	spine = true
	w = 30.0 if big else 20.0
	h = 88.0 if big else 58.0
	max_hp = 520.0 if big else 246.0
	dmg = 102.0
	speed = 82.0 if big else 72.0
	tough = 19.0
	call_sound = "striker"
	var k := 1.4 if big else 1.0
	attacks = {
		"swing": {"wind": 29, "hit": 5, "reach": 60.0 * k, "tall": 50.0 * k, "low": 6.0, "rest": 36, "push": 150.0, "next": ["back", 60]},
		"back": {"wind": 20, "hit": 5, "reach": 60.0 * k, "tall": 50.0 * k, "low": 6.0, "dmg": 0.9, "rest": 36, "push": 150.0, "next": ["over", 45]},
		"over": {"wind": 44, "hit": 5, "reach": 62.0 * k, "tall": 66.0 * k, "low": 0.0, "dmg": 1.7, "kind": "heavy", "rest": 74, "push": 170.0},
	}

func _hunt(world, p, dx: float, near: float) -> void:
	var many := busy(world, ["windup", "strike"])
	follow(p, dx, near, 48.0 if many < 2 else 116.0, speed)
	if not level_with(p) or many >= 2:
		return
	if near < blow("swing").reach - 5.0:
		start(world, "over" if world.rng.randi_range(1, 100) <= 28 else "swing")

func _lands(world, _p) -> void:
	if act == "over":
		ignite(world)
		world.emit("anvil", x + facing * 42.0, y)
		if role == "elite" and power >= 3: # sparks run along the floor
			for i in 2:
				world.shoot("ember", x + facing * 44.0, y - 14.0, facing * (130.0 + 90.0 * i), -190.0, dmg * 0.35, 520.0, 120)
