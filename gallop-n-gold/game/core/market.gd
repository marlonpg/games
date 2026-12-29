class_name Market
## Shop, horse trading, auctions and hiring.
static func item_price(id: String) -> int: var i: Dictionary = Db.item[id]; return maxi(1, roundi(i.price * (1.0 - (Ranch.sum("discount") if i.cat != "tack" else 0.0))))
static func buy_item(id: String, n := 1, quiet := false) -> String:
	var i: Dictionary = Db.item[id]; var c := item_price(id) * n
	if i.cat == "tack":
		if Game.owned.has(id): return "You already own this."
		if not Ranch.has("tack"): return "Build a Tack Room first."
	if not Game.can_pay(c): return "Not enough money."
	if i.cat == "tack": Game.owned[id] = true
	else: Game.items[id] = int(Game.items.get(id, 0)) + n
	Game.pay(-c, "supplies", "%s%s" % [i.name, " x%d" % n if n > 1 else ""]); return ""
static func sell_item(id: String) -> String:
	if int(Game.items.get(id, 0)) <= 0: return "None to sell."
	Game.items[id] -= 1; Game.pay(maxi(1, item_price(id) / 2), "supplies", "Sold " + Db.item[id].name); return ""
static func equip(h: Horse, id: String) -> String:
	var i: Dictionary = Db.item.get(id, {})
	if not i.has("slot"): return "That cannot be worn."
	if not Game.owned.has(id): return "You do not own that yet."
	h.equip[i.slot] = id; Game.changed.emit(); return ""
static func unequip(h: Horse, slot: String) -> void: if h.equip.has(slot): h.equip[slot] = ""; Game.changed.emit()

## Worth is spread over racing form, unproven potential, breeding value and record, so a slow horse can still be valuable.
static func value(h: Horse) -> int:
	var o := h.overall(); var a := h.age(Game.day); var form := pow(maxf(o - 12, 1) / 20.0, 2.5) * 620.0
	var pot := pow(maxf(h.potential_overall() - 20, 1) / 25.0, 2.6) * 330.0 * clampf(1.5 - a * .13, .15, 1.4); var agef := 1.0 if a < 7 else maxf(.25, 1.0 - (a - 7) * .13)
	if h.retired: form *= .1; agef = .8
	var brd := pow(maxf(h.potential_overall() - 30, 1) / 30.0, 2.2) * 260.0 * Genetics.rarity(h.genes); var v: float = (form * agef + pot + brd + h.record.earnings * .10 + h.record.wins * 90) * Db.breeds[h.breed].price * lerpf(.7, 1.0, h.cond.health / 100.0)
	return maxi(150, roundi(v / 10.0) * 10)
static func sell_price(h: Horse) -> int: return roundi(value(h) * Db.econ.sell_factor / 10.0) * 10

static func morning() -> void:
	if Game.day % 3 == 0: refresh()
	if Game.day % 7 == 2: refresh_staff()
	if Game.day % 7 == 5: new_auction()
	elif not Game.auction.is_empty(): Game.auction = {}
static func _rating() -> float: return clampf(27 + Game.rep * .045 + Game.day * .06, 27, 68)
static func hint(h: Horse) -> String:
	var o := h.overall() + Game.rng.randfn(0, 5); return "Seller says: " + (["A kind sort, good for a first horse.", "Has a bit of go when it feels like it.", "Moves nicely. Vet has seen it.", "Real engine on this one.", "People keep asking about it."][clampi(int((o - 22) / 10.0), 0, 4)])
static func refresh() -> void:
	Game.market.clear()
	for i in int(Db.econ.market_size):
		var h := Horse.generate(Game.rng, _rating() + Game.rng.randfn(0, 6), "", -1, Game.day); h.owner = "market"; h.hint = hint(h)
		Game.market.append({"horse": h.to_dict(), "price": roundi(value(h) * Game.rng.randf_range(.82, 1.22) / 10.0) * 10, "inspected": false})
static func buy(idx: int) -> Dictionary:
	var m: Dictionary = Game.market[idx]
	if Game.horses.size() >= Ranch.capacity(): return {"err": "No free stall. Build or upgrade a stable."}
	if not Game.can_pay(int(m.price)): return {"err": "Not enough money."}
	var h := Horse.from_dict(m.horse); Game.market.remove_at(idx); Game.own(h, int(m.price)); return {"horse": h}
