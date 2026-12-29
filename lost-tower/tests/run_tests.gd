extends SceneTree
## godot --headless --path . -s tests/run_tests.gd -- rules | items | floor1 ... floor10 | spider | rat | villager | guard (add 2 to 5 for one power) | combat | style1 | style5 | style7 | style10 | weapons

const Heat := preload("res://sim/heat.gd")
const World := preload("res://sim/world_sim.gd")
const Levels := preload("res://sim/level_data.gd")
const Service := preload("res://service/local_service.gd")
const Bot := preload("res://tests/bot.gd")
const Rules := preload("res://sim/rules.gd")
const Items := preload("res://sim/items.gd")
const Hero := preload("res://sim/hero.gd")
var fails := 0

func check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FAIL  ") + what)
	if not ok:
		fails += 1

func service(p_seed := 1) -> Service:
	var s := Service.new()
	s.path = ""
	s.rng.seed = p_seed
	return s

func ready_chest(s: Service) -> void:
	s.enter(1, 1, 0)
	s.report_kill("normal")

func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var part := args[0] if args.size() > 0 else "rules"
	if part == "rules":
		rules()
	elif part == "shapes":
		shapes()
	elif part == "items":
		items()
	elif part == "bosses":
		bosses()
	elif part == "heroes":
		heroes()
	elif part == "skills":
		skills()
	elif part.begins_with("mage"): # the same floors with a staff
		play(int(part.trim_prefix("mage")), staff(int(part.trim_prefix("mage"))), "mage")
	elif part.begins_with("why"): # why20mage, why30block: what happens in three boss fights
		why(part.to_int(), part.lstrip("why0123456789"))
	elif part == "kitchen":
		kitchen()
	elif part == "barracks":
		barracks()
	elif part == "kits": # what a hero has on by each floor, to compare
		for id in range(6, 101): # and the mage can really wear it
			var hero := by_then(id, "mage")
			for piece: Dictionary in dress_mage(id).values() + [staff(id)]:
				if Items.unfit(piece, hero) != "": check(false, "floor %d, mage, %s: %s" % [id, piece.id, Items.unfit(piece, hero)])
		for id in [10, 20, 30, 40, 50, 60, 70, 80, 90, 100]:
			for k: Dictionary in [kit(id), kit_mage(id)]:
				print(id, " ", k.cls, " hp ", k.hp, " armor ", k.armor, " takes ", snappedf(Items.armor_cut(k.armor), 0.01), " damage +", snappedf(k.dmg, 1), "% mana ", k.mana)
	elif part == "mirrors":
		mirrors()
	elif part == "gardens":
		gardens()
	elif part == "forge":
		forge()
	elif part == "library":
		library()
	elif part == "cathedral":
		cathedral()
	elif part == "court":
		court()
	elif part.begins_with("throne"): # the ghost of a boss: throne94, throne94mage, throne94roll
		var how := part.lstrip("throne0123456789")
		play(part.to_int(), staff(part.to_int()) if how == "mage" else gear(part.to_int()), how if how != "" else "block", true)
	elif part.begins_with("floor"):
		floor_run(int(part.trim_prefix("floor")))
	elif part == "combat":
		combat()
	elif part.begins_with("style"): # the same fights won in different ways
		var id := part.to_int()
		for style in ["roll", "block", "parry"]:
			if part.ends_with(style) or part.right(1).is_valid_int(): # style28roll is only one of them
				play(id, gear(id), style)
	elif part.begins_with("weak"): # the gear of an earlier floor must not be enough
		weak(int(part.trim_prefix("weak")))
	elif part.begins_with("weapons"): # weapons_axe is only one of them
		for weapon in Rules.WEAPONS if part == "weapons" else [part.trim_prefix("weapons_")]:
			play(5, {"type": "weapon", "id": weapon, "plus": 2}, "block")
	elif part.begins_with("haunt"): # the ghosts of a floor as Elites: haunt94
		haunt(part.to_int())
	elif part.right(1).is_valid_int():
		elite(part.left(-1), int(part.right(1)))
	else:
		for power in [2, 3, 4, 5]:
			elite(part, power)
	print("FAILED: %d" % fails if fails else "PASSED " + part)
	quit(1 if fails else 0)

func rules() -> void:
	print("Gamble")
	var s := service()
	var loses := 0
	for i in 20000:
		ready_chest(s)
		if not s.pull().win:
			loses += 1
	check(absf(loses / 20000.0 - 0.40) < 0.012, "Elite wakes about 40%% of the time (%.1f%%)" % (loses / 200.0))
	var seen := {2: 0, 3: 0, 4: 0}
	for i in 20000:
		s.chest = "elite"; s.rolls = 0; s.coins = 20
		seen[s.reroll()] += 1
	check(absf(seen[2] / 20000.0 - 0.35) < 0.012 and absf(seen[4] / 20000.0 - 0.25) < 0.012, "Elite power rolls 2x/3x/4x: %s" % seen)
	s.chest = "elite"; s.rolls = 0; s.coins = 85
	s.reroll(); s.reroll()
	check(s.coins == 5 and s.reroll() == 0, "extra rolls cost 20 then 60, and are refused without coins")
	s.enter(1, 1, 0)
	check(s.pull().is_empty(), "the chest is refused before the floor is cleared")
	ready_chest(s); s.pull()
	check(s.pull().is_empty(), "the chest cannot be pulled twice")

	print("Climbing")
	s = service()
	s.enter(5, 1, 0)
	check(s.floor_now == 1, "a floor you have not reached is refused")
	for i in 40: # a win on floor 1 opens floor 2 and nothing more
		ready_chest(s)
		if s.pull().win: break
	s.enter(9, 1, 0)
	check(s.floor_now == 2 and s.deepest == 2, "winning a floor opens the next one")
	s.enter(2, 3, 0)
	check(s.open_way() and s.deepest == 3 and s.chest == "locked" and s.pull().is_empty(), "the door opens while monsters live, but the chest does not")
	s.chest = "elite_fight"; check(not s.open_way(), "nobody walks away from the Elite"); s.elite_power = 2; s.report_kill("elite"); check(s.open_way(), "when it is dead he may go")
	s.deepest = 9; s.enter(9, 1, 0); s._finish(); s.enter(10, 1, 0)
	check(not s.open_way() and s.deepest == 10, "a boss floor stays locked")
	var safe := true
	for i in 3000:
		s.enter(10, 1, 0); s.report_kill("boss", "widow")
		safe = safe and s.pull().win
	check(safe and s.bosses == [10] and s.deepest == 11, "the boss chest never wakes an Elite, and opens the next zone")

	print("Death, graves and vault")
	s = service()
	s.coins = 100
	s.gear.weapon = sword(2)
	bag(s, [Items.jewel(), Items.make("weapon", "axe")])
	s.enter(0, 0, 0)
	check(s.move({"at": "bag", "i": 0}, "vault") and s.vault.size() == 1, "an item can be stored in the vault")
	s.enter(1, 8, 0)
	check(not s.move({"at": "bag", "i": 0}, "vault") and not s.move({"at": "bag", "i": 0}, "vault3") and s.store({"at": "bag", "i": 0}) == "", "but only in the Village")
	var lost: Dictionary = s.die(700.0, 1000)
	check(s.coins == 80 and s.items.is_empty() and s.gear.size() == 6 and s.weapon().id == "sword" and lost.items == 1, "death takes 20% of the coins and the bag. What you wear stays on you")
	check(s.grave.coins == 20 and lost.coins == 20, "the lost coins lie in the grave")
	check(s.vault.size() == 1, "the vault is safe")
	s.enter(1, 8, 1100)
	s.dig(1200)
	check(s.gear.size() == 6 and s.weapon().id == "sword" and s.items.size() == 1 and s.items[0].id == "axe", "the owner can dig within the hour, and has his bag again")
	check(s.coins == 100, "and gets the coins back")
	s.die(700.0, 2000)
	check(s.dig(2000 + 3600).is_empty() and s.robbed.size() == 1 and s.gear.size() == 6, "after one hour the grave is no longer protected")
	check(s.robbed_coins == 20 and s.coins == 80, "the robber has the coins too")
	check(s.report_kill("robber").drops.size() == 1 and s.ground.size() == 1 and s.coins == 110 and not s.has_robber(), "killing the robber drops everything, the coins too")
	s.die(1.0, 9000); bag(s, [Items.make("weapon", "axe")]); s.die(2.0, 9001); bag(s, [Items.make("ring", "bone")]); s.die(2.0, 9002)
	check(s.robbed.size() == 1 and s.grave.items[0].id == "bone", "dying again opens the first grave")
	check(s.robbed_coins + s.grave.coins + s.coins == 110, "no coin disappears, however often he dies")
	s = service(); s.gear = {}; s.items = []; s.coins = 10; s.enter(1, 8, 0); s.die(300.0, 0); s.enter(1, 8, 1)
	check(s.grave.items.is_empty() and s.dig(2).coins == 2 and s.coins == 10, "a grave with only coins works as well")

	s = service(); bag(s, [Items.make("weapon", "axe")]); s.enter(1, 8, 0) # a grave of an older game also holds what he wore
	var worn := sword(3); worn.slot = "weapon"; s.gear.erase("weapon"); s.grave = {"floor": 1, "x": 9.0, "until": 99, "items": [worn], "coins": 0}; s.dig(1)
	check(s.gear.weapon.plus == 3 and not s.gear.weapon.has("slot") and s.grave.is_empty(), "graves of old saves still give the worn gear back")

	print("Simulation")
	var same := true
	for id in [1, 6, 9, 10, 11, 12, 14, 19]:
		var w := World.new()
		w.setup(Levels.get_floor(id), 99, Items.SHOVEL, 3)
		var bot := Bot.new()
		for i in 3500:
			w.tick(bot.input(w))
		if id != 10:
			w.command("elite", 5)
		for i in 1200:
			w.tick(bot.input(w))
		var again := World.new()
		again.setup(Levels.get_floor(id), 99, Items.SHOVEL, 3)
		for r in w.recording:
			if r is Array: again.command(r[1], r[2])
			else: again.tick(r)
		same = same and w.fingerprint() == again.fingerprint()
	var walk := World.new()
	walk.setup(Levels.village(), 1, Items.SHOVEL, 3)
	var fell := false
	for i in 1500:
		walk.tick(2) # to the right
		fell = fell or walk.player.y > Levels.GROUND + 1.0
	check(not fell and walk.player.x > walk.level.forest_x + 700.0 and walk.player.x < 3312.0, "you can walk from the Village into the forest until the thorns stop you (x %d)" % walk.player.x)
	check(same, "replaying the inputs gives exactly the same result on floors 1, 6, 9 and 10")

## No floor may look like another one. The stones of a hall are read from left to right, three at a time: what they are,
## how high they are and how far apart. The same three on two floors are a repeated pattern.
func shapes() -> void:
	var said := {}
	var signs := {}
	for id in range(1, Levels.LAST + 1):
		var l := Levels.plain_floor(id)
		var bad := []
		var own: Array = l.solids.slice(4)
		for k: Array in [["hammers", 1], ["pours", 1], ["belts", 1], ["ovens", 1], ["grease", 1], ["shards", 1], ["mirrors", 0], ["pods", 0], ["hedges", 1]]:
			for q: Array in l.get(k[0], []):
				var wide: float = q[1] if k[1] == 1 else 0.0
				for s: Rect2 in own:
					if s.end.y > Levels.GROUND - 1.0 and s.position.x < q[0] + wide - 1.0 and s.end.x > q[0] + 1.0:
						bad.append("%s at %d in a block" % [k[0], q[0]])
						break
		for s: Rect2 in own + l.planks:
			for r: Rect2 in own:
				if s != r and s.size.y < 9.0 and s.intersects(r):
					bad.append("ledge in a block at %d" % s.position.x)
		var list: Array = own.filter(func(r): return r.size.x > 16.0).map(func(r): return ["block" if r.end.y > Levels.GROUND - 1.0 else "hangs", r.position.x, r.position.y, r.size.x]) + l.planks.map(func(r): return ["ledge", r.position.x, r.position.y, r.size.x])
		for i in own.size(): # a stair is one thing
			if own[i].size.x <= 16.0 and (i == 0 or absf(own[i - 1].end.x - own[i].position.x) > 0.5 or own[i - 1].size.x > 16.0):
				var n := 0
				while i + n < own.size() and own[i + n].size.x <= 16.0: n += 1
				list.append(["stair", own[i].position.x, Levels.GROUND - n * 8.0, n * 14.0])
		list.sort_custom(func(a, b): return a[1] < b[1])
		var mine := []
		for i in list.size() - 2:
			var words := []
			for j in 3:
				words.append("%s %d" % [list[i + j][0], roundi(list[i + j][2] / 12.0)])
				if j > 0: words.append(roundi((list[i + j][1] - list[i + j - 1][1]) / 40.0))
			mine.append(str(words))
		signs[id] = mine
		var whole := Levels.get_floor(id)
		for s: Array in whole.spawns:
			for r: Rect2 in whole.solids:
				if s[1] > r.position.x and s[1] < r.end.x and s[2] - 8.0 > r.position.y and s[2] - 8.0 < r.end.y:
					bad.append("%s in stone at %d,%d" % [s[0], s[1], s[2]])
		var bot := Bot.new() # and every place can be reached, and left again
		var places := Bot.places_of(l, 0.0, l.width, 40.0, 310.0)
		var first := bot._under(places, 40.0, Levels.GROUND - 80.0)
		var last := bot._under(places, l.chest_x, Levels.GROUND)
		for i in places.size():
			var r: Rect2 = places[i][0]
			if r.size.x < 24.0 or r.position.y < 60.0:
				continue
			if i != first and bot.find(places, first, i, 40.0).is_empty():
				bad.append("nobody can reach %d,%d" % [r.position.x, r.position.y])
			if i != last and bot.find(places, last, i, l.chest_x).is_empty(): # somebody may still wait there
				bad.append("no way back to %d,%d" % [r.position.x, r.position.y])
			if i != last and bot.find(places, i, last, r.get_center().x).is_empty():
				bad.append("no way out of %d,%d" % [r.position.x, r.position.y])
		check(bad.is_empty(), "floor %d: everything has its place %s" % [id, bad.slice(0, 6)])
		for q: Array in Levels.Wings.PLAN.get(id, []):
			var o: Dictionary = q[2]
			var sign := "%s %s %s %s %s %s" % [q[0], o.get("up", o.get("in", o.get("with", o.get("look", "")))), o.get("down", o.get("out", "")), o.get("bends", ""), o.get("at", ""), ["island" if o.has("island") else "", "fire" if o.has("flues") or o.has("flue") else "", "iron" if o.has("iron") else ""]]
			sign += str(o.get("towers", "")) + str(o.get("peaks", ""))
			check(not said.has(sign), "floor %d: its %s is like no other%s" % [id, q[0], "" if not said.has(sign) else ", but floor %d has it too (%s)" % [said[sign], sign]])
			said[sign] = id
	var worst := [0.0, 0, 0]
	for a: int in signs:
		for b: int in signs:
			if a != b and signs[a].size() > 2:
				var same: float = signs[a].filter(func(t): return t in signs[b]).size() / float(signs[a].size())
				if same > worst[0]: worst = [same, a, b]
				if same > 0.3: check(false, "floor %d repeats %d%% of the hall of floor %d" % [a, same * 100, b])
	check(worst[0] <= 0.3, "no hall repeats another one: at most %d%% (floor %d and floor %d)" % [worst[0] * 100, worst[1], worst[2]])

func sword(plus := 0) -> Dictionary:
	return Items.make("weapon", "sword", plus)

func bag(s: Service, list: Array) -> void:
	for i in list:
		Items.put(s.items, Service.BAG, i)

## No two items may share a cell, and none may stick out.
func tidy(list: Array, grid: Vector2i) -> bool:
	return list.all(func(i): return Items.fits(list, grid, i, int(i.x), int(i.y)))

