extends SceneTree
## Makes a character for testing, with the best things its floor can give. Use tools/hero.sh, it guards the save.
##   godot --headless --path . -s tools/make_hero.gd -- FILE list
##   godot --headless --path . -s tools/make_hero.gd -- FILE new name=Reaper cls=knight floor=60 plus=15 weapon=scythe

const Service := preload("res://service/local_service.gd")
const Items := preload("res://sim/items.gd")
const Hero := preload("res://sim/hero.gd")
const Levels := preload("res://sim/level_data.gd")
const Rules := preload("res://sim/rules.gd")
const LEGENDARY := 4
const PER_FLOOR := 4 # levels: a hero who climbs is about this strong
const LIKES := { # the bonuses, best first
	"weapon": ["dmg", "crit", "force", "life"], "helm": ["hp", "armor", "crit", "regen"], "armor": ["hp", "armor", "stamina", "life"],
	"gloves": ["dmg", "crit", "force", "armor"], "boots": ["stamina", "armor", "regen", "coins"], "cloak": ["hp", "stamina", "crit", "regen"],
	"shield": ["hp", "stamina", "armor", "regen"], "ring": ["dmg", "hp", "crit", "stamina"]}

var s = Service.new()
var opt := {"name": "Reaper", "cls": "knight", "floor": str(Levels.LAST), "level": "", "plus": str(Rules.PLUS_MAX), "weapon": "", "weapon2": "", "coins": "200000", "jewels": str(Rules.STACK), "drop": ""}
var top := 1

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	s.path = args[0]
	s.load_save()
	for a in args.slice(2):
		var k := a.get_slice("=", 0)
		if not opt.has(k) or not "=" in a:
			return _stop("I do not know '%s'. Options: %s" % [a, ", ".join(opt.keys())])
		opt[k] = a.substr(k.length() + 1)
	match args[1]:
		"list": _list(); quit()
		"new", "refill": _make(args[1] == "refill")
		_: _stop("Say list, new or refill.")

func _stop(why: String) -> void:
	print("FAILED: ", why)
	quit(1)

func _list() -> void:
	for i in s.heroes.size():
		var h: Dictionary = s.heroes[i]
		print("%s %s: %s, level %d, floor %d, %d coins, wears %d, carries %d%s" % [">" if i == s.who else " ", h.hero.name, h.hero.cls, h.hero.level, h.get("deepest", 1), h.get("coins", 0), h.get("gear", {}).size(), h.get("items", []).size(), "" if h.get("grave", {}).is_empty() else ", grave on floor %d" % h.grave.floor])
	print("%d of %d places used" % [s.heroes.size(), Service.HEROES])

func _others(but: int) -> String:
	var list := []
	for i in s.heroes.size():
		if i != but:
			var one: Dictionary = s.heroes[i].duplicate()
			one.erase("deepest") # new floors open by themselves for who has beaten the last one
			list.append(one)
	return JSON.stringify(JSON.parse_string(JSON.stringify([list, s.vault, s.vault2, s.vault3])))

## A refill gives new things. The old ones go to the vault. Returns what has no room there.
func _stash() -> Array:
	var old: Array = s.items.duplicate(true)
	old.append_array(s.gear.values().duplicate(true))
	old.sort_custom(func(a, b): return Items.size(a).x * Items.size(a).y > Items.size(b).x * Items.size(b).y) # big things first: more fits
	var had: int = s.vault.size() + s.vault2.size() + s.vault3.size()
	var left := old.filter(func(it): return not Service.VAULTS.any(func(tab): return Items.put(s.get(tab), Service.VAULT, it)))
	print("  %d old things go to the vault (%d things there before, %d now)%s" % [old.size() - left.size(), had, s.vault.size() + s.vault2.size() + s.vault3.size(), "" if left.is_empty() else ", to the bag: " + ", ".join(left.map(func(i): return Items.title(i)))])
	return left

