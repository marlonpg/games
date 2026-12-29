extends RefCounted
## The authority for everything that has value: gambles, loot, coins, items, shops and graves.
## Offline it runs here. Online, a server keeps the same functions and the client only asks.

const Rules := preload("res://sim/rules.gd")
const Items := preload("res://sim/items.gd")
const Hero := preload("res://sim/hero.gd")
const Levels := preload("res://sim/level_data.gd")
const BAG := Vector2i(10, 6)
const VAULT := Vector2i(10, 11)
const VAULTS := ["vault", "vault2", "vault3"] # its tabs. Each one is a grid of its own
const HEROES := 5
const NAME_MAX := 14
const SHELF := Vector2i(10, 11)
const STALL := Vector2i(10, 9)
const SELL := {"smith": 0.25, "market": 0.35} # part of the price you get

var rng := RandomNumberGenerator.new()
var path := "user://save.json"
var heroes := []     # every character of this player, packed. See _pack()
var who := -1        # which one plays. -1: nobody yet
var started := false # there is a saved game
var hero := Hero.fresh()
var coins := 0
var flasks := Rules.FLASKS
var gear := {}       # worn: slot -> item. Lost on death
var items := []      # the bag. Each item has its place in the grid. Lost on death
var vault := []      # safe. The first tab
var vault2 := []
var vault3 := []
var ground := []     # lying on this floor: {uid, item, x}. Gone when you leave
var grave := {}      # {floor, x, until, items, coins}
var robbed := []     # items a monster is carrying
var robbed_coins := 0 # and the coins in its pockets
var smith := []      # what the blacksmith sells
var market := []     # what the merchant of the Blackmarket has today
var market_day := -1 # changes after every trip to the tower
var trips := 0
var floor_now := 0
var deepest := 1     # highest floor you may enter
var bosses := []     # floors whose boss you have killed
var kills_left := 0
var throne := false  # floors 91 to 99: the ghost of the boss is beaten
var chest := "locked" # locked, ready, elite, elite_fight, done
var elite_power := 0
var rolls := 0
var next_uid := 1

func _init() -> void:
	rng.randomize()
	gear = Items.start_gear()

func weapon() -> Dictionary:
	return gear.get("weapon", Items.bare(hero.cls))

func stats() -> Dictionary:
	return Items.stats(gear, hero)

func enter(floor_id: int, enemy_count: int, now: int) -> int:
	floor_now = clampi(floor_id, 0, deepest)
	ground.clear()
	if floor_now == 0:
		flasks = maxi(flasks, Rules.FLASKS)
		_stock()
	else:
		trips += 1
	kills_left = enemy_count
	chest = "locked"
	throne = false
	elite_power = 0
	rolls = 0
	check_grave(now)
	save()
	return rng.randi()

# --- loot ----------------------------------------------------------------------