func items() -> void:
	print("Rolling items")
	var rng := RandomNumberGenerator.new()
	rng.seed = 4
	var count := [0, 0, 0, 0, 0, 0]
	var bad := []
	var icons: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/items.json"))
	for i in 20000:
		var it := Items.roll(rng, 1 + i % 30, "chest")
		count[Items.rarity(it)] += 1
		var q: Array = icons.get(Items.icon(it), [0, 0, 0])
		if (it.rarity < 5 and it.mods.size() != Items.MOD_COUNT[it.rarity]) or Vector2i(q[1], q[2]) != Items.size(it) or Items.price(it) <= 0 or Items.title(it) == "":
			bad.append(it)
	check(bad.is_empty(), "20000 random items are all correct %s" % [bad.slice(0, 2)])
	var rich := Service.new(); rich.deepest = 30; rich._stock()
	check(rich.smith.any(func(q): return q.id == "cleaver") and rich.smith.size() == 18 and tidy(rich.smith, Service.SHELF), "the smith has room for all his goods on floor 30 (%d)" % rich.smith.size())
	var frames := load("res://view/frames.gd")
	var no_icon: Array = (Rules.WEAPONS.keys() + Items.KINDS.shield.keys()).filter(func(k): return not k in frames.ICON)
	check(no_icon.is_empty() and frames.ICONS.get_width() == frames.ICON.size() * 34, "every weapon and shield has its small picture %s" % [no_icon])
	check(absf(count[4] / 200.0 - 3.0) < 0.6 and count[1] > count[2] and count[2] > count[3], "rarity follows the table: %s" % [count])
	var early := true
	for i in 3000:
		early = early and not Items.roll(rng, 1, "chest").id in ["tower", "crown", "greatsword"]
	check(early, "the best kinds are not found on floor 1")
	for key: String in Items.UNIQUES:
		var u := Items.unique(key)
		if not icons.has(Items.icon(u)) or Items.about(u) == "": bad.append(key)
	check(bad.is_empty(), "all %d uniques have a picture and a text" % Items.UNIQUES.size())

	print("Bag and gear")
	var s := service()
	var full := 0
	for i in 200:
		if Items.put(s.items, Service.BAG, Items.roll(rng, 9, "chest")): full += 1
	check(tidy(s.items, Service.BAG) and full >= 9, "items fill the bag without touching (%d)" % full)
	s.hero.str = 200; s.hero.agi = 200; s.hero.level = 100 # strong enough for all of it
	s.sort("bag")
	check(tidy(s.items, Service.BAG) and s.items.size() == full, "sorting loses nothing")
	s.items = []
	bag(s, [sword(1), Items.make("weapon", "axe"), Items.make("helm", "knight")])
	check(s.equip({"at": "bag", "i": 0}) and s.weapon().id == "sword" and s.items.size() == 2, "wearing takes it out of the bag")
	check(s.equip({"at": "bag", "i": 0}) and s.weapon().id == "axe" and s.gear.weapon2.id == "sword", "a second weapon goes to your hands, the first to your back")
	s.swap_weapons()
	check(s.weapon().id == "sword" and s.gear.weapon2.id == "axe", "Q swaps them")
	s.equip({"at": "bag", "i": 0})
	check(s.gear.helm.id == "knight" and s.items.size() == 1 and s.items[0].id == "iron", "the old helm goes back to the bag")
	check(not s.equip({"at": "bag", "i": 0}, "boots"), "a helm does not fit on your feet")
	check(s.move({"at": "gear", "i": "helm"}, "bag") and not s.gear.has("helm") and tidy(s.items, Service.BAG), "taking off")
	check(s.move({"at": "bag", "i": 0}, "bag", 7, 3) and int(s.items[0].x) == 7, "moving inside the bag")
	check(not s.move({"at": "bag", "i": 0}, "bag", 9, 3), "nothing may stick out")
	s.items = []
	for i in 60: Items.put(s.items, Service.BAG, Items.make("ring", "bone"))
	check(not s.move({"at": "gear", "i": "armor"}, "bag") and s.gear.has("armor"), "a full bag refuses, and nothing is lost")
	var d: Dictionary = s.discard({"at": "bag", "i": 5}, 50.0)
	check(s.items.size() == 59 and s.ground.size() == 1 and s.pick_up(d.uid) and s.ground.is_empty() and not s.pick_up(d.uid), "dropping and picking up, only once")

	print("Numbers")
	var start := Items.stats(Items.start_gear())
	check(start.armor == 40.0 and is_equal_approx(Items.armor_cut(start.armor), 1.0) and start.load < Items.HEAVY, "the first gear: %d armor, weight %d%%" % [start.armor, start.load * 100])
	var none := Items.stats({})
	check(Items.armor_cut(none.armor) > 1.25 and Items.armor_cut(none.armor) < 1.4, "in rags every blow is stronger (x%.2f)" % Items.armor_cut(none.armor))
	var tank := Items.stats({"helm": Items.make("helm", "knight"), "armor": Items.make("armor", "tower"), "gloves": Items.make("gloves", "tower"), "boots": Items.make("boots", "tower"), "shield": Items.make("shield", "tower"), "weapon": Items.make("weapon", "greatsword")})
	check(tank.load > 1.0 and Items.armor_cut(tank.armor) < 0.85, "the heaviest gear: x%.2f damage, weight %d%%" % [Items.armor_cut(tank.armor), tank.load * 100])
	const P := preload("res://sim/player_sim.gd")
	var far := []
	for q: Dictionary in [start, tank]:
		var w := duel("", 0); w.command("gear", q)
		var x: float = w.player.x
		hold(w, P.ROLL | P.RIGHT, 2); var n := 2
		while w.player.state == "roll": w.tick(0); n += 1
		far.append([n, w.player.x - x])
	check(far[1][0] > far[0][0] and far[1][1] < far[0][1], "heavy gear rolls slower and shorter %s" % [far])
	var hurt := []
	for q: Dictionary in [none, start, tank]:
		var w := duel("", 0); w.command("gear", q); w.player.take_hit(w, 30.0, -1); hurt.append(100 - int(w.player.hp))
	check(hurt[0] > hurt[1] and hurt[1] == 30 and hurt[2] < 30, "armor stops damage %s" % [hurt])
	var strong := {}
	for m in ["", "dmg", "life", "hp"]:
		var g := {"weapon": sword()}
		if m != "": g.ring = {"type": "ring", "id": "bone", "rarity": 1, "mods": {m: 50}}
		var w := duel("rat", 34.0); w.command("gear", Items.stats(g)); w.player.hp = 40.0; w.enemies[0].hp = 25.0; w.enemies[0].speed = 0.0; w.enemies[0].cooldown = 999
		hold(w, P.ATTACK, 2); hold(w, 0, 20)
		strong[m] = [w.enemies.size() == 0 or w.enemies[0].hp <= 0.0, w.player.hp, w.player.gear.hp]
	check(not strong[""][0] and strong.dmg[0] and strong.hp[2] == 150.0, "bonuses work in a fight %s" % strong)
	var shields := {}
	for id in ["coffin", "buckler", "tower"]:
		var w := duel("", 0); w.command("gear", Items.stats({"shield": Items.make("shield", id), "helm": Items.make("helm", "iron")}))
		hold(w, P.BLOCK, 14); w.player.take_hit(w, 20.0, -1); shields[id] = [w.player.state, w.player.hp]
	check(shields.buckler[0] == "parry" and shields.coffin[0] == "guard" and shields.tower[1] == 100.0, "shields differ: the buckler parries longer, the tower shield stops all %s" % shields)

	print("Shops")
	s = service(); s.enter(0, 0, 0); s.coins = 500
	check(s.smith.size() == 15 and tidy(s.smith, Service.SHELF), "the blacksmith has %d things" % s.smith.size())
	var at := -1
	for i in s.smith.size(): if s.smith[i].id == "sword": at = i
	check(s.buy("smith", at) and s.coins == 280 and s.items[0].id == "sword" and not is_same(s.items[0], s.smith[at]), "buying a sword costs 220")
	bag(s, [Items.jewel(), Items.jewel()])
	check(s.use_jewel({"at": "bag", "i": 1}, {"at": "bag", "i": 0}).win and int(s.items[0].plus) == 1 and int(s.smith[at].plus) == 0 and s.jewels("bless") == 1, "a Jewel of Bless gives +1")
	check(s.use_jewel({"at": "bag", "i": 1}, {"at": "gear", "i": "armor"}).win and Items.armor(s.gear.armor) == 20.0 and s.jewels("bless") == 0 and s.find_jewel("bless").is_empty(), "also to armor that you wear")
	var before: int = s.coins
	var paid: int = s.sell("smith", {"at": "bag", "i": 0})
	check(paid > 50 and paid < 90 and s.coins == before + paid and s.items.is_empty(), "selling it back pays %d" % paid)
	check(s.market.size() >= 7 and tidy(s.market, Service.STALL), "the Blackmarket has %d things" % s.market.size())
	var today: Array = s.market.map(func(i): return Items.title(i))
	s.enter(0, 0, 0)
	var same: bool = today == s.market.map(func(i): return Items.title(i))
	s.enter(1, 1, 0); s.enter(0, 0, 0)
	check(same and today != s.market.map(func(i): return Items.title(i)), "it changes only after a trip to the tower")
	s.coins = 60
	var got: Dictionary = s.mystery()
	check(not got.is_empty() and s.coins == 0 and s.items.size() == 1 and s.mystery().is_empty(), "a closed box: %s" % Items.title(got))
	s.enter(1, 1, 0); s.coins = 999
	check(not s.buy("smith", 0) and s.mystery().is_empty() and s.sell("smith", {"at": "bag", "i": 0}) == 0, "no shops inside the tower")

	print("Jewels")
	s = service(3); s.enter(1, 1, 0) # inside the tower: jewels work everywhere
	var drop := func(id: String, plus: int, luck := false) -> Dictionary: # one jewel on one sword
		s.items = []
		var w := Items.make("weapon", "sword", plus)
		if luck: w.luck = true
		bag(s, [w, Items.jewel(id)])
		return s.use_jewel({"at": "bag", "i": 1}, {"at": "bag", "i": 0})
	var safe := 0
	for i in 600: safe += 1 if drop.call("bless", i % 6).get("plus", -1) == i % 6 + 1 else 0
	check(safe == 600, "Bless never fails from +0 to +6 (600 times)")
	check(drop.call("bless", 6).is_empty() and s.items.size() == 2 and drop.call("soul", 5).is_empty() and drop.call("soul", 9).is_empty() and drop.call("chaos", 9).is_empty() and s.items.size() == 2, "the wrong jewel is refused, and you keep it")
	var won := {}
	var after := {}
	for q: Array in [[6, false], [7, false], [8, false], [7, true]]:
		var n := 0
		for i in 4000:
			var r: Dictionary = drop.call("soul", q[0], q[1])
			if r.win: n += 1
			else: after[q[0]] = r.plus
		won[str(q)] = n / 40.0
	check(absf(won["[6, false]"] - 50.0) < 3.0 and absf(won["[7, false]"] - 50.0) < 3.0 and absf(won["[8, false]"] - 50.0) < 3.0 and absf(won["[7, true]"] - 75.0) < 3.0, "Soul works half of the time, on a lucky item 75%% %s" % won)
	check(after == {6: 5, 7: 0, 8: 0}, "a failure at +6 costs one level, later all of them %s" % after)
	s.items = []; bag(s, [Items.make("ring", "bone"), Items.jewel(), Items.jewel()])
	check(s.use_jewel({"at": "bag", "i": 1}, {"at": "bag", "i": 0}).is_empty() and s.use_jewel({"at": "bag", "i": 1}, {"at": "bag", "i": 1}).is_empty() and s.items.size() == 2, "not on rings, and not on other jewels")
	var smith := func(plus: int, extra := 0) -> Dictionary:
		s.items = []; s.coins = 5000
		bag(s, [Items.make("weapon", "sword", plus)])
		var need: Dictionary = Rules.FORGE.get(plus + 1, Rules.FORGE[10])
		for id: String in Rules.FORGE_JEWELS:
			for i in need[id] - extra: bag(s, [Items.jewel(id)])
		return s.forge({"at": "bag", "i": 0})
	check(smith.call(9).is_empty(), "no anvil inside the tower")
	s.enter(0, 0, 0)
	check(smith.call(8).is_empty() and smith.call(15).is_empty() and s.items[0].plus == 15 and smith.call(11, 1).is_empty() and s.coins == 5000, "the anvil refuses other levels, and missing jewels cost nothing")
	var rates := {}
	var clean := true
	for plus in range(9, 15):
		var n := 0
		for i in 1500:
			var r: Dictionary = smith.call(plus)
			clean = clean and s.coins == 5000 - Rules.FORGE[plus + 1].coins and s.items.size() == (1 if r.win else 0) and (not r.win or s.items[0].plus == plus + 1)
			n += 1 if r.win else 0
		rates[plus + 1] = n / 15.0
	check(rates.keys().all(func(l): return absf(rates[l] - Rules.FORGE[l].chance) < 5.0), "the chance of each level %s" % rates)
	check(clean, "a failure destroys the item, and the jewels and coins are always spent")
	check(Rules.damage_of(Items.make("weapon", "sword", 9)) == 34.0 and Rules.damage_of(Items.make("weapon", "sword", 15)) == 50.0 and Items.shine(Items.make("helm", "iron", 6)) == 0 and Items.shine(Items.make("helm", "iron", 13)) == 3, "a sword does 18, 34 at +9 and 50 at +15, and shines from +7")
	var nailed := func(plus: int, with: Array, give := true) -> Dictionary:
		s.items = []; s.coins = 5000; bag(s, [Items.make("weapon", "sword", plus)])
		for id: String in Rules.FORGE_JEWELS: bag(s, [Items.jewel(id, Rules.FORGE[plus + 1][id])])
		if give: bag(s, [Items.jewel("charm", 2), Items.jewel("nail", 2)])
		return s.forge({"at": "bag", "i": 0}, with)
	var charmed := 0
	var nail_ok := true
	for i in 3000:
		var r: Dictionary = nailed.call(12, ["charm", "nail"])
		charmed += 1 if r.win else 0
		nail_ok = nail_ok and s.items[0].plus == (13 if r.win else 11) and r.plus == s.items[0].plus and s.jewels("charm") == 1 and s.jewels("nail") == 1
	check(nail_ok and absf(charmed / 30.0 - 65.0) < 3.0, "with both talismans +13 works in %.0f of 100, a failure costs one level, and one of each is used up" % (charmed / 30.0))
	nail_ok = true
	for i in 200:
		var r: Dictionary = nailed.call(9, ["nail"])
		nail_ok = nail_ok and (r.win or s.items[0].plus == 9) and s.jewels("charm") == 2
	check(nail_ok, "the nail never lets it fall below +9, and a talisman that you did not lay down stays")
	nail_ok = true
	for i in 200:
		var r: Dictionary = nailed.call(12, ["charm", "nail"], false)
		nail_ok = nail_ok and (r.win or s.items.is_empty())
	check(nail_ok and Items.jewel_block("nail", Items.make("weapon", "sword", 9)) != "", "who has no nail loses the item, and it does nothing outside of the anvil")
	var kinds := {}
	for i in 4000:
		var j: String = Items.random_jewel(rng).id
		kinds[j] = kinds.get(j, 0) + 1
	check(kinds.size() == 5 and kinds.bless > kinds.soul and kinds.soul > kinds.chaos, "you find more Bless than Soul, and more Soul than Chaos %s" % kinds)

	print("Piles of jewels")
	s = service(9); s.enter(0, 0, 0); s.items = []
	for i in 70: bag(s, [Items.jewel("soul")])
	check(s.items.map(func(i): return int(i.n)) == [30, 30, 10] and s.jewels("soul") == 70, "70 jewels lie on three piles of 30, 30 and 10")
	var half: Dictionary = s.split({"at": "bag", "i": 0})
	check(int(s.items[0].n) == 15 and int(s.item_at(half).n) == 15 and tidy(s.items, Service.BAG) and s.jewels("soul") == 70, "a split pile is two halves in two cells")
	var here: Dictionary = s.items[2]
	check(s.move(half, "bag", int(here.x), int(here.y)) and int(here.n) == 25 and s.items.size() == 3, "a pile dropped on another one becomes one")
	check(s.split({"at": "bag", "i": 0}).size() == 2 and s.store({"at": "bag", "i": 0}) == "vault" and s.store({"at": "bag", "i": 0}) == "vault" and s.vault.size() == 2 and s.vault[0].n == 30, "in the vault they find their pile")
	s.sort("bag"); check(tidy(s.items, Service.BAG) and s.jewels("soul") + s.vault[0].n + s.vault[1].n == 70, "nothing is lost on the way")
	s.items = []; bag(s, [Items.jewel("bless")]); check(s.split({"at": "bag", "i": 0}).is_empty(), "one jewel stays one")
	s.items = []; bag(s, [Items.jewel("bless", 30), sword()])
	for i in 6: s.use_jewel({"at": "bag", "i": 0}, {"at": "bag", "i": 1})
	check(s.items[0].n == 24 and s.items[1].plus == 6, "using them takes one after the other")
	var pay: int = s.coins; s.sell("smith", {"at": "bag", "i": 0}); check(s.coins == pay + 24 * 30, "selling a pile pays for all of them")
	s.items = []
	for i in 59: s.items.append({"type": "ring", "id": "bone", "x": i % 10, "y": i / 10})
	s.items.append({"type": "jewel", "id": "soul", "n": 28, "x": 9, "y": 5})
	check(Items.put(s.items, Service.BAG, Items.jewel("soul", 2)) and not Items.put(s.items, Service.BAG, Items.jewel("soul")) and s.jewels("soul") == 30, "a full bag still takes jewels until the pile is full")

	print("Bonuses")
	var fine := true
	var dmgs := {}
	for i in 12000:
		var it := Items.roll(rng, 1 + i % 100, "elite")
		for m: String in it.mods:
			if it.rarity < 5: fine = fine and Items.tier(it, m) >= 1 and Items.tier(it, m) <= Items.tier_top(it.level) and is_equal_approx(it.mods[m], Items.tier(it, m) * Items.MODS[m].step)
			if m == "dmg" and it.rarity < 5: dmgs[int(it.mods[m])] = true
	var steps := dmgs.keys(); steps.sort()
	check(fine and steps == [7, 14, 21, 28, 35, 42, 49, 56, 63, 70], "bonuses come in steps, up to 10 of them: damage %s" % [steps])
	var again := {"up": 0, "down": 0, "others": 0}
	var kept := true
	for i in 3000:
		var it := Items.roll(rng, 50, "great", "weapon", "sword"); it.erase("unique"); it.rarity = 4; Items.roll_mods(rng, it)
		s.items = []; bag(s, [it, Items.jewel("harmony"), Items.jewel("creation")])
		var names: Array = it.mods.keys()
		var r: Dictionary = s.use_jewel(s.find_jewel("harmony"), {"at": "bag", "i": 0})
		kept = kept and it.mods.keys() == names and it.mods.keys().all(func(m): return Items.tier(it, m) >= 1 and Items.tier(it, m) <= 6)
		again.up += r.moved.values().count(1) + r.moved.values().count(2); again.down += r.moved.values().count(-1)
		s.use_jewel(s.find_jewel("creation"), {"at": "bag", "i": 0})
		kept = kept and it.mods.size() == names.size()
		if i % 10 == 0: again.others += 1 if it.mods.keys() != names else 0
	check(kept and again.up > 3000 and again.down > 3000, "Harmony moves each bonus up or down inside its limits, Creation makes as many new ones %s" % again)
	var whole := Items.unique("twin")
	s.items = []; bag(s, [whole, Items.jewel("creation"), Items.jewel("harmony", 9), sword()])
	check(s.use_jewel(s.find_jewel("creation"), {"at": "bag", "i": 0}).is_empty() and s.use_jewel(s.find_jewel("harmony"), {"at": "bag", "i": 3}).is_empty(), "a unique item stays what it is, and an item without bonuses has nothing to change")
	for i in 9: s.use_jewel(s.find_jewel("harmony"), {"at": "bag", "i": 0})
	check(whole.mods.dmg >= 30 and whole.mods.dmg <= 46 and whole.mods.size() == 3, "but Harmony moves its numbers between 80 and 120 in 100 (damage %d, made with 38)" % whole.mods.dmg)

	print("Saved games")
	s = service(8); s.path = "user://test_items.json"; s.create("knight", "Test")
	s.coins = 77; s.gear.weapon = sword(3); bag(s, [Items.roll(rng, 5, "great"), Items.jewel()]); s.enter(0, 0, 0)
	var t := service(); t.path = s.path; t.load_save()
	check(t.coins == 77 and int(t.weapon().plus) == 3 and Items.title(t.items[0]) == Items.title(s.items[0]) and str(t.stats()) == str(s.stats()) and tidy(t.items, Service.BAG), "a saved game comes back the same %s" % [[t.coins, Items.title(t.items[0]), Items.title(s.items[0]), t.stats(), s.stats()]])
	for i in 60: bag(s, [Items.make("armor", "iron")]); s.store({"at": "bag", "i": s.items.size() - 1}, "vault2")
	var n := [s.vault.size(), s.vault2.size(), s.vault3.size()]
	check(n == [15, 15, 15] and tidy(s.vault, Service.VAULT) and tidy(s.vault2, Service.VAULT) and tidy(s.vault3, Service.VAULT), "the vault has three tabs, and a full one sends the item on: %s" % [n])
	check(s.store({"at": "bag", "i": s.items.size() - 1}) == "", "but a full vault is full")
	s.items = s.items.slice(0, 1); check(s.move({"at": "vault2", "i": 3}, "bag") and s.vault2.size() == 14 and s.move({"at": "vault3", "i": 0}, "vault2") and s.vault3.size() == 14, "items move between the tabs and the bag")
	t = service(); t.path = s.path; t.load_save()
	check(t.vault.size() == 15 and t.vault2.size() == 15 and t.vault3.size() == 14, "a saved game keeps all three")
	var f := FileAccess.open(s.path, FileAccess.WRITE)
	f.store_string('{"coins":50,"flasks":3,"items":[{"type":"jewel","id":"blood"},{"type":"weapon","id":"axe","plus":2},{"type":"weapon","id":"spear","plus":0}],"equipped":1,"vault":[{"type":"weapon","id":"sword","plus":1}],"grave":{},"robbed":[],"deepest":4,"bosses":[]}'); f.close()
	t = service(); t.path = s.path; t.load_save()
	check(t.weapon().id == "axe" and int(t.weapon().plus) == 2 and t.items.size() == 2 and t.vault.size() == 1 and t.deepest == 4 and t.gear.size() == 6 and t.jewels("bless") == 1, "an old game keeps everything, and its Blood Jewel is a Jewel of Bless")
	check(FileAccess.file_exists("user://test_items_old.json"), "and a copy of the old file")
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_items.json")); DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_items_old.json"))

# --- characters ------------------------------------------------------------------

func heroes() -> void:
	print("Levels")
	var foes := []
	for level: int in [97, 90, 73]: # the hound is level 97
		var w := World.new(); w.setup(Levels.get_floor(25), 1, Items.SHOVEL, 3, Items.stats({}, Hero.grown("knight", level)))
		var e = w.spawn("hound", 400.0, Levels.GROUND, "idle"); foes.append(e.max_hp)
	check(foes[0] == foes[1] and foes[2] > foes[0] * 1.2, "eight levels below a monster cost nothing, more of them do (hound: %s)" % [foes])
	var m := World.new(); var l := Levels.get_floor(7); l.spawns = []; l.planks = []; m.setup(l, 1, Items.BRANCH, 3)
	m.player.x = 400.0; m.shoot("knife", 520.0, m.player.y - 31.0, -120.0, 0.0, 10.0, 0.0); m.cast("bolt", 10.0, 1.0)
	for i in 40: m.tick(0)
	check(m.shots.is_empty() and m.player.hp == m.player.gear.hp, "a bolt from the staff knocks a knife out of the air")
	var s := service(3); s.create("knight", "Alma")
	check(s.hero.level == 1 and s.stats().hp == 100.0 and s.stats().mana == 50.0 and s.gear.values().all(func(i): return Items.unfit(i, s.hero) == ""), "a new knight can wear all he has")
	var ups := 0
	for i in 60: s.enter(1, 99, 0); ups += s.report_kill("normal", "spider").ups
	check(s.hero.level > 6 and s.hero.level < 14 and ups == s.hero.level - 1 and s.hero.points == ups * 5, "60 spiders make him level %d, and give %d points" % [s.hero.level, s.hero.points])
	check(Hero.worth("spider", "normal", 0, 60) * 8 < Hero.worth("spider", "normal", 0, 1) and Hero.worth("spider", "elite", 5, 1) > 8 * Hero.worth("spider", "normal", 0, 1), "weak monsters teach a strong hero almost nothing, an Elite a lot")
	var a := s.stats()
	var p: int = s.hero.points
	check(s.spend_point("str", 10) == 10 and s.spend_point("vit", 8) == 8 and s.spend_point("agi", 9999) == p - 18 and s.spend_point("ene") == 0 and s.hero.points == 0, "you cannot spend more points than you have")
	var b := s.stats()
	check(b.dmg == a.dmg + 1.0 and b.hp == a.hp + 2.0 and b.stamina > a.stamina and b.speed > 0.0 and b.carry > a.carry, "strength hits harder and carries more, vitality is health, agility is speed")
	s.enter(0, 0, 0); s.coins = 0
	check(not s.reset_points(), "forgetting costs coins")
	s.coins = 1000
	check(s.reset_points() and s.hero.points == p and s.hero.str == 28 and s.coins == 1000 - s.reset_cost(), "and gives every point back")
	print("What items need")
	for cls in Hero.CALLINGS:
		check(Items.start_gear(cls).values().all(func(i): return Items.unfit(i, Hero.fresh(cls)) == "") and Items.unfit(Items.bare(cls), Hero.fresh(cls)) == "", "a new %s can use everything he begins with" % cls)
	var line := []
	for w: String in Items.WEAPON_FLOOR:
		var n := Items.needs(Items.make("weapon", w)); line.append("%s %s" % [w, n])
		var h := Hero.grown("mage" if Rules.WEAPONS[w].get("magic", false) else "knight", 1 + 4 * (Items.WEAPON_FLOOR[w] - 1))
		var most := Hero.grown(h.cls, h.level, [0.5, 0.2, 0.25, 0.05] if h.cls == "knight" else [])
		check(Items.unfit(Items.make("weapon", w), most) == "" or Items.WEAPON_FLOOR[w] < 6, "who comes to floor %d can use what lies there: %s" % [Items.WEAPON_FLOOR[w], w])
	for type in ["helm", "armor", "gloves", "boots", "shield", "cloak", "ring"]:
		for id: String in Items.KINDS[type]:
			var k: Dictionary = Items.KINDS[type][id]
			line.append("%s %s %s" % [id, type, Items.needs(Items.make(type, id))])
			var at := maxi(1, 1 + 4 * (int(k.get("floor", 1)) - 1))
			check(Items.unfit(Items.make(type, id), Hero.grown(k.get("cls", "knight"), at, [0.5, 0.2, 0.25, 0.05] if k.get("cls", "") == "" else [])) == "" or k.get("floor", 1) < 6, "%s %s" % [id, type])
	print("        ", ", ".join(line))
	s = service(4); s.create("knight", "Bram"); s.items = [Items.make("weapon", "greatsword"), Items.make("weapon", "marrow")]
	for i in 2: s.items[i].x = i * 3; s.items[i].y = 0
	check(not s.equip({"at": "bag", "i": 0}) and not s.equip({"at": "bag", "i": 1}) and s.items.size() == 2 and not s.gear.has("weapon"), "too weak: it stays in the bag (%s)" % Items.unfit(s.items[0], s.hero))
	s.hero.str = 400; s.hero.ene = 400; s.hero.level = 200
	check(s.equip({"at": "bag", "i": 0}) and not s.equip({"at": "bag", "i": 0}) and s.weapon().id == "greatsword", "strong enough: he takes it. Only a mage uses a staff")

	print("Several characters")
	s = service(5); s.path = "user://test_heroes.json"
	check(s.create("knight", "Alma") == "" and s.create("mage", "Bram") == "" and s.create("mage", "bram") != "" and s.create("mage", "x") != "" and s.create("cook", "Carl") != "" and s.heroes.size() == 2, "names must be free and not too short")
	check(s.hero.cls == "mage" and s.weapon().id == "branch" and s.who == 1, "the new one plays")
	s.coins = 55; s.hero.level = 9; s.hero.points = 12
	var ring := Items.make("ring", "bone"); Items.put(s.items, Service.BAG, ring)
	check(s.store({"at": "bag", "i": 0}) == "vault" and s.choose(0) and s.coins == 0 and s.hero.level == 1 and s.items.is_empty() and s.vault.size() == 1 and s.move({"at": "vault", "i": 0}, "bag") and s.items[0].id == "bone", "what one puts in the vault, the other can take out")
	s.die(0.0, 0)
	var t := service(); t.path = s.path; t.load_save()
	check(t.heroes.size() == 2 and t.who == 0 and t.hero.name == "Alma" and not t.grave.is_empty() and t.choose(1) and t.coins == 55 and t.hero.level == 9 and t.hero.points == 12 and t.grave.is_empty() and t.gear.armor.id == "robe", "all come back from a saved game, each with his own coins, level and grave")
	check(t.remove(1) and t.heroes.size() == 1 and t.hero.name == "Alma" and t.remove(0) and t.who == -1 and t.heroes.is_empty(), "characters can be deleted")
	s = service(); s.path = t.path; s.load_save()
	check(s.heroes.is_empty() and s.who == -1 and s.started, "and stay deleted")
	for i in 5: s.create("knight", "Hero%d" % i)
	check(s.create("knight", "Sixth") != "" and s.heroes.size() == 5, "five is enough")
	print("A game from before there were levels")
	var f := FileAccess.open(s.path, FileAccess.WRITE)
	f.store_string('{"version":2,"coins":22814,"flasks":5,"gear":{"weapon":{"type":"weapon","id":"cleaver","plus":7},"helm":{"type":"helm","id":"bell","plus":1}},"items":[{"type":"jewel","id":"soul","x":3,"y":2}],"vault":[{"type":"weapon","id":"sword","plus":1,"x":0,"y":0}],"vault2":[],"vault3":[{"type":"jewel","id":"chaos","x":0,"y":0}],"grave":{"floor":30,"x":200,"until":9,"items":[{"type":"ring","id":"bone"}],"coins":40},"robbed":[],"trips":80,"market":[],"market_day":80,"deepest":30,"bosses":[10,20,30]}'); f.close()
	t = service(); t.path = s.path; t.load_save()
	check(t.coins == 22814 and t.weapon().id == "cleaver" and t.items.size() == 1 and t.vault.size() == 1 and t.vault3.size() == 1 and t.grave.items.size() == 1 and t.trips == 80 and t.bosses == [10, 20, 30] and t.flasks == 5, "it keeps everything")
	check(t.hero.level >= 117 and t.hero.points == (t.hero.level - 1) * 5 and FileAccess.file_exists("user://test_heroes_v2.json"), "it becomes a knight of level %d with %d free points, and the old file stays" % [t.hero.level, t.hero.points])
	t.save(); s = service(); s.path = t.path; s.load_save()
	check(s.coins == 22814 and s.hero.level == t.hero.level and s.heroes.size() == 1, "and it is saved in the new way")
	f = FileAccess.open(s.path, FileAccess.WRITE); f.store_string("{oh no"); f.close()
	s = service(); s.path = t.path; s.load_save(); check(FileAccess.file_exists("user://test_heroes_broken.json"), "a broken file is kept, too")
	for e in ["", "_v2", "_broken"]: DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test_heroes%s.json" % e))

