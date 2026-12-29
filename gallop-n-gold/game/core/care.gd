class_name Care
## Feeding, grooming, rest, training, injury. Game abstraction only, not husbandry advice.
static func G() -> Node: return Game
static func hourly() -> void:
	for h: Horse in Game.horses:
		var c := h.cond; var out := h.turnout
		c.fed = maxf(0, c.fed - (1.5 if Game.time > 6 and Game.time < 21 else .8)); c.clean = maxf(0, c.clean - (.8 if out else .5))
		c.energy = minf(100, c.energy + (1.5 + h.attrs.recovery * .014) * (1.2 if out else 1.0) * (.5 if c.fed < 25 else 1.0))
		var want: float = 38.0 + c.fed * .22 + c.clean * .14 + (14.0 if out else 0.0) + minf(12, Ranch.mood()); c.mood = move_toward(c.mood, clampf(want, 0, 100), .7)
		if c.fed < 15: c.health = maxf(20, c.health - .5)

static func morning() -> void:
	var heal := 3.0 + (4.0 if Ranch.has("vet") else 0.0) + (3.0 if _staff("vet") > 0 else 0.0)
	var hands := _staff("hand"); var farrier := _staff("farrier")
	if _staff("manager") > 0: _restock()
	for h: Horse in Game.horses:
		if h.cond.fed > 25: h.cond.health = minf(100, h.cond.health + heal)
		if not h.injury.is_empty():
			h.injury.days = int(h.injury.days) - (2 if Ranch.has("vet") else 1)
			if h.injury.days <= 0: h.injury = {}; Game.note("%s is sound again." % h.name, "medkit", "horse:%d" % h.id)
		if hands > 0:
			hands -= 1
			if h.cond.fed < 60: feed(h, "oats" if int(Game.items.get("oats", 0)) > 3 else "hay", true)
			if h.cond.clean < 60: groom(h, true)
		var over := Game.day - h.hoof_day - int(Db.econ.hoof_days)
		if over >= -2 and farrier > 0: farrier -= 1; hoof(h, true)
		elif over == 0: Game.note("%s is due a hoof trim." % h.name, "horseshoe", "horse:%d" % h.id, false, "hoof%d" % h.id)
		elif over > 0: h.cond.health = maxf(30, h.cond.health - 1.5)
		if h.cond.fed < 30: Game.note("%s is hungry." % h.name, "hay", "horse:%d" % h.id, true, "fed%d" % h.id)
		var y := h.age(Game.day)
		if not h.retired and y >= Db.econ.retire_age: retire(h, true)
		if h.age_days(Game.day) == int(Db.econ.adult_days): Game.note("%s has grown up and can start racing." % h.name, "horse", "horse:%d" % h.id, true)
		if h.stage(Game.day) in ["Foal", "Yearling"]:   # youngsters close part of the gap to their potential as they grow
			for k in Db.ATTRS: h.attrs[k] = minf(h.potential[k], h.attrs[k] + (h.potential[k] - h.attrs[k]) * .011)
			h.insight = minf(1, h.insight + .008)

static func _staff(role: String) -> int:
	var n := 0
	for s in Game.staff: if s.role == role: n += int(s.capacity)
	return n
static func _restock() -> void:
	for p in [["hay", 8], ["oats", 6], ["groom", 5]]:
		var need: int = p[1] + Game.horses.size() * 2 - int(Game.items.get(p[0], 0))
		if need > 0: Market.buy_item(p[0], need, true)

static func use(id: String) -> bool:
	if int(Game.items.get(id, 0)) <= 0: return false
	Game.items[id] = int(Game.items[id]) - 1; return true
static func feed(h: Horse, id: String, auto := false) -> String:
	if h.cond.fed > 92 and Db.item[id].cat == "feed": return "%s is full." % h.name
	if not use(id):
		if auto: Game.note("The feed store is empty.", "hay", "market:supplies", true, "nofeed")
		return "You are out of %s." % Db.item[id].name.to_lower()
	var i: Dictionary = Db.item[id]; h.cond.fed = minf(100, h.cond.fed + i.get("food", 0)); h.cond.mood = minf(100, h.cond.mood + i.get("mood", 0)); h.cond.energy = minf(100, h.cond.energy + i.get("energy", 0))
	Game.clear_key("fed%d" % h.id); Game.clear_key("nofeed"); if not auto: Game.changed.emit()
	return ""
static func groom(h: Horse, auto := false) -> String:
	if h.cond.clean > 94: return "%s is already gleaming." % h.name
	if not use("groom"): return "You are out of grooming supplies."
	h.cond.clean = minf(100, h.cond.clean + 55); h.cond.mood = minf(100, h.cond.mood + 6); h.insight = minf(1, h.insight + .01); if not auto: Game.changed.emit()
	return ""
