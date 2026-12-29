class_name Breeding
## Bounded inheritance: foals regress toward the breed average, so stats cannot be stacked without limit.
static func why_not(sire: Horse, dam: Horse, own_sire := true) -> String:
	if not Ranch.has("breeding"): return "Build a Breeding Barn first."
	if dam == null or sire == null: return "Choose both parents."
	if dam.sex != "mare" or sire.sex != "stallion": return "Pair a mare with a stallion."
	for h in [dam, sire] if own_sire else [dam]:
		if not h.is_adult(Game.day): return "%s is too young." % h.name
		if not h.injury.is_empty(): return "%s is recovering." % h.name
		if h.cond.health < 50: return "%s needs better health." % h.name
		if h.breed_ready > Game.day: return "%s needs %d more days." % [h.name, h.breed_ready - Game.day]
	if not dam.pregnant.is_empty(): return "%s is already in foal." % dam.name
	if dam.age(Game.day) > 16: return "%s is too old to carry a foal." % dam.name
	if related(sire, dam): return "Closely related. Choose an outside line."
	if Game.horses.size() + expecting() >= Ranch.capacity(): return "Keep a stall free for the foal."
	if not Game.can_pay(cost(own_sire)): return "Costs %s." % Db.money(cost(own_sire))
	return ""
static func cost(own_sire: bool) -> int: return int(Db.econ.breed_cost) + (0 if own_sire else int(Db.econ.stud_fee))
static func expecting() -> int:
	var n := 0
	for h: Horse in Game.horses: n += int(not h.pregnant.is_empty())
	return n
static func ancestors(id: int, depth := 2) -> Array:
	var o := [id]; var e: Dictionary = Game.registry.get(str(id), {})
	if depth > 0: for k in ["sire", "dam"]: if int(e.get(k, 0)) > 0: o.append_array(ancestors(int(e[k]), depth - 1))
	return o
static func related(a: Horse, b: Horse) -> bool:
	if a.id == 0 or b.id == 0: return false
	var x := ancestors(a.id); for i in ancestors(b.id): if i in x: return true
	return false
static func breed(sire: Horse, dam: Horse, own_sire := true) -> String:
	var e := why_not(sire, dam, own_sire)
	if e != "": return e
	if sire.id == 0: sire.id = Game.new_id()
	Game.register(sire); Game.pay(-cost(own_sire), "breeding", "%s x %s" % [dam.name, sire.name]); dam.pregnant = {"due": Game.day + int(Db.econ.gestation_days), "sire": sire.to_dict()}; Races.withdraw_all(dam.id)
	dam.breed_ready = Game.day + int(Db.econ.gestation_days) + int(Db.econ.breed_cooldown); if own_sire: sire.breed_ready = Game.day + 3
	return ""
static func make_foal(sire: Horse, dam: Horse, r: RandomNumberGenerator, day: int) -> Horse:
	var f := Horse.new(); f.breed = dam.breed if r.randf() < .5 else sire.breed; f.sex = "mare" if r.randf() < .5 else "stallion"; f.birth = day; f.hoof_day = day; f.genes = Genetics.cross(sire.genes, dam.genes, r)
	f.sire = sire.id; f.dam = dam.id; f.generation = maxi(sire.generation, dam.generation) + 1; f.name = Db.names.foal[r.randi() % Db.names.foal.size()] + " " + Db.names.second[r.randi() % Db.names.second.size()]
	for k in Db.ATTRS:
		var mid := lerpf(sire.potential[k], dam.potential[k], r.randf_range(.25, .75)); var mean: float = 52.0 + Db.breeds[f.breed].bias[k]
		f.potential[k] = clampf(mean + (mid - mean) * .88 + r.randfn(2.0, 6.5), 12, 98); f.attrs[k] = f.potential[k] * r.randf_range(.26, .36)
	f.cond = {"health": 100.0, "energy": 90.0, "fed": 85.0, "clean": 80.0, "mood": 85.0}; f.equip = f.equip.duplicate(); f.set_temper(); return f
static func morning() -> void:
	for h: Horse in Game.horses.duplicate():
		if h.pregnant.is_empty() or int(h.pregnant.due) > Game.day: continue
		var f := make_foal(Horse.from_dict(h.pregnant.sire), h, Game.rng, Game.day); h.pregnant = {}; Game.own(f); f.insight = .1; Game.stats.foals += 1
		Game.note("%s has a foal: %s!" % [h.name, f.name], "breeding", "horse:%d" % f.id, true); Game.event.emit("foal", {"id": f.id, "dam": h.id})
static func refresh_studs() -> void:
	if not Game.studs.is_empty() and Game.day % 7 != 0: return
	Game.studs.clear()
	for i in 4: var h := Horse.generate(Game.rng, clampf(42 + Game.rep * .035 + Game.rng.randfn(0, 4), 40, 74), "", Game.rng.randf_range(4, 9), Game.day); h.sex = "stallion"; h.owner = "stud"; h.revealed = true; Game.studs.append(h.to_dict())