func strong(cls := "knight", level := 80) -> Dictionary:
	return Items.stats(Items.start_gear(cls), Hero.grown(cls, level))

func cast(w: World, key: int, ticks := 60) -> Dictionary:
	var seen := {}
	hold(w, 0, 2)
	for i in ticks:
		w.tick(key if i < 3 else 0)
		for e in w.events: seen[e.type] = seen.get(e.type, 0) + 1
		w.events.clear()
	return seen

func skills() -> void:
	const P := preload("res://sim/player_sim.gd")
	print("Skills of the knight")
	var w := plain("spider", 40.0); w.player.wear(strong("knight", 1)); w.player.mana = 50.0
	check(cast(w, P.SKILL1).has("no_level") and w.player.mana == 50.0, "a skill needs its level")
	w = plain("spider", 40.0); w.player.wear(strong()); w.player.mana = 3.0
	check(cast(w, P.SKILL1, 5).has("no_mana") and w.player.state == "move", "and mana")
	for q: Array in [["whirl", P.SKILL1, 40.0], ["wave", P.SKILL2, 150.0], ["burial", P.SKILL4, 90.0]]:
		w = plain("butcher", q[2]); w.player.wear(strong()); w.player.mana = w.player.gear.mana
		var full: float = w.enemies[0].hp
		var before: float = w.player.mana
		var seen := cast(w, q[1], 90)
		check(seen.has("skill_" + q[0]) and w.enemies[0].hp < full and w.player.mana < before and w.player.state in ["move", "hurt"], "%s: %d damage at %d px" % [q[0], full - w.enemies[0].hp, q[2]])
	var lost := []
	for k in 2:
		w = plain("", 0); w.player.wear(strong())
		if k == 1: w.player.mana = 99.0; cast(w, P.SKILL3, 40)
		var hp: float = w.player.hp
		w.player.burn(w, 30.0) if w.player.has_method("burn") else null
		lost.append(hp - w.player.hp)
	check(lost[1] < lost[0] * 0.75, "Iron Will: %d instead of %d damage" % [lost[1], lost[0]])
	print("The mage")
	for q: Array in [["light", P.ATTACK, 200.0], ["heavy", P.HEAVY, 150.0], ["pillar", P.SKILL1, 180.0], ["frost", P.SKILL4, 80.0]]:
		w = plain("butcher", q[2]); w.player.weapon = Items.make("weapon", "candle"); w.player.wear(strong("mage")); w.player.mana = w.player.gear.mana
		var full: float = w.enemies[0].hp; cast(w, q[1], 100)
		check(w.enemies[0].hp < full, "%s: %d damage at %d px" % [q[0], full - w.enemies[0].hp, q[2]])
		if q[0] == "frost": check(w.enemies[0].frozen > 0, "and it is frozen")
	w = plain("", 0); w.player.weapon = Items.BRANCH; w.player.wear(strong("mage")); w.player.mana = 90.0
	var x: float = w.player.x; cast(w, P.SKILL2 | P.RIGHT, 30); check(w.player.x > x + 95.0, "Blink: %d px" % (w.player.x - x))
	w.player.x = w.level.width - 60.0; hold(w, 0, 5); cast(w, P.SKILL2 | P.RIGHT, 30); check(w.player.x < w.level.width - 5.0, "never through a wall")
	cast(w, P.SKILL3, 40); var hp: float = w.player.hp; var m: float = w.player.mana; w.player.burn(w, 30.0) if w.player.has_method("burn") else null
	check(w.player.mana < m - 8.0 and w.player.hp > hp - 20.0, "Soul Barrier: %d health and %d mana pay for 30 damage" % [hp - w.player.hp, m - w.player.mana])

## An empty room with one enemy, dist pixels in front of the hero.
func duel(species: String, dist: float, weapon := "sword", role := "normal", power := 1, face := -1) -> World:
	var w := World.new()
	var l := Levels.get_floor(7); l.spawns = []; l.planks = []; l.solids = l.solids.slice(0, 4); l.erase("stairs") # flat ground: only floor, walls and ceiling
	w.setup(l, 3, {"type": "weapon", "id": weapon, "plus": 0}, 3)
	w.player.gear.level = 400 # these tests are about moves, not about levels
	w.player.x = 400.0
	if species != "":
		var e = w.spawn(species, 400.0 + dist, Levels.GROUND, "idle", role, power)
		e.facing = face
		e.cooldown = 60
		if species == "villager": e.stood_up = true
	w.tick(0); w.tick(0)
	return w

## Holds the buttons for some ticks. Stops early when the check says so.
func hold(w: World, bits: int, n: int, stop := Callable()) -> bool:
	for i in n:
		w.tick(bits)
		if stop.is_valid() and stop.call():
			return true
	return false

func events(w: World, type: String) -> int:
	return w.events.filter(func(e): return e.type == type).size()

func combat() -> void:
	const P := preload("res://sim/player_sim.gd")
	print("Attacks")
	var w := duel("", 0)
	hold(w, P.ATTACK, 2); var light: float = 100.0 - w.player.stamina
	check(w.player.state == "attack" and w.player.act.name == "slash", "light attack")
	w = duel("", 0)
	hold(w, P.HEAVY, 2); var heavy: float = 100.0 - w.player.stamina
	check(w.player.act.heavy and heavy > light * 1.5, "heavy attack costs more stamina (%d and %d)" % [light, heavy])
	var dealt := {}
	for how in [["light", P.ATTACK, 2], ["heavy", P.HEAVY, 2], ["charged", P.HEAVY, 70]]:
		w = duel("guard", 44.0, "sword"); w.enemies[0].set_state("recover"); w.enemies[0].hp = 999.0; w.enemies[0].tough = 999.0
		w.enemies[0].speed = 0.0; w.enemies[0].windup = 999; w.enemies[0].open_ticks = 999; w.enemies[0].set_state("open"); w.enemies[0].species = "x"
		w.player.facing = 1
		w.player.weapon.id = "axe"
		# an open enemy would give a critical, so look at the plain blow only
		w.enemies[0].set_state("windup")
		hold(w, how[1], how[2]); hold(w, 0, 60)
		dealt[how[0]] = 999.0 - w.enemies[0].hp
	check(dealt.heavy > dealt.light * 1.7 and dealt.charged > dealt.heavy * 1.4, "damage grows from light to heavy to charged: %s" % dealt)
	w = duel("", 0)
	hold(w, P.RIGHT | P.SPRINT, 30)
	check(w.player.vx > 190.0 and w.player.stamina < 96.0, "sprinting is fast and uses stamina (%.0f px/s, %.0f left)" % [w.player.vx, w.player.stamina])
	hold(w, P.RIGHT | P.SPRINT | P.ATTACK, 2)
	check(w.player.act.name == "sweep", "running attack")
	w = duel("villager", 60.0)
	hold(w, P.JUMP | P.RIGHT, 14); hold(w, P.JUMP | P.RIGHT | P.HEAVY, 2)
	check(w.player.act.name == "jump", "jump attack")
	hold(w, 0, 60)
	check(events(w, "plunge") == 1 and w.enemies[0].hp < w.enemies[0].max_hp - 20.0, "it lands on the enemy (hp %d of %d)" % [w.enemies[0].hp, w.enemies[0].max_hp])
	var sets := {}
	for id in Rules.WEAPONS:
		var d: Dictionary = Rules.WEAPONS[id]
		sets[[d.light, d.heavy, d.run, d.windup]] = true
	check(sets.size() == Rules.WEAPONS.size(), "all %d weapons fight differently" % sets.size())

	print("Stamina")
	w = duel("", 0)
	var swings := 0
	for i in 400:
		w.tick(P.ATTACK if i % 2 == 0 else 0)
	swings = events(w, "swing")
	check(events(w, "tired") > 0 and swings < 16, "attacking without a break runs out of stamina (%d swings in 400 ticks)" % swings)
	hold(w, 0, 200)
	check(w.player.stamina == 100.0, "it comes back when you rest")

	print("Shield")
	var hit := func(bits: int, early: int, kind := "", face := 1) -> World:
		var v := duel("", 0)
		v.player.facing = face
		if early > 0: hold(v, bits, early)
		v.player.take_hit(v, 20.0, -1, null, kind)
		return v
	w = hit.call(P.BLOCK, 25)
	check(w.player.hp == 97.0 and w.player.stamina < 85.0 and w.player.state == "guard", "blocking stops 85%% of the damage and costs stamina (%d hp, %d stamina)" % [w.player.hp, w.player.stamina])
	check(hit.call(P.BLOCK, 25, "", -1).player.hp == 80.0, "a shield does not cover your back")
	check(hit.call(P.BLOCK, 25, "wave").player.hp == 80.0, "waves run under the shield")
	check(hit.call(P.BLOCK, 5).player.hp == 100.0, "raising it just in time is a parry")
	check(hit.call(P.BLOCK, 5, "heavy").player.hp < 100.0, "charges cannot be parried")
	w = duel("", 0); hold(w, P.BLOCK, 25)
	for i in 5: w.player.take_hit(w, 20.0, -1)
	check(w.player.state == "broken" and events(w, "guard_broken") == 1, "blocking too much breaks your guard")
	w = duel("", 0); hold(w, P.BLOCK, 10); hold(w, 0, 3); hold(w, P.BLOCK, 3); w.player.take_hit(w, 20.0, -1)
	check(w.player.state == "guard", "tapping the shield again and again does not parry")

	print("Parry and riposte")
	for species in ["spider", "rat", "villager", "guard", "warrior", "wretch"]:
		w = duel(species, 40.0)
		var e = w.enemies[0]
		e.set_state("windup"); e.t = e.windup - 5
		hold(w, P.BLOCK, 20, func(): return e.state == "open")
		var opened: bool = e.state == "open"
		hold(w, 0, 10); e.hp = 400.0
		hold(w, P.ATTACK, 2); var began: bool = w.player.state == "crit"; hold(w, 0, 30)
		check(opened and began and is_equal_approx(e.hp, 400.0 - 54.0), "%s: parry opens it, the riposte takes %d" % [species, 400 - e.hp])

	var missed := []
	for species in ["spider", "rat", "villager", "guard", "warrior", "wretch"]: # the flash starts 13 ticks early
		for dist in [34.0, 46.0, 55.0] if species != "wretch" else [28.0, 34.0, 44.0]: # short arms
			for at in [9, 6, 3]:
				w = duel(species, dist)
				var foe = w.enemies[0]
				foe.set_state("windup"); foe.t = 1
				hold(w, 0, 60, func(): return foe.contact_in(w.player) <= at)
				if not hold(w, P.BLOCK, 24, func(): return foe.state == "open"): missed.append([species, dist, at])
	check(missed.is_empty(), "raising the shield during the white flash always parries %s" % [missed])

	var late := {}
	for q: Array in [["villager", "raise", 70.0], ["rat", "rev", 90.0], ["rat", "rev", 120.0], ["guard", "aim", 90.0], ["guard", "aim", 120.0]]: # the red flash too
		for power in [3, 4]:
			w = duel(q[0], q[2], "sword", "elite", power)
			var foe = w.enemies[0]
			foe.set_state(q[1])
			var said := -1
			for i in 120:
				w.tick(0)
				if w.player.hp < 100.0: break
				if said < 0 and foe.danger_in(w.player) in range(0, 8): said = i + foe.danger_in(w.player)
				if foe.state in ["recover", "hurt"]: said = -99; break
			late["%s %d at %d" % [q[1], power, q[2]]] = w.ticks - 3 - said
	check(late.values().all(func(d): return absi(d) <= 2), "the red flash ends when the blow lands (ticks off: %s)" % late)

	print("Backstab")
	w = duel("guard", 80.0, "sword", "normal", 1, 1)
	hold(w, P.RIGHT, 40, func(): return w.enemies[0].x - w.player.x < 34.0)
	hold(w, P.ATTACK, 2); var stabbed: bool = w.player.state == "crit" and w.player.behind; hold(w, 0, 30)
	check(stabbed and w.enemies[0].hp < w.enemies[0].max_hp * 0.42, "a guard that did not see you takes a backstab (hp %d of %d)" % [w.enemies[0].hp, w.enemies[0].max_hp])
	w = duel("guard", 60.0); var g = w.enemies[0]; g.set_state("windup"); g.t = g.windup - 6; g.again = false
	hold(w, P.RIGHT | P.ROLL, 26); hold(w, P.LEFT, 3); hold(w, 0, 1)
	hold(w, P.ATTACK, 2)
	check(w.player.hp == 100.0 and w.player.state == "crit", "rolling through its swing puts you behind it (%s, %d hp)" % [w.player.state, w.player.hp])

	print("Bone Warrior")
	w = duel("warrior", 36.0, "sword", "normal", 1, 1); var bw = w.enemies[0]; bw.hp = 500.0; bw.max_hp = 500.0
	hold(w, P.ATTACK, 2); hold(w, 0, 12)
	check(w.player.state != "crit" and bw.hp == 500.0 and events(w, "block") == 1, "the shield on its back stops a backstab")
	w = duel("warrior", 36.0); bw = w.enemies[0]; bw.hp = 500.0; hold(w, P.ATTACK, 2); hold(w, 0, 12)
	check(bw.hp == 482.0, "from the front nothing protects it (%d)" % (500 - bw.hp))
	w = duel("warrior", 36.0, "sword", "normal", 1, 1); bw = w.enemies[0]; bw.hp = 500.0
	hold(w, P.HEAVY, 2); hold(w, 0, 40, func(): return bw.bare)
	check(bw.bare and bw.state == "open", "a heavy attack from behind breaks the shield")
	hold(w, 0, 50); bw.facing = 1; bw.set_state("chase"); w.player.x = bw.x - 34.0; w.player.facing = 1
	w.player.stamina = 100.0; hold(w, P.ATTACK, 2)
	check(w.player.state == "crit" and w.player.behind, "after that a backstab works (%s)" % w.player.state)
	w = duel("warrior", -34.0); bw = w.enemies[0]; bw.facing = -1; bw.set_state("bash"); var told := -1
	for i in 40:
		if told < 0 and bw.danger_in(w.player) == 6: told = i + 6
		w.tick(0)
		if w.player.hp < 100.0: told -= i; break
	check(w.player.hp < 100.0 and absi(told) <= 2, "who stays behind it gets the shield, and the red flash tells it (%d ticks off)" % told)
	w = duel("warrior", 150.0, "sword", "elite", 3); bw = w.enemies[0]; w.player.safe = 100000; bw.set_state("throw"); hold(w, 0, 44)
	var out: bool = not bw.covered(); hold(w, 0, 200, func(): return bw.covered())
	check(out and bw.covered() and w.shots.is_empty(), "the Elite throws its shield and it comes back")
	var off := []
	for dist in [90.0, 115.0, 140.0]:
		w = duel("warrior", dist, "sword", "elite", 3); bw = w.enemies[0]; bw.set_state("throw"); var due := -1
		for i in 120:
			if due < 0 and bw.state == "throw" and bw.danger_in(w.player) <= 13: due = i + bw.danger_in(w.player)
			w.tick(0)
			if w.player.hp < 100.0: off.append(i - due); break
	check(off.size() == 3 and off.all(func(d): return d in range(0, 30)), "its red flash comes before the shield (ticks after it: %s)" % [off])
	w = duel("warrior", 40.0); var second = w.spawn("warrior", 470.0, Levels.GROUND, "chase"); var third = w.spawn("warrior", 500.0, Levels.GROUND, "chase"); w.player.safe = 1000000; var both := 0
	for i in 1500:
		w.tick(0); w.player.hp = 100.0; w.player.safe = 1000
		if w.enemies.filter(func(e): return e.state in ["windup", "strike"]).size() > 1: both += 1
	check(both < 30, "in a row only one attacks at a time (%d of 1500 ticks)" % both)
	var strength := {}; var odd := []; var many := []
	for id in range(1, Levels.LAST + 1):
		var f := World.new(); f.setup(Levels.get_floor(id), 1, Items.SHOVEL, 3); many.append(f.enemies.size())
		for e in f.enemies:
			var kind: String = e.species + (" ghost" if id in range(91, 100) else "") # the dead of floors 91 to 99 are stronger than the living, but equal among themselves
			if strength.get_or_add(kind, [e.max_hp, e.dmg]) != [e.max_hp, e.dmg]: odd.append([id, kind])
	check(strength.keys().all(func(k): return not k.ends_with(" ghost") or strength[k][0] > strength[k.trim_suffix(" ghost")][0]), "a ghost is stronger than the same monster in life")
	check(odd.is_empty() and strength.size() >= 16, "the same monster is the same on every floor %s" % [odd])
	check([2, 4, 6, 8, 9].all(func(id): return many[id - 1] > many[id - 2]), "a floor with the monsters of the one before has more of them %s" % [many.slice(0, 10)])

	print("Bone Wretch")
	w = duel("wretch", 40.0); var wr = w.enemies[0]; wr.set_state("buried"); w.player.x = 300.0; hold(w, P.ATTACK, 2); hold(w, 0, 40)
	var hidden: bool = wr.state == "buried"; w.player.x = 400.0; hold(w, 0, 4); var out_now: bool = wr.state == "rise"; hold(w, 0, 44)
	check(hidden and out_now and wr.state != "rise", "it waits in the wall until you are near, then climbs out (%s)" % wr.state)
	w = duel("wretch", 34.0); wr = w.enemies[0]; w.player.safe = 100000; wr.start("claw"); hold(w, 0, 32); var again_now: bool = wr.state == "windup" and wr.act == "again"; hold(w, 0, 26)
	check(again_now and wr.state == "recover", "it claws twice, then you can hit back")
	w = duel("wretch", 90.0); wr = w.enemies[0]; wr.start("jump"); hold(w, 0, 70, func(): return w.player.hp < 100.0); hold(w, 0, 20)
	check(w.player.hp < 100.0 and wr.state == "recover" and wr.rest == 50, "its jump reaches you, and then it lies on its face")
	var by := {}
	for q: Array in [["shovel", 10], ["spear", 14], ["sword", 18]]:
		w = duel("wretch", 34.0, q[0]); wr = w.enemies[0]; wr.hp = 100.0; wr.cooldown = 999; wr.speed = 0.0; hold(w, P.ATTACK, 2); hold(w, 0, 22); by[q[0]] = (100.0 - wr.hp) / q[1]
	check(is_equal_approx(by.shovel, 1.3) and by.spear < 0.85 and by.sword == 1.0, "bones break under the shovel, a spear goes between them (%s)" % by)
	w = duel("wretch", 40.0, "sword", "elite", 3); wr = w.enemies[0]; wr.set_state("frenzy"); w.player.stamina = 100.0; hold(w, 0, 22); hold(w, P.BLOCK, 16, func(): return wr.state == "open")
	check(wr.state == "open", "one parry stops the frenzy of the Elite")

	print("Poise and guard breaks")
	var need := {}
	for id in ["dagger", "sword", "greatsword"]:
		w = duel("villager", 40.0, id); w.enemies[0].hp = 999.0; w.enemies[0].max_hp = 999.0; w.enemies[0].speed = 0.0; w.enemies[0].cooldown = 9999
		var hits := 0
		for i in 400:
			w.enemies[0].x = w.player.x + 34.0; w.enemies[0].cooldown = 99
			var hp_was: float = w.enemies[0].hp
			w.tick(P.ATTACK if i % 2 == 0 else 0); w.player.stamina = 100.0
			if w.enemies[0].hp < hp_was: hits += 1
			if w.enemies[0].state == "hurt": break
		need[id] = hits
	check(need.greatsword == 1 and need.sword == 2 and need.dagger > 2, "hits to stagger a villager: %s" % need)
	w = duel("guard", 36.0); hold(w, P.ATTACK, 2); hold(w, 0, 12)
	check(events(w, "block") == 1 and w.enemies[0].hp == w.enemies[0].max_hp, "a guard blocks a light attack")
	w = duel("guard", 36.0); hold(w, P.HEAVY, 2); hold(w, 0, 30, func(): return w.enemies[0].state == "open")
	check(w.enemies[0].state == "open", "a heavy attack breaks its guard")
	w = duel("guard", 36.0); hold(w, P.BLOCK, 12); hold(w, P.BLOCK | P.ATTACK, 2); hold(w, P.BLOCK, 14, func(): return w.enemies[0].state == "open")
	check(w.player.act.name == "kick" and w.enemies[0].state == "open", "a kick breaks its guard")
	w = duel("guard", 36.0, "greatsword"); w.enemies[0].set_state("windup"); w.enemies[0].t = 18
	hold(w, P.ATTACK, 2); hold(w, 0, 40, func(): return w.enemies[0].hp < 40.0)
	check(w.player.hp < 100.0 and w.enemies[0].hp < 40.0, "a greatsword swings through a hit (%d hp left)" % w.player.hp)
	w = duel("widow", 100.0, "sword", "boss"); w.enemies[0].set_state("strike"); w.enemies[0].parried(w)
	var first: String = w.enemies[0].state
	for i in 2: w.enemies[0].parried(w)
	check(first == "recover" and w.enemies[0].state == "open", "three parries open the Widow")

	print("Moments of invulnerability")
	w = duel("", 0); hold(w, P.ROLL | P.RIGHT, 8); w.player.take_hit(w, 20.0, -1)
	check(w.player.hp == 100.0, "a roll passes through an attack")
	w = duel("", 0); hold(w, P.ROLL | P.RIGHT, 22); w.player.take_hit(w, 20.0, -1)
	check(w.player.hp == 80.0, "but not at its end")