static func vet(h: Horse) -> String:
	if not h.injury.is_empty(): return _vet_injury(h)
	if h.cond.health > 95: return "%s is in good health." % h.name
	if not Game.can_pay(int(Db.econ.vet_cost)): return "The vet costs %s." % Db.money(Db.econ.vet_cost)
	Game.pay(-int(Db.econ.vet_cost), "care", "Vet visit, " + h.name); h.cond.health = minf(100, h.cond.health + 40); return ""
static func _vet_injury(h: Horse) -> String:
	if h.injury.get("treated", false): return "Already treated. Rest will do the remainder."
	if not Game.can_pay(int(Db.econ.vet_cost)): return "The vet costs %s." % Db.money(Db.econ.vet_cost)
	Game.pay(-int(Db.econ.vet_cost), "care", "Vet visit, " + h.name); h.injury.treated = true; h.injury.days = maxi(1, int(h.injury.days) / 2); return ""
static func hoof(h: Horse, auto := false) -> String:
	if Game.day - h.hoof_day < 5: return "The farrier was here recently."
	var c := int(Db.econ.farrier_cost) / (2 if auto else 1)
	if not Game.can_pay(c): return "The farrier costs %s." % Db.money(c)
	Game.pay(-c, "care", "Farrier, " + h.name); h.hoof_day = Game.day; Game.clear_key("hoof%d" % h.id); return ""

static func train_block(h: Horse) -> String:   ## "" when the horse can train right now
	if h.stage(Game.day) == "Foal": return "Foals grow and play. Training starts later."
	if not h.injury.is_empty(): return "%s is recovering." % h.name
	if h.retired: return "%s is retired." % h.name
	if h.trained_day == Game.day: return "Already trained today."
	if not h.pregnant.is_empty(): return "In foal. Light turnout only."
	return ""
## One session a day. Gains shrink toward the horse's cap; tired horses gain nothing and risk a strain.
static func train(h: Horse, attr: String, trainer := false) -> Dictionary:
	var e := train_block(h)
	if e != "": return {"err": e}
	h.trained_day = Game.day; var over: bool = h.cond.energy < 40.0; var gain := 0.0
	if not over:
		var gap: float = h.potential[attr] - h.attrs[attr]
		gain = gap * Db.econ.train_gain * (1.0 + Ranch.train_bonus() + (.2 if trainer else 0.0)) * lerpf(.6, 1.15, h.readiness()) * Game.rng.randf_range(.8, 1.2); h.attrs[attr] = minf(h.potential[attr], h.attrs[attr] + gain)
	h.cond.energy = maxf(0, h.cond.energy - 30); h.cond.fed = maxf(0, h.cond.fed - 8); h.cond.clean = maxf(0, h.cond.clean - 14); h.insight = minf(1, h.insight + .05)
	var hurt := false
	if over: h.cond.mood = maxf(0, h.cond.mood - 14); h.cond.health = maxf(20, h.cond.health - 6); hurt = maybe_injure(h, .22)
	h.set_temper(); Game.register(h); Game.changed.emit()
	return {"gain": gain, "over": over, "hurt": hurt, "capped": h.potential[attr] - h.attrs[attr] < .5}
static func maybe_injure(h: Horse, chance: float) -> bool:
	if Game.rng.randf() >= chance: return false
	var kinds := [["Sore muscles", 2, 4], ["A minor strain", 4, 7], ["A bruised hoof", 3, 5]]; var k: Array = kinds[Game.rng.randi() % kinds.size()]
	h.injury = {"name": k[0], "days": Game.rng.randi_range(k[1], k[2])}; Game.note("%s: %s. Rest for %d days." % [h.name, k[0].to_lower(), h.injury.days], "medkit", "horse:%d" % h.id, true); return true
static func run_plans() -> void:   ## only trainers run the daily plan automatically
	var cap := _staff("trainer")
	for h: Horse in Game.horses:
		if cap <= 0: return
		if h.plan == "rest" or h.cond.energy < 48 or not h.injury.is_empty() or h.retired or h.stage(Game.day) == "Foal" or not h.pregnant.is_empty(): continue
		if Races.entry_on(h.id, Game.day) or Races.entry_on(h.id, Game.day + 1): continue
		cap -= 1; train(h, h.plan, true)
static func retire(h: Horse, auto := false) -> void:
	h.retired = true; h.plan = "rest"; Races.withdraw_all(h.id); Game.register(h)
	Game.note("%s retires from racing to a quiet life%s." % [h.name, " after a long career" if auto else ""], "star", "horse:%d" % h.id, true)
static func turnout(h: Horse, on: bool) -> String:
	if on:
		var used := 0
		for o: Horse in Game.horses: used += int(o.turnout)
		if used >= Ranch.turnout_capacity(): return "The paddock is full. Build another."
	h.turnout = on; Game.changed.emit(); return ""