func _make(refill: bool) -> void:
	top = int(opt.floor)
	if top < 1 or top > Levels.LAST: return _stop("There are floors 1 to %d." % Levels.LAST)
	if int(opt.plus) < 0 or int(opt.plus) > Rules.PLUS_MAX: return _stop("plus goes from 0 to %d." % Rules.PLUS_MAX)
	for k: String in ["weapon", "weapon2"]:
		if opt[k] != "" and not Items.WEAPON_FLOOR.has(opt[k]): return _stop("Weapons: %s" % ", ".join(Items.WEAPON_FLOOR.keys()))
	var at := -1
	var left := []
	for i in s.heroes.size():
		if s.heroes[i].hero.name.to_lower() == opt.name.to_lower(): at = i
	if refill and at < 0: return _stop("There is no %s." % opt.name)
	var before := _others(at if refill else -1)
	if refill:
		s.choose(at)
		opt.cls = s.hero.cls
		opt.name = s.hero.name
		opt.coins = str(maxi(int(opt.coins), s.coins)) # nobody gets poorer
		if opt.drop == "": left = _stash()
		before = _others(at)
	else:
		var why: String = s.create(opt.cls, opt.name)
		if why != "": return _stop(why)
		at = s.who
	s.hero = Hero.grown(opt.cls, int(opt.level) if opt.level != "" else top * PER_FLOOR)
	s.hero.name = opt.name.strip_edges()
	s.coins = int(opt.coins)
	s.flasks = Rules.FLASK_MAX
	s.deepest = top
	s.bosses = range(10, top, 10)
	s.gear = _wear()
	s.items = _carry()
	var lost := left.filter(func(it): return not Items.put(s.items, Service.BAG, it))
	if not lost.is_empty(): return _stop("No room in the vault or the bag for: %s. Make room, or say drop=1 to throw the old things away." % ", ".join(lost.map(func(i): return Items.title(i))))
	s.save()
	# read it again, like the game will do
	s = Service.new()
	s.path = OS.get_cmdline_user_args()[0]
	s.load_save()
	if _others(at) != before: return _stop("Another character or the vault has changed.")
	for it: Dictionary in s.gear.values():
		var no := Items.unfit(it, s.hero)
		if no != "": return _stop("%s: %s" % [Items.title(it), no])
	_list()
	for slot: String in s.gear: print("  %s: %s %s" % [slot, Items.title(s.gear[slot]), s.gear[slot].mods])
	print("  bag: ", ", ".join(s.items.map(func(i): return Items.title(i) + (" x%d" % Items.count(i) if i.type == "jewel" else ""))))
	var st: Dictionary = s.stats()
	print("  health %d, stamina %d, armor %d, damage %d, mana %d, weight %d%% of what he can carry%s" % [st.hp, st.stamina, st.armor, Rules.damage_of(s.weapon()) * (1.0 + st.dmg / 100.0), st.mana, st.load * 100, ": HEAVY, slow rolls" if st.load > Items.HEAVY else ""])
	quit()

func _item(type: String, id: String, rarity := LEGENDARY, plus := int(opt.plus)) -> Dictionary:
	var it := Items.make(type, id, 0 if type == "ring" else plus)
	it.level = top
	it.rarity = rarity
	if type != "ring": it.luck = true
	it.mods = {}
	for m: String in LIKES[type].slice(0, Items.MOD_COUNT[rarity]):
		if opt.cls == "mage" and m in ["force", "regen"] and type in Items.MODS.mana.on: m = "mana"
		it.mods[m] = Items.MODS[m].step * (Items.tier_top(top) if rarity == LEGENDARY else maxi(1, Items.tier_top(top) - 3))
	return it

## The kinds of this slot that he can wear, best first.
func _best(type: String) -> Array:
	var from: Dictionary = Items.WEAPON_FLOOR if type == "weapon" else Items.KINDS[type]
	var good := {}
	for id: String in from:
		var first: int = from[id] if type == "weapon" else from[id].floor
		var info: Dictionary = Rules.WEAPONS[id] if type == "weapon" else from[id]
		if first > top or Items.unfit(Items.make(type, id), s.hero) != "": continue
		if type == "weapon" and info.get("magic", false) != (opt.cls == "mage"): continue
		good[id] = float(first) if type in ["weapon", "ring", "shield"] else float(info.armor)
		if opt.cls == "mage" and info.get("cls", "") == "mage": good[id] = first * 100.0 # what was made for her
	var ids := good.keys()
	ids.sort_custom(func(a, b): return good[a] > good[b])
	return ids

func _wear() -> Dictionary:
	var gear := {}
	for type: String in LIKES:
		var ids := _best(type)
		if not ids.is_empty(): gear[type] = _item(type, ids[0])
	var arms := _best("weapon")
	for i in 2:
		var slot: String = ["weapon", "weapon2"][i]
		var id: String = opt[slot] if opt[slot] != "" else ""
		if id == "":
			var left := arms.filter(func(a): return a != gear.get("weapon", {}).get("id", "") or i == 0)
			id = left[0] if not left.is_empty() else ""
		if id != "": gear[slot] = _item("weapon", id)
	for type: String in ["armor", "shield", "boots", "gloves", "helm"]: # nobody can test a fight with slow rolls
		for id: String in _best(type):
			if Items.stats(gear, s.hero).load <= Items.HEAVY: return gear
			var it := _item(type, id)
			if Items.weight(it) < Items.weight(gear[type]): gear[type] = it
	return gear

## The unique pieces of the last ten floors, one plain armor to try jewels on, and jewels.
func _carry() -> Array:
	var bag := []
	for id: String in Rules.JEWEL:
		if int(opt.jewels) > 0: _put(bag, Items.jewel(id, mini(int(opt.jewels), Rules.STACK)))
	_put(bag, _item("armor", s.gear.armor.id, 2, 0))
	for key: String in Items.UNIQUES:
		var from: int = Items.UNIQUES[key].get("level", 1)
		var it := Items.unique(key)
		it.plus = int(opt.plus) if it.type != "ring" else 0
		if from > top - 10 and from <= top and Items.unfit(it, s.hero) == "" and (it.type != "weapon" or Rules.WEAPONS[it.id].get("magic", false) == (opt.cls == "mage")):
			_put(bag, it)
	return bag

func _put(bag: Array, it: Dictionary) -> void:
	if not Items.put(bag, Service.BAG, it): print("  no room in the bag: ", Items.title(it))
