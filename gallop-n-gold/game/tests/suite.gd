extends RefCounted
var t: Object
func R(s: int) -> RandomNumberGenerator: var r := RandomNumberGenerator.new(); r.seed = s; return r
func total() -> int:
	var s := 0
	for l in Game.ledger: s += int(l.amount)
	return s
func reconciled(m: String) -> void: t.ok(Game.money == int(Db.econ.start_money) + total(), "ledger reconciles: " + m)
func starter(rating := 34.0) -> Horse: var h := Horse.generate(R(5), rating, "thoroughbred", 3, Game.day); Game.own(h); return h
func plain(v: float, over := {}) -> Horse:
	var h := Horse.generate(R(9), 50, "thoroughbred", 4, 0); for k in Db.ATTRS: h.attrs[k] = float(over.get(k, v))
	for c in h.cond: h.cond[c] = 95.0
	return h

func test_data_references() -> void:
	for i in Db.items: t.ok(Db.sprites.has("i_" + i.icon), "icon for " + i.id)
	for b in Db.buildings: t.ok(Db.sprites.has(b + "_r0") or Db.sprites.has(b) or b in ["paddock"], "sprite for " + b)
	for b in Db.breeds: t.ok(absf(Db.breeds[b].bias.values().reduce(func(a, c): return a + c, 0)) < 25, "breed bias bounded " + b)
func test_horse_roundtrip() -> void:
	Game.new_game(1); var h := starter(); var d: Dictionary = JSON.parse_string(JSON.stringify(h.to_dict())); var g := Horse.from_dict(d)
	t.ok(JSON.stringify(g.to_dict()) == JSON.stringify(Horse.from_dict(JSON.parse_string(JSON.stringify(g.to_dict()))).to_dict()), "horse round trip"); t.ok(g.id == h.id and g.name == h.name and absf(g.attrs.speed - h.attrs.speed) < .001, "identity kept")
	t.ok(JSON.stringify(Horse.generate(R(3), 40).to_dict()) == JSON.stringify(Horse.generate(R(3), 40).to_dict()), "generation reproducible")
func test_save_roundtrip_and_corruption() -> void:
	Game.new_game(2); starter(); Game.advance(30); var p := "user://test_save.json"; var a := JSON.stringify(Game.to_dict()); t.ok(Game.save_game(p), "save"); t.ok(Game.save_game(p), "second save makes a backup")
	Game.new_game(3); t.ok(Game.load_game(p) == "", "load"); t.ok(JSON.stringify(JSON.parse_string(JSON.stringify(Game.to_dict()))) == JSON.stringify(JSON.parse_string(a)), "state identical after load")
	var f := FileAccess.open(p, FileAccess.WRITE); f.store_string("{broken"); f.close(); t.ok(Game.load_game(p) == "backup", "corrupt save recovers from backup"); t.ok(FileAccess.get_file_as_string(p) == "{broken", "damaged file left alone")
	var g := FileAccess.open(p + ".bak", FileAccess.WRITE); g.store_string("nope"); g.close(); t.ok(Game.load_game(p).length() > 10, "both damaged gives an error"); for x in [p, p + ".bak"]: DirAccess.remove_absolute(x)
	var old := {"version": 1, "horses": [], "money": 7.0}; t.ok(Game.from_dict(old) and Game.money == 7, "old save migrates")
func test_race_deterministic_and_finishes() -> void:
	var e := []; for i in 8: var h := Horse.generate(R(i + 1), 45, "", 4, 0); h.id = i + 1; e.append({"horse": h, "style": ["front", "stalker", "closer"][i % 3], "stable": 0})
	for d in [600, 1200, 2000]:
		var a := RaceSim.new().setup(e, d, 77).run_all(); var b := RaceSim.new().setup(e, d, 77).run_all(); t.ok(JSON.stringify(a.result()) == JSON.stringify(b.result()), "same seed same result %d" % d); t.ok(a.done, "finished"); var w: float = a.order[0].finish
		t.ok(w > d / 18.5 and w < d / 12.5, "plausible winning time %d m: %.1f s" % [d, w]); t.ok(a.order[-1].finish - w < w * .16, "field stays together %d: %.1f" % [d, a.order[-1].finish - w])
func _wins(a: Horse, b: Horse, d: int, n := 24) -> int:
	var w := 0; a.id = 1; b.id = 2
	for s in n: if RaceSim.new().setup([{"horse": a}, {"horse": b}], d, s).run_all(.1).order[0].hid == 1: w += 1
	return w
