extends Node
## Owns the save-able game state, the clock and the ledger. Feature rules live in the service classes (Care, Races, Market, Breeding, Ranch).
const VERSION := 3
static var SAVE := "user://save.json" if not Db.sandbox() else "user://shot_save.json"
signal changed
signal notified(n: Dictionary)
signal race_due(race: Dictionary)
signal day_started(day: int)
signal event(kind: String, data: Dictionary)   ## moments worth a cut-in: foal, auction, bankrupt
var rng := RandomNumberGenerator.new()
var active := false
# --- saved
var day := 0; var time := 7.0; var money := 0; var rep := 0; var next_id := 1; var ranch_name := "Gallop n' Gold Ranch"; var player_name := "Alex"
var horses: Array[Horse] = []; var registry := {}; var rivals := {}; var ledger: Array = []; var notes: Array = []
var races: Array = []; var bets: Array = []; var results: Array = []; var market: Array = []; var auction := {}; var staff: Array = []; var hire_pool: Array = []
var items := {}; var owned := {}; var buildings: Array = []; var paths: Array = []; var loan := 0; var trophies: Array = []; var stats := {"races": 0, "wins": 0, "foals": 0, "best_win": 0}
var silks := {"design": "sash", "a": "3c60bc", "b": "f4c840", "cap": "f4c840"}; var flags := {}; var studs: Array = []
# --- clock
var speed := 1; var paused := true; var locks := 0; var last_hour := 7
const SAVED := ["day", "time", "money", "rep", "next_id", "ranch_name", "player_name", "registry", "rivals", "ledger", "notes", "races", "bets", "results", "market", "auction", "staff", "hire_pool", "items", "owned", "buildings", "paths", "loan", "trophies", "stats", "silks", "flags", "studs", "last_hour"]
const INTS := ["day", "money", "rep", "next_id", "loan", "last_hour"]

func new_game(seed_ := 0) -> void:
	rng.seed = seed_ if seed_ != 0 else int(Time.get_unix_time_from_system() * 1000) % 2147483647
	day = 0; time = 8.0; last_hour = 8; money = Db.econ.start_money; rep = 0; next_id = 1; loan = 0
	for a in [horses, ledger, notes, races, bets, results, market, staff, hire_pool, buildings, paths, trophies, studs]: a.clear()
	for d in [registry, rivals, auction, items, owned, flags]: d.clear()
	stats = {"races": 0, "wins": 0, "foals": 0, "best_win": 0}
	items = {"hay": 10, "oats": 4, "apple": 5, "carrot": 5, "groom": 8}
	for i in Db.items: if i.get("free", false): owned[i.id] = true
	Ranch.default_layout(); Races.init_rivals(); Races.schedule(); Market.refresh(); Market.refresh_staff(); Breeding.refresh_studs()
	active = true; paused = true; speed = 1; locks = 0

func _process(delta: float) -> void:
	if active and not paused and locks == 0: advance(delta * speed * 24.0 / Db.econ.day_seconds)

func lock() -> void: locks += 1
func unlock() -> void: locks = maxi(0, locks - 1)

func advance(hours: float) -> void:
	var left := hours; var was := paused
	while left > 0:
		var step := minf(left, floorf(time) + 1.0 - time)
		time += step; left -= step
		if time >= floorf(time) and int(time) != last_hour or time >= 24.0:
			if time >= 24.0 - .00001: time = 0.0; day += 1
			last_hour = int(time); _hour(last_hour)
			if paused and not was: return   # an event stopped the clock

func _hour(h: int) -> void:
	Care.hourly()
	if h == int(Db.econ.race_hour): Races.race_time()
	match h:
		5: _morning()
		9: Care.run_plans()
		20: Market.resolve_auction_if_ignored()
		23: save_game()
	changed.emit()

func _morning() -> void:
	Races.expire(); Care.morning(); Ranch.morning(); Breeding.morning(); Races.schedule(); Market.morning(); Breeding.refresh_studs()
	if day % int(Db.econ.week_days) == 0: weekly()
	warn_money(); day_started.emit(day)

func upcoming_costs() -> Dictionary:   ## weekly bill, itemised
	var c := {"wages": 0, "horses": horses.size() * int(Db.econ.horse_upkeep) * 7 / 2, "stables": Ranch.count_cat("stable") * int(Db.econ.stable_upkeep), "loan": ceili(loan * Db.econ.loan_interest)}
	for s in staff: c.wages += int(s.wage)
	c.total = c.wages + c.horses + c.stables + c.loan
	return c

func weekly() -> void:
	var c := upcoming_costs()
	if c.wages > 0: pay(-c.wages, "wages", "Weekly wages")
	pay(-c.horses, "care", "Board and bedding"); pay(-c.stables, "upkeep", "Stable upkeep")
	if loan > 0: pay(-c.loan, "loan", "Loan interest")
	note("Weekly bills paid: %s" % Db.money(c.total), "finance", "finance")