## Returns what the kill gave: {coins, flasks, drops}. The drops lie on the ground at x until somebody picks them up.
## Role: normal, minion, robber, elite or boss.
func report_kill(role: String, species := "spider", x := 0.0) -> Dictionary:
	var got := {"coins": 0, "items": [], "flasks": 0}
	var learned := Hero.worth(species, role, elite_power, hero.level, Rules.ghost_level(floor_now) if Levels.Court.of(floor_now) > 0 else 0) if hero.level < Hero.TOP else 0
	var ups := Hero.gain(hero, learned)
	match role:
		"normal":
			if not species in Rules.WILD:
				kills_left -= 1
			if kills_left == 0 and chest == "locked":
				chest = "ready"
			got.coins = _coins(3, 8) if not species in ["rat", "wretch", "eel"] else _coins(2, 5)
			if rng.randi_range(1, 100) <= Rules.DROP_CHANCE.get(species, 10):
				if floor_now > 90 and rng.randi_range(1, 100) <= 30:
					got.items.append(Items.roll(rng, floor_now, "kill", "weapon", Rules.DROPS_LAST[rng.randi() % Rules.DROPS_LAST.size()]))
				elif floor_now < 91 and Rules.DROPS.has(species) and rng.randi_range(1, 100) <= 30:
					got.items.append(Items.roll(rng, floor_now, "kill", "weapon", Rules.DROPS[species]))
				else:
					got.items.append(Items.roll(rng, floor_now, "kill", "", "", hero.cls))
			if rng.randi_range(1, 100) <= Rules.JEWEL_CHANCE:
				got.items.append(Items.random_jewel(rng))
		"robber":
			got.coins = 10 + robbed_coins
			got.items = robbed
			robbed = []
			robbed_coins = 0
		"elite":
			if chest == "elite_fight":
				_finish()
				got = _loot(Rules.ELITE_LOOT[elite_power], elite_power)
		"boss":
			if Levels.Court.of(floor_now) > 0: # it kept the door, not the chest
				throne = true
			else:
				kills_left = 0
				if chest == "locked":
					chest = "ready"
			got.coins = _coins(60, 90)
			got.items = [Items.roll(rng, floor_now, "boss", "", "", hero.cls), Items.roll(rng, floor_now, "boss", "", "", hero.cls), Items.jewel("bless"), Items.jewel("soul")]
			if rng.randi_range(1, 100) <= 50:
				got.items.append(Items.jewel("chaos"))
			_talisman(got.items, "boss")
			if rng.randi_range(1, 100) <= 30:
				got.items.append(Items.unique(Rules.BOSSES.get(species, Rules.BOSSES.widow).unique))
			if not floor_now in bosses:
				bosses.append(floor_now)
	got = _give(got, x)
	got.exp = learned
	got.ups = ups
	return got

## The floor is won: the next one opens for good.
func _finish() -> void:
	chest = "done"
	deepest = maxi(deepest, mini(floor_now + 1, Levels.LAST))

## The door up. It opens at any time, but never past a living boss, and not while the Elite of the chest is awake.
func open_way() -> bool:
	if chest in ["elite", "elite_fight"] or safe_chest() and chest == "locked" or Levels.Court.of(floor_now) > 0 and not throne:
		return false
	if floor_now > 0:
		deepest = maxi(deepest, mini(floor_now + 1, Levels.LAST))
		save()
	return true

## A boss chest has no skulls in it.
func safe_chest() -> bool:
	return floor_now > 0 and floor_now % 10 == 0

func pull(x := 0.0) -> Dictionary:
	if chest != "ready":
		return {}
	var symbols := [_reel(), _reel(), _reel()]
	if safe_chest():
		symbols = [_treasure(), _treasure(), _treasure()]
	var win := symbols.count("skull") < 2
	var got := {"coins": 0, "items": [], "flasks": 0}
	if win:
		_finish()
		for s: String in symbols:
			_add_symbol(got, s)
		got = _give(got, x)
	else:
		chest = "elite"
		elite_power = 5
	return {"symbols": symbols, "win": win, "got": got, "safe": safe_chest()}

func use_flask() -> void:
	flasks = maxi(0, flasks - 1)
	save()

func reroll_cost() -> int:
	return (Rules.ELITE_ROLL_COST + 4 * maxi(0, floor_now - 1)) * int(pow(3, rolls))

func reroll() -> int:
	if chest != "elite" or coins < reroll_cost():
		return 0
	coins -= reroll_cost()
	rolls += 1
	elite_power = Items.pick(rng, Rules.ELITE_ROLL)
	save()
	return elite_power

func start_elite() -> int:
	if chest != "elite":
		return 0
	chest = "elite_fight"
	return elite_power

func _reel() -> String:
	return Items.pick(rng, Rules.REEL)

func _treasure() -> String:
	var table := Rules.REEL.duplicate()
	table.erase("skull")
	return Items.pick(rng, table)

func _coins(from: int, to: int) -> int:
	return roundi(rng.randi_range(from, to) * Rules.floor_coins(floor_now) * (1.0 + stats().coins / 100.0))

func _add_symbol(got: Dictionary, s: String, quality := "chest") -> void:
	match s:
		"coins":
			got.coins += _coins(12, 25)
		"flask":
			got.flasks += 1
		"jewel":
			got.items.append(Items.random_jewel(rng))
		"gear":
			got.items.append(Items.roll(rng, floor_now, quality, "", "", hero.cls))