func test_attributes_trade_off() -> void:
	var sprinter := plain(50, {"speed": 60, "accel": 68, "stamina": 28}); var stayer := plain(50, {"speed": 48, "accel": 40, "stamina": 78}); var s := _wins(sprinter, stayer, 600); var l := _wins(sprinter, stayer, 2000)
	t.ok(s >= 17, "sprinter wins short races (%d/24)" % s); t.ok(l <= 7, "stayer wins long races (sprinter %d/24)" % l)
	for k in Db.ATTRS:
		var w := 0
		for d in [800, 1600]: w += _wins(plain(50, {k: 85}), plain(50), d, 12)
		t.ok(w >= 11, "%s helps (%d/24)" % [k, w])
	var fresh := plain(50); var tired := plain(50); for c in tired.cond: tired.cond[c] = 30.0
	t.ok(_wins(fresh, tired, 1000) >= 20, "condition matters")
func test_burst_spam_not_optimal() -> void:
	var res := {}
	for mode in ["spam", "smart"]:
		var tot := 0.0
		for s in 6:
			var sim := RaceSim.new().setup([{"horse": plain(50), "player": true}], 1600, s); sim.start(); var r: RaceSim.Runner = sim.runners[0]
			while not sim.done:
				if mode == "spam": r.pace = 2; sim.command(r, "burst")
				else: r.pace = 1 if r.s < 1050 else 2; if r.s > 1150: sim.command(r, "burst", 1.0)
				sim.tick(.05)
			tot += r.finish
		res[mode] = tot / 6
	t.ok(res.smart < res.spam - .5, "smart %.1f beats spam %.1f" % [res.smart, res.spam])
func test_no_overlap() -> void:
	var e := []; for i in 8: var h := Horse.generate(R(i + 40), 50, "", 4, 0); h.id = i + 1; e.append({"horse": h, "style": ["front", "stalker", "closer"][i % 3]})
	var bad := 0; var ticks := 0; var sim := RaceSim.new().setup(e, 1200, 5); sim.start()
	while not sim.done and sim.time < 200:
		sim.tick(); ticks += 1
		if ticks % 10: continue
		for a in sim.runners: for b in sim.runners: if a != b and a.finish < 0 and b.finish < 0 and absf(a.lane - b.lane) < .5 and absf(a.s - b.s) < 1.7 and sim.time > 2: bad += 1
	t.ok(bad < ticks / 100, "horses rarely overlap (%d of %d)" % [bad, ticks])
func test_settle_once_and_money() -> void:
	Game.new_game(4); var h := starter(); var r: Dictionary = {}; for x in Game.races: if x.tier == "local": r = x; break
	t.ok(Races.enter(r, h) == "", "enter"); t.ok(Game.money == int(Db.econ.start_money) - int(r.fee), "fee charged"); t.ok(Races.enter(r, h) != "", "no double entry"); Game.day = int(r.day); var m := Game.money; var out := Races.settle(r, Races.sim(r).run_all().result()); var after := Game.money
	t.ok(after - m == int(out.prize), "prize paid"); t.ok(Races.settle(r, []).is_empty() and Game.money == after, "settles exactly once"); t.ok(h.record.runs == 1 and h.history.size() == 1, "recorded once"); reconciled("race")
func test_eligibility() -> void:
	Game.new_game(5); var h := starter(); var r: Dictionary = Game.races[0]; h.birth = Game.day - 10; t.ok(Races.why_not(r, h).contains("young"), "foal refused"); h.birth = -100; h.injury = {"name": "x", "days": 30}; t.ok(Races.why_not(r, h) != "", "injured refused"); h.injury = {}
	for x in Game.races: if x.tier == "national": t.ok(Races.why_not(x, h).contains("reputation"), "tier locked"); break
	var same := Game.races.filter(func(x): return int(x.day) == int(r.day) and x != r and x.tier in ["local", "village"]); if same: Races.enter(r, h); t.ok(Races.why_not(same[0], h) != "", "no overlapping events")