func warn_money() -> void:
	var due := 7 - day % 7; var c := upcoming_costs()
	if money < 0:
		if int(flags.get("debt", -9)) < day - 2: flags["debt"] = day; note("You are in the red. Sell a horse, let staff go, borrow, or run the free Village Dash.", "finance", "finance", true)
	elif due <= 3 and money < c.total and int(flags.get("warn", -9)) < day - 4: flags["warn"] = day; note("Bills of %s are due in %d days and you have %s." % [Db.money(c.total), due, Db.money(money)], "finance", "finance", true)

## Every change of money goes through here, so the ledger always reconciles.
func pay(amount: int, cat: String, text: String) -> void:
	if amount == 0: return
	money += amount; ledger.append({"day": day, "amount": amount, "cat": cat, "text": text, "balance": money})
	if ledger.size() > 600:   # fold old rows into an opening balance
		var s := 0
		for i in 200: s += int(ledger[i].amount)
		ledger = ledger.slice(200); ledger.push_front({"day": ledger[0].day, "amount": s, "cat": "carried", "text": "Carried forward", "balance": int(ledger[0].balance) - int(ledger[0].amount)})
	changed.emit()
func can_pay(c: int) -> bool: return money >= c

func borrow(v: int) -> bool:
	if v <= 0 or loan + v > int(Db.econ.loan_max): return false
	loan += v; pay(v, "loan", "Loan from the bank"); return true
func repay(v: int) -> bool:
	v = mini(v, loan)
	if v <= 0 or money < v: return false
	loan -= v; pay(-v, "loan", "Loan repayment"); return true

func note(text: String, icon := "star", target := "", urgent := false, key := "") -> void:
	if key != "":
		for n in notes: if n.get("key", "") == key and not n.read: return   # do not repeat an unresolved notice
	var n := {"day": day, "time": time, "text": text, "icon": icon, "target": target, "urgent": urgent, "read": false, "key": key}
	notes.push_front(n); if notes.size() > 60: notes.resize(60)
	notified.emit(n)
func clear_key(key: String) -> void: for n in notes: if n.get("key", "") == key: n.read = true

func horse(id: int) -> Horse:
	for h in horses: if h.id == id: return h
	return null
func new_id() -> int: next_id += 1; return next_id - 1

## Pedigree book: survives sale and retirement. Parentage is written once and never overwritten.
func register(h: Horse) -> void:
	var k := str(h.id); var old: Dictionary = registry.get(k, {})
	registry[k] = {"id": h.id, "name": h.name, "breed": h.breed, "sex": h.sex, "birth": h.birth, "genes": h.genes, "sire": old.get("sire", h.sire), "dam": old.get("dam", h.dam), "record": h.record.duplicate(), "overall": h.overall(), "owner": h.owner, "retired": h.retired, "generation": h.generation}

func own(h: Horse, price := 0, why := "") -> void:
	if h.id == 0: h.id = new_id()
	h.owner = "player"; h.revealed = true; h.insight = maxf(h.insight, .25); h.bought_for = price; horses.append(h); register(h)
	if price > 0: pay(-price, "horses", why if why != "" else "Bought " + h.name)

# ------------------------------------------------------------------ persistence
func to_dict() -> Dictionary:
	var d := {"version": VERSION}
	for k in SAVED: d[k] = get(k)
	d["horses"] = horses.map(func(h: Horse) -> Dictionary: return h.to_dict()); d["rng"] = str(rng.state)
	return d
func from_dict(d: Dictionary) -> bool:
	if not d.has("version") or not d.has("horses"): return false
	d = migrate(d)
	for k in SAVED:
		if not d.has(k): continue
		var v: Variant = d[k]
		if k in INTS: v = int(v)
		if get(k) is Array: get(k).assign(v)
		else: set(k, v)
	horses.clear(); for h in d.horses: horses.append(Horse.from_dict(h))
	for k in items: items[k] = int(items[k])
	rng.state = int(d.get("rng", "1")); active = true; paused = true; locks = 0; changed.emit()
	return true
static func migrate(d: Dictionary) -> Dictionary:
	var v := int(d.version)
	if v < 2: d["loan"] = d.get("loan", 0); d["trophies"] = d.get("trophies", [])
	if v < 3: d["studs"] = d.get("studs", []); d["paths"] = d.get("paths", [])
	d["version"] = VERSION; return d

func save_game(path := SAVE) -> bool:   ## write aside, verify, then swap, keeping the previous save as .bak
	if not active: return false
	var txt := JSON.stringify(to_dict()); var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null: note("Could not save the game.", "settings", "", true); return false
	f.store_string(txt); f.close()
	if FileAccess.get_file_as_string(path + ".tmp").length() != txt.length(): return false
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"): DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".tmp", path) == OK
func has_save(path := SAVE) -> bool: return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")
func load_game(path := SAVE) -> String:   ## "" on success, "backup" when recovered, else an error; never overwrites the damaged file
	for p in [path, path + ".bak"]:
		if not FileAccess.file_exists(p): continue
		var js := JSON.new()
		if js.parse(FileAccess.get_file_as_string(p)) == OK and js.data is Dictionary and from_dict(js.data): return "" if p == path else "backup"
	return "The save file is damaged and no backup could be read. It was left untouched."
