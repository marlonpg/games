extends GamePanel
var race := {}; var pick := 0; var runner := 0; var stake := 50
func _init() -> void: title = "Racing office"; ic = "race"; tabs = ["Races", "Calendar", "Results"]
func build() -> void:
	match tab:
		"Races": _races()
		"Calendar": _calendar()
		"Results": _results()
static func surface(r: Dictionary) -> String: return "%d m %s at %s" % [r.distance, r.surface, Db.course(r.course).name]
func _races() -> void:
	var open := Game.races.filter(func(r): return not r.done and int(r.day) >= Game.day); open.sort_custom(func(a, b): return int(a.day) * 1000 + Db.tiers.find(Db.tier(a.tier)) < int(b.day) * 1000 + Db.tiers.find(Db.tier(b.tier)))
	if arg != "": for r in open: if str(r.id) == arg: race = r
	arg = ""; if race.is_empty() or race not in open: race = open[0] if not open.is_empty() else {}
	if race.is_empty(): body.add_child(UI.label("No races are scheduled.", 28)); return
	var l := UI.col([], 6); var d := -1
	for r in open:
		if int(r.day) != d: d = int(r.day); l.add_child(UI.label("%s   %s" % [Races.when(d).left(1).to_upper() + Races.when(d).substr(1), Ranch.date_text(d)], 22, UI.GOLD, true))
		var t := Db.tier(r.tier); var c := ColorRect.new(); c.color = Color(t.color); c.custom_minimum_size = Vector2(8, 44); var lock := Game.rep < int(t.rep); var st := UI.label("Entered" if int(r.entry) != 0 else ("Rep %d" % t.rep if lock else Db.money(r.purse)), 22, UI.GOOD if int(r.entry) != 0 else (UI.BAD if lock else UI.CREAM), true)
		l.add_child(UI.click_card(UI.row([c, UI.grow(UI.col([UI.label(r.name, 24, UI.CREAM, true), UI.label("%d m %s" % [r.distance, r.surface], 20, UI.DIM)], 0)), st], 12), func(): race = r; pick = 0; runner = 0; refresh(), r == race))
	var s := UI.scroll(l); s.custom_minimum_size.x = 470; s.size_flags_horizontal = SIZE_FILL; var v := UI.col([], 12); UI.grow(v, true); var row := UI.row([s, v], 22); UI.grow(row, true); body.add_child(row); _detail(v)
func _detail(v: Container) -> void:
	var t := Db.tier(race.tier); var mine := Game.horse(int(race.entry)); var today: bool = int(race.day) == Game.day
	v.add_child(UI.row([UI.col([UI.label(race.name, 40, Color(t.color).lightened(.25), true), UI.label("%s %s" % [t.blurb, surface(race)], 23, UI.DIM)], 0), UI.gap(), _course()], 12)); var tiles := UI.row([], 10)
	for q in [["Runs", "%s, 14:00" % Races.when(int(race.day))], ["Purse", Db.money(race.purse)], ["Winner takes", Db.money(race.purse * Db.race.purse_split[0])], ["Entry fee", Db.money(race.fee) if race.fee > 0 else "Free"], ["Reputation", "+%d for a win" % t.rep_gain]]: tiles.add_child(UI.grow(well([UI.label(q[0], 19, UI.DIM), UI.label(q[1], 25, UI.CREAM, true)], 0, 14)))
	v.add_child(tiles); var o := Races.odds(race); var f := UI.col([], 5)
	for h: Horse in Races.field(race):
		var me := h.owner == "player"; var a := UI.label("%.1f" % o[h.id], 24, UI.GOLD, true); a.tooltip_text = "Odds: a $10 bet would return %s." % Db.money(Races.payout(10, o[h.id])); a.mouse_filter = MOUSE_FILTER_PASS; var q := UI.row([UI.swatch(Art.silks_of(h), 34), Portrait.make(h, Vector2(44, 44), true), UI.grow(UI.col([UI.label(h.name, 23, UI.GOLD if me else UI.CREAM, true), UI.label("%s   %d wins from %d" % [Game.ranch_name if me else h.owner, h.record.wins, h.record.runs], 18, UI.DIM)], 0)), a], 10)
		if me or mine or not today: f.add_child(UI.card(q, "card_sel" if me else "card", 10))
		else: f.add_child(UI.click_card(q, func(): pick = h.id; refresh(), pick == h.id))
	var left := UI.col([UI.label("The field, with odds", 24, UI.CREAM, true), UI.scroll(f)], 6); UI.grow(left, true); var right := UI.col([], 8); right.custom_minimum_size.x = 440; var r := UI.row([left, right], 18); UI.grow(r, true); v.add_child(r)
	if mine: _entered(right, mine)
	else: _enter(right); if today: _bet(right, o)
