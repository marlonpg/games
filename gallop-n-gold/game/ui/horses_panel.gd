extends GamePanel
var sel: Horse
func _init() -> void: title = "Horses"; ic = "horse"; tabs = ["Overview", "Training", "Tack", "Record", "Pedigree"]
func build() -> void:
	if sel == null or sel not in Game.horses: sel = Game.horse(int(arg)) if arg != "" else null
	if sel == null and not Game.horses.is_empty(): sel = Game.horses[0]
	if sel == null: body.add_child(UI.label("Your stable is empty. Visit the market to find your first horse.", 28)); return
	var list := UI.col([], 8)
	for h: Horse in Game.horses:
		var st := UI.row([], 4); if not h.injury.is_empty(): st.add_child(UI.icon("bandage", 26, "Injured"))
		if h.turnout: st.add_child(UI.icon("hay", 26, "In the paddock"))
		if not h.pregnant.is_empty(): st.add_child(UI.icon("breeding", 26, "In foal"))
		for r in Game.races: if int(r.entry) == h.id and not r.done: st.add_child(UI.icon("race", 26, "Entered to race")); break
		list.add_child(UI.click_card(UI.row([Portrait.make(h, Vector2(76, 76), true), UI.grow(UI.col([UI.label(h.name, 24, UI.CREAM, true), UI.row([UI.label("%s, %s" % [h.stage(Game.day), h.age_text(Game.day)], 20, UI.DIM), UI.gap(), st], 4), UI.bar(h.readiness() * 100, 100, UI.heat(h.readiness() * 100), 100, 12)], 2))], 12), func(): sel = h; arg = str(h.id); refresh(), h == sel))
	var s := UI.scroll(list); s.custom_minimum_size.x = 400; s.size_flags_horizontal = SIZE_FILL
	var side := UI.col([UI.label("%d of %d stalls used" % [Game.horses.size(), Ranch.capacity()], 22, UI.DIM), s], 8); var right := UI.col([], 12); UI.grow(right, true); var row := UI.row([side, right], 22); UI.grow(row, true); body.add_child(row)
	match tab:
		"Overview": _overview(right)
		"Training": _training(right)
		"Tack": _tack(right)
		"Record": _record(right)
		"Pedigree": _pedigree(right)
func _head(kids := []) -> Control:
	var h := sel; return UI.row([UI.label(h.name, 40, UI.CREAM, true), tag("%s %s" % [h.coat_text(Game.day), Db.breeds[h.breed].name], UI.BLUE), tag(h.sex.capitalize() if h.stage(Game.day) != "Foal" else ("Filly" if h.sex == "mare" else "Colt"), UI.DIM), UI.gap()] + kids, 12)
func _overview(v: Container) -> void:
	var h := sel; v.add_child(_head([UI.button("Rename", _rename, "btn", 22)])); var bars := UI.col([], 8); var names := {"health": "Health", "energy": "Energy", "fed": "Fed", "clean": "Coat care", "mood": "Mood"}
	for k in names: var l := UI.label(names[k], 24); l.custom_minimum_size.x = 120; var n := UI.label("%d" % roundi(h.cond[k]), 24, UI.CREAM, true); n.custom_minimum_size.x = 48; n.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; var b := UI.bar(h.cond[k], 100, UI.heat(h.cond[k]), 260, 24); b.size_flags_vertical = SIZE_SHRINK_CENTER; bars.add_child(UI.row([l, UI.grow(b), n], 10))
	var due := maxi(0, int(Db.econ.hoof_days) - (Game.day - h.hoof_day)); var info := UI.col([UI.label(h.condition_note(), 24, UI.GOLD, false, true), bars, stat("Ready to run", "%d%%" % roundi(h.readiness() * 100), UI.heat(h.readiness() * 100)), stat("Age", h.age_text(Game.day)), stat("Temperament", h.temperament), stat("Hoof trim", "due now" if due == 0 else "in %d days" % due, UI.BAD if due == 0 else UI.CREAM), stat("Estimated value", Db.money(Market.value(h)), UI.GOLD)], 8); info.custom_minimum_size.x = 540
	if not h.pregnant.is_empty(): info.add_child(stat("Foal due", "in %d days" % (int(h.pregnant.due) - Game.day), UI.GOOD))
	v.add_child(UI.row([UI.grow(Portrait.make(h, Vector2(560, 430))), info], 20)); var g := UI.row([], 8)
	for i in ["hay", "oats", "apple", "carrot"]: var b := UI.button("%s (%d)" % [{"hay": "Hay", "oats": "Oats", "apple": "Apple", "carrot": "Carrots"}[i], int(Game.items.get(i, 0))], func(): if act(Care.feed(h, i), "", "munch"): shell.pop(h.id, i), "green", 22, i); b.tooltip_text = "%s: %s" % [Db.item[i].name, Db.item[i].desc]; g.add_child(b)
	g.add_child(UI.button("Groom (%d)" % int(Game.items.get("groom", 0)), func(): if act(Care.groom(h), "", "brush"): shell.pop(h.id, "star"), "green", 22, "brush")); v.add_child(g)
	var out := UI.button("Bring in" if h.turnout else "Turn out", func(): act(Care.turnout(h, not h.turnout), "", "gate"), "btn", 22, "hay"); out.tooltip_text = "Horses in the paddock recover faster and are happier. %d places in total." % Ranch.turnout_capacity()
	var g2 := UI.row([out, UI.button("Vet %s" % Db.money(Db.econ.vet_cost), func(): act(Care.vet(h), "The vet has seen to %s." % h.name), "btn", 22, "medkit"), UI.button("Farrier %s" % Db.money(Db.econ.farrier_cost), func(): act(Care.hoof(h), "%s has fresh hooves." % h.name, "hammer"), "btn", 22, "horseshoe"), UI.gap()], 8)
	if h.is_adult(Game.day) and not h.retired: g2.add_child(UI.button("Retire", func(): shell.confirm("Retire %s?" % h.name, "Retired horses stop racing and training for good. They stay on the ranch, and can still have foals.", "Retire", func(): Care.retire(h); _later()), "btn", 22))
	g2.add_child(UI.button("Sell %s" % Db.money(Market.sell_price(h)), func(): shell.confirm("Sell %s?" % h.name, "A good home will take %s for %s. The family tree keeps the name. This cannot be undone." % [h.name, Db.money(Market.sell_price(h))], "Sell", func(): act(Market.sell(h), "%s has a new home." % h.name, "coin")), "red", 22, "coin")); v.add_child(g2)