## Elite loot has no skulls in it. 4x adds a sure jewel, 5x also an item that is at least Epic.
func _loot(count: int, power: int) -> Dictionary:
	var got := {"coins": 0, "items": [], "flasks": 0}
	if power >= 4:
		_add_symbol(got, "jewel")
		count -= 1
	if power >= 5:
		_add_symbol(got, "gear", "great")
		count -= 1
	_talisman(got.items, power)
	_add_symbol(got, "gear", "elite")
	for i in count - 1:
		_add_symbol(got, _treasure(), "elite")
	return got

## Bosses and the strongest Elites sometimes have something for the anvil.
func _talisman(to: Array, from: Variant) -> void:
	if rng.randi_range(1, 100) <= Rules.TALISMAN_CHANCE.get(from, 0):
		to.append(Items.talisman(rng))

## Coins and flasks are yours at once. Items fall to the ground.
func _give(got: Dictionary, x: float) -> Dictionary:
	coins += got.coins
	flasks = mini(Rules.FLASK_MAX, flasks + got.flasks)
	got.drops = got.items.map(func(i): return _lay(i, x))
	save()
	return got

func _lay(item: Dictionary, x: float) -> Dictionary:
	item.erase("x")
	item.erase("y")
	var d := {"uid": next_uid, "item": item, "x": x}
	next_uid += 1
	ground.append(d)
	return d

## Returns false when the bag has no room for it.
func pick_up(uid: int) -> bool:
	for d: Dictionary in ground:
		if d.uid == uid:
			if not Items.put(items, BAG, d.item):
				return false
			ground.erase(d)
			save()
			return true
	return false

# --- death -----------------------------------------------------------------------

## What he wears stays on him. The bag goes into the grave, and the coins that fall out of his purse. Nothing disappears.
func die(x: float, now: int, y := Rules.GROUND) -> Dictionary:
	var lost := int(ceil(coins * Rules.DEATH_COIN_LOSS))
	coins -= lost
	_rob() # a second death leaves the first grave open to anyone
	var all := items
	if all.size() > 0 or lost > 0:
		grave = {"floor": floor_now, "x": x, "y": y, "until": now + Rules.GRAVE_SECONDS, "items": all, "coins": lost}
	items = []
	flasks = Rules.FLASKS
	save()
	return {"coins": lost, "items": all.size()}

func check_grave(now: int) -> void:
	if not grave.is_empty() and now >= int(grave.until):
		_rob()

func _rob() -> void:
	robbed.append_array(grave.get("items", []))
	robbed_coins += grave_coins()
	grave = {}

func grave_coins() -> int:
	return int(grave.get("coins", 0))

## A monster of the next floor carries what was taken out of a grave.
func has_robber() -> bool:
	return not robbed.is_empty() or robbed_coins > 0

## All goes back in the bag, or on the ground when there is no room. (Graves of old saves hold worn gear too: he puts it on.)
func dig(now: int) -> Dictionary:
	check_grave(now)
	if grave.is_empty() or int(grave.floor) != floor_now:
		return {}
	var got: Array = grave.items
	var x: float = grave.x
	var drops := []
	var money := grave_coins()
	coins += money
	grave = {}
	for item: Dictionary in got:
		var slot: String = item.get("slot", "")
		item.erase("slot")
		if slot != "" and not gear.has(slot):
			gear[slot] = item
		elif not Items.put(items, BAG, item):
			drops.append(_lay(item, x))
	save()
	return {"items": got, "drops": drops, "coins": money}

# --- moving items ---------------------------------------------------------------
# A place is {"at": "bag" | one of VAULTS | "smith" | "market", "i": index} or {"at": "gear", "i": slot}.

func list_of(at: String) -> Array:
	return {"bag": items, "vault": vault, "vault2": vault2, "vault3": vault3, "smith": smith, "market": market}.get(at, [])

func grid_of(at: String) -> Vector2i:
	return VAULT if at in VAULTS else {"bag": BAG, "market": STALL}.get(at, SHELF)

