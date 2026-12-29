extends "res://tests/run_tests.gd"
## What hurts the hero on a floor: tests/damage.gd -- 13 14 21:roll:sword ...   Prints damage by monster and attack, and where the bot dies.
func _init() -> void:
	for a in OS.get_cmdline_user_args():
		var how := a.split(":"); var id := int(how[0]); var weapon := gear(id)
		if how.size() > 2: weapon = {"type": "weapon", "id": how[2], "plus": 9}
		var by := {}; var died := {}; var won := 0; var taken := 0.0
		for i in 16:
			var w := World.new(); w.setup(Levels.get_floor(id), i, weapon, 3, kit(id)); var bot := Bot.new(); if how.size() > 1: bot.style = how[1]
			var hp: float = w.player.hp
			while not w.cleared and w.player.hp > 0.0 and w.ticks < 60 * 200:
				w.tick(bot.input(w))
				var burnt: bool = w.events.any(func(e): return e.type == "player_burn")
				var meat: bool = w.events.any(func(e): return e.type == "meat")
				w.events.clear()
				if w.player.hp < hp:
					var from := "fire" if burnt else ("meat" if meat else "shot")
					for e in w.enemies:
						if from == "shot" and e.alive() and e.struck and e.state in ["strike", "leap", "rush", "dash", "bash", "raise", "frenzy", "fall"] and absf(e.x - w.player.x) < 110.0:
							from = e.species + " " + (str(e.act) if "act" in e else e.state)
					by[from] = by.get(from, 0.0) + hp - w.player.hp; taken += hp - w.player.hp
				hp = w.player.hp
			if w.cleared: won += 1
			else:
				var where := "%d" % (int(w.player.x / 200.0) * 200); died[where] = died.get(where, 0) + 1
		var list := by.keys(); list.sort_custom(func(p, q): return by[p] > by[q])
		print("floor %s: %d/16 won, %.0f damage a run | " % [a, won, taken / 16.0], ", ".join(list.slice(0, 7).map(func(k): return "%s %d%%" % [k, 100.0 * by[k] / taken])), " | dies at ", died)
	quit()