func test_betting() -> void:
	Game.new_game(6); starter(); var r: Dictionary = Game.races[0]; Game.day = int(r.day); Game.time = 9.0; var o := Races.odds(r); var p := 0.0; for k in o: p += 1.0 / o[k]
	t.ok(p > 1.0, "odds include a margin (%.2f)" % p); var hid: int = o.keys()[0]; t.ok(Races.bet(r, hid, 999999) != "", "cannot overbet"); t.ok(Races.bet(r, hid, -5) != "", "no negative stake"); var m := Game.money; t.ok(Races.bet(r, hid, 100) == "", "bet"); t.ok(Game.money == m - 100, "stake taken"); t.ok(Races.payout(100, 3.5) == 350, "payout maths")
	var res := Races.sim(r).run_all().result(); for i in res.size(): if int(res[i].hid) == hid: var x = res[i]; res.remove_at(i); res.push_front(x); break
	for i in res.size(): res[i].place = i + 1
	Races.settle(r, res); t.ok(Game.money == m - 100 + Races.payout(100, o[hid]), "winning bet paid once"); reconciled("bet")
func test_odds_track_results() -> void:
	Game.new_game(7); var fav := 0; var c := 0
	for i in 30:
		var r := Races.make("local", 3); var o := Races.odds(r); var res := Races.sim(r).run_all(.1).result(); c += 1; var best: int = o.keys()[0]
		for k in o: if o[k] < o[best]: best = k
		fav += int(int(res[0].hid) == best)   # clearly above chance, far from always
	t.ok(fav >= 8 and fav <= 27, "favourite wins %d/30" % fav)
func test_training() -> void:
	Game.new_game(8); var h := starter(); h.cond.energy = 100.0; var a: float = h.attrs.speed; var g := Care.train(h, "speed"); t.ok(g.gain > 0 and h.attrs.speed > a, "training improves"); t.ok(Care.train(h, "speed").has("err"), "once a day")
	for i in 200: h.trained_day = -1; h.cond.energy = 100.0; h.injury = {}; Care.train(h, "speed")
	t.ok(h.attrs.speed <= h.potential.speed + .001, "respects the cap"); h.trained_day = -1; h.cond.energy = 20.0; var b: float = h.attrs.stamina; Care.train(h, "stamina"); t.ok(h.attrs.stamina == b, "overtraining gains nothing")
func test_breeding() -> void:
	Game.new_game(9); Game.money = 50000; Game.pay(-0, "", ""); var m := Horse.generate(R(1), 60, "arabian", 4, 0); m.sex = "mare"; var s := Horse.generate(R(2), 60, "quarter", 4, 0); s.sex = "stallion"; Game.own(m); Game.own(s); t.ok(Breeding.breed(s, m) != "", "needs a barn")
	Game.buildings.append({"id": 999, "type": "breeding", "x": 30, "y": 30, "rot": 0, "ready": 0}); for h in [m, s]: h.cond.health = 90.0
	t.ok(Breeding.breed(s, m) == "", "bred"); t.ok(Breeding.breed(s, m) != "", "no repeat"); m.cond.fed = 100.0; var c := Game.horses.size(); for i in 9: Game.day += 1; Breeding.morning()
	t.ok(Game.horses.size() == c + 1, "one foal"); var f: Horse = Game.horses[-1]; t.ok(f.sire == s.id and f.dam == m.id, "parents linked"); t.ok(Breeding.related(f, m), "relatedness found"); Game.horses.erase(m); t.ok(Game.registry.has(str(m.id)) and int(Game.registry[str(f.id)].dam) == m.id, "pedigree survives sale"); f.dam = 5; Game.register(f); t.ok(int(Game.registry[str(f.id)].dam) == m.id, "parentage not overwritten")
	var a := s; var b := m; var r := R(4)   # selective breeding over 12 generations stays bounded
	for g in 12:
		var best: Array = range(6).map(func(_i): return Breeding.make_foal(a, b, r, 0)); best.sort_custom(func(x, y): return x.potential_overall() > y.potential_overall()); a = best[0]; b = best[1]
	t.ok(a.potential_overall() < 93, "no runaway stats (%.0f)" % a.potential_overall()); t.ok(a.potential_overall() > 62, "selection still pays (%.0f)" % a.potential_overall())
func test_coat_genetics() -> void:
	var r := R(1); var seen := {}
	for i in 3000: var br: String = Db.breeds.keys()[i % Db.breeds.size()]; var g := Genetics.random_genes(br, r); for a in [0, 100, 400]: var c := Genetics.coat(g, a); seen[c] = true; if not Db.coats.has(c): t.ok(false, "coat exists " + c)
	t.ok(seen.size() >= 11, "variety of coats (%d)" % seen.size()); var ch := {"E": [0, 0], "A": [1, 1], "Cr": [0, 0], "D": [0, 0], "G": [0, 0], "TO": [0, 0], "LP": [0, 0], "face": [.1, .1], "legs": [0.0, 0.0, 0.0, 0.0], "seed": 1}
	for i in 50: t.ok(Genetics.coat(Genetics.cross(ch, ch, r), 0) in ["chestnut", "liver"], "chestnut x chestnut is chestnut")