## What each boss can do, and what the hero can do about it.
func bosses() -> void:
	const P := preload("res://sim/player_sim.gd")
	print("The Brood Widow")
	var w := duel("", 0)
	hold(w, P.RIGHT, 40); var free: float = absf(w.player.vx)
	w = duel("", 0); w.webs.add(w, 440.0, 78.0, w.player.y); hold(w, P.RIGHT, 40)
	check(w.player.x > 405.0 and absf(w.player.vx) > 40.0 and absf(w.player.vx) < free * 0.7, "a web slows him, but it does not nail him down (%d and %d)" % [free, w.player.vx])
	hold(w, P.ATTACK, 2); hold(w, 0, 30)
	check(w.webs.list.is_empty(), "a sword cuts the web")
	w = duel("", 0); w.webs.add(w, 420.0, 78.0, w.player.y); hold(w, 0, 12); hold(w, P.ROLL | P.RIGHT, 2); hold(w, 0, 20)
	check(w.webs.list.is_empty(), "a roll tears it")
	var snare := func(bits: int, wait: int) -> World:
		var q := plain("", 0.0); var e = q.spawn("widow", 600.0, Levels.GROUND, "idle", "boss", 1); e.facing = -1; q.tick(0)
		e.set_state("snare"); hold(q, 0, wait); hold(q, bits, 2); hold(q, bits & P.BLOCK, 26, func(): return q.player.state == "webbed")
		return q
	check(snare.call(0, 38).player.state == "webbed", "her thread ties him up")
	check(snare.call(P.BLOCK, 38).player.state != "webbed", "a shield stops the thread")
	check(snare.call(P.ROLL | P.RIGHT, 51).player.state != "webbed", "a roll goes through it")
	var times := []
	for busy in [false, true]:
		w = duel("", 0); w.player.tie_up(w); var n := 0
		while w.player.state == "webbed" and n < 400:
			w.tick((P.LEFT if n / 7 % 2 else P.RIGHT) if busy else 0); n += 1
		times.append(n)
	check(times[0] <= 125 and times[1] * 2 < times[0] + 10, "pressing keys breaks the silk sooner (%d ticks, else %d)" % [times[1], times[0]])
	w = duel("widow", 260.0, "sword", "boss"); w.player.x = 900.0; w.enemies[0].x = 300.0; w.enemies[0].set_state("rush")
	hold(w, 0, 120, func(): return w.enemies[0].state == "open")
	check(w.enemies[0].state == "open" and w.player.hp == 100.0, "she runs into the wall and lies open")
	w = duel("widow", 60.0, "sword", "boss"); w.enemies[0].set_state("ceiling"); w.enemies[0].y = w.enemies[0].CEILING; w.enemies[0].phase = 2
	w.enemies[0].take_hit(w, 9999.0, 1); hold(w, 0, 90)
	check(w.enemies[0].state == "dead" and w.enemies[0].y > 290.0, "killed on the ceiling she falls to the floor")
	check(same("widow", 10), "the same buttons give the same fight")
	print("The Drowned Abbot")
	var souls := func(act: String) -> World: # one soul comes from 120 px away
		var q := duel("abbot", 160.0, "sword", "boss"); var e = q.enemies[0]; e.cooldown = 900; e.set_state("chase"); e.souls_wait = 9999
		q.shoot("soul", 0.0, 0.0, 0.0, 0.0, 20.0, 0.0, 900); q.shots[0].merge({"by": e, "a": 0.0, "wait": 2, "back": false}); hold(q, 0, 3); q.shots[0].x = 500.0; q.shots[0].y = 284.0; q.shots[0].vx = -170.0; q.shots[0].vy = 0.0; e.x = 620.0; e.cooldown = 900
		for i in 200:
			var bits := 0
			if act == "strike" and not q.shots.is_empty() and q.shots[0].x - q.player.x < 62.0 and i % 2 == 0 and q.player.state == "move": bits = P.ATTACK
			if act == "block": bits = P.BLOCK
			e.vx = 0.0; e.x = 620.0; e.cooldown = 900; q.tick(bits)
			if q.shots.is_empty(): break
		return q
	w = souls.call(""); check(w.player.hp < 100.0 and w.enemies[0].hp == w.enemies[0].max_hp, "a soul hits the hero")
	w = souls.call("strike"); check(w.player.hp == 100.0 and w.enemies[0].hp < w.enemies[0].max_hp, "a sword sends it back, and it hurts him (%d of %d hp)" % [w.enemies[0].hp, w.enemies[0].max_hp])
	w = souls.call("block"); check(w.player.hp > 90.0, "a shield stops it")
	w = duel("abbot", 60.0, "sword", "boss"); var ab = w.enemies[0]; ab.set_state("surge"); ab.phase = 2; ab.depth = 30.0; hold(w, 0, 60, func(): return w.player.hp < 100.0)
	check(ab.state == "rise" and w.player.hp == 100.0, "nothing happens to who left the bubbles")
	w = duel("abbot", 10.0, "sword", "boss"); ab = w.enemies[0]; ab.set_state("surge"); ab.phase = 2; ab.depth = 30.0; hold(w, 0, 60, func(): return w.player.hp < 100.0)
	check(w.player.hp < 100.0, "he comes up under who stays")
	w = duel("abbot", 200.0, "sword", "boss"); ab = w.enemies[0]; ab.phase = 2; ab.depth = 30.0; ab.set_state("under"); ab.rung(); w.player.x = 60.0; hold(w, 0, 120, func(): return ab.state == "open")
	check(ab.state == "open", "without water he lies on the stones")
	w = duel("abbot", 90.0, "sword", "boss"); ab = w.enemies[0]; ab.phase = 3; w.player.safe = 30; ab.start("swing"); ab.t = ab.windup - 1; hold(w, 0, 4); ab.set_state("recover"); ab.x += 200.0
	check(ab.echoes.size() == 1 and w.player.hp == 100.0, "in the end a ghost learns his blow"); hold(w, 0, 60, func(): return w.player.hp < 100.0); check(w.player.hp < 100.0, "and repeats it where he stood")
	check(same("abbot", 20), "the same buttons give the same fight")

	print("Mother Gristle")
	var cook := func(dist: float, state: String) -> World:
		var q := plain("", 0.0); var e = q.spawn("gristle", 400.0 + dist, Levels.GROUND, "idle", "boss", 1); e.facing = -1; e.cooldown = 900; e.set_state(state); return q
	w = cook.call(200.0, "throw"); hold(w, 0, 90, func(): return w.player.hp < 100.0); check(w.player.hp < 100.0, "her cleaver flies")
	w = cook.call(200.0, "throw"); w.player.safe = 80; hold(w, 0, 160, func(): return w.player.hp < 100.0); check(w.player.hp < 100.0, "and hits on its way back")
	w = cook.call(200.0, "throw"); hold(w, 0, 40); hold(w, P.JUMP, 34); check(w.player.hp == 100.0, "he can jump over it")
	w = cook.call(60.0, "reach"); hold(w, 0, 60, func(): return w.player.state == "webbed"); var held: bool = w.player.state == "webbed"; var had: float = w.player.hp; hold(w, 0, 60); check(held and w.player.hp < had, "she holds him and bites")
	w = cook.call(60.0, "reach"); hold(w, P.BLOCK, 60); check(w.player.state != "webbed", "she cannot hold a shield")
	w = cook.call(60.0, "reach"); hold(w, 0, 60, func(): return w.player.state == "webbed"); var n := 0
	while w.player.state == "webbed" and n < 200: w.tick(P.LEFT if n / 7 % 2 else P.RIGHT); n += 1
	hold(w, 0, 3); check(n < 70 and w.enemies[0].state == "open", "he breaks free, and she is open (%d ticks)" % n); hold(w, 0, 60); check(w.player.grounded, "and he falls back on his feet")
	w = cook.call(160.0, "crouch"); hold(w, P.LEFT, 200, func(): return w.enemies[0].state == "flat"); check(w.player.hp == 100.0 and w.shots.size() >= 3, "who runs from her jump is safe, but the hams fall (%d)" % w.shots.size())
	w = cook.call(0.0, "flat"); w.shoot("ham", 400.0, 40.0, 0.0, 0.0, 20.0, 0.0, 300); w.shots[-1].wait = 20; w.enemies[0].x = 900.0; hold(w, 0, 90, func(): return w.player.hp < 100.0); check(w.player.hp < 100.0, "a ham on the head hurts")
	w = cook.call(110.0, "gulp"); w.enemies[0].phase = 3; hold(w, 0, 90, func(): return w.player.hp < 100.0); check(w.player.hp < 100.0, "her breath burns along the floor")
	w = cook.call(22.0, "gulp"); w.enemies[0].phase = 3; hold(w, 0, 100, func(): return w.enemies[0].state == "open"); check(w.player.hp == 100.0 and w.enemies[0].state == "open", "at her feet nothing burns, and then she has no breath")
	check(same("gristle", 30), "the same buttons give the same fight")
	print("Bosses that get up again")
	var room := func(id: int, dist: float) -> World: # its own room, and its second life has begun
		var q := World.new(); q.setup(Levels.get_floor(id), 3, {"type": "weapon", "id": "sword", "plus": 0}, 3); q.player.gear.level = 400; var e = q.enemies[0]
		q.player.gear.hp = 5000.0; q.player.hp = 5000.0; q.player.x = q.level.width * 0.5; q.player.y = Levels.GROUND; e.y = Levels.GROUND; e.x = q.player.x + dist; e.facing = -1; e.set_state("chase"); e.take_hit(q, 999999.0, 1); return q
	for id: int in [20, 30, 40, 50, 60, 70]:
		w = room.call(id, 160.0); var e = w.enemies[0]; var first: float = e.max_hp
		check(e.state == "fallen" and e.alive() and events(w, "kill") == 0 and w.player.flasks == 4, "floor %d: it falls, but it is not dead, and one flask fills again" % id)
		e.take_hit(w, 500.0, 1); hold(w, 0, 200); check(e.state == "rises" and not w.cleared, "nobody can strike it on the floor")
		hold(w, 0, 100, func(): return e.state == "chase"); check(e.phase == 4 and e.max_hp < first * 0.8 and e.hp == e.max_hp and e.title() != "", "it gets up as %s with %d of %d health" % [e.title(), e.max_hp, first])
		e.set_state("chase"); e.take_hit(w, 999999.0, 1); hold(w, 0, 200); check(e.state == "dead" and w.cleared, "the second death is the last one")
		check(same("", id, true), "the same buttons give the same fight")
	var alive := func(id: int, dist: float, state: String) -> World:
		var q: World = room.call(id, dist); var e = q.enemies[0]; hold(q, 0, 400, func(): return e.state == "chase"); q.player.x = q.level.width * 0.5; q.player.hp = 5000.0; e.x = q.player.x + dist; e.cooldown = 900; e.set_state(state); return q
	w = alive.call(20, 200.0, "chase"); hold(w, 0, 120); w.player.hp = 5000.0; w.enemies[0].x = w.player.x + 200.0; w.enemies[0].set_state("count"); hold(w, 0, 200, func(): return w.enemies[0].state == "open")
	check(w.player.hp < 5000.0 and w.enemies[0].state == "open", "at three the water strikes who stands in it, and then he is empty")
	w = alive.call(20, 200.0, "chase"); hold(w, 0, 120); w.player.hp = 5000.0; w.enemies[0].x = w.player.x + 200.0; w.enemies[0].set_state("count"); hold(w, 0, 166); hold(w, P.JUMP, 24)
	check(w.player.hp == 5000.0, "who jumps out of the water at three is safe (%d)" % w.player.hp)
	w = alive.call(30, 150.0, "crouch"); w.enemies[0].hops = 2; var lands := 0; var was := ""
	for i in 500:
		w.tick(0); if was == "flop" and w.enemies[0].state != "flop": lands += 1
		was = w.enemies[0].state
		if was == "open": break
	check(lands == 3 and was == "open", "Gristle jumps three times, then her legs give way (%d)" % lands)
	w = alive.call(40, 200.0, "soar"); hold(w, 0, 60); check(w.enemies[0].y < 0.0, "the Captain jumps out of sight"); hold(w, 0, 100, func(): return w.enemies[0].state == "recover"); check(w.player.hp < 5000.0 and w.enemies[0].y == Levels.GROUND, "and lands on who stands still")
	w = alive.call(40, 200.0, "march"); hold(w, 0, 330); check(w.player.hp < 5000.0, "his volleys walk through the whole room")
	for who: String in ["widow", "abbot", "gristle", "captain"]:
		w = alive.call(50, 260.0, "chase"); var g = w.enemies[0]; g.past_wait = 9999; g.enter_wait = 9999; g.fan_wait = 9999; g.mend_wait = 9999; g.speed = 0.0
		g.past.append({"who": who, "x": w.player.x if who in ["widow", "gristle"] else w.player.x - 90.0, "facing": 1, "t": 0, "struck": false}); hold(w, 0, 130, func(): return w.player.hp < 5000.0)
		check(w.player.hp < 5000.0, "the memory of the %s strikes" % who); hold(w, 0, 130); check(g.past.is_empty(), "and it is gone")

## The same fight twice must be the same fight: the server will play it again.
func same(species: String, floor_id: int, again := false) -> bool:
	var marks := []
	for i in 2:
		var w := World.new(); var bot := Bot.new()
		if again:
			w.setup(Levels.get_floor(floor_id), 3, {"type": "weapon", "id": "sword", "plus": 9}, 3); w.player.hp = 2000.0; w.player.x = w.enemies[0].x - 150.0; w.enemies[0].set_state("chase"); w.enemies[0].take_hit(w, 99999.0, 1)
		else:
			w = duel(species, 200.0, "sword", "boss"); w.player.hp = 400.0; w.enemies[0].phase = 2
		for n in 2400: w.tick(bot.input(w))
		marks.append(w.fingerprint())
	return marks[0] == marks[1]

## Like duel(), on an empty flat floor.
func plain(species: String, dist: float) -> World:
	var w := World.new()
	var l := Levels.get_floor(21); l.spawns = []; l.planks = []; l.grease = []
	l.solids = l.solids.filter(func(r): return r.position.y >= Levels.GROUND)
	w.setup(l, 3, {"type": "weapon", "id": "sword", "plus": 0}, 3)
	w.player.gear.level = 400 # about moves, not about levels
	w.player.x = 400.0
	if species != "":
		var e = w.spawn(species, 400.0 + dist, Levels.GROUND, "idle")
		e.facing = -1
		e.cooldown = 60
	w.tick(0); w.tick(0)
	return w