func _course() -> Control: var c := ColorRect.new(); c.color = Color("48944a") if race.surface == "turf" else Color("9c6c44"); c.custom_minimum_size = Vector2(54, 54); c.tooltip_text = race.surface.capitalize(); return c
func _entered(v: Container, h: Horse) -> void:
	v.add_child(UI.label("Your runner", 24, UI.CREAM, true)); v.add_child(Portrait.make(h, Vector2(430, 250))); v.add_child(UI.label("%s is %d%% ready." % [h.name, roundi(h.readiness() * 100)], 26, UI.heat(h.readiness() * 100), true)); v.add_child(UI.label(h.condition_note() if h.readiness() < .8 else "In fine shape. Keep them fed and rested until 14:00.", 22, UI.DIM, false, true))
	v.add_child(UI.button("Open profile", func(): shell.open("horses", str(h.id)), "btn", 22)); var back := int(race.fee) / 2 if int(race.day) > Game.day else 0
	v.add_child(UI.button("Withdraw", func(): shell.confirm("Withdraw %s?" % h.name, "You get %s of the entry fee back." % Db.money(back) if back > 0 else "There is no refund.", "Withdraw", func(): Races.withdraw(race); _later()), "red", 22))
func _enter(v: Container) -> void:
	v.add_child(UI.label("Enter a horse", 24, UI.CREAM, true)); var l := UI.col([], 6); var good: Horse = null
	for h: Horse in Game.horses:
		var e := Races.why_not(race, h); if e == "" and (runner == 0 or runner == h.id): good = h; runner = h.id
	for h: Horse in Game.horses:
		var e := Races.why_not(race, h); var k := UI.row([Portrait.make(h, Vector2(56, 56), true), UI.grow(UI.col([UI.label(h.name, 23, UI.CREAM if e == "" else UI.DIM, true), UI.label(e if e != "" else "Rating %d, %d%% ready" % [roundi(h.overall()), roundi(h.readiness() * 100)], 19, UI.BAD if e != "" else UI.DIM, false, true)], 0))], 10)
		l.add_child(UI.card(k, "well", 12) if e != "" else UI.click_card(k, func(): runner = h.id; refresh(), h.id == runner))
	v.add_child(UI.scroll(l)); if good == null: return
	var ch := RaceSim.win_chances(Races.field(race) + [good], race.distance); var c: float = ch[-1]; v.add_child(UI.label("Our read: %s" % ("a clear favourite" if c > .4 else ("a real chance" if c > .18 else ("an outsider" if c > .06 else "badly outclassed"))), 22, UI.heat(c * 250)))
	v.add_child(UI.button("Enter %s%s" % [good.name, " for %s" % Db.money(race.fee) if race.fee > 0 else ""], func(): act(Races.enter(race, good), "%s is in!" % good.name, "bell"), "gold", 26, "race"))