func item_at(from: Dictionary) -> Dictionary:
	if from.at == "gear":
		return gear.get(from.i, {})
	var l := list_of(from.at)
	return l[from.i] if from.i >= 0 and from.i < l.size() else {}

func _own(at: String) -> bool:
	return at in ["bag", "gear"] or (at in VAULTS and floor_now == 0)

func _remove(from: Dictionary) -> void:
	if from.at == "gear":
		gear.erase(from.i)
	else:
		list_of(from.at).remove_at(from.i)

## Moves an item to a free place of a grid. Without x and y it goes to the first free one.
func move(from: Dictionary, at: String, x := -1, y := -1) -> bool:
	var item := item_at(from)
	if item.is_empty() or not _own(from.at) or not (at == "bag" or at in VAULTS) or not _own(at):
		return false
	var to := list_of(at)
	if item.type == "jewel": # onto a pile of the same kind
		var here := to.filter(func(i): return Items.same_pile(i, item) and Items.count(i) < Rules.STACK)
		if x >= 0:
			here = here.filter(func(i): return int(i.x) == x and int(i.y) == y)
		elif from.at == at:
			here = []
		if not here.is_empty():
			for pile: Dictionary in here:
				Items.pile_up(pile, item)
			if item.n == 0:
				_remove(from)
			else:
				move(from, at) # what was too much finds its own place
			save()
			return true
	var spot := Vector2i(x, y) if x >= 0 else Items.spot(to.filter(func(i): return not is_same(i, item)), grid_of(at), item)
	if spot.x < 0 or not Items.fits(to, grid_of(at), item, spot.x, spot.y):
		return false
	if from.at != at:
		_remove(from)
		to.append(item)
	item.x = spot.x
	item.y = spot.y
	save()
	return true

## Half of a pile of jewels goes to a free cell. Returns its place, or {}.
func split(from: Dictionary) -> Dictionary:
	var item := item_at(from)
	if item.is_empty() or item.type != "jewel" or Items.count(item) < 2 or not (from.at == "bag" or from.at in VAULTS) or not _own(from.at):
		return {}
	var l := list_of(from.at)
	var half := Items.jewel(item.id, Items.count(item) / 2)
	var best := Vector2i(-1, -1)
	var g := grid_of(from.at)
	for y in g.y: # the nearest free one
		for x in g.x:
			if Items.fits(l, g, half, x, y) and (best.x < 0 or Vector2i(x, y).distance_squared_to(Vector2i(int(item.x), int(item.y))) < best.distance_squared_to(Vector2i(int(item.x), int(item.y)))):
				best = Vector2i(x, y)
	if best.x < 0:
		return {}
	item.n = Items.count(item) - half.n
	half.x = best.x
	half.y = best.y
	l.append(half)
	save()
	return {"at": from.at, "i": l.size() - 1}

## Takes one jewel from a pile.
func _spend_jewel(from: Dictionary) -> void:
	var pile := item_at(from)
	pile.n = Items.count(pile) - 1
	if pile.n <= 0:
		_remove(from)

## Stores an item in this tab of the vault, or in the next one with room. Returns the tab, or "".
func store(from: Dictionary, tab := "vault") -> String:
	var first := maxi(0, VAULTS.find(tab))
	for i in VAULTS.size():
		var at: String = VAULTS[(first + i) % VAULTS.size()]
		if from.at != at and move(from, at):
			return at
	return ""

## Wears an item. What was there goes to the bag.
func equip(from: Dictionary, slot := "") -> bool:
	var item := item_at(from)
	if item.is_empty() or not _own(from.at) or item.type == "jewel":
		return false
	if slot == "":
		slot = item.type
		if slot == "weapon" and Items.unfit(item, hero) == "" and gear.has("weapon") and not gear.has("weapon2"):
			swap_weapons() # the new weapon goes to your hands, the old one to your back
	if from.at != "gear" and Items.unfit(item, hero) != "":
		return false
	if not Items.fits_slot(item, slot) or (from.at == "gear" and from.i == slot):
		return false
	var old: Dictionary = gear.get(slot, {})
	_remove(from)
	if not old.is_empty():
		if from.at == "gear": # the two weapons change places
			gear[from.i] = old
		else:
			var place := Vector2i(int(item.x), int(item.y))
			var back := list_of(from.at)
			if Items.fits(back, grid_of(from.at), old, place.x, place.y):
				old.x = place.x
				old.y = place.y
				back.append(old)
			elif not Items.put(items, BAG, old):
				list_of(from.at).insert(from.i, item) # no room: nothing happens
				return false
	item.erase("x")
	item.erase("y")
	gear[slot] = item
	save()
	return true

