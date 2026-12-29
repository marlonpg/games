class_name Races
## Race calendar, entries, betting, results and payouts.
static func init_rivals() -> void:
	for t in Db.tiers:
		var pool := []
		for i in 11:
			var st := i % Db.stables.size(); var h := Horse.generate(Game.rng, Game.rng.randf_range(t.rating[0], t.rating[1]), "", -1, 0)
			h.id = Game.new_id(); h.owner = Db.stables[st].name; h.stable = st; h.record = {"runs": Game.rng.randi_range(2, 14), "wins": 0, "places": 0, "earnings": 0}; h.record.wins = Game.rng.randi_range(0, maxi(1, int(h.record.runs) / 4)); h.record.places = h.record.wins + Game.rng.randi_range(0, 3)
			pool.append(h.to_dict())
		Game.rivals[t.id] = pool
static func rival(id: int) -> Horse:
	for t in Game.rivals: for d in Game.rivals[t]: if int(d.id) == id: return Horse.from_dict(d)
	return null

static func schedule() -> void:
	var have := {}
	for r in Game.races: have[int(r.day)] = true
	for d in range(Game.day, Game.day + 8):
		if have.has(d) or d < 1: continue
		var picks := ["village"]; var pool := ["local", "local", "regional", "regional", "national", "elite"]
		picks.append("local" if d % 2 == 1 else "regional"); picks.append(pool[Game.rng.randi() % pool.size()])
		if d % int(Db.econ.year_days) == int(Db.econ.year_days) - 1: picks = ["village", "regional", "gold"]
		var seen := {}
		for id in picks:
			if seen.has(id): continue
			seen[id] = true; Game.races.append(make(id, d))
static func make(tid: String, d: int) -> Dictionary:
	var t := Db.tier(tid); var r := Game.rng; var dist: int = Db.race.distances[r.randi() % (4 if tid in ["village", "local"] else 6)]
	if tid == "gold": dist = 2000
	var c: Dictionary = Db.courses[0] if tid == "village" else (Db.courses[4] if tid == "gold" else Db.courses[1 + r.randi() % (Db.courses.size() - 1)]); var n := r.randi_range(t.field[0], t.field[1])
	var ids := range(Game.rivals[tid].size()); var f := []
	while f.size() < n: f.append(int(Game.rivals[tid][ids.pop_at(r.randi() % ids.size())].id))
	return {"id": Game.new_id(), "tier": tid, "day": d, "name": t.name, "distance": dist, "course": c.id, "surface": c.surface, "fee": int(t.fee), "purse": int(t.purse), "field": f, "entry": 0, "seed": r.randi(), "done": false}
static func get_race(id: int) -> Dictionary:
	for r in Game.races: if int(r.id) == id: return r
	return {}
static func entry_on(hid: int, d: int) -> bool:
	for r in Game.races: if int(r.entry) == hid and int(r.day) == d and not r.done: return true
	return false

static func why_not(race: Dictionary, h: Horse) -> String:
	if race.done or int(race.day) < Game.day or int(race.day) == Game.day and Game.time >= Db.econ.race_hour: return "Entries are closed."
	if int(race.entry) != 0: return "You already have a runner."
	var t := Db.tier(race.tier)
	if Game.rep < int(t.rep): return "Needs %d reputation. You have %d." % [t.rep, Game.rep]
	var e := h.can_race(Game.day, int(race.day))
	if e != "": return e
	if entry_on(h.id, int(race.day)): return "%s already runs that day." % h.name
	if race.tier == "village" and h.overall() > 52: return "%s is too good for the Village Dash." % h.name
	if h.equip.saddle == "" or h.equip.bridle == "": return "A saddle and bridle are required."
	if not Game.can_pay(int(race.fee)): return "The entry fee is %s." % Db.money(race.fee)
	return ""
static func enter(race: Dictionary, h: Horse) -> String:
	var e := why_not(race, h)
	if e != "": return e
	race.entry = h.id; Game.pay(-int(race.fee), "entry", "Entry, %s (%s)" % [race.name, h.name]); Game.flags["entered"] = true
	Game.note("%s is entered in the %s, %s." % [h.name, race.name, when(int(race.day))], "race", "racing"); return ""
static func when(d: int) -> String: return "today" if d == Game.day else ("tomorrow" if d == Game.day + 1 else "in %d days" % (d - Game.day))
static func withdraw(race: Dictionary) -> int:   ## half the fee back before race day, nothing on the day
	if int(race.entry) == 0 or race.done: return 0
	var back := int(race.fee) / 2 if int(race.day) > Game.day else 0
	race.entry = 0; if back > 0: Game.pay(back, "entry", "Withdrawal refund, " + race.name)
	Game.changed.emit(); return back
static func withdraw_all(hid: int) -> void: for r in Game.races: if int(r.entry) == hid and not r.done: withdraw(r)

static func field(race: Dictionary) -> Array:   ## Horse list, player's entry last
	var o := []
	for id in race.field: var h := rival(int(id)); if h: o.append(h)
	var p := Game.horse(int(race.entry)); if p: o.append(p)
	return o
static func entries(race: Dictionary) -> Array:
	var o := []; var t := Db.tiers.find(Db.tier(race.tier))
	for h: Horse in field(race): o.append({"horse": h, "player": h.owner == "player", "stable": h.stable, "style": "stalker" if h.owner == "player" else Db.stables[h.stable].style, "skill": .72 if h.owner == "player" else clampf(.42 + t * .09, 0, .95)})
	return o