func test_buildings() -> void:
	Game.new_game(10); starter(); t.ok(Ranch.build("shed", 0, 0, 0) != "" if Db.buildings.has("shed") else true, ""); t.ok(Ranch.build("feed", 15, 14, 0) != "", "no overlap"); t.ok(Ranch.build("feed", 1, 1, 0) != "", "inside land"); var m := Game.money; t.ok(Ranch.build("feed", 30, 12, 0) == "", "build"); t.ok(Game.money == m - int(Db.buildings.feed.cost), "charged once"); t.ok(not Ranch.has("feed"), "takes a day"); Game.advance(24); t.ok(Ranch.has("feed"), "then opens")
	for b in Game.buildings: if b.type == "stable1": t.ok(Ranch.demolish(b) != "", "stalls protected"); break
	reconciled("building")
func test_equipment() -> void:
	Game.new_game(11); var h := starter(); t.ok(Market.equip(h, "hay") != "", "feed is not wearable"); t.ok(Market.equip(h, "cloth_gold") != "", "must own"); Game.owned["cloth_gold"] = true; t.ok(Market.equip(h, "cloth_gold") == "" and h.equip.cloth == "cloth_gold", "equips to its slot"); var g := Horse.from_dict(JSON.parse_string(JSON.stringify(h.to_dict()))); t.ok(g.equip.cloth == "cloth_gold", "equipment saved")
func test_auction() -> void:
	var o := []
	for k in 2: Game.new_game(12); Game.horses.clear(); Market.new_auction(); var log := range(60).map(func(_i): return Market.room()); o.append(JSON.stringify(log) + str(Game.auction.bid)); 
	t.ok(o[0] == o[1], "auction reproducible"); Game.new_game(13); starter(); Game.money = 100; Market.new_auction(); Game.auction.bid = 500; t.ok(Market.bid() != "", "cannot bid beyond funds"); var c := Game.horses.size(); Game.money = 90000; Game.auction.bid = 0
	for i in 200: if Game.auction.done: break
	while not Game.auction.done: Market.bid(); Market.room()
	t.ok(Game.horses.size() == c + 1, "won exactly one horse"); Market.room(); t.ok(Game.horses.size() == c + 1, "resolves once")
func test_calendar_events_once() -> void:
	Game.new_game(14); starter(); var days := []; var f := func(d: int) -> void: days.append(d)
	Game.day_started.connect(f); Game.paused = false; for i in 400: Game.advance(.7); Game.paused = false
	Game.day_started.disconnect(f); var u := {}; for d in days: u[d] = true
	t.ok(u.size() == days.size() and days.size() >= 11, "each day starts once (%d)" % days.size()); reconciled("280 hours")
func test_economy_journeys() -> void:   ## simple bot careers: care daily, race when fit
	var stuck := 0; var ends := []
	for s in 5:
		Game.new_game(100 + s); var h := Horse.generate(R(s + 20), 32, "", 3, 0); Game.own(h); var low := 99999
		for d in 28:
			Game.advance(24 - Game.time + 6.0); Game.paused = false; for q: Horse in Game.horses: Care.feed(q, "hay"); Care.groom(q); if q.cond.energy > 62 and d % 3 == 0: Care.train(q, "speed")
			for k in ["hay", "groom"]: if int(Game.items.get(k, 0)) < 3 and Game.money > 100: Market.buy_item(k, 6)
			for r in Game.races.duplicate():
				if int(r.day) == Game.day and h.cond.energy > 70 and Races.why_not(r, h) == "" and r.tier in ["village", "local"]: Races.enter(r, h); Races.settle(r, Races.sim(r).run_all(.1).result()); break
			low = mini(low, Game.money)
		ends.append(Game.money); stuck += int(Game.money < 0 and Game.loan >= int(Db.econ.loan_max)); reconciled("career %d" % s)
	print("  balances after a year: ", ends); t.ok(stuck == 0, "no unrecoverable careers")

# ------------------------------------------------------------------ presentation layer
func _src() -> String:
	var o := ""; for d in ["core", "race", "ranch", "ui", ""]: for f in DirAccess.get_files_at("res://game/" + d): if f.ends_with(".gd"): o += FileAccess.get_file_as_string("res://game/%s/%s" % [d, f] if d != "" else "res://game/" + f) + "\n"
	return o