func _bet(v: Container, o: Dictionary) -> void:
	for b in Game.bets: if int(b.race) == int(race.id): v.add_child(well([UI.label("Your bet: %s on %s at %.1f" % [Db.money(b.amount), b.name, b.odds], 23, UI.GOLD, true, true), UI.label("Returns %s if it wins." % Db.money(Races.payout(int(b.amount), b.odds)), 21, UI.DIM)])); return
	if Game.time >= Db.econ.race_hour: return
	if not o.has(pick): v.add_child(UI.label("Or pick a horse in the field to place a bet with ranch money.", 21, UI.DIM, false, true)); return
	var cap := maxi(20, int(Game.money * Db.econ.bet_max_share)); stake = clampi(stake, 10, cap); var h := Races.rival(pick); var ch := UI.row([], 6); for d in [-50, -10, 10, 50]: ch.add_child(UI.button("%+d" % d, func(): stake = clampi(stake + d, 10, cap); refresh(), "btn", 20))
	v.add_child(well([UI.label("Bet on %s" % h.name, 24, UI.CREAM, true), stat("Stake", Db.money(stake)), ch, stat("Returns if it wins", Db.money(Races.payout(stake, o[pick])), UI.GOOD), UI.button("Place bet", func(): act(Races.bet(race, pick, stake), "Bet placed. Good luck!", "coin"), "gold", 24)]))
func _calendar() -> void:
	var y: int = Db.econ.year_days; var start := Game.day / y * y; body.add_child(UI.label("Year %d. Four weeks, four seasons." % (Game.day / y + 1), 24, UI.DIM)); var g := UI.grid(7, [], 8); UI.grow(g, true)
	for i in y:
		var d := start + i; var c := UI.col([UI.row([UI.label(Ranch.date_text(d).split(",")[0], 20, UI.GOLD if d == Game.day else UI.CREAM, true), UI.gap()], 4)], 2)
		for r in Game.races: if int(r.day) == d and int(r.entry) != 0: var h := Game.horse(int(r.entry)); c.add_child(UI.label("%s: %s" % [r.name, h.name if h else ""], 18, UI.GOOD, false, true))
		if d >= Game.day:
			if d % 7 == 0 and d > 0: c.add_child(UI.label("Weekly bills", 18, UI.BAD))
			if d % 7 == 5: c.add_child(UI.label("Auction", 18, UI.BLUE))
			if i == y - 1: c.add_child(UI.label("The Gold Cup", 18, UI.GOLD))
			for h: Horse in Game.horses:
				if not h.pregnant.is_empty() and int(h.pregnant.due) == d: c.add_child(UI.label("%s's foal is due" % h.name, 18, Color("f8b4c4"), false, true))
				if h.hoof_day + int(Db.econ.hoof_days) == d: c.add_child(UI.label("Farrier: %s" % h.name, 18, UI.DIM, false, true))
		var k := UI.card(c, "card_sel" if d == Game.day else ("well" if d < Game.day else "card"), 10); UI.grow(k, true); k.custom_minimum_size = Vector2(210, 160); g.add_child(k)
	body.add_child(g)
func _results() -> void:
	if Game.results.is_empty(): body.add_child(UI.label("No results yet. Races run every day at 14:00.", 26, UI.DIM)); return
	var l := UI.col([], 6)
	for r in Game.results:
		var top := []; for x in r.top: top.append("%s %s" % [UI.ordinal(int(x.place)), x.name])
		var d := UI.label(Ranch.date_text(int(r.day)), 21, UI.DIM); d.custom_minimum_size.x = 220; l.add_child(UI.card(UI.row([d, UI.grow(UI.col([UI.label("%s, %d m" % [r.name, r.distance], 24, UI.CREAM, true), UI.label("    ".join(top), 21, UI.DIM)], 0)), UI.label("You: %s" % UI.ordinal(int(r.player)) if int(r.player) > 0 else "", 26, UI.GOLD, true)], 14), "card", 12))
	body.add_child(UI.scroll(l))