func swap_weapons() -> void:
	var a: Dictionary = gear.get("weapon", {})
	var b: Dictionary = gear.get("weapon2", {})
	gear.erase("weapon")
	gear.erase("weapon2")
	if not b.is_empty(): gear.weapon = b
	if not a.is_empty(): gear.weapon2 = a
	save()

func discard(from: Dictionary, x: float) -> Dictionary:
	var item := item_at(from)
	if item.is_empty() or not _own(from.at):
		return {}
	_remove(from)
	var d := _lay(item, x)
	save()
	return d

## Big things first, so the free cells are together.
func sort(at: String) -> void:
	if not (at == "bag" or at in VAULTS) or not _own(at):
		return
	var l := list_of(at)
	Items.gather(l)
	var before := l.map(func(i): return [i.x, i.y])
	var all := l.duplicate()
	all.sort_custom(func(a, b):
		var p := Items.size(a)
		var q := Items.size(b)
		if p.y != q.y: return p.y > q.y
		if p.x != q.x: return p.x > q.x
		return Items.icon(a) + str(9 - Items.rarity(a)) < Items.icon(b) + str(9 - Items.rarity(b)))
	var done := []
	for item: Dictionary in all:
		if not Items.put(done, grid_of(at), item):
			for i in l.size():
				l[i].x = before[i][0]
				l[i].y = before[i][1]
			return
	l.assign(done)
	save()

# --- shops ------------------------------------------------------------------------

func _stock() -> void:
	smith.clear()
	var mage: bool = hero.cls == "mage"
	for w in ["dagger", "axe", "spear", "sword", "greatsword"] if not mage else ["dagger", "sword"]:
		Items.put(smith, SHELF, Items.make("weapon", w))
	if mage:
		for q: Array in [["weapon", "candle", 1], ["weapon", "crosier", 13], ["weapon", "marrow", 23], ["helm", "hat", 1], ["helm", "veil", 14], ["armor", "robe", 1], ["armor", "vestment", 13], ["armor", "shroud", 24]]:
			if deepest >= q[2]: Items.put(smith, SHELF, Items.make(q[0], q[1]))
	for q: Array in [["armor", "leather"], ["armor", "iron"], ["shield", "buckler"], ["helm", "cap"], ["helm", "iron"], ["gloves", "leather"], ["gloves", "iron"], ["boots", "leather"], ["boots", "iron"], ["cloak", "red"]]:
		if mage and q[0] in ["helm", "armor"] or deepest >= 12 and (q[1] == "leather" or q[1] == "cap"): # nobody asks for that any more, and the shelf is full
			continue
		Items.put(smith, SHELF, Items.make(q[0], q[1]))
	if deepest >= 4: Items.put(smith, SHELF, Items.make("shield", "kite"))
	if deepest >= 6: Items.put(smith, SHELF, Items.make("helm", "knight"))
	if deepest >= 8 and not mage: Items.put(smith, SHELF, Items.make("armor", "tower"))
	if deepest >= 12 and not mage: Items.put(smith, SHELF, Items.make("armor", "habit"))
	if deepest >= 13 and not mage: Items.put(smith, SHELF, Items.make("weapon", "mace"))
	if deepest >= 22 and not mage: Items.put(smith, SHELF, Items.make("armor", "apron"))
	if deepest >= 23 and not mage: Items.put(smith, SHELF, Items.make("weapon", "cleaver"))
	if market_day != trips:
		market_day = trips
		market.clear()
		for i in 9:
			Items.put(market, STALL, Items.roll(rng, deepest, "market", "", "", hero.cls))
		Items.put(market, STALL, Items.jewel("bless"))
		Items.put(market, STALL, Items.random_jewel(rng))
		var extra := []
		_talisman(extra, "market")
		for one: Dictionary in extra:
			Items.put(market, STALL, one)