static func inspect(idx: int) -> String:
	if not Game.can_pay(int(Db.econ.inspect_fee)): return "Not enough money."
	Game.pay(-int(Db.econ.inspect_fee), "horses", "Pre-purchase check"); Game.market[idx].inspected = true; return ""
static func sell(h: Horse) -> String:
	var active := 0
	for o: Horse in Game.horses: active += int(not o.retired)
	if active <= 1 and not h.retired: return "Keep at least one horse you can work with."
	if Races.pending().get("entry", 0) == h.id: return "Racing today."
	Races.withdraw_all(h.id); var p := sell_price(h); Game.horses.erase(h); h.owner = "sold"; Game.register(h); Game.pay(p, "horses", "Sold " + h.name); return ""

# --- auctions: seeded bidders with private limits; the player acts, then the room answers
static func new_auction() -> void:
	var h := Horse.generate(Game.rng, _rating() + Game.rng.randf_range(5, 15), "", Game.rng.randf_range(2, 4.5), Game.day); h.owner = "auction"; h.hint = hint(h); var v := value(h); var b := []
	for i in 3: b.append({"name": Db.stables[Game.rng.randi() % Db.stables.size()].owner, "limit": roundi(v * Game.rng.randf_range(.55, 1.08) / 10.0) * 10})
	Game.auction = {"horse": h.to_dict(), "open": roundi(v * .4 / 10.0) * 10, "bid": 0, "leader": "", "bidders": b, "done": false, "step": maxi(20, roundi(v * .05 / 10.0) * 10), "going": 0}
	Game.note("Auction today: %s, %s. Closes at 20:00." % [h.name, Db.breeds[h.breed].name], "bell", "market:auction", true)
static func next_bid() -> int: var a := Game.auction; return int(a.open) if int(a.bid) == 0 else int(a.bid) + int(a.step)
static func bid() -> String:
	var a := Game.auction
	if a.is_empty() or a.done: return "The auction is over."
	if a.leader == "You": return "You are already the high bidder."
	if Game.horses.size() >= Ranch.capacity(): return "No free stall for another horse."
	if not Game.can_pay(next_bid()): return "That bid is more than you have."
	a.bid = next_bid(); a.leader = "You"; a.going = 0; return ""
static func room() -> String:   ## one beat of the auction; returns what happened
	var a := Game.auction
	if a.is_empty() or a.done: return ""
	var best := {}
	for b in a.bidders: if b.name != a.leader and int(b.limit) >= next_bid() and (best.is_empty() or int(b.limit) > int(best.limit)): best = b
	if not best.is_empty(): a.bid = next_bid(); a.leader = best.name; a.going = 0; return "%s bids %s" % [best.name, Db.money(a.bid)]
	a.going += 1
	if a.going < 3: return ["Going once...", "Going twice..."][int(a.going) - 1]
	a.done = true
	if a.leader == "You": var h := Horse.from_dict(a.horse); Game.own(h, int(a.bid), "Won %s at auction" % h.name); a["won"] = h.id; return "Sold to you!"
	return "Sold to %s." % a.leader if a.leader != "" else "No sale."
static func resolve_auction_if_ignored() -> void:
	var n := 0
	while not Game.auction.is_empty() and not Game.auction.done and n < 200: room(); n += 1

# --- staff
static func refresh_staff() -> void:
	Game.hire_pool.clear()
	for role in Db.staff:
		var s: Dictionary = Db.staff[role]; var k := Game.rng.randf()
		Game.hire_pool.append({"id": Game.new_id(), "role": role, "name": Db.names.people[Game.rng.randi() % Db.names.people.size()], "skill": k, "wage": roundi(lerpf(s.wage[0], s.wage[1], k) / 5.0) * 5, "capacity": roundi(lerpf(s.capacity[0], s.capacity[1], k))})
static func staff_cap() -> int: return 1 + int(Ranch.sum("staff"))
static func hire(i: int) -> String:
	var p: Dictionary = Game.hire_pool[i]
	if Game.staff.size() >= staff_cap(): return "No bed free. Build a Bunkhouse."
	if Game.rep < int(Db.staff[p.role].get("rep", 0)): return "Needs %d reputation." % Db.staff[p.role].rep
	if not Game.can_pay(int(p.wage)): return "The first week's wage is due now."
	Game.hire_pool.remove_at(i); Game.staff.append(p); Game.pay(-int(p.wage), "wages", "First week, " + p.name); return ""
static func fire(i: int) -> void: Game.staff.remove_at(i); Game.changed.emit()