func _rename() -> void:
	var h := sel; shell.ask("Name your horse", h.name, func(s: String): h.name = s; Game.register(h); Game.changed.emit())
static func fuzz(h: Horse, k: String) -> Array:   ## what the player believes the ceiling is; narrows as insight grows
	var u := 1.0 - h.insight; var c: float = h.potential[k] + (hash(k + str(h.id)) % 200 / 100.0 - 1.0) * u * 7; var w := u * 11 + .5; return [clampi(roundi(maxf(c - w, h.attrs[k])), 0, 99), clampi(roundi(maxf(c + w, h.attrs[k])), 0, 99)]
func _training(v: Container) -> void:
	var h := sel; v.add_child(_head([UI.label("Rating %d" % roundi(h.overall()), 32, UI.GOLD, true)])); var why := Care.train_block(h)
	v.add_child(UI.label(why if why != "" else "One session a day. Training costs 30 energy, and works best on a rested, happy horse.", 24, UI.BAD if why != "" else UI.DIM, false, true))
	for k in Db.ATTRS:
		var f := fuzz(h, k); var n := UI.label(Db.ATTR_NAME[k], 26, UI.CREAM, true); n.custom_minimum_size.x = 170; var b := UI.bar(h.attrs[k], 100, UI.BLUE, 330, 28, f[1]); b.size_flags_vertical = SIZE_SHRINK_CENTER; b.tooltip_text = "Pale section: how far this horse might still go. Training, grooming and racing sharpen the estimate."
		var num := UI.label("%d" % roundi(h.attrs[k]), 28, UI.CREAM, true); num.custom_minimum_size.x = 44; var cap := UI.label("could reach %d-%d" % f if f[1] - f[0] > 1 else "tops out at %d" % f[1], 21, UI.DIM); cap.custom_minimum_size.x = 190; var d := UI.label(Db.ATTR_DESC[k], 20, UI.DIM); var t := UI.button("Train", func(): _train(k), "green", 22); t.disabled = why != ""
		v.add_child(UI.card(UI.row([UI.grow(UI.col([UI.row([n, UI.grow(b), num, cap], 12), d], 0)), t], 16), "card", 14))
	var p := UI.row([UI.label("Daily plan", 24, UI.CREAM, true)], 6); for k in ["rest"] + Db.ATTRS: p.add_child(UI.button("Rest" if k == "rest" else Db.ATTR_NAME[k], func(): h.plan = k; Game.changed.emit(), "gold" if h.plan == k else "btn", 20))
	v.add_child(p); v.add_child(UI.label("A trainer follows the plan each morning at 9:00, and skips tired or entered horses." if Care._staff("trainer") > 0 else "Plans need a trainer on staff. You can still train by hand here.", 21, UI.DIM))
func _train(k: String) -> void:
	var h := sel; var go := func():
		var r := Care.train(h, k)
		if r.has("err"): act(r.err); return
		if r.over: act("%s was too tired to learn anything.%s" % [h.name, " It ended in a strain." if r.hurt else ""])
		elif r.capped: act("", "%s has reached the limit in %s." % [h.name, Db.ATTR_NAME[k].to_lower()])
		else: act("", "%s: %s +%.1f" % [h.name, Db.ATTR_NAME[k], r.gain], "star"); shell.pop(h.id, "star")
	if h.cond.energy < 40: shell.confirm("%s is tired" % h.name, "Training now teaches nothing and risks a strain.", "Train anyway", go)
	else: go.call()