func cost(at: String, item: Dictionary) -> int:
	return roundi(Items.price(item) * (1.0 if at == "smith" else 1.6))

func value(at: String, item: Dictionary) -> int:
	return maxi(1, roundi(Items.price(item) * SELL[at])) if item.type != "jewel" else int(Items.info(item).sell) * Items.count(item)

func buy(at: String, i: int) -> bool:
	var item := item_at({"at": at, "i": i})
	if floor_now != 0 or not at in ["smith", "market"] or item.is_empty() or coins < cost(at, item):
		return false
	var mine := item.duplicate(true)
	if not Items.put(items, BAG, mine):
		return false
	coins -= cost(at, item)
	if at == "market":
		market.remove_at(i) # there is only one of each
	save()
	return true

func sell(at: String, from: Dictionary) -> int:
	var item := item_at(from)
	if floor_now != 0 or not SELL.has(at) or item.is_empty() or not from.at in ["bag", "gear"]:
		return 0
	_remove(from)
	coins += value(at, item)
	save()
	return value(at, item)

func mystery_cost() -> int:
	return 60 + 12 * (deepest - 1)

## A closed box at the Blackmarket. Returns the item, or {} without coins or room.
func mystery() -> Dictionary:
	if floor_now != 0 or coins < mystery_cost() or Items.spot(items, BAG, Items.make("weapon", "greatsword")).x < 0: # the biggest thing in a box
		return {}
	coins -= mystery_cost()
	var item := Items.roll(rng, deepest, "mystery", "", "", hero.cls)
	Items.put(items, BAG, item)
	save()
	return item

func buy_flask() -> bool:
	if floor_now != 0 or coins < 15 or flasks >= Rules.FLASK_MAX:
		return false
	coins -= 15
	flasks += 1
	save()
	return true

# --- jewels -------------------------------------------------------------------------

## How many of one kind are in the bag.
func jewels(id: String) -> int:
	return items.reduce(func(sum, i): return sum + (Items.count(i) if i.type == "jewel" and i.id == id else 0), 0)

func find_jewel(id: String) -> Dictionary:
	for i in items.size():
		if items[i].type == "jewel" and items[i].id == id:
			return {"at": "bag", "i": i}
	return {}

## Drops a jewel of the bag on an item that you wear or carry. This works everywhere.
## Returns {} when it is not allowed, or {win, before, plus, item}. For the jewels that change bonuses: {win, item, moved}.
func use_jewel(jewel: Dictionary, to: Dictionary) -> Dictionary:
	var stone := item_at(jewel) if jewel.get("at", "") == "bag" else {}
	var item := item_at(to) if to.get("at", "") in ["bag", "gear"] else {}
	if stone.is_empty() or stone.type != "jewel" or item.is_empty() or Items.jewel_block(stone.id, item) != "":
		return {}
	var id: String = stone.id
	_spend_jewel(jewel)
	if id == "creation":
		var old: Dictionary = item.mods
		for i in 8: # never the same again
			Items.roll_mods(rng, item)
			if item.mods != old:
				break
		save()
		return {"win": true, "item": item, "moved": {}, "old": old}
	if id == "harmony":
		var moved := Items.harmonize(rng, item)
		save()
		return {"win": moved.values().reduce(func(a, b): return a + b, 0) >= 0, "item": item, "moved": moved}
	var before := int(item.get("plus", 0))
	var win := rng.randi_range(1, 100) <= Items.chance(item)
	item.plus = before + 1 if win else Items.after_fail(item)
	save()
	return {"win": win, "before": before, "plus": item.plus, "item": item}

## Why the blacksmith cannot work on this item now. "" when he can.
func forge_block(item: Dictionary) -> String:
	if Items.next_step(item) != "forge":
		return "The anvil is for items from +9 to +14."
	var need: Dictionary = Rules.FORGE[int(item.plus) + 1]
	for id: String in Rules.FORGE_JEWELS:
		if jewels(id) < need[id]:
			return "You need more jewels: %s." % Items.KINDS.jewel[id].name
	return "" if coins >= need.coins else "You need %d coins." % need.coins