## Grease, fire, ovens, the meat rail and the boss of floors 21 to 30.
func kitchen() -> void:
	const P := preload("res://sim/player_sim.gd")
	var w: World
	print("Grease")
	var way := {}
	for k in ["stone", "grease", "nailed"]:
		w = plain("", 0)
		if k != "stone": w.add_grease(400.0, 400.0, -1)
		if k == "nailed": w.player.gear.grip = 100.0
		hold(w, P.RIGHT, 30); var from: float = w.player.x
		hold(w, 0, 40); way[k] = w.player.x - from
	check(way.grease > way.stone + 8.0 and absf(way.nailed - way.stone) < 2.0, "the hero slides after a run: %.0f px on stone, %.0f on grease, %.0f with nails" % [way.stone, way.grease, way.nailed])

	print("Fire")
	w = plain("", 0); w.add_grease(500.0, 300.0, -1); w.light(640.0, Levels.GROUND); hold(w, 0, 10)
	check(w.player.hp == 100.0, "fire needs time to run along the grease")
	hold(w, 0, 100)
	check(w.player.hp < 100.0 and events(w, "player_burn") > 1, "then it bites (%d hp left)" % w.player.hp)
	var left := {}
	for res in [0.0, 50.0]:
		w = plain("", 0); w.player.gear.fire = res; w.add_fire(400.0, 80.0, 60); hold(w, 0, 60); left[res] = 100.0 - w.player.hp
	check(left[50.0] < left[0.0] * 0.7 and left[50.0] > 0.0, "gear against fire helps: %d instead of %d" % [left[50.0], left[0.0]])
	w = plain("", 0); hold(w, P.BLOCK, 14); w.add_fire(400.0, 80.0, 30); hold(w, P.BLOCK, 30)
	check(w.player.hp < 100.0, "a shield does not stop fire")
	w = plain("scullion", 200.0); w.enemies[0].speed = 0.0; w.enemies[0].cooldown = 9999; w.add_fire(600.0, 120.0, 90); hold(w, 0, 90)
	check(w.enemies[0].hp < w.enemies[0].max_hp, "fire burns monsters too")
	w = plain("", 0); w.add_fire(460.0, 60.0, 120); w.player.stamina = 100.0
	hold(w, P.ROLL | P.RIGHT, 2); hold(w, P.RIGHT, 34)
	var rolled: float = w.player.hp
	w = plain("", 0); w.add_fire(460.0, 60.0, 120); hold(w, P.RIGHT, 50)
	check(rolled > w.player.hp, "a roll goes through fire better than a walk (%d and %d hp)" % [rolled, w.player.hp])
	w = plain("", 0); w.add_grease(500.0, 200.0, -1); w.light(500.0, Levels.GROUND); hold(w, 0, Heat.LONG + 90)
	check(not w.heat.slippery(500.0, Levels.GROUND) and not w.heat.fire_at(w, 500.0, Levels.GROUND), "burnt grease is dry stone")
	hold(w, 0, Heat.DRY)
	check(w.heat.slippery(500.0, Levels.GROUND), "and it comes back later")

	print("Ovens")
	w = plain("", 0); w.heat.ovens.append({"x": 380.0, "w": 40.0, "period": 300, "offset": 299 - w.ticks % 300, "y": Levels.GROUND}); hold(w, 0, Heat.GLOW - 4)
	check(w.player.hp == 100.0 and events(w, "glow_red") == 1, "an oven glows before it burns")
	hold(w, 0, 40); check(w.player.hp < 100.0, "then its fire comes out")
	w.heat.oven_on = false; var hp: float = w.player.hp; hold(w, 0, 300)
	check(w.player.hp == hp, "a cold oven is only an oven")

	print("The meat rail")
	w = plain("", 0); w.heat.rails.append({"from": 200.0, "to": 700.0, "gap": 500.0, "speed": 120.0, "y": Levels.GROUND - 10.0, "t": 0.0})
	check(hold(w, 0, 200, func(): return w.player.hp < 100.0), "a carcass knocks you down when you do not look")
	w = plain("", 0); w.heat.rails.append({"from": 200.0, "to": 700.0, "gap": 500.0, "speed": 120.0, "y": Levels.GROUND - 10.0, "t": 0.0})
	hold(w, 0, 112); hold(w, P.ATTACK, 2); hold(w, 0, 20, func(): return w.heat.stop > 0)
	check(w.heat.stop > 0 and w.player.hp == 100.0, "a blow stops the rail")

	print("The cooks")
	w = plain("butcher", 150.0); w.enemies[0].hook_wait = 0; w.enemies[0].cooldown = 0
	hold(w, 0, 160, func(): return w.enemies[0].state == "pull")
	var far: float = absf(w.enemies[0].x - w.player.x); hold(w, 0, 30)
	check(absf(w.enemies[0].x - w.player.x) < far - 40.0, "his hook pulls you to him (%d to %d px)" % [far, absf(w.enemies[0].x - w.player.x)])
	w = plain("butcher", 150.0); w.enemies[0].hook_wait = 0; w.enemies[0].cooldown = 0
	hold(w, 0, 160, func(): return w.shots.any(func(s): return s.kind == "hook"))
	hold(w, 0, 6); hold(w, P.ROLL | P.RIGHT, 2); hold(w, 0, 40)
	check(w.enemies[0].state != "pull" and w.player.hp == 100.0, "a roll goes under the hook")
	w = plain("tallow", 300.0); var tal = w.enemies[0]; tal.set_state("chase"); w.add_fire(700.0, 100.0, 40); hold(w, 0, 20)
	check(not tal.lit and tal.kindle > 0, "fire makes his wick smoke first"); hold(w, 0, 60)
	check(tal.lit and tal.hp > tal.max_hp * 0.8, "then the Tallow Man burns, and it does not hurt him much")
	w.player.x = tal.x - 40.0; tal.die(w, 1, false); hp = w.player.hp; hold(w, 0, 30); var early: float = w.player.hp; hold(w, 0, 20)
	check(w.player.hp < early and events(w, "burst") == 1, "he bursts a moment after his death")
	w = plain("tallow", 300.0); tal = w.enemies[0]; tal.set_state("chase"); w.player.x = tal.x - 40.0; tal.die(w, 1, false); hold(w, 0, 80)
	check(events(w, "burst") == 0 and w.player.hp == 100.0, "a cold one does not")

	print("Mother Gristle")
	w = World.new(); w.setup(Levels.get_floor(30), 5, gear(30), 3, kit(30)); hold(w, 0, 60)
	var g = w.enemies.filter(func(e): return e.species == "gristle")[0]
	check(g.state == "sleep", "she stirs her pot until somebody comes near")
	g.take_hit(w, 200.0, 1); check(g.hp == g.max_hp, "and nobody can hurt her before that")
	w.player.x = g.x - 150.0; hold(w, 0, 100); check(g.state != "sleep" and g.state != "wake", "then she turns round")
	g.take_hit(w, g.max_hp * 0.36, 1); check(g.phase == 2 and g.state == "ring", "the second phase starts below two thirds")
	w.player.gear.armor = 999.0; w.player.x = g.x - 260.0
	for i in 60: w.tick(0); w.player.hp = 100.0
	check(w.heat.slippery(g.x, Levels.GROUND), "she turns the cauldron over: grease")
	for i in 700:
		w.tick(0); w.player.hp = 100.0; w.player.x = 80.0
		if g.state == "eat": break
	check(g.state == "eat", "she calls helpers and eats one"); hp = g.hp
	for i in 110: w.tick(0); w.player.hp = 100.0; w.player.x = 80.0
	check(g.hp > hp, "it heals her (%d to %d)" % [hp, g.hp])
	g.set_state("eat"); hp = g.hp; g.poise = g.tough * 0.35; g.take_hit(w, 10.0, 1, 100.0, true)
	check(g.state == "open", "a hard blow while she eats opens her")
	g.downed = false; g.set_state("chase"); g.take_hit(w, g.hp - g.max_hp * 0.3, 1)
	for i in 80: w.tick(0); w.player.hp = 100.0; w.player.x = 80.0
	check(g.phase == 3 and w.heat.oven_on, "the third phase wakes the ovens")
	g.set_state("chase"); g.lives = 0; g.take_hit(w, 9999.0, 1, 10.0, true); hold(w, 0, 100)
	check(not w.heat.oven_on and not w.enemies.any(func(e): return e.alive()), "with her everything goes out")

	print("The same seed gives the same fight")
	for id in [23, 24, 26, 30]:
		var marks := []
		for k in 2:
			w = World.new(); w.setup(Levels.get_floor(id), 9, gear(id), 3, kit(id)); var bot := Bot.new()
			for i in 1500: w.tick(bot.input(w)); w.events.clear()
			marks.append(w.fingerprint())
		check(marks[0] == marks[1], "floor %d" % id)

func barracks() -> void:
	const P := preload("res://sim/player_sim.gd")
	const Siege := preload("res://sim/siege.gd")
	var w: World
	print("Volleys")
	w = plain("", 0); w.siege.order(300.0, 300.0); hold(w, 0, Siege.WARN - 2)
	check(w.player.hp == 100.0 and events(w, "volley") == 1, "a horn warns before the bolts fall")
	hold(w, 0, 50); var hurt: float = 100.0 - w.player.hp
	check(hurt > 20.0, "then they hurt (%d)" % hurt)
	w = plain("", 0); w.siege.order(300.0, 300.0); hold(w, 0, 60); hold(w, P.BLOCK, 70)
	check(100.0 - w.player.hp < hurt * 0.5, "a raised shield helps (%d)" % (100.0 - w.player.hp))
	w = plain("", 0); w.level = w.level.duplicate(true); w.level.planks.append(Rect2(w.player.x - 40.0, 220.0, 80.0, 8.0)); w.siege.order(300.0, 300.0); hold(w, 0, 130)
	check(w.player.hp == 100.0, "under a ledge nothing finds you")
	w = plain("", 0); w.player.gear.bolt = 50.0; w.siege.order(300.0, 300.0); hold(w, 0, 130)
	check(100.0 - w.player.hp < hurt * 0.7, "gear against bolts helps (%d)" % (100.0 - w.player.hp))

	print("Powder")
	w = plain("", 0); var k: Dictionary = w.siege.add_keg(w.player.x + 30.0, Levels.GROUND); hold(w, P.ATTACK, 2); hold(w, 0, 30)
	check(k.fuse >= 0, "a blow lights the fuse"); hold(w, 0, 60)
	check(w.player.hp < 100.0 and w.siege.kegs.is_empty(), "who stays there is burnt (%d hp left)" % w.player.hp)
	w = plain("", 0); k = w.siege.add_keg(w.player.x + 30.0, Levels.GROUND, 50); hold(w, P.ATTACK, 2); hold(w, 0, 24); var flew: float = k.x - w.player.x; hold(w, 0, 50)
	check(flew > 60.0 and w.player.hp == 100.0, "a burning keg flies away when you hit it (%d px)" % flew)
	w = plain("deserter", 300.0); w.enemies[0].speed = 0.0; w.siege.add_keg(w.enemies[0].x + 10.0, Levels.GROUND, 5); var hp: float = w.enemies[0].hp; hold(w, 0, 20)
	check(w.enemies[0].hp <= hp - 100.0, "it hurts soldiers much more")
	w = plain("", 0); w.siege.add_keg(700.0, Levels.GROUND, 5); w.siege.add_keg(760.0, Levels.GROUND); w.siege.add_keg(820.0, Levels.GROUND); hold(w, 0, 60)
	check(w.siege.kegs.is_empty() and events(w, "boom") == 3, "one keg lights the next")

	print("Soldiers")
	w = plain("arbalest", 60.0); var a = w.enemies[0]; a.loaded = false; a.facing = 1; a.set_state("reload"); hp = a.hp; a.take_hit(w, 40.0, 1, 10.0)
	check(a.hp > hp - 10.0 and a.state == "reload", "the wood on his back stops a light blow"); a.take_hit(w, 40.0, 1, 20.0, true)
	check(a.state == "open", "a heavy one turns him round and opens him")
	w = plain("deserter", 200.0); var d = w.enemies[0]; d.set_state("chase"); var o: World = w; var dr = o.spawn("drummer", 640.0, Levels.GROUND, "drum"); hold(o, 0, 20)
	check(d.beat > 0 and d.pace() > d.speed, "the drum drives him"); dr.die(o, 1, false); check(d.state == "hurt" and d.beat == 0, "and when it breaks he stands still")
	w = plain("sapper", 200.0); var s = w.enemies[0]; s.set_state("chase"); s.hp = s.max_hp * 0.3; hold(w, 0, 200, func(): return events(w, "boom") > 0)
	check(events(w, "boom") > 0 and not s.alive(), "a badly hurt Sapper blows himself up")
	w = plain("halberdier", 70.0); var hb = w.enemies[0]; hb.set_state("chase"); hb.start(w, "hew"); hold(w, 0, 50); var far: float = 100.0 - w.player.hp
	w = plain("halberdier", 18.0); hb = w.enemies[0]; hb.set_state("chase"); hb.start(w, "hew"); hold(w, 0, 41); var close: float = 100.0 - w.player.hp
	check(far > 0.0 and close < far * 0.6, "close to him the halberd is only a stick (%d, not %d)" % [close, far])

	print("The Headless Captain")
	w = World.new(); w.setup(Levels.get_floor(40), 5, gear(40), 3, kit(40)); hold(w, 0, 60); var c = w.enemies[0]
	check(c.state == "sleep", "he kneels until somebody comes near"); c.take_hit(w, 300.0, 1); check(c.hp == c.max_hp, "and cannot be hurt before that")
	w.player.x = 420.0; hold(w, 0, 110); check(not c.state in ["sleep", "wake"], "then he stands up")
	w.player.gear.armor = 9999.0; w.siege.kegs.clear()
	c.x = 500.0; c.facing = 1; w.player.x = 650.0; c.set_state("ready"); hold(w, 0, 36); hold(w, P.ROLL | P.LEFT, 2); hold(w, 0, 200, func(): return c.state == "open")
	check(c.state == "open" and c.x > 1080.0, "his charge ends in the wall, and there he is open (x %d)" % c.x)
	c.set_state("chase"); c.x = 500.0; c.facing = 1; w.player.x = 700.0; w.player.set_state("move"); w.siege.add_keg(640.0, Levels.GROUND); hp = c.hp; c.set_state("ready"); hold(w, 0, 80, func(): return c.state == "open")
	check(c.state == "open" and c.hp < hp, "or in a keg of powder")
	c.set_state("chase"); c.x = 500.0; c.facing = 1; w.player.x = 640.0; w.player.facing = -1; w.player.set_state("move"); c.set_state("bowl"); hold(w, 0, 40); hp = c.hp
	check(not c.head.is_empty(), "he throws his head"); c.head.x = 600.0; hold(w, P.ATTACK, 2); hold(w, 0, 60, func(): return c.state == "open")
	check(c.state == "open" and c.hp < hp, "strike it, and it flies back into him")
	c.set_state("shout"); w.siege.orders.clear(); hold(w, 0, 40)
	check(w.siege.orders.size() == 4, "he orders a volley, and one stripe of the hall stays safe")
	c.downed = false; c.set_state("chase"); c.take_hit(w, c.hp - c.max_hp * 0.6, 1); check(c.phase == 2, "the second phase starts below two thirds"); hold(w, 0, 100)
	for i in 600:
		w.tick(0); w.player.hp = 100.0; w.player.safe = 9999
		if w.enemies.size() > 1: break
	check(w.enemies.size() > 1, "nobody leaves: dead soldiers come"); c.downed = false; c.set_state("chase"); c.take_hit(w, c.hp - c.max_hp * 0.3, 1); hold(w, 0, 100)
	check(c.phase == 3 and not c.post.is_empty(), "in the third he plants his head on a pike")
	c.post.t = 0; c.post.way = 1; w.player.x = c.post.x - 150.0; hold(w, 0, 3); check(c.blind(), "behind its eyes the body is blind")
	c.set_state("chase"); c.facing = 1; c.x = w.player.x + 30.0; check(w.player.can_critical(c) or c.back_open(1), "and can be stabbed in the back")
	w.player.x = c.post.x + 100.0; hold(w, 0, 3); check(not c.blind(), "before them he sees")
	c.touched(w, Rect2(c.post.x - 5.0, 230.0, 10.0, 60.0), 1); check(c.post.daze > 0 and c.state in ["open", "chase", "windup", "recover"], "a blow on the head makes it blind for a while")
	c.set_state("chase"); c.downed = false; c.lives = 0; c.take_hit(w, 99999.0, 1); hold(w, 0, 200); check(w.cleared, "with him everybody may go")

	print("The same seed gives the same fight")
	for id in [32, 35, 37, 40]:
		var marks := []
		for q in 2:
			w = World.new(); w.setup(Levels.get_floor(id), 9, gear(id), 3, kit(id)); var bot := Bot.new()
			for i in 1500: w.tick(bot.input(w)); w.events.clear()
			marks.append(w.fingerprint())
		check(marks[0] == marks[1], "floor %d" % id)

func mirrors() -> void:
	const P := preload("res://sim/player_sim.gd")
	const Glass := preload("res://sim/glass.gd")
	var room := func(kind := "", dist := 0.0) -> World:
		var q: World = plain(kind, dist); q.glass.watched = true; return q
	var w: World
	print("Mirrors and splinters")
	w = World.new(); w.setup(Levels.get_floor(42), 1, gear(42), 3, kit(42)); w.enemies = w.enemies.slice(0, 1); w.enemies[0].x = 2000.0; w.player.x = 450.0; hold(w, 0, 5)
	check(w.glass.mirrors[0].stir > 0, "the glass moves when you stand in front of it"); hold(w, 0, 80)
	check(w.enemies.any(func(e): return e.species == "reflection"), "then you step out")
	w = World.new(); w.setup(Levels.get_floor(42), 1, gear(42), 3, kit(42)); w.enemies = w.enemies.slice(0, 1); w.enemies[0].x = 2000.0; w.player.x = 425.0; hold(w, P.HEAVY, 2); hold(w, 0, 90)
	check(w.glass.mirrors[0].broken and not w.enemies.any(func(e): return e.species == "reflection"), "a heavy blow breaks it, and nobody comes")
	var hp: float = w.player.hp; w.player.x = 400.0; hold(w, P.RIGHT, 40); var ran: float = hp - w.player.hp
	w.player.x = 400.0; w.player.hp = hp; w.glass.cut_wait = 0; hold(w, P.BLOCK, 10); hold(w, P.BLOCK | P.RIGHT, 60)
	check(ran > 0.0 and w.player.hp == hp, "splinters cut who runs (%d), not who walks behind his shield" % ran)

	print("The guests")
	w = room.call("silver", 40.0); var s = w.enemies[0]; s.set_state("chase"); s.speed = 0.0; s.cooldown = 999; s.facing = -1; hp = s.hp; s.take_hit(w, 50.0, 1)
	check(hp - s.hp < 8.0 and events(w, "ring_back") == 1, "a light blow rings back from silver"); hp = s.hp; s.take_hit(w, 50.0, 1, 20.0, true)
	check(hp - s.hp >= 25.0 and s.state != "chase", "a heavy one goes through"); s.set_state("chase"); hp = s.hp; s.take_hit(w, 50.0, -1); check(hp - s.hp >= 50.0, "and nothing protects his back")
	w = room.call("reflection", 70.0); var r = w.enemies[0]; r.set_state("chase"); hold(w, 0, 10); hold(w, P.ROLL | P.LEFT, 2); var rolled := false; var struck := false
	for i in 110:
		w.tick(0); rolled = rolled or r.state == "roll"
	hold(w, P.ATTACK, 2); w.player.safe = 9999
	for i in 100:
		w.tick(0); struck = struck or r.state == "windup"
	check(rolled and struck, "a reflection rolls when you rolled, and strikes when you struck")
	w = room.call("porcelain", 60.0); var d = w.enemies[0]; var stepped := false
	for i in 900:
		if d.state in ["chase", "recover", "windup"] : d.set_state("chase")
		d.cooldown = 9; d.step_wait = 0; d.x = w.player.x + 60.0; d.hp = d.max_hp; w.player.stamina = 100.0; w.player.safe = 99; w.tick(P.ATTACK if i % 40 == 0 else 0)
		if d.state == "step": stepped = true; break
	check(stepped, "the dancer steps back from your blow")
	w = room.call("chamberlain", 60.0); var c = w.enemies[0]; w.glass.mirrors = []; for x in [700.0, 760.0]: w.glass.mirrors.append({"x": x, "y": Levels.GROUND, "crack": 0, "broken": false, "stir": -1, "wait": 9999, "id": 0, "still": 0})
	c.set_state("chase"); hold(w, 0, 60); check(c.x >= 690.0, "the Chamberlain leaves by another mirror (x %d)" % c.x)
	w = room.call("chamberlain", 60.0); c = w.enemies[0]; c.set_state("chase"); hold(w, 0, 60); check(c.x < 640.0, "without mirrors he stays")
	w = room.call("shardling", 60.0); w.enemies[0].die(w, 1, false); check(w.glass.shards.size() == 1, "where a Shardling breaks the floor is sharp")

	print("The Faceless")
	w = World.new(); w.setup(Levels.get_floor(50), 5, gear(50), 3, kit(50)); hold(w, 0, 60); var f = w.enemies[0]
	check(f.state == "sleep", "it stands before the glass until somebody comes near"); w.player.x = 470.0; hold(w, 0, 120); check(not f.state in ["sleep", "wake"] and f.weapon == w.player.weapon.id, "then it has your weapon")
	w.player.gear.armor = 99999.0; w.player.gear.hp = 9999.0; w.player.hp = 9999.0
	f.set_state("guard"); f.facing = -1; w.player.x = f.x - 40.0; hp = f.hp; f.take_hit(w, 100.0, 1); check(hp - f.hp < 20.0, "it blocks like you"); hp = f.hp; f.take_hit(w, 100.0, 1, 10.0, true); check(hp - f.hp >= 50.0, "and a heavy blow breaks that")
	f.set_state("chase"); w.player.x = f.x - 220.0; f.hp = f.max_hp * 0.75; hold(w, 0, 14); check(f.state == "drink" and f.flask == 0, "it has one flask")
	f.set_state("chase"); f.take_hit(w, f.hp - f.max_hp * 0.6, 1); hold(w, 0, 115); check(f.phase == 2 and f.h > 90.0, "under the face is something tall")
	w.player.x = 600.0; f.x = 520.0; f.cooldown = 0; f.set_state("enter"); hold(w, 0, 32); check(f.state == "inside" and f.gate != null, "it goes into a mirror"); w.glass.smash(w, f.gate); hold(w, 0, 2)
	check(f.state == "open", "break the one that moves and it falls out")
	f.set_state("chase"); f.x = 520.0; f.set_state("enter"); hold(w, 0, 32); var at: float = f.gate.x; hold(w, 0, 90, func(): return f.state == "strike"); check(f.state == "strike" and absf(f.x - at) < 60.0, "or it comes out there and strikes")
	f.downed = false; f.set_state("chase"); f.take_hit(w, f.hp - f.max_hp * 0.3, 1); hold(w, 0, 115); check(f.phase == 3, "the third phase"); w.player.x = 620.0; f.x = 540.0; f.cooldown = 999; f.enter_wait = 9999; f.fan_wait = 9999; f.mend_wait = 9999; hold(w, 0, 40)
	check(not f.copy.is_empty() and (f.copy.x - w.player.x) * (f.x - w.player.x) < 0.0, "there are two of it, and you stand in the middle"); hold(w, 0, 30); var i := 0
	while not f.copy.is_empty() and i < 6: f.copy.still = -99; f.touched(w, Rect2(f.copy.x - 4.0, 250.0, 8.0, 30.0), 1); i += 1
	check(f.copy.is_empty() and i <= 2, "the other one breaks like glass"); f.set_state("chase"); f.downed = false; f.lives = 0; f.take_hit(w, 99999.0, 1); hold(w, 0, 200); check(w.cleared and w.glass.standing().is_empty(), "with it all mirrors break (%s, %d mirrors, %s)" % [w.cleared, w.glass.standing().size(), w.enemies.map(func(e): return e.species + e.state)])

	print("The same seed gives the same fight")
	for id in [42, 46, 47, 50]:
		var marks := []
		for q in 2:
			w = World.new(); w.setup(Levels.get_floor(id), 9, gear(id), 3, kit(id)); var bot := Bot.new()
			for t in 1500: w.tick(bot.input(w)); w.events.clear()
			marks.append(w.fingerprint())
		check(marks[0] == marks[1], "floor %d" % id)