func _tack(v: Container) -> void:
	var h := sel; v.add_child(_head([UI.button("Edit stable silks", func(): shell.open("silks"), "btn", 22, "silks")])); var g := UI.col([], 10); var a := UI.row([Portrait.make(h, Vector2(560, 480)), UI.grow(UI.scroll(g))], 20); UI.grow(a, true); v.add_child(a)
	g.add_child(UI.label("Tack is for show. It never changes how a horse runs.", 22, UI.DIM, false, true))
	for slot in [["saddle", "Saddle"], ["cloth", "Number cloth"], ["bridle", "Bridle"]]:
		g.add_child(UI.label(slot[1], 26, UI.GOLD, true))
		for i in Db.items:
			if i.get("slot", "") != slot[0]: continue
			var on: bool = h.equip[slot[0]] == i.id; var has: bool = Game.owned.has(i.id); var b: Button
			if on: b = UI.button("Worn", Callable(), "btn", 20); b.disabled = true
			elif has: b = UI.button("Wear", func(): act(Market.equip(h, i.id), "", "gate"), "green", 20)
			else: b = UI.button(Db.money(i.price), func(): act(Market.buy_item(i.id), "Bought %s." % i.name, "coin"), "gold", 20)
			var c := ColorRect.new(); c.color = Color(i.get("color", "8c5a36")); c.custom_minimum_size = Vector2(30, 30); c.size_flags_vertical = SIZE_SHRINK_CENTER; g.add_child(UI.card(UI.row([c, UI.grow(UI.col([UI.label(i.name, 23, UI.CREAM, true), UI.label(i.desc, 19, UI.DIM)], 0)), b], 12), "card_sel" if on else "card", 12))
func _record(v: Container) -> void:
	var h := sel; var r := h.record; v.add_child(_head()); v.add_child(UI.label(h.best_at(), 24, UI.GOLD)); var tiles := UI.row([], 12)
	for q in [["Races", str(r.runs)], ["Wins", str(r.wins)], ["Top three", str(r.places)], ["Win rate", "%d%%" % (100 * r.wins / maxi(1, r.runs))], ["Earnings", Db.money(r.earnings)]]: tiles.add_child(UI.grow(well([UI.label(q[0], 21, UI.DIM), UI.label(q[1], 36, UI.CREAM, true)], 0)))
	v.add_child(tiles); if h.history.is_empty(): v.add_child(UI.label("No races yet. Enter one from the Racing office.", 26, UI.DIM)); return
	var l := UI.col([], 6)
	for e in h.history: var p := UI.label(UI.ordinal(int(e.place)), 26, UI.GOLD if e.place <= 3 else UI.CREAM, true); p.custom_minimum_size.x = 70; var d := UI.label(Ranch.date_text(int(e.day)), 21, UI.DIM); d.custom_minimum_size.x = 220; l.add_child(UI.card(UI.row([p, UI.grow(UI.label(e.race, 24)), UI.label("%d m   %.2f s" % [e.distance, e.time], 22, UI.DIM), d, UI.label(Db.money(e.prize), 24, UI.GOLD, true)], 14), "card", 12))
	v.add_child(UI.scroll(l))
func _pedigree(v: Container) -> void:
	var h := sel; v.add_child(_head([UI.label("Generation %d" % h.generation, 24, UI.DIM)])); var col := func(kids): var c := UI.col(kids, 14); c.alignment = BoxContainer.ALIGNMENT_CENTER; UI.grow(c, true); return c
	var e: Dictionary = Game.registry.get(str(h.id), {}); var s := int(e.get("sire", 0)); var d := int(e.get("dam", 0)); var up := func(id: int, k: String) -> int: return int(Game.registry.get(str(id), {}).get(k, 0))
	var tree := UI.row([col.call([Portrait.make(h, Vector2(330, 290)), UI.label(h.name, 26, UI.CREAM, true)]), col.call([_ped(s, "Sire"), _ped(d, "Dam")]), col.call([_ped(up.call(s, "sire"), "Grandsire"), _ped(up.call(s, "dam"), "Granddam"), _ped(up.call(d, "sire"), "Grandsire"), _ped(up.call(d, "dam"), "Granddam")])], 26); UI.grow(tree, true); v.add_child(tree)
	var kids := []; for k in Game.registry: if int(Game.registry[k].get("sire", 0)) == h.id or int(Game.registry[k].get("dam", 0)) == h.id: kids.append(Game.registry[k].name)
	v.add_child(UI.label("Foals: " + (", ".join(kids) if not kids.is_empty() else "none yet"), 24, UI.DIM, false, true))
func _ped(id: int, role: String) -> Control:
	var e: Dictionary = Game.registry.get(str(id), {}); if e.is_empty(): return UI.card(UI.col([UI.label(role, 19, UI.DIM), UI.label("Unknown", 24, UI.DIM)], 0), "well", 16)
	return UI.card(UI.col([UI.label(role, 19, UI.DIM), UI.label(e.name, 26, UI.CREAM, true), UI.label("%s, %s" % [Db.breeds[e.breed].name, Genetics.describe(e.genes, 200)], 20, UI.BLUE), UI.label("%d wins from %d starts" % [e.record.wins, e.record.runs], 20, UI.DIM)], 0), "card", 16)