func test_every_referenced_sound_and_icon_exists() -> void:
	var s := _src(); var n := 0
	for q in [["sfx\\(\"([a-z_0-9]+)\"", "res://assets/audio/sfx/%s.wav"], ["play_music\\(\"([a-z_]+)\"", "res://assets/audio/music/%s.wav"], ["UI\\.icon\\(\"([a-z_]+)\"", "res://assets/art/exports/individual/i_%s_body.png"], ["Art\\.ui\\(\"([a-z_]+)\"", "res://assets/art/exports/ui/%s.png"]]:
		var r := RegEx.create_from_string(q[0])
		for m in r.search_all(s): n += 1; t.ok(ResourceLoader.exists(q[1] % m.get_string(1)), "missing " + q[1] % m.get_string(1))
	for i in Db.items: t.ok(Db.sprites.has("i_" + i.icon), "item icon " + i.icon)
	for b in Db.buildings: t.ok(Db.sprites.has("i_" + Db.buildings[b].icon), "building icon " + b); t.ok(b == "paddock" or Db.sprites.has(b) or Db.sprites.has(b + "_r0") and Db.sprites.has(b + "_r1"), "building art " + b)
	for r in Db.staff: t.ok(Db.sheets.has(r), "staff art " + r)
	t.ok(n > 40, "scan found references")
func test_horse_sheets_cover_every_state() -> void:
	for b in Db.breeds:
		for g in RaceHorse.STRIDE: t.ok(Db.sheets[b + "_race"].clips.has(g), b + " race " + g)
		for d in Actor.DIRS: for s in ["idle", "graze", "walk", "trot"]: t.ok(Db.sheets[b + "_ranch"].clips.has(s + "_" + d), "%s ranch %s_%s" % [b, s, d])
	for d in Actor.DIRS: t.ok(Db.sheets.foal_ranch.clips.has("walk_" + d), "foal " + d)
func test_iso_maths() -> void:
	for p in [Vector2(3, 7), Vector2(20.5, 11.25)]: t.ok(RanchWorld.uniso(RanchWorld.iso(p)).distance_to(p) < .001, "iso roundtrip")
	t.ok(Actor.dir_of(Vector2(1, 0)) == "se" and Actor.dir_of(Vector2(1, -1)) == "e" and Actor.dir_of(Vector2(-1, -1)) == "n" and Actor.dir_of(Vector2(0, 1)) == "sw", "facing follows travel")
func test_every_window_opens_in_empty_and_busy_games() -> void:
	var shell: Node = load("res://game/main.tscn").instantiate(); t.root.add_child(shell); t.ok(shell.title != null, "title shows")
	for busy in [false, true]:
		Game.new_game(77)
		if busy:
			Game.money = 40000; for i in 3: Game.own(Horse.generate(R(i + 3), 42, "", 3, Game.day))
			for b in [["breeding", 30, 10], ["tack", 33, 16], ["staff", 22, 10]]: Ranch.build(b[0], b[1], b[2], 0)
			for i in 6: Game.paused = false; Game.advance(24.0)
			Market.hire(0); Market.new_auction()
		shell.enter_ranch()
		for id in shell.PANELS:
			shell.open(id); t.ok(shell.panel is GamePanel and shell.panel.body.get_child_count() > 0, "%s opens (busy %s)" % [id, busy])
			for tab in shell.panel.tabs: shell.panel.tab = tab; shell.panel.refresh(); t.ok(shell.panel.body.get_child_count() > 0, "%s / %s has content (busy %s)" % [id, tab, busy])
		shell.close(); t.ok(Game.locks == 0, "closing releases the clock")
	shell.free()
func test_minimap_matches_track() -> void:
	Game.new_game(5); var r := Races.make("local", 1); var m := Minimap.new(); m.sim = Races.sim(r); m.size = Vector2(500, 330); var a := m.point(m.sim.distance - 1, 0); var b := m.point(m.sim.distance, 0)
	t.ok(a.distance_to(b) < 3, "finish is continuous"); t.ok(m.point(0, 0).distance_to(m.point(float(Db.race.loop), 0)) < .01, "one lap returns to the start"); var ok := true
	for s in range(0, int(Db.race.loop), 5): var p := m.point(s, 7); ok = ok and Rect2(0, 40, 500, 290).has_point(p)
	t.ok(ok, "course stays inside the map card"); m.free()