## The rules of the sixth zone.
func gardens() -> void:
	var G := Levels.GROUND; var P := preload("res://sim/player_sim.gd")
	var room := func(species := "", x := 500.0) -> World:
		var w := World.new(); var l := Levels.plain_floor(51); l.spawns = []; l.solids = l.solids.slice(0, 4); l.planks = []; l.start = 400.0
		if species != "": l.spawns.append([species, x, G, "idle", -1])
		w.setup(l, 3, gear(56), 3, kit(56)); w.player.x = 400.0; hold(w, 0, 3); return w
	print("Dust")
	var w: World = room.call(); w.garden.plant(460.0, G, false); w.garden.pods[0].age = 99
	hold(w, P.RIGHT | P.BLOCK, 90); check(w.garden.clouds.is_empty() and w.player.x > 470.0, "a puffball sleeps when somebody walks slowly (x %d)" % w.player.x)
	w.player.x = 400.0; hold(w, 0, 20); hold(w, P.RIGHT, 40); check(w.garden.pods[0].swell >= 0, "it swells when he runs past"); hold(w, 0, 40); check(w.garden.clouds.size() == 1, "and bursts")
	w.player.x = 460.0; w.player.gear.mask = 0.0; hold(w, 0, 40); var clean: float = w.player.rot; check(clean > 30.0, "the dust rots him (%d)" % clean)
	w.player.rot = 0.0; w.player.gear.mask = 50.0; hold(w, 0, 40); check(w.player.rot < clean * 0.6, "a mask keeps half of it away"); w.player.gear.mask = 0.0
	w.player.rot = 99.5; hold(w, 0, 3); check(w.player.sick > 0, "a full bar makes him sick"); var hp: float = w.player.hp; w.player.x = 700.0; hold(w, 0, 200); check(w.player.hp < hp, "and that costs health"); hold(w, P.DRINK, 2); hold(w, 0, 44); check(w.player.sick == 0 and w.player.rot == 0.0, "a flask washes it off")
	w = room.call("pruner", 520.0); w.garden.puff(w, 520.0, G); w.enemies[0].set_state("open"); hold(w, 0, 30); hp = w.enemies[0].hp; w.garden.spark(w, 520.0, G - 10.0); check(w.garden.clouds[0].left <= 0 and w.enemies[0].hp < hp * 0.8, "dust burns, and who stands in it burns too")
	w = room.call(); w.garden.hedge(450.0, 40.0, G, -1); w.garden.hedges[0].age = 99; hp = w.player.hp; hold(w, P.RIGHT, 40); check(w.player.hp < hp and w.player.x < 450.0, "a hedge pricks and throws him back")
	w.player.x = 415.0; w.player.facing = 1; w.player.vx = 0.0
	for i in 5: hold(w, P.ATTACK, 2); hold(w, 0, 50)
	check(w.garden.hedges.is_empty(), "and falls after three blows")
	w = room.call(); w.garden.root(400.0, G, 50.0); hp = w.player.hp; hold(w, 0, 60); check(w.player.hp < hp, "a root comes out where the earth cracks"); w = room.call(); w.garden.root(400.0, G, 50.0); hold(w, 0, 14); hold(w, P.RIGHT, 40); check(w.player.hp == w.player.gear.hp, "who walks away is safe")
	print("Caps and vines")
	w = room.call(); w.level.movers.append({"kind": "cap", "x": 380.0, "y": G - 14.0, "w": 60.0, "solid": true, "dx": 0.0, "dy": 0.0, "t": -1, "x0": 380.0, "y0": G - 14.0}); w.player.y = G - 420.0 - 14.0; w.level.solids = [w.level.solids[0]]; w.player.peak = w.player.y; w.player.grounded = false; hp = w.player.hp; var top := G
	for i in 200:
		w.tick(0)
		if i > 80: top = minf(top, w.player.y)
	check(w.player.hp == hp and top < G - 120.0, "a cap catches a deep fall and throws him up (%d)" % (G - top))
	w = room.call(); w.terrain.ladders = [{"x": 400.0, "w": 70.0, "top": G - 200.0, "bottom": G}, {"x": 470.0, "w": 70.0, "top": G - 200.0, "bottom": G - 60.0, "dry": true, "hangs": true, "t": 0}]
	hold(w, P.UP, 70); hold(w, P.RIGHT, 50); check(w.player.state == "climb" and w.player.x > 440.0, "he climbs from one vine to the next (x %d)" % w.player.x); hold(w, 0, 100); check(w.player.state != "climb", "and a dry one tears")
	print("The monsters")
	w = room.call("graft", 480.0); var e = w.enemies[0]; e.set_state("buried"); hold(w, 0, 6); check(e.state == "rise", "a Graft stands up when somebody comes near"); hold(w, 0, 40); check(e.state != "rise", "and hunts")
	w = room.call("strawman", 480.0); e = w.enemies[0]; e.set_state("hang"); hold(w, 0, 60); check(e.state == "hang", "the Strawman waits"); w.player.x = 440.0; hold(w, 0, 3); check(e.state == "windup", "until he can reach you"); hp = e.hp; e.burn(w, 10.0); check(hp - e.hp > 25.0, "he burns like straw")
	w = room.call("sower", 560.0); e = w.enemies[0]; e.set_state("chase"); e.sow_wait = 0; hold(w, 0, 120); check(w.garden.pods.size() > 0, "what the Sower throws becomes a puffball"); e.die(w, 1, false); hold(w, 0, 40); check(w.garden.clouds.size() > 0, "and he bursts into dust")
	w = room.call("briar", 520.0); e = w.enemies[0]; e.set_state("chase"); e.lash_wait = 0; e.call_wait = 999; w.player.gear.armor = 9999.0; hold(w, 0, 110, func(): return e.state == "pull"); check(e.state == "pull", "the lash of the Briar Knight catches him"); hold(w, 0, 30); check(absf(e.x - w.player.x) < 80.0, "and pulls him near (%d)" % absf(e.x - w.player.x))
	w = room.call("moth", 420.0); e = w.enemies[0]; e.y = G - 110.0; e.set_state("shed"); hold(w, 0, 90); check(w.garden.clouds.size() > 0, "the moth lets its dust fall")

	print("The Rotting Gardener")
	w = World.new(); w.setup(Levels.get_floor(60), 5, gear(60), 3, kit(60)); hold(w, 0, 60); var b = w.enemies[0]
	check(b.state == "sleep", "he digs until somebody comes near"); w.player.x = 520.0; hold(w, 0, 110); check(not b.state in ["sleep", "wake"], "then he looks up"); w.player.gear.armor = 99999.0
	b.x = 650.0; w.player.x = 560.0; b.set_state("sow"); hold(w, 0, 40); check(w.garden.beds.size() == 1, "he sows a bed"); b.set_state("open"); b.open_ticks = 900; hold(w, 0, 24); w.player.x = w.garden.beds[0].x - 34.0; w.player.facing = 1; hold(w, P.ATTACK, 2); hold(w, 0, 40); check(w.garden.beds.is_empty(), "and one blow kills the sprout")
	w.garden.sow(300.0, G, "thorns"); hold(w, 0, 230); check(w.garden.hedges.size() == 1, "or it blooms")
	b.set_state("chase"); b.take_hit(w, b.hp - b.max_hp * 0.6, 1); hold(w, 0, 100); check(b.phase == 2, "the second phase")
	b.plant_wait = 0; b.cooldown = 0; b.sow_wait = 999; b.dig_wait = 999; b.x = 700.0; w.player.x = 560.0; b.set_state("chase"); hold(w, 0, 30); check(b.state == "rooted" and b.flowers.size() == 2, "he plants himself (%s)" % b.state); hp = b.hp; hold(w, 0, 60); check(b.hp > hp, "and heals"); for i in 2: b.touched(w, Rect2(70.0, 260.0, 20.0, 40.0), 1); hold(w, 0, 12)
	check(b.state == "open", "cut a flower, and he is torn open (%s)" % b.state); b.set_state("chase"); b.take_hit(w, b.hp - b.max_hp * 0.3, 1); hold(w, 0, 100); check(b.phase == 3, "the third phase")
	b.set_state("chase"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 420); check(b.phase == 4 and b.alive() and b.walls.size() == 2, "then the tree gets up (%s)" % b.state); hold(w, 0, 900); check(b.walls[0] > 200.0, "and the room grows closed (%d)" % b.walls[0])
	b.downed = false; b.set_state("chase"); w.player.x = 480.0; b.x = 700.0; b.facing = -1; b.set_state("feast"); hold(w, 0, 70); check(b.state == "open", "when it eats nothing, its heart is open (%s)" % b.state); b.take_hit(w, 99999.0, 1); hold(w, 0, 200); check(w.cleared, "it dies only once more")

	print("The same seed gives the same fight")
	for id in [52, 55, 57, 60]:
		var marks := []
		for q in 2:
			w = World.new(); w.setup(Levels.get_floor(id), 9, gear(id), 3, kit(id)); var bot := Bot.new()
			for t in 1500: w.tick(bot.input(w)); w.events.clear()
			marks.append(w.fingerprint())
		check(marks[0] == marks[1], "floor %d" % id)

func forge() -> void:
	var G := Levels.GROUND; var P := preload("res://sim/player_sim.gd")
	var room := func(species := "", x := 500.0, more := {}) -> World:
		var w := World.new(); var l := Levels.plain_floor(61); l.spawns = []; l.solids = l.solids.slice(0, 4); l.planks = []; l.basins = []; l.start = 400.0; l.merge(more, true)
		if species != "": l.spawns.append([species, x, G, "idle", -1])
		w.setup(l, 3, gear(66), 3, kit(66)); w.player.x = 400.0; hold(w, 0, 3); return w
	print("The machine")
	var w: World = room.call("", 0.0, {"pours": [[380.0, 40.0, 0, 0]]}); w.forge.pours.clear(); w.forge.pour(400.0, G); var hp: float = w.player.hp
	hold(w, 0, 50); check(w.player.hp == hp, "first it only drips"); hold(w, 0, 20); check(w.player.hp < hp, "then the iron falls"); hp = w.player.hp; hold(w, 0, 30); w.player.x = 400.0; hold(w, 0, 30); check(w.player.hp < hp, "and the floor stays hot"); hold(w, 0, 200); check(w.forge.pours.is_empty(), "until it is cold")
	w = room.call(); w.forge.pour(400.0, G); hp = w.player.hp; hold(w, 0, 20); hold(w, P.RIGHT, 40); hold(w, 0, 120); check(w.player.hp == hp, "who walks away is safe")
	w = room.call("", 0.0, {"hammers": [[400.0, 60.0, 240, 230]]}); hp = w.player.hp; hold(w, 0, 40); check(w.player.hp == hp, "a hammer shakes first"); hold(w, 0, 20); check(w.player.hp < hp, "and then it falls")
	w = room.call("striker", 460.0, {"hammers": [[460.0, 60.0, 240, 230]]}); w.enemies[0].set_state("open"); w.enemies[0].open_ticks = 200; hp = w.enemies[0].hp; hold(w, 0, 60); check(w.enemies[0].hp < hp * 0.8, "on everybody")
	w = room.call("", 0.0, {"traps": [[600.0, 430.0]]}); hold(w, 0, 300); check(w.forge.hammers[0].t < 0, "the one on a chain waits"); hold(w, P.ATTACK, 2); hold(w, 0, 20); check(w.forge.hammers[0].t >= 0, "until somebody strikes the chain")
	w = room.call("", 0.0, {"belts": [[380.0, 200.0, 50.0]]}); hold(w, 0, 60); check(w.player.x > 440.0, "a belt carries him (x %d)" % w.player.x)
	w = World.new(); w.setup(Levels.get_floor(67), 3, gear(67), 3, kit(67)); var q: Dictionary = w.forge.lavas[0]; w.enemies.clear(); w.player.x = q.x + 40.0; w.player.y = q.low - 100.0; w.player.peak = w.player.y; w.player.weight = 0.0; hold(w, 0, 2); check(q.t >= 0, "the iron wakes when he is on his way"); hp = w.player.hp; w.player.x = q.x + 40.0; hold(w, 0, 500); check(w.player.hp < hp, "and burns who waits")
	print("Iron")
	w = room.call("striker", 470.0); var e = w.enemies[0]; hp = e.hp; e.set_state("chase"); e.take_hit(w, 40.0, 1, 1.0); check(hp - e.hp == 30.0, "black iron is hard (%d of 40)" % (hp - e.hp)); e.ignite(w); hp = e.hp; e.take_hit(w, 40.0, 1, 1.0); check(hp - e.hp == 60.0, "glowing iron is soft (%d of 40)" % (hp - e.hp))
	w = room.call("striker", 470.0, {"basins": [{"x": 420.0, "w": 120.0, "y": G - 8.0}]}); e = w.enemies[0]; e.set_state("chase"); e.speed = 0.0; hold(w, 0, 4); hp = e.hp; e.ignite(w); hold(w, 0, 3); check(e.state == "open" and hp - e.hp >= e.max_hp * 0.24, "and cracks in water")
	w = room.call("thrall", 560.0); e = w.enemies[0]; e.throw_wait = 0; e.set_state("throw"); e.facing = -1; var far := 0.0; var twice := 0; w.player.gear.armor = 9999.0
	for i in 200:
		w.tick(0); far = maxf(far, absf(e.ball.get("x", e.x) - e.x)); twice += events(w, "player_hit"); w.events.clear(); w.player.x = 400.0
	check(far > 170.0 and e.ball.is_empty(), "the Thrall throws his ball far, and drags it home (%d px)" % far)
	w = room.call("bellows", 480.0); e = w.enemies[0]; e.set_state("breathe"); e.facing = -1; hp = w.player.hp; hold(w, 0, 48); check(w.player.hp == hp, "the Bellows breathes in"); hold(w, 0, 30); check(w.player.hp < hp, "and then the air burns")
	w = room.call("bellows", 480.0); e = w.enemies[0]; e.set_state("breathe"); e.facing = -1; e.t = 36; w.player.x = 510.0; hp = w.player.hp; hold(w, 0, 60); check(w.player.hp == hp, "but not behind him")
	w = room.call("hollow", 520.0); e = w.enemies[0]; e.set_state("stand"); hold(w, 0, 90); check(e.state == "stand", "a Hollow Plate stands among the empty ones"); w.player.x = 450.0; hold(w, 0, 3); check(e.state == "windup", "until you are near"); e.set_state("chase"); e.take_hit(w, e.max_hp * 0.7, 1, 1.0); check(e.broken and e.hot(), "at half of its health it breaks open, and glows"); e.die(w, 1, false); hold(w, 0, 40); check(not w.heat.fires.is_empty(), "and in the end it pours out")
	w = room.call("clinker", 480.0); w.enemies[0].die(w, 1, false); hold(w, 0, 30); check(not w.heat.fires.is_empty(), "where a Clinker dies the floor burns")
	print("The Chained Smith")
	w = World.new(); w.setup(Levels.get_floor(70), 5, gear(70), 3, kit(70)); hold(w, 0, 60); var b = w.enemies[0]
	check(b.state == "sleep", "he works until somebody comes near"); w.player.x = 560.0; hold(w, 0, 130); check(not b.state in ["sleep", "wake"], "then he hears you"); w.player.gear.armor = 99999.0
	b.x = 700.0; w.player.x = 560.0; b.anvil.x = 460.0; b.set_state("drag"); hold(w, 0, 80); check(b.anvil.x > 560.0, "the anvil slides through the room (x %d)" % b.anvil.x)
	b.x = 330.0; b.cooldown = 900; b.set_state("open"); b.open_ticks = 300; hp = b.hp; w.player.x = 262.0; w.player.facing = -1; w.player.set_state("move"); hold(w, P.LEFT, 2); hold(w, P.ATTACK, 2); hold(w, 0, 60); check(b.hp < hp and b.glow > 0, "a blow on the chain, and the great hammer falls on him")
	b.set_state("chase"); b.take_hit(w, b.hp - b.max_hp * 0.6, 1); hold(w, 0, 100); check(b.phase == 2, "the second phase"); b.set_state("anvil"); hold(w, 0, 100); check(w.forge.pours.size() >= 3, "he rings the anvil, and the roof pours")
	b.set_state("chase"); b.take_hit(w, b.hp - b.max_hp * 0.3, 1); hold(w, 0, 100); check(b.phase == 3, "the third phase"); b.set_state("whirl"); hp = w.player.hp; w.player.x = b.x - 100.0; hold(w, 0, 60); check(w.player.hp < hp, "the anvil flies round him")
	b.set_state("chase"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 420); check(b.phase == 4 and b.alive(), "then the armor stands up (%s)" % b.state)
	b.cooldown = 0; b.heat = 100.0; b.set_state("chase"); hold(w, 0, 3); check(b.state == "burst", "white hot it bursts"); w.player.x = b.x - 60.0; hp = w.player.hp; hold(w, 0, 80); check(w.player.hp < hp, "and who is near burns")
	b.set_state("chase"); b.x = 120.0; b.heat = 80.0; b.cracked = 0; hp = b.hp; hold(w, 0, 4); check(b.state == "open" and b.hp < hp and b.heat < 5.0, "in the water it cracks"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 200); check(w.cleared, "it dies only once more")
	print("The same seed gives the same fight")
	for id in [63, 65, 67, 70]:
		var marks := []
		for r in 2:
			w = World.new(); w.setup(Levels.get_floor(id), 9, gear(id), 3, kit(id)); var bot := Bot.new()
			for t in 1500: w.tick(bot.input(w)); w.events.clear()
			marks.append(w.fingerprint())
		check(marks[0] == marks[1], "floor %d" % id)

func library() -> void:
	var G := Levels.GROUND; var P := preload("res://sim/player_sim.gd")
	var room := func(species := "", x := 500.0, more := {}) -> World:
		var w := World.new(); var l := Levels.plain_floor(71); l.spawns = []; l.solids = l.solids.slice(0, 4); l.planks = []; l.lanterns = []; l.inks = []; l.start = 400.0; l.erase("stairs"); l.merge(more, true)
		if species != "": l.spawns.append([species, x, G, "idle", -1])
		w.setup(l, 3, gear(76), 3, kit(76)); w.player.x = 400.0; hold(w, 0, 3); return w
	print("Lamps and ink")
	var w: World = room.call("", 0.0, {"lanterns": [[430.0, G]], "inks": [[440.0, 100.0, G]]}); var lib = w.library
	hold(w, P.RIGHT, 40); var slow: float = w.player.vx; check(lib.ink_at(w.player.x, G) and slow < 80.0, "ink holds his feet (%d)" % slow); w.player.x = 400.0; hold(w, 0, 4); hold(w, P.ATTACK, 2); hold(w, 0, 40); check(lib.lamps[0].lit > 0, "a blow lights a lamp"); hold(w, 0, 60); check(not lib.ink_at(480.0, G), "in its light the ink dries"); hold(w, 0, lib.BURNS); check(lib.lamps[0].lit == 0, "and then it goes out"); hold(w, 0, 60); check(lib.ink_at(480.0, G), "and the ink is wet again")
	print("Noise")
	w = room.call("", 0.0, {"cases": [[430.0, 1, G]]}); lib = w.library; hold(w, P.RIGHT, 100); check(lib.cases[0].t < 0, "a shelf stands still when he walks past")
	w.player.x = 440.0; w.player.gear.quiet = 0.0; var hp: float = w.player.hp
	for i in 6: hold(w, P.ROLL, 2); w.player.x = 470.0; w.player.stamina = 200.0; hold(w, 0, 20)
	check(lib.cases[0].t >= 0, "rolling brings it down"); hold(w, 0, 60); check(w.player.hp < hp, "on him")
	w = room.call("binder", 480.0, {"cases": [[430.0, 1, G]]}); var e = w.enemies[0]; e.set_state("open"); e.open_ticks = 400; hp = e.hp; w.library.noise(w, 430.0, G, 5.0); hold(w, 0, 50); check(e.hp < hp * 0.6 or not e.alive(), "or on them")
	w = room.call("lector", 470.0); e = w.enemies[0]; e.set_state("reads"); e.facing = 1; hold(w, P.RIGHT, 12); hold(w, 0, 100); check(e.state == "reads", "a Lector sleeps when he comes softly"); hp = e.hp; var amount := 60.0; e.take_hit(w, amount, 1); check(hp - e.hp > amount * 2.0, "and a sleeper is hurt much more"); w = room.call("lector", 520.0); e = w.enemies[0]; e.set_state("reads")
	for i in 5: hold(w, P.ROLL, 2); w.player.x = 440.0; w.player.stamina = 200.0; hold(w, 0, 24)
	check(e.state != "reads", "noise wakes him")
	print("Words")
	w = room.call(); w.library.write(380.0, 120.0, G, 90.0); hp = w.player.hp; hold(w, 0, 50); check(w.player.hp == hp, "first a line is only written"); hold(w, 0, 20); check(w.player.hp < hp, "then it burns")
	w = room.call(); w.library.seal(w, 90.0); hp = w.player.hp; hold(w, 0, 90); check(w.player.hp < hp, "a seal falls on who stands"); w = room.call(); w.library.seal(w, 90.0); hold(w, 0, 47); hold(w, P.RIGHT, 40); check(w.player.hp == w.player.gear.hp, "and misses who walks away")
	w = room.call("binder", 540.0); e = w.enemies[0]; e.set_state("needle"); hold(w, 0, 70); check(w.player.x > 425.0, "the needle pulls him (x %d)" % w.player.x)
	w = room.call("snuffer", 500.0, {"lanterns": [[520.0, G, 1]]}); hold(w, 0, 130); check(w.library.lamps[0].lit == 0, "the Snuffer puts the lamp out"); e = w.enemies[0]; e.set_state("fade"); hold(w, 0, 50); check(e.immune(), "in the dark he is gone"); w.player.facing = 1; hold(w, 0, 20); check((e.x - w.player.x) * w.player.facing < 60.0 and e.state != "fade", "and comes back")
	print("Pages, books and ladders")
	w = room.call(); w.terrain.winds = [{"x": 340.0, "w": 120.0, "top": 60.0, "bottom": G, "push": 0.0, "lift": -128.0, "period": 0, "on": 0, "offset": 0}]; w.level.solids = [w.level.solids[0]]; hold(w, 0, 20); check(w.player.grounded, "the pages let him stand"); hold(w, P.JUMP, 70); check(w.player.y < G - 100.0, "and carry him when he jumps (y %d)" % w.player.y)
	w.terrain.winds[0].lift = 72.0; w.player.y = G - 230.0; w.player.vy = 0.0; hp = w.player.hp; hold(w, 0, 260); check(w.player.grounded and w.player.hp == hp, "or let him down softly")
	w = room.call(); w.terrain.ladders = [{"x": 400.0, "x0": 400.0, "far": 200.0, "top": G - 140.0, "bottom": G, "period": 500, "offset": 0}]; w.level.planks = [Rect2(560, G - 140.0, 90, 8)]; w.level.erase("columns"); hold(w, 0, 497 - w.ticks % 500); w.player.x = w.terrain.ladders[0].x; hold(w, P.UP, 130); var far: float = w.player.x; hold(w, 0, 200); check(far > 402.0 and w.player.x > 550.0 and w.player.state == "move", "a rolling ladder takes him along (x %d, %s)" % [w.player.x, w.player.state])
	print("The Blind Archivist")
	w = World.new(); w.setup(Levels.get_floor(80), 5, gear(80), 3, kit(80)); w.player.x = 590.0; hold(w, 0, 130); var b = w.enemies[0]; w.player.gear.armor = 99999.0; check(not b.state in ["sleep", "wake"], "he hears you come in")
	w.player.x = b.x - 210.0; w.library.heard_at = -9999; b.set_state("chase"); b.cooldown = 0; hold(w, 0, 100); check(b.state == "listen" or b.act == "grope", "who is quiet is not there (%s)" % b.state)
	b.set_state("chase"); b.cooldown = 60; w.player.x = 440.0; w.player.facing = 1; w.player.set_state("move"); hold(w, P.ATTACK, 2); hold(w, 0, 60); check(w.library.bells[0].t > 0, "he can strike the bell"); var stood := false
	for i in 260: w.tick(0); stood = stood or b.state == "open"
	check(stood, "and the bell brings him out of his mind")
	b.set_state("chase"); b.take_hit(w, b.hp - b.max_hp * 0.6, 1); hold(w, 0, 100); check(b.phase == 2, "the second phase"); b.knows = true; b.set_state("write"); hold(w, 0, 60); check(w.library.lines.size() >= 2, "he writes on the floor")
	b.set_state("chase"); b.take_hit(w, b.hp - b.max_hp * 0.3, 1); hold(w, 0, 100); check(b.phase == 3 and w.library.lamps.all(func(l): return l.lit == 0), "the third phase, in the dark")
	b.set_state("chase"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 420); check(b.phase == 4 and b.alive(), "then the ink gets up (%s)" % b.state)
	w.player.set_state("move"); b.gaze_wait = 999; b.x = 1000.0; w.player.x = 760.0; w.player.gear.armor = 60.0; b.set_state("gaze"); hp = w.player.hp; hold(w, 0, 190); check(w.player.hp == hp, "the eye does not see who stands still"); b.x = 1000.0; w.player.x = 500.0; b.set_state("gaze"); hold(w, 0, 60); hold(w, P.RIGHT, 40); check(w.player.hp < hp, "but it burns who moves"); w.player.gear.armor = 99999.0
	b.dry_wait = 0; b.x = w.library.lamps[1].x; w.library.lamps[1].lit = 900; b.set_state("chase"); hp = b.hp; hold(w, 0, 3); check(b.state == "open" and b.hp < hp, "the light dries it"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 200); check(w.cleared, "it dies only once more")
	print("The same seed gives the same fight")
	for id in [73, 74, 76, 79, 80]:
		var marks := []
		for r in 2:
			w = World.new(); w.setup(Levels.get_floor(id), 9, gear(id), 3, kit(id)); var bot := Bot.new()
			for t in 1500: w.tick(bot.input(w)); w.events.clear()
			marks.append(w.fingerprint())
		check(marks[0] == marks[1], "floor %d" % id)