## The blacksmith tries +10 to +15. When it fails the item is gone, and the jewels and coins always are.
## with: the talismans that lie beside it, "charm" and "nail". They are used up, too.
func forge(from: Dictionary, with := []) -> Dictionary:
	var item := item_at(from) if from.get("at", "") in ["bag", "gear"] else {}
	if floor_now != 0 or item.is_empty() or forge_block(item) != "":
		return {}
	var before := int(item.plus)
	var need: Dictionary = Rules.FORGE[before + 1]
	with = Rules.TALISMAN.keys().filter(func(id): return id in with and jewels(id) > 0)
	var win := rng.randi_range(1, 100) <= Items.chance(item, "charm" in with)
	var held := not win and "nail" in with
	if win:
		item.plus = before + 1
	elif held:
		item.plus = maxi(Rules.SOUL_MAX, before - 1)
	else:
		_remove(from)
	for id: String in with:
		_spend_jewel(find_jewel(id))
	coins -= need.coins
	for id: String in Rules.FORGE_JEWELS:
		for i in need[id]:
			_spend_jewel(find_jewel(id))
	save()
	return {"win": win, "held": held, "before": before, "plus": int(item.plus) if win or held else 0, "item": item}

# --- characters ---------------------------------------------------------------------
# One account has up to HEROES characters. Each has his own level, coins, bag, gear and grave. All share the vault.

## The current character goes back into the list.
func _pack() -> Dictionary:
	return {"hero": hero, "coins": coins, "flasks": flasks, "gear": gear, "items": items, "grave": grave, "robbed": robbed, "robbed_coins": robbed_coins,
		"market": market, "market_day": market_day, "trips": trips, "deepest": deepest, "bosses": bosses}

func _unpack(d: Dictionary) -> void:
	hero = d.get("hero", Hero.fresh())
	for k: String in hero:
		if k != "name" and k != "cls":
			hero[k] = int(hero[k])
	coins = int(d.get("coins", 0))
	flasks = int(d.get("flasks", Rules.FLASKS))
	gear = d.get("gear", {})
	items = d.get("items", [])
	grave = d.get("grave", {})
	robbed = d.get("robbed", [])
	robbed_coins = int(d.get("robbed_coins", 0))
	market = d.get("market", [])
	market_day = int(d.get("market_day", -1))
	trips = int(d.get("trips", 0))
	bosses = d.get("bosses", []).map(func(b): return int(b))
	deepest = clampi(int(d.get("deepest", 1)), 1, Levels.LAST)
	if bosses.has(deepest) and deepest < Levels.LAST: # a gate that was built after he opened it
		deepest += 1
	for l: Array in [items, market, robbed, grave.get("items", []), gear.values()]:
		for item: Dictionary in l:
			Items.renew(item)
	Items.gather(items)
	ground.clear()
	smith.clear()
	floor_now = 0
	chest = "locked"

## Plays with this character of the list.
func choose(i: int) -> bool:
	if i < 0 or i >= heroes.size():
		return false
	if who >= 0:
		heroes[who] = _pack()
	who = i
	_unpack(heroes[i])
	save()
	return true

## Returns "" when he was made, or why not.
func create(cls: String, name: String) -> String:
	name = name.strip_edges()
	if heroes.size() >= HEROES:
		return "You have %d characters already." % HEROES
	if not Hero.CALLINGS.has(cls) or name.length() < 2 or name.length() > NAME_MAX:
		return "A name has 2 to %d letters." % NAME_MAX
	if heroes.any(func(h): return h.hero.name.to_lower() == name.to_lower()):
		return "You have somebody with this name."
	heroes.append({"hero": Hero.fresh(cls, name), "gear": Items.start_gear(cls)})
	choose(heroes.size() - 1)
	return ""

## He is gone with all he wears and carries, and so is his grave. The vault stays.
func remove(i: int) -> bool:
	if i < 0 or i >= heroes.size():
		return false
	if who >= 0:
		heroes[who] = _pack()
	heroes.remove_at(i)
	who = -1
	if heroes.is_empty():
		_unpack({"gear": Items.start_gear()})
		save()
	else:
		choose(mini(i, heroes.size() - 1))
	return true