static func sim(race: Dictionary) -> RaceSim: return RaceSim.new().setup(entries(race), race.distance, int(race.seed), race.surface)
static func odds(race: Dictionary) -> Dictionary:   ## decimal odds per horse id, with the bookmaker's margin
	var f := field(race); var c := RaceSim.win_chances(f, race.distance); var o := {}
	for i in f.size(): o[f[i].id] = clampf(snappedf((1.0 - Db.econ.bet_margin) / maxf(c[i], .008), .1), 1.1, 60.0)
	return o

static func bet(race: Dictionary, hid: int, amount: int) -> String:
	if race.done or int(race.day) != Game.day or Game.time >= Db.econ.race_hour: return "Betting opens on race day and closes at the off."
	if int(race.entry) != 0: return "Owners may not bet on races they run in."
	if amount <= 0: return "Choose a stake."
	if amount > maxi(20, int(Game.money * Db.econ.bet_max_share)): return "House limit: a quarter of your balance."
	if not Game.can_pay(amount): return "Not enough money."
	for b in Game.bets: if int(b.race) == int(race.id): return "You already have a bet on this race."
	var o: float = odds(race)[hid]; Game.bets.append({"race": int(race.id), "horse": hid, "amount": amount, "odds": o, "name": rival(hid).name}); Game.pay(-amount, "bets", "Bet on %s at %.1f" % [rival(hid).name, o]); return ""
static func payout(amount: int, o: float) -> int: return floori(amount * o)

static func race_time() -> void:
	for r in Game.races:
		if int(r.day) != Game.day or r.done: continue
		if int(r.entry) != 0:
			var h := Game.horse(int(r.entry)); var e := "Horse is gone." if h == null else h.can_race(Game.day)
			if e != "": Game.note("%s could not start: %s" % [r.name, e], "race", "racing", true); r.entry = 0; r.done = true; continue
			Game.paused = true; Game.race_due.emit(r)
		else:
			var b := false
			for x in Game.bets: if int(x.race) == int(r.id): b = true
			if b: Game.paused = true; Game.race_due.emit(r)
			else: settle(r, sim(r).run_all(.15).result())
static func pending() -> Dictionary:
	for r in Game.races: if int(r.day) == Game.day and not r.done and Game.time >= Db.econ.race_hour: return r
	return {}
static func expire() -> void:
	for r in Game.races.duplicate():
		if int(r.day) < Game.day - 1: Game.races.erase(r)
		elif int(r.day) < Game.day and not r.done: settle(r, sim(r).run_all(.15).result())

## Applies a finished race exactly once: records, prize, reputation, wear, bets.
static func settle(race: Dictionary, res: Array) -> Dictionary:
	if race.done: return {}
	race.done = true; var t := Db.tier(race.tier); var split: Array = Db.race.purse_split; var out := {"race": race.duplicate(true), "result": res, "prize": 0, "rep": 0, "bet": {}, "place": 0}
	for x in res:
		var p := int(x.place); var prize := roundi(race.purse * split[p - 1]) if p <= split.size() else 0; x["prize"] = prize
		if int(x.hid) == int(race.entry) and int(race.entry) != 0:
			var h := Game.horse(int(x.hid)); out.place = p; out.prize = prize
			var g := int(t.rep_gain); out.rep = g if p == 1 else (g / 2 if p == 2 else (g / 4 if p == 3 else 0)); Game.rep += int(out.rep)
			h.record.runs += 1; h.record.wins += int(p == 1); h.record.places += int(p <= 3); h.record.earnings += prize
			h.history.push_front({"day": Game.day, "race": race.name, "tier": race.tier, "distance": race.distance, "place": p, "of": res.size(), "time": x.time, "prize": prize}); if h.history.size() > 40: h.history.resize(40)
			if prize > 0: Game.pay(prize, "prize", "Prize, %s (%s)" % [race.name, h.name])
			h.cond.energy = maxf(0, h.cond.energy - (30 + race.distance * .014)); h.cond.fed = maxf(0, h.cond.fed - 12); h.cond.clean = maxf(0, h.cond.clean - 28); h.cond.mood = clampf(h.cond.mood + (10 if p <= 3 else -3), 0, 100); h.insight = minf(1, h.insight + .12)
			for k in ["speed", "stamina"]: h.attrs[k] = minf(h.potential[k], h.attrs[k] + .25)
			Care.maybe_injure(h, .015 + (.08 if h.cond.health < 60 else 0.0)); Game.stats.races += 1; Game.stats.wins += int(p == 1); Game.stats.best_win = maxi(int(Game.stats.best_win), prize); Game.flags["raced"] = true
			if p == 1 and t.get("championship", false): Game.trophies.append({"day": Game.day, "race": race.name, "horse": h.name})
			Game.register(h)
		else:
			for d in Game.rivals[race.tier]: if int(d.id) == int(x.hid): d.record.runs += 1; d.record.wins += int(p == 1); d.record.places += int(p <= 3); d.record.earnings += prize
	for b in Game.bets.duplicate():
		if int(b.race) != int(race.id): continue
		var won := int(res[0].hid) == int(b.horse); var pay := payout(int(b.amount), float(b.odds)) if won else 0; out.bet = {"won": won, "pay": pay, "name": b.name, "amount": b.amount}
		if won: Game.pay(pay, "bets", "Winning bet on %s" % b.name)
		Game.bets.erase(b)
	Game.results.push_front({"day": Game.day, "name": race.name, "tier": race.tier, "distance": race.distance, "top": res.slice(0, 3), "player": out.place}); if Game.results.size() > 40: Game.results.resize(40)
	Game.changed.emit(); return out