func cathedral() -> void:
	var G := Levels.GROUND; var P := preload("res://sim/player_sim.gd"); var C := preload("res://sim/cathedral.gd")
	var room := func(species := "", x := 500.0, more := {}) -> World:
		var w := World.new(); var l := Levels.plain_floor(81); l.spawns = []; l.solids = l.solids.slice(0, 4); l.planks = []; l.roses = []; l.start = 400.0; l.erase("stairs"); l.merge(more, true)
		if species != "": l.spawns.append([species, x, G, "idle", -1])
		w.setup(l, 3, gear(86), 3, kit(86)); w.player.x = 400.0; hold(w, 0, 3); return w
	print("The hymn")
	var w: World = room.call("penitent", 540.0, {"roses": [[350.0, 200.0, G]]}); var p = w.player; var e = w.enemies[0]; e.set_state("chase"); w.ticks = C.CHORD - 40; var hp: float = p.hp; var eh: float = e.hp; hold(w, 0, 36); p.x = 400.0; hp = p.hp; hold(w, 0, 14)
	check(p.hp < hp, "the light burns him"); check(eh - e.hp > e.max_hp * 0.3, "and the others"); w = room.call("", 0.0, {"roses": [[350.0, 200.0, G]]}); p = w.player; w.ticks = C.CHORD - 40; p.x = 580.0; hp = p.hp; hold(w, 0, 60); check(p.hp == hp, "but not beside it")
	w = room.call("", 0.0, {"roses": [[350.0, 200.0, G]], "mute": true}); w.ticks = C.CHORD - 40; hp = w.player.hp; hold(w, 0, 60); check(w.player.hp == hp, "where the Choir sings the windows wait"); w.cathedral.call_chord(); hold(w, 0, 180); check(w.player.hp < hp, "until it calls them")
	print("Blood and iron")
	w = room.call("", 0.0, {"chalices": [[410.0, G]]}); p = w.player; p.hp = 100.0; hold(w, P.UP, 3); hold(w, 0, 40); check(w.cathedral.blood > 0 and p.hp > 100.0 and w.cathedral.power() > 1.0 and w.cathedral.frail() > 1.0, "the cup makes him strong and weak"); hold(w, 0, C.BLOOD); check(w.cathedral.power() == 1.0, "for a while")
	w = room.call("", 0.0, {"censers": [[480.0, G, 0.0, 0.62, 0.0]]}); hp = w.player.hp; hold(w, 0, 200); check(w.player.hp < hp, "a censer hits who stands in its way")
	w = room.call("templar", 540.0, {"censers": [[430.0, G, 0.0, 0.05, 0.0]]}); e = w.enemies[0]; e.set_state("open"); e.open_ticks = 300; eh = e.hp; hold(w, P.ATTACK, 2); hold(w, 0, 90); check(e.hp < eh * 0.6, "struck away it hits them")
	print("The congregation")
	w = room.call("votary", 520.0); w.spawn("templar", 430.0, G, "chase"); hold(w, 0, 70); var t = w.enemies.filter(func(q): return q.species == "templar")[0]; check(w.cathedral.warded(w, t), "the Votary sings for the others"); w.enemies[0].die(w, 1, false); check(not w.cathedral.warded(w, t), "until she is dead")
	w = room.call("templar", 460.0); e = w.enemies[0]; e.oath_wait = 0; e.set_state("chase"); hold(w, 0, 20); check(e.state == "oath", "the Templar swears"); hp = w.player.hp; hold(w, 0, 100); check(w.player.hp == hp and e.state == "recover", "and does nothing when nobody strikes him")
	e.set_state("oath"); e.t = 20; eh = e.hp; e.take_hit(w, 200.0, 1); check(e.act == "answer" and eh - e.hp < 60.0, "who strikes him gets the answer")
	w = room.call("thurifer", 420.0); e = w.enemies[0]; e.start(w, "round"); hp = w.player.hp; e.speed = 0.0; w.player.x = e.x - 12.0; hold(w, 0, 56); check(w.player.hp == hp, "under the chain the censer goes by"); w.player.x = e.x - 74.0; e.start(w, "round"); hold(w, 0, 56); check(w.player.hp < hp, "farther away it does not")
	w = room.call("bishop", 520.0); w.spawn("penitent", 560.0, G, "chase"); w.enemies[1].hp = 40.0; e = w.enemies[0]; e.cup_wait = 0; e.set_state("drinks"); hold(w, 0, e.DRINKS + 4); check(w.enemies[1].hp > 60.0, "the Bishop heals the others"); e.set_state("drinks"); e.t = 10; e.take_hit(w, 20.0, 1); check(e.state == "open", "the cup can be struck out of his hand")
	w = room.call("bishop", 520.0); e = w.enemies[0]; e.facing = -1; e.set_state("lances"); hp = w.player.hp; hold(w, 0, 130); check(w.player.hp < hp, "his lances run along the floor")
	w = room.call("seraph", 420.0); e = w.enemies[0]; e.y = G - 110.0; e.set_state("beam"); hp = w.player.hp; hold(w, 0, 76); check(w.player.hp < hp, "the light of the Seraph comes from above"); e.set_state("beam"); e.y = G - 110.0; hold(w, 0, 36); w.player.x += 80.0; hp = w.player.hp; hold(w, 0, 40); check(w.player.hp == hp, "where he was a moment ago")
	print("Wheels, ropes and banners")
	w = room.call("", 0.0, {"movers": [{"kind": "spoke", "x": 0.0, "y": 0.0, "w": 48.0, "cx": 420.0, "cy": G - 100.0, "r": 60.0, "turn": 500, "offset": 0}]}); var m: Dictionary = w.level.movers[0]; w.player.x = m.x + 24.0; w.player.y = m.y - 2.0; w.player.vy = 0.0
	for i in 200: hold(w, 0 if absf(w.player.x - m.x - 24.0) < 4.0 else (P.RIGHT if w.player.x < m.x + 24.0 else P.LEFT), 1)
	check(w.player.ride != null and absf(w.player.y - m.y) < 2.0, "a wheel carries him")
	w = room.call(); w.terrain.ladders = [{"x": 400.0, "top": G - 200.0, "bottom": G, "cloth": true, "t": 0, "torn": G - 200.0}]; w.player.y = G - 180.0; w.player.set_state("climb"); w.player.ladder = w.terrain.ladders[0]; hp = w.player.hp; hold(w, 0, 90); check(w.player.y > G - 30.0 and w.player.hp == hp, "a banner tears, and lets him down (y %d)" % w.player.y); hold(w, P.DOWN, 30); hold(w, 0, 260); check(w.terrain.ladders[0].t == 0, "later it hangs there again")
	print("The Choir")
	w = World.new(); w.setup(Levels.get_floor(90), 5, gear(90), 3, kit(90)); w.player.x = 700.0; var seen := {}
	w.player.gear.armor = 99999.0; hold(w, 0, 140); var b = w.enemies[0]; check(not b.state in ["sleep", "wake"], "it stops humming when you come near (%s)" % b.state)
	b.x = 800.0; b.cooldown = 90; b.wary = 0; b.set_state("chase"); w.player.set_state("move"); w.player.x = 690.0; w.player.facing = 1; hp = b.hp; hold(w, P.ATTACK, 2); hold(w, 0, 70); check(b.state == "open" and b.hp < hp, "the great censer knocks it open (%s)" % b.state)
	b.set_state("chase"); b.take_hit(w, b.hp - b.max_hp * 0.6, 1); check(b.phase == 2, "the tenor"); hold(w, 0, 100); b.set_state("chase"); w.player.x = b.x - 80.0; b.start(w, "sweep"); hold(w, 0, 60); check(b.canon.size() > 0, "every blow has an echo")
	b.set_state("chord"); hold(w, 0, 60); check(w.cathedral.sung >= 0, "it calls the chord"); b.set_state("chase"); b.take_hit(w, b.hp - b.max_hp * 0.3, 1); hold(w, 0, 100); check(b.phase == 3, "the soprano"); b.set_state("verses"); hold(w, 0, 40); check(w.cathedral.verses.size() > 6, "the floor is full of light")
	b.set_state("chase"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 420); check(b.phase == 4 and b.alive(), "then the First Voice stands up (%s)" % b.state)
	w.player.set_state("move"); w.player.gear.armor = 60.0; b.set_state("note"); b.x = 900.0; w.player.x = 860.0; hp = w.player.hp; hold(w, 0, 110); check(w.player.hp == hp and b.state == "breath", "near her the note is still"); b.set_state("note"); w.player.x = b.x - 200.0; hold(w, 0, 96); check(w.player.hp < hp, "far away it burns")
	b.set_state("chase"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 200); check(w.cleared, "she dies only once more")
	print("The same seed gives the same fight")
	for id in [81, 85, 86, 87, 90]:
		var marks := []
		for r in 2:
			w = World.new(); w.setup(Levels.get_floor(id), 9, gear(id), 3, kit(id)); var bot := Bot.new()
			for i in 1500: w.tick(bot.input(w)); w.events.clear()
			marks.append(w.fingerprint())
		check(marks[0] == marks[1], "floor %d" % id)

func court() -> void:
	var G := Levels.GROUND; var P := preload("res://sim/player_sim.gd"); var T := preload("res://sim/terrain.gd")
	var room := func(species := "", x := 500.0, more := {}) -> World:
		var w := World.new(); var l := Levels.plain_floor(81); l.spawns = []; l.solids = l.solids.slice(0, 4); l.planks = []; l.roses = []; l.start = 400.0; l.erase("stairs"); l.merge(more, true)
		if species != "": l.spawns.append([species, x, G, "idle", -1])
		w.setup(l, 3, gear(96), 3, kit(96)); w.player.x = 400.0; hold(w, 0, 3); return w
	print("The dead of the ninety floors")
	for id in range(91, 100):
		var l := Levels.get_floor(id); var kinds := {}
		for s: Array in l.spawns: kinds[s[0]] = true
		var missing: Array = l.elites.filter(func(k): return not kinds.has(k))
		check(missing.is_empty() and kinds.size() >= l.elites.size() and l.ghost == id - 90, "floor %d: %s" % [id, ", ".join(kinds.keys())])
	print("A ghost leaves a soul")
	var w: World = room.call("guard", 560.0, {"ghost": 1}); var e = w.enemies[0]; check(e.ghost and e.max_hp > 1500.0, "an old guard is strong now (%d)" % e.max_hp)
	e.die(w, 1, false); hold(w, 0, 80); check(w.souls.size() == 1 and not w.cleared, "its light stays, and the floor is not done")
	w.player.hp = 100.0; w.player.x = 560.0; hold(w, 0, 3); check(w.souls.is_empty() and w.player.hp > 100.0, "who walks through it lets it go, and is healed a little"); hold(w, 0, 3); check(w.cleared, "now the floor is done")
	w = room.call("guard", 900.0, {"ghost": 1}); w.enemies[0].die(w, 1, false); hold(w, 0, w.SOUL + 10); check(w.enemies.any(func(q): return q.alive() and q.rested and absf(q.hp - e.max_hp * 0.5) < 2.0), "left alone it stands up once more, with half of its health")
	for q in w.enemies.filter(func(q): return q.alive()): q.die(w, 1, false)
	hold(w, 0, 10); check(w.souls.is_empty() and w.cleared, "but only once")
	w = room.call("guard", 540.0); w.enemies[0].die(w, 1, false); hold(w, 0, 10); check(w.souls.is_empty(), "the living leave none")
	print("Nobody falls out of the world")
	w = room.call("guard", 640.0); w.enemies[0].y = 3000.0; hold(w, 0, 20); check(w.enemies[0].y < 400.0, "he is put back (%d)" % w.enemies[0].y)
	print("The lantern of the King")
	var wing: Dictionary = {}
	for id in range(91, 100):
		var l := Levels.get_floor(id)
		if l.movers.any(func(m): return m.kind == "road"): wing = l; break
	check(not wing.is_empty(), "there is a road of light"); w = World.new(); w.setup(wing, 3, gear(96), 3, kit(96)); w.player.gear.armor = 99999.0
	var was := {}
	for i in 1500:
		hold(w, 0, 1)
		for m: Dictionary in w.terrain.movers:
			if m.kind == "road": was[[m.x, m.y, m.solid]] = true
	check(was.keys().filter(func(k): return k[2]).size() > 0 and was.keys().filter(func(k): return not k[2]).size() > 0, "it carries only while the light is there")
	print("The throne")
	var s := service(); s.hero.level = 380; s.deepest = 95; s.enter(94, 2, 0); check(not s.open_way(), "the door is locked before the throne")
	s.report_kill("normal", "deserter"); s.report_kill("normal", "deserter"); check(s.chest == "ready" and not s.open_way(), "also when all are gone")
	s.report_kill("boss", "captain"); check(s.throne and s.open_way(), "the ghost of the boss opens it"); s.enter(94, 2, 0); check(not s.throne, "and it sits there again")
	var a := Levels.arena(94); w = World.new(); w.setup(a, 3, gear(94), 3, kit(94)); w.command("carry", {"hp": 77.0, "mana": 9.0, "flasks": 1}); check(w.enemies.size() == 1 and w.enemies[0].species == "captain" and w.enemies[0].ghost and w.player.hp == 77.0 and w.player.flasks == 1, "he goes there as he is")
	print("The Death King")
	w = World.new(); w.setup(Levels.get_floor(100), 5, gear(100), 3, kit(100)); w.player.gear.armor = 99999.0; w.player.gear.hp = 99999.0; w.player.hp = 99999.0; var b = w.enemies[0]
	check(b.state == "digs", "he digs"); w.player.x = b.x - 300.0; hold(w, 0, 150); check(b.state != "digs" and b.state != "wake", "until somebody comes (%s)" % b.state)
	var ask := func(state: String, near: float, ticks: int) -> int:
		b.x = 800.0; w.player.x = 800.0 - near; w.player.y = G; w.player.set_state("move"); b.facing = -1; b.vx = 0.0; b.set_state(state); events(w, "x"); var n := 0
		for i in ticks: w.tick(0); w.player.hp = 99999.0
		return n
	b.set_state("chase"); b.x = 800.0; w.player.x = 620.0; b._fall(w); hold(w, 0, 80); check(b.graves.size() == 1, "where the shovel falls a grave stays open")
	var at: float = b.graves[0].x; b.set_state("chase"); b.cooldown = 60; w.player.x = at; w.player.y = G; w.player.set_state("move"); hold(w, 0, 30); check(w.player.state == "held" or b.graves.is_empty(), "who steps into it is buried (%s)" % w.player.state)
	b.graves = [{"x": 620.0, "t": 60}]; b.x = 800.0; b.facing = -1; w.player.x = 656.0; w.player.y = G; w.player.set_state("move"); b._fall(w); b.t = b.FALL - 2; b.tip = 625.0; hold(w, 0, 40); check(b.state == "open" and b.stuck, "in an open grave the shovel sticks (%s %d, tip %d, %s)" % [b.state, b.t, b.tip, b.graves])
	b.graves = []; ask.call("scoop", 260.0, 56); check(w.shots.any(func(q): return q.kind == "clod"), "he throws earth"); ask.call("stone", 200.0, 50); check(b.past.size() > 0, "a stone from his back calls one of the nine")
	ask.call("bell", 200.0, 40); check(w.shots.any(func(q): return q.get("look", "") == "tomb"), "the bell brings gravestones down")
	b.set_state("chase"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 420); check(b.phase == 4 and b.alive() and b.title() == "The Death King", "then the King puts his crown on (%s)" % b.state)
	ask.call("lamps", 200.0, 40); check(b.lights.size() > 3, "the light shows where it will burn"); ask.call("sink", 200.0, 60); check(b.immune() and b.below(), "he goes into the earth"); ask.call("furrow", 200.0, 50); check(w.shots.any(func(q): return q.get("look", "") == "flame"), "and his sword sends fire along the floor")
	b.set_state("chase"); b.downed = false; b.take_hit(w, 99999.0, 1); hold(w, 0, 200); check(w.cleared, "he dies only once more")
	print("The same seed gives the same fight")
	for id in [91, 92, 94, 96, 98, 100, 193, 199]:
		var marks := []
		for r in 2:
			w = World.new(); w.setup(Levels.get_floor(id) if id < 101 else Levels.arena(id - 100), 9, gear(mini(id, 99)), 3, kit(mini(id, 99))); var bot := Bot.new()
			for i in 1500: w.tick(bot.input(w)); w.events.clear()
			marks.append(w.fingerprint())
		check(marks[0] == marks[1], "floor %d" % id)

## Armor a player would have by then. Up to floor 11 the gear of the start is enough for a careful player.
func kit(id: int) -> Dictionary:
	if id < 12: return Items.stats(Items.start_gear(), by_then(id))
	if id > 90: return kit_court(id)
	if id > 80: return kit_cathedral(id)
	if id > 70: return kit_library(id)
	if id > 60: return kit_forge(id)
	if id > 50: return kit_gardens(id)
	if id > 40: return kit_mirrors(id)
	if id > 30: return kit_barracks(id)
	if id > 20: return kit_kitchen(id)
	var p := clampi(id - 9, 2, 8)
	var g := {"helm": Items.make("helm", "knight", p), "armor": Items.make("armor", "iron" if id < 14 else "habit", p), "gloves": Items.make("gloves", "iron" if id < 16 else "drowned", p),
		"boots": Items.make("boots", "iron" if id < 15 else "eelskin", p), "cloak": Items.make("cloak", "moss" if id < 15 else "weed", p), "ring": Items.make("ring", "bone")}
	if id >= 14: g.shield = Items.make("shield", "round", p)
	var hp := clampi(5 * (id - 10), 5, 45) # what the bonuses give, all together
	g.armor.mods = {"hp": hp}; g.ring.mods = {"dmg": 6 + (id - 12)}; g.boots.mods = {"stamina": 10 + id - 12}
	return Items.stats(g, by_then(id))

## A hero who climbed to this floor: four levels for each one.
func by_then(id: int, cls := "knight") -> Dictionary:
	return Hero.grown(cls, 1 + 4 * (id - 1))

func staff(id: int) -> Dictionary:
	if id <= 2: return Items.BRANCH
	if id <= 12: return {"type": "weapon", "id": "candle", "plus": mini(id - 3, 9)}
	if id <= 22: return {"type": "weapon", "id": "crosier", "plus": clampi(id - 11, 3, 9)}
	if id <= 32: return {"type": "weapon", "id": "marrow", "plus": clampi(id - 17, 6, 9)}
	if id > 92: return {"type": "weapon", "id": "gravelamp", "plus": clampi(id - 87, 6, 9)}
	if id > 82: return {"type": "weapon", "id": "censer", "plus": clampi(id - 77, 6, 9)}
	if id > 72: return {"type": "weapon", "id": "inkwell", "plus": clampi(id - 67, 6, 9)}
	if id > 62: return {"type": "weapon", "id": "crucible", "plus": clampi(id - 57, 6, 9)}
	if id > 52: return {"type": "weapon", "id": "thorn", "plus": clampi(id - 47, 6, 9)}
	if id > 42: return {"type": "weapon", "id": "mirror", "plus": clampi(id - 37, 6, 9)}
	return {"type": "weapon", "id": "beacon", "plus": clampi(id - 27, 6, 9)}