func spend_point(stat: String, n := 1) -> int:
	n = mini(n, hero.points)
	if not stat in Hero.STATS or n <= 0:
		return 0
	hero.points -= n
	hero[stat] += n
	save()
	return n

func reset_cost() -> int:
	return 20 + 5 * hero.level

## All points come back. What he is too weak to wear now goes to the bag, or to the vault.
func reset_points() -> bool:
	if floor_now != 0 or coins < reset_cost():
		return false
	var free := 0
	for k: String in Hero.STATS:
		free += int(Hero.above(hero, k))
	if free == 0:
		return false
	coins -= reset_cost()
	hero.points += free
	for k: String in Hero.STATS:
		hero[k] = Hero.CALLINGS[hero.cls][k]
	for slot: String in gear.keys():
		if Items.unfit(gear[slot], hero) != "":
			var from := {"at": "gear", "i": slot}
			if not move(from, "bag"):
				store(from) # without any room at all he keeps it on
	save()
	return true

# --- saving -----------------------------------------------------------------------

func save() -> void:
	if path == "" or who < 0 and not started:
		return
	if who >= 0:
		heroes[who] = _pack()
	var text := JSON.stringify({"version": 3, "who": who, "heroes": heroes, "vault": vault, "vault2": vault2, "vault3": vault3}, "", false) # unsorted: the order of the bonuses makes the name
	var f := FileAccess.open(path + ".new", FileAccess.WRITE)
	if f and f.store_string(text):
		f.close()
		DirAccess.rename_absolute(path + ".new", path) # the old file is only replaced by a whole one
		started = true

func load_save() -> void:
	if not FileAccess.file_exists(path):
		return
	var text := FileAccess.get_file_as_string(path)
	var d = JSON.parse_string(text)
	if not d is Dictionary:
		_keep(text, "_broken") # never write over something that we cannot read
		return
	started = true
	vault = d.get("vault", [])
	vault2 = d.get("vault2", [])
	vault3 = d.get("vault3", [])
	if int(d.get("version", 1)) >= 3:
		heroes = d.get("heroes", [])
		who = clampi(int(d.get("who", 0)), -1, heroes.size() - 1)
		if who < 0 and not heroes.is_empty():
			who = 0
		if who >= 0:
			_unpack(heroes[who])
	else: # from before there were levels: he learned something on every floor he climbed
		_keep(text, "_old" if not d.has("version") else "_v2")
		if not d.has("version"):
			_old_save(d)
		d.hero = Hero.fresh("knight", "Gravedigger")
		if not d.has("version"):
			d.gear = gear
			d.items = items
			d.coins = coins
		_unpack(d)
		hero.level = mini(Hero.TOP, 1 + 4 * (deepest - 1))
		hero.points = (hero.level - 1) * Hero.POINTS
		heroes = [_pack()]
		who = 0
	for l: Array in [vault, vault2, vault3]:
		for item: Dictionary in l:
			Items.renew(item)
		Items.gather(l)

func _keep(text: String, end: String) -> void:
	if path == "" or FileAccess.file_exists(path.get_basename() + end + ".json"):
		return
	var f := FileAccess.open(path.get_basename() + end + ".json", FileAccess.WRITE)
	if f:
		f.store_string(text)

## Saves from before items had a place in a grid.
func _old_save(d: Dictionary) -> void:
	coins = int(d.get("coins", 0))
	var held := int(d.get("equipped", -1))
	var old: Array = d.get("items", [])
	items = []
	vault = []
	for item: Dictionary in d.get("vault", []) + old:
		Items.renew(item)
	for item: Dictionary in d.get("vault", []):
		if not Items.put(vault, VAULT, item): coins += Items.price(item)
	for i in old.size():
		if i == held and old[i].type == "weapon":
			gear.weapon = old[i]
		elif not Items.put(items, BAG, old[i]) and not Items.put(vault, VAULT, old[i]):
			coins += Items.price(old[i])