## The fifth zone: silver, glass and silk.
func kit_mirrors(id: int) -> Dictionary:
	var p := clampi(id - 37, 5, 9)
	var g := {"helm": Items.make("helm", "sallet", 9) if id < 46 else Items.make("helm", "mask", p), "armor": Items.make("armor", "brigand", 9) if id < 43 else Items.make("armor", "mirror", p),
		"gloves": Items.make("gloves", "mailed", 9) if id < 45 else Items.make("gloves", "silver", p), "boots": Items.make("boots", "march", 9) if id < 45 else Items.make("boots", "silver", p),
		"cloak": Items.make("cloak", "banner", 9) if id < 45 else Items.make("cloak", "silk", p), "shield": Items.make("shield", "pavise", 9) if id < 45 else Items.make("shield", "glass", p), "ring": Items.make("ring", "signet" if id < 46 else "glass")}
	g.armor.mods = {"hp": 60 + id - 40}; g.ring.mods = {"dmg": 38 + (id - 40), "hp": 40 + (id - 40)}; g.boots.mods = {"stamina": 38 + id - 40}; g.cloak.mods = {"hp": 28 + id - 40, "regen": 14}
	return Items.stats(g, by_then(id))

## The sixth zone: bark, roots and a mask against the dust.
func kit_gardens(id: int) -> Dictionary:
	var p := clampi(id - 47, 5, 9)
	var g := {"helm": Items.make("helm", "mask", 9) if id < 54 else Items.make("helm", "beak", p), "armor": Items.make("armor", "mirror", 9) if id < 53 else Items.make("armor", "bark", p),
		"gloves": Items.make("gloves", "silver", 9) if id < 55 else Items.make("gloves", "root", p), "boots": Items.make("boots", "silver", 9) if id < 55 else Items.make("boots", "root", p),
		"cloak": Items.make("cloak", "silk", 9) if id < 55 else Items.make("cloak", "moth", p), "shield": Items.make("shield", "glass", 9) if id < 55 else Items.make("shield", "hedge", p), "ring": Items.make("ring", "glass" if id < 56 else "seed")}
	g.armor.mods = {"hp": 74 + id - 50}; g.ring.mods = {"dmg": 50 + (id - 50), "hp": 52 + (id - 50)}; g.boots.mods = {"stamina": 50 + id - 50}; g.cloak.mods = {"hp": 40 + id - 50, "regen": 16}
	return Items.stats(g, by_then(id))

## The seventh zone: what the forge made for the King, and did not give him.
func kit_forge(id: int) -> Dictionary:
	var p := clampi(id - 57, 5, 9)
	var g := {"helm": Items.make("helm", "beak", 9) if id < 64 else Items.make("helm", "weld", p), "armor": Items.make("armor", "bark", 9) if id < 63 else Items.make("armor", "plate", p),
		"gloves": Items.make("gloves", "root", 9) if id < 65 else Items.make("gloves", "mitts", p), "boots": Items.make("boots", "root", 9) if id < 65 else Items.make("boots", "soles", p),
		"cloak": Items.make("cloak", "moth", 9) if id < 65 else Items.make("cloak", "scorch", p), "shield": Items.make("shield", "hedge", 9) if id < 65 else Items.make("shield", "door", p), "ring": Items.make("ring", "seed" if id < 66 else "slag")}
	g.armor.mods = {"hp": 88 + id - 60}; g.ring.mods = {"dmg": 62 + (id - 60), "hp": 64 + (id - 60)}; g.boots.mods = {"stamina": 62 + id - 60}; g.cloak.mods = {"hp": 52 + id - 60, "regen": 18}
	return Items.stats(g, by_then(id))

## The eighth zone: skins, pages and soft soles.
func kit_library(id: int) -> Dictionary:
	var p := clampi(id - 67, 5, 9)
	var g := {"helm": Items.make("helm", "weld", 9) if id < 74 else Items.make("helm", "fold", p), "armor": Items.make("armor", "plate", 9) if id < 73 else Items.make("armor", "vellum", p),
		"gloves": Items.make("gloves", "mitts", 9) if id < 75 else Items.make("gloves", "ink", p), "boots": Items.make("boots", "soles", 9) if id < 75 else Items.make("boots", "felt", p),
		"cloak": Items.make("cloak", "scorch", 9) if id < 75 else Items.make("cloak", "pages", p), "shield": Items.make("shield", "door", 9) if id < 75 else Items.make("shield", "book", p), "ring": Items.make("ring", "slag" if id < 76 else "seal")}
	g.armor.mods = {"hp": 102 + id - 70}; g.ring.mods = {"dmg": 74 + (id - 70), "hp": 76 + (id - 70)}; g.boots.mods = {"stamina": 74 + id - 70}; g.cloak.mods = {"hp": 64 + id - 70, "regen": 20}
	return Items.stats(g, by_then(id))

## The ninth zone: wax, a holy finger behind glass, and boots that came a long way.
func kit_cathedral(id: int) -> Dictionary:
	var p := clampi(id - 77, 5, 9)
	var g := {"helm": Items.make("helm", "fold", 9) if id < 84 else Items.make("helm", "cone", p), "armor": Items.make("armor", "vellum", 9) if id < 83 else Items.make("armor", "reliquary", p),
		"gloves": Items.make("gloves", "ink", 9) if id < 85 else Items.make("gloves", "pierced", p), "boots": Items.make("boots", "felt", 9) if id < 85 else Items.make("boots", "pilgrim", p),
		"cloak": Items.make("cloak", "pages", 9) if id < 85 else Items.make("cloak", "altar", p), "shield": Items.make("shield", "book", 9) if id < 85 else Items.make("shield", "rose", p), "ring": Items.make("ring", "seal" if id < 86 else ("vow" if id < 96 else "royal"))}
	g.armor.mods = {"hp": 116 + id - 80}; g.ring.mods = {"dmg": 86 + (id - 80), "hp": 88 + (id - 80)}; g.boots.mods = {"stamina": 86 + id - 80}; g.cloak.mods = {"hp": 76 + id - 80, "regen": 22}
	return Items.stats(g, by_then(id))

## The last zone: what the Kings before him were buried in.
func kit_court(id: int) -> Dictionary:
	var p := clampi(id - 87, 5, 9)
	var g := {"helm": Items.make("helm", "cone", 9) if id < 94 else Items.make("helm", "digger", p), "armor": Items.make("armor", "reliquary", 9) if id < 93 else Items.make("armor", "barrow", p),
		"gloves": Items.make("gloves", "pierced", 9) if id < 95 else Items.make("gloves", "bonehand", p), "boots": Items.make("boots", "pilgrim", 9) if id < 95 else Items.make("boots", "clay", p),
		"cloak": Items.make("cloak", "altar", 9) if id < 95 else Items.make("cloak", "pall", p), "shield": Items.make("shield", "rose", 9) if id < 95 else Items.make("shield", "headstone", p), "ring": Items.make("ring", "vow" if id < 96 else "royal")}
	g.armor.mods = {"hp": 128 + id - 90}; g.ring.mods = {"dmg": 98 + (id - 90), "hp": 98 + (id - 90)}; g.boots.mods = {"stamina": 98 + id - 90}; g.cloak.mods = {"hp": 88 + id - 90, "regen": 24}
	return Items.stats(g, by_then(id))

## What a mage wears by then.
func kit_mage(id: int) -> Dictionary:
	return Items.stats(dress_mage(id), by_then(id, "mage"))

func dress_mage(id: int) -> Dictionary:
	if id < 6: return Items.start_gear("mage")
	var p := clampi((id - 1) % 10 + 1, 2, 9)
	var late := maxi(p, 6)
	var g := {"helm": Items.make("helm", "hat" if id < 14 else ("veil" if id < 32 else ("miter" if id < 53 else ("wreath" if id < 63 else ("soothood" if id < 73 else ("reader" if id < 83 else ("halo" if id < 93 else "diadem")))))), p if id < 14 else late), "armor": Items.make("armor", "robe" if id < 13 else ("vestment" if id < 24 else ("shroud" if id < 32 else ("chaplain" if id < 43 else ("gown" if id < 53 else ("sower" if id < 63 else ("smoke" if id < 73 else ("margin" if id < 83 else ("surplice" if id < 93 else "winding")))))))), p if id < 24 else late),
		"gloves": Items.make("gloves", "leather" if id < 24 else "hide", p if id < 24 else late),
		"boots": Items.make("boots", "leather" if id < 15 else "eelskin", p if id < 24 else 9),
		"cloak": Items.make("cloak", "red" if id < 15 else ("weed" if id < 25 else ("soot" if id < 35 else ("banner" if id < 45 else ("silk" if id < 55 else ("moth" if id < 65 else ("scorch" if id < 75 else ("pages" if id < 85 else ("altar" if id < 95 else "pall")))))))), p if id < 24 else late),
		"ring": Items.make("ring", "bone" if id < 25 else ("ember" if id < 34 else ("signet" if id < 46 else ("glass" if id < 56 else ("seed" if id < 66 else ("slag" if id < 76 else ("seal" if id < 86 else ("vow" if id < 96 else "royal"))))))))}
	if id >= 10:
		g.armor.mods = {"hp": 10 + id}; g.ring.mods = {"dmg": id / 2, "mana": 8}; g.boots.mods = {"stamina": id / 2}; g.cloak.mods = {"hp": id / 2}
	return g

## The third zone: the last things of the crypts first, then what the kitchens give, with better bonuses.
func kit_kitchen(id: int) -> Dictionary:
	var p := clampi(id - 17, 5, 9)
	var g := {"helm": Items.make("helm", "bell", 9) if id < 25 else Items.make("helm", "cinder", p), "armor": Items.make("armor", "drowned", 8) if id < 23 else Items.make("armor", "apron", p),
		"gloves": Items.make("gloves", "drowned", 9) if id < 23 else Items.make("gloves", "hide", p), "boots": Items.make("boots", "eelskin", 9) if id < 24 else Items.make("boots", "nailed", p),
		"cloak": Items.make("cloak", "weed", 9) if id < 24 else Items.make("cloak", "soot", p), "shield": Items.make("shield", "round", 9) if id < 25 else Items.make("shield", "pot", p),
		"ring": Items.make("ring", "bone" if id < 25 else "ember")}
	g.armor.mods = {"hp": 24 + 2 * (id - 20)}; g.ring.mods = {"dmg": 16 + (id - 20), "hp": 20 + (id - 20)}; g.boots.mods = {"stamina": 20 + id - 20}; g.cloak.mods = {"hp": 8 + id - 20, "regen": 10}
	return Items.stats(g, by_then(id))

## The fourth zone: what the soldiers left.
func kit_barracks(id: int) -> Dictionary:
	var p := clampi(id - 27, 5, 9)
	var g := {"helm": Items.make("helm", "cinder", 9) if id < 34 else Items.make("helm", "sallet", p), "armor": Items.make("armor", "cinder", 9) if id < 33 else Items.make("armor", "brigand", p),
		"gloves": Items.make("gloves", "hide", 9) if id < 34 else Items.make("gloves", "mailed", p), "boots": Items.make("boots", "nailed", 9) if id < 34 else Items.make("boots", "march", p),
		"cloak": Items.make("cloak", "soot", 9) if id < 35 else Items.make("cloak", "banner", p), "shield": Items.make("shield", "pot", 9), "ring": Items.make("ring", "ember" if id < 35 else "signet")}
	g.armor.mods = {"hp": 40 + id - 30}; g.ring.mods = {"dmg": 24 + (id - 30), "hp": 26 + (id - 30)}; g.boots.mods = {"stamina": 26 + id - 30}; g.cloak.mods = {"hp": 16 + id - 30, "regen": 12}
	return Items.stats(g, by_then(id))

## The weapon a player would have by then.
func gear(id: int) -> Dictionary:
	if id <= 2: return Items.SHOVEL
	if id <= 5: return {"type": "weapon", "id": "axe", "plus": id - 2}
	if id > 92: return {"type": "weapon", "id": "regent", "plus": clampi(id - 87, 6, 9)}
	if id > 82: return {"type": "weapon", "id": "nail", "plus": clampi(id - 77, 6, 9)}
	if id > 72: return {"type": "weapon", "id": "quill", "plus": clampi(id - 67, 6, 9)}
	if id > 62: return {"type": "weapon", "id": "brand", "plus": clampi(id - 57, 6, 9)}
	if id > 53: return {"type": "weapon", "id": "sickle", "plus": clampi(id - 47, 6, 9)}
	if id > 42: return {"type": "weapon", "id": "rapier", "plus": clampi(id - 37, 6, 9)}
	if id > 32: return {"type": "weapon", "id": "saber", "plus": clampi(id - 27, 6, 9)}
	if id > 20: return {"type": "weapon", "id": "halberd" if id < 23 else "cleaver", "plus": 9 if id < 23 else clampi(id - 17, 6, 9)}
	return {"type": "weapon", "id": "sword", "plus": mini(id - 5, 9)} # more than +9 needs luck at the anvil

func floor_run(id: int) -> void:
	play(id, gear(id), "block")

func play(id: int, weapon: Dictionary, style: String, throne := false) -> void:
	var runs := 12 if Levels.get_floor(id).has("wings") and not throne else 24 # these are long
	var clears := 0
	var hp := 0.0
	var time := 0.0
	var stuck := 0
	var crits := 0
	var parries := 0
	var ends := []
	for i in runs:
		var l := Levels.get_floor(id) if not throne else Levels.arena(id)
		var w := World.new(); w.setup(l, i, weapon, 3, kit(id) if style != "mage" else kit_mage(id))
		if not l.has("wings"): # nothing there is left to chance: without this all the runs would be one and the same
			for e in w.enemies: e.cooldown += w.rng.randi_range(0, 24); e.x += w.rng.randf_range(-3.0, 3.0)
		var bot := Bot.new(); bot.style = style
		if not l.has("wings"): # and he does not always come in at the same moment
			for j in w.rng.randi_range(0, 50): w.tick(0)
			w.player.x += w.rng.randf_range(0.0, 24.0)
		while not w.cleared and w.player.hp > 0.0 and w.ticks < 60 * 300 and bot.waits < 600: # one that it left behind in a tower or a cellar it does not go back for
			w.tick(bot.input(w))
			for e in w.events:
				if e.type == "crit": crits += 1
				elif e.type == "parry": parries += 1
			w.events.clear()
		if w.cleared or bot.waits >= 600:
			clears += 1; hp += w.player.hp; time += w.ticks / 60.0
		elif w.player.hp <= 0.0:
			ends.append("%d,%d %ds stage %d" % [w.player.x, w.player.y, w.ticks / 60, bot.stage])
		else:
			stuck += 1
			if stuck == 1:
				print("        stuck: player %d,%d stage %d leg %d %s  " % [w.player.x, w.player.y, bot.stage, bot.leg, w.level.wings[bot.stage / 2].route.slice(maxi(0, bot.leg - 1), bot.leg + 2) if bot.stage % 2 == 1 else ""], w.enemies.filter(func(e): return e.alive()).map(func(e): return [e.species, e.state, int(e.x), int(e.y)]))
	if clears < runs / 2 and not ends.is_empty(): print("        died at: ", " | ".join(ends))
	check(clears >= (runs / 4 if style != "mage" or id != 30 else 2) and stuck == 0, "%s %d with %s, %s: %d/%d cleared, %.0f hp left, %.0f s, %d stuck, %d criticals, %d parries" % ["throne" if throne else "floor", id, Items.title(weapon), style, clears, runs, hp / maxf(1, clears), time / maxf(1, clears), stuck, crits, parries])

func why(id: int, style: String) -> void:
	for i in 3:
		var w := World.new(); w.setup(Levels.get_floor(id), i, staff(id) if style == "mage" else gear(id), 3, kit_mage(id) if style == "mage" else kit(id))
		var bot := Bot.new(); bot.style = style
		var boss = w.enemies[0]; var hits := {}; var hurt := {}; var states := {}
		while not w.cleared and w.player.hp > 0.0 and w.ticks < 9000:
			w.tick(bot.input(w))
			var k: String = boss.state + ("/" + boss.act if boss.state in ["windup", "strike"] else "")
			states[k] = states.get(k, 0) + 1
			for e in w.events:
				if e.type in ["player_hit", "player_burn"]: hurt[k] = hurt.get(k, 0) + int(e.value)
				if e.type in ["hit", "crit"]: hits[int(e.value)] = hits.get(int(e.value), 0) + 1
			w.events.clear()
		print("ok  %s %d s, hero %d/%d, boss %d/%d" % ["won" if w.cleared else "lost", w.ticks / 60, w.player.hp, w.player.gear.hp, boss.hp, boss.max_hp], "\n        hits ", hits, "\n        hurt ", hurt, "\n        states ", states)

func weak(id: int) -> void:
	var wins := [0, 0]
	for k in 2:
		var from: int = id if k == 0 else ({27: 20, 50: 41, 79: 72}.get(id, id - 6))
		for i in 16:
			var w := World.new(); w.setup(Levels.get_floor(id), i, gear(from), 3, kit(from)); var bot := Bot.new()
			if not w.level.has("wings"): # not sixteen times the same fight
				for j in w.rng.randi_range(0, 50): w.tick(0)
				w.player.x += w.rng.randf_range(0.0, 24.0)
			while not w.cleared and w.player.hp > 0.0 and w.ticks < 60 * 300 and bot.waits < 600:
				w.tick(bot.input(w)); w.events.clear()
			if w.cleared or bot.waits >= 600: wins[k] += 1
	check(wins[1] <= 5 and wins[0] >= wins[1] + 3, "floor %d needs better gear: %d/16 with the gear of that floor, %d/16 with the gear of floor %d" % [id, wins[0], wins[1], {27: 20, 50: 41, 79: 72}.get(id, id - 6)])

## Every kind of ghost of this floor as an Elite, twice as strong and five times as strong.
func haunt(id: int) -> void:
	for species: String in Levels.plain_floor(id).elites:
		for power in [2, 5]:
			var wins := 0; var late := 0; var left := 0.0
			for i in 10:
				var w := World.new(); var l := Levels.plain_floor(id); l.spawns = []; l.start = l.chest_x - 150.0; l.elite = species
				w.setup(l, i, gear(id), 2, Items.stats({}, by_then(id)) if id < 21 else kit(id)); w.command("elite", power)
				if i == 0: check(w.enemies[0].ghost and w.enemies[0].role == "elite", "the ghost of a %s" % species)
				var bot := Bot.new()
				while w.player.hp > 0.0 and w.enemies.any(func(e): return e.alive()) and w.ticks < 60 * 120: w.tick(bot.input(w))
				if w.ticks >= 60 * 120: late += 1
				elif w.player.hp > 0.0: wins += 1; left += w.player.hp
			check(late == 0 and wins >= (7 if power == 2 else 1), "floor %d, %s %dx: %d/10, %.0f hp left" % [id, species, power, wins, left / maxi(1, wins)])

func elite(species: String, power: int) -> void:
	var id: int = {"spider": 1, "rat": 3, "villager": 5, "guard": 7, "warrior": 11, "wretch": 12, "drowned": 13, "eel": 15, "cantor": 16, "scullion": 21, "butcher": 22, "tallow": 24, "hound": 25, "stoker": 26, "deserter": 31, "arbalest": 32, "halberdier": 33, "drummer": 35, "sapper": 36, "shardling": 41, "porcelain": 42, "silver": 44, "chamberlain": 46, "graft": 51, "pruner": 52, "sower": 53, "strawman": 54, "briar": 56, "clinker": 61, "striker": 62, "thrall": 63, "bellows": 64, "hollow": 66, "inkling": 71, "scribe": 71, "folio": 72, "lector": 73, "binder": 74, "snuffer": 76, "penitent": 81, "thurifer": 81, "seraph": 82, "votary": 83, "templar": 84, "bishop": 86}[species]
	for weapon in ["shovel", "axe", "sword"] if id < 21 else (["shovel", "sword", "cleaver"] if id < 31 else (["sword", "cleaver", "saber"] if id < 41 else (["cleaver", "saber", "rapier"] if id < 51 else (["saber", "rapier", "sickle"] if id < 61 else (["rapier", "sickle", "brand"] if id < 71 else (["sickle", "brand", "quill"] if id < 81 else ["brand", "quill", "nail"])))))):
		var wins := 0
		var left := 0.0
		var time := 0.0
		var late := 0
		for i in 24:
			var w := World.new()
			var l := Levels.plain_floor(id); l.spawns = []; l.start = l.chest_x - 150.0; l.elite = species
			w.setup(l, i, {"type": "weapon", "id": weapon, "plus": id / 2 if id < 21 else 9}, 2, Items.stats({}, by_then(id)) if id < 21 else kit(id)); w.command("elite", power)
			if i == 0: check(w.enemies.any(func(e): return e.species == species and e.role == "elite"), "it is an Elite %s" % species)
			var bot := Bot.new()
			while w.player.hp > 0.0 and w.enemies.any(func(e): return e.alive()) and w.ticks < 60 * 120:
				w.tick(bot.input(w))
			if w.ticks >= 60 * 120:
				late += 1
			elif w.player.hp > 0.0:
				wins += 1; time += w.ticks / 60.0; left += w.player.hp
		check(wins > 0 or ((power == 5 or power == 4 and id > 30) and weapon == ("shovel" if id < 31 else ("sword" if id < 41 else ("cleaver" if id < 51 else ("saber" if id < 61 else ("rapier" if id < 71 else ("sickle" if id < 81 else "brand"))))))), "Elite %s %dx with %s +%d: %d/24 wins, %.0f s, %.0f hp left, %d too long" % [species, power, weapon, id / 2 if id < 21 else 9, wins, time / maxf(1, wins), left / maxf(1, wins), late])
