extends GamePanel
func _init() -> void: title = "Finance"; ic = "finance"; tabs = ["Overview", "Ledger"]
const NAMES := {"prize": "Prize money", "bets": "Betting", "entry": "Race entries", "horses": "Horse trading", "care": "Horse care", "wages": "Wages", "upkeep": "Upkeep", "supplies": "Supplies and tack", "building": "Building", "breeding": "Breeding", "loan": "Loan", "carried": "Carried forward"}
func build() -> void:
	if tab == "Ledger": _ledger(); return
	var c := Game.upcoming_costs(); var due := 7 - Game.day % 7; var tiles := UI.row([], 12)
	for q in [["Balance", Db.money(Game.money), UI.CREAM if Game.money >= 0 else UI.BAD], ["Next bills, in %d day%s" % [due, "" if due == 1 else "s"], Db.money(c.total), UI.CREAM if Game.money >= c.total else UI.BAD], ["Loan", Db.money(Game.loan), UI.CREAM], ["Horses worth", Db.money(Game.horses.reduce(func(a, h): return a + Market.value(h), 0)), UI.CREAM]]: tiles.add_child(UI.grow(well([UI.label(q[0], 21, UI.DIM), UI.label(q[1], 40, q[2], true)], 0)))
	body.add_child(tiles); var ch := BalanceChart.new(); ch.custom_minimum_size = Vector2(900, 300); UI.grow(ch, true); var left := UI.col([UI.label("Balance over the last four weeks", 26, UI.CREAM, true), ch], 8); UI.grow(left, true); var cats := {}
	for l in Game.ledger: if int(l.day) > Game.day - 28 and l.cat != "carried": cats[l.cat] = int(cats.get(l.cat, 0)) + int(l.amount)
	var ks := cats.keys(); ks.sort_custom(func(a, b): return absi(cats[a]) > absi(cats[b])); var mx := 1; for k in ks: mx = maxi(mx, absi(cats[k]))
	var tb := UI.col([UI.label("Money in and out, last four weeks", 26, UI.CREAM, true)], 6); for k in ks.slice(0, 9): var n := UI.label(NAMES.get(k, k), 22, UI.DIM); n.custom_minimum_size.x = 190; var b := Diverge.new(); b.v = cats[k] / float(mx); b.custom_minimum_size = Vector2(190, 20); b.size_flags_vertical = SIZE_SHRINK_CENTER; var v := UI.label(("+" if cats[k] > 0 else "") + Db.money(cats[k]), 23, UI.CREAM, true); v.custom_minimum_size.x = 100; v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; tb.add_child(UI.row([n, UI.grow(b), v], 10))
	if ks.is_empty(): tb.add_child(UI.label("Nothing yet.", 23, UI.DIM))
	tb.custom_minimum_size.x = 580; var r := UI.row([left, tb], 24); UI.grow(r, true); body.add_child(r); var L := UI.row([UI.col([UI.label("Weekly bills", 24, UI.CREAM, true), UI.label("Wages %s,  board %s,  stables %s,  interest %s" % [Db.money(c.wages), Db.money(c.horses), Db.money(c.stables), Db.money(c.loan)], 22, UI.DIM)], 0), UI.gap(), UI.label("Loan: 5% interest a week, up to " + Db.money(Db.econ.loan_max), 21, UI.DIM)], 10)
	var b1 := UI.button("Borrow $1,000", func(): act("" if Game.borrow(1000) else "The bank will not lend more.", "The bank has paid out $1,000.", "coin"), "btn", 22); b1.disabled = Game.loan + 1000 > Db.econ.loan_max; var b2 := UI.button("Repay $1,000" if Game.loan > 1000 else "Repay %s" % Db.money(Game.loan), func(): act("" if Game.repay(1000) else "Not enough money.", "", "coin"), "green", 22); b2.disabled = Game.loan == 0; L.add_child(b1); L.add_child(b2); body.add_child(UI.card(L, "card", 18))
func _ledger() -> void:
	var l := UI.col([], 4)
	for i in range(Game.ledger.size() - 1, maxi(-1, Game.ledger.size() - 121), -1): var e: Dictionary = Game.ledger[i]; var d := UI.label(Ranch.date_text(int(e.day)), 21, UI.DIM); d.custom_minimum_size.x = 230; var a := UI.label(("+" if e.amount > 0 else "") + Db.money(e.amount), 24, UI.GOOD if e.amount > 0 else UI.CREAM, true); a.custom_minimum_size.x = 140; a.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; var b := UI.label(Db.money(e.balance), 22, UI.DIM); b.custom_minimum_size.x = 150; b.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; l.add_child(UI.card(UI.row([d, UI.grow(UI.label(e.text, 23)), UI.label(NAMES.get(e.cat, e.cat), 20, UI.DIM), a, b], 14), "card", 10))
	if Game.ledger.is_empty(): l.add_child(UI.label("No transactions yet.", 24, UI.DIM))
	body.add_child(UI.scroll(l))
class Diverge extends Control:   ## bar left of centre for money out, right for money in; the signed number sits beside it
	var v := 0.0
	func _draw() -> void: var m := roundf(size.x / 2); draw_rect(Rect2(m - 1, 0, 2, size.y), Color("5c5070")); var w := roundf(absf(v) * (m - 4)); draw_rect(Rect2(m + 2 if v > 0 else m - 2 - w, 2, w, size.y - 4), UI.BLUE if v > 0 else Color("dc8c58"))
class BalanceChart extends Control:   ## one series, end label, crosshair on hover; the Ledger tab is the table view
	var pts: Array = []; var hov := -1
	func _ready() -> void:
		var by := {}; for l in Game.ledger: by[int(l.day)] = int(l.balance)
		var v: int = Db.econ.start_money if Game.ledger.is_empty() else int(Game.ledger[0].balance) - int(Game.ledger[0].amount)
		for d in range(0, Game.day + 1): v = by.get(d, v); if d > Game.day - 28: pts.append([d, v])
		if pts.size() == 1: pts.push_front([pts[0][0] - 1, v])
	func _gui_input(e: InputEvent) -> void: if e is InputEventMouseMotion: hov = clampi(roundi((e.position.x - 90) / (size.x - 210) * (pts.size() - 1)), 0, pts.size() - 1); queue_redraw()
	func _notification(w: int) -> void: if w == NOTIFICATION_MOUSE_EXIT: hov = -1; queue_redraw()
	func _draw() -> void:
		draw_style_box(UI.box("well", 9, 0), Rect2(Vector2.ZERO, size)); var hi := 1000.0; var lo := 0.0; for p in pts: hi = maxf(hi, p[1]); lo = minf(lo, p[1])
		var step := pow(10, floorf(log(hi - lo) / log(10)))
		while (hi - lo) / step > 4: step *= 2
		hi = ceilf(hi / step) * step; lo = floorf(lo / step) * step
		var X := func(i: int) -> float: return 90 + (size.x - 210) * i / maxf(1, pts.size() - 1)
		var Y := func(v: float) -> float: return 24 + (size.y - 72) * (1 - (v - lo) / (hi - lo))
		var g := lo
		while g <= hi + .1: draw_line(Vector2(90, Y.call(g)), Vector2(size.x - 120, Y.call(g)), Color(1, 1, 1, .18 if g == 0 else .07), 2); draw_string(UI.F, Vector2(8, Y.call(g) + 7), Db.money(g), HORIZONTAL_ALIGNMENT_RIGHT, 74, UI.fs(18), UI.DIM); g += step
		var L := PackedVector2Array(); for i in pts.size(): L.append(Vector2(X.call(i), Y.call(pts[i][1])))
		draw_polyline(L, UI.BLUE, 3); draw_circle(L[-1], 6, Color("1a1428")); draw_circle(L[-1], 5, UI.BLUE); draw_string(UI.H, L[-1] + Vector2(12, 7), Db.money(pts[-1][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(22), UI.CREAM)
		for i in [0, pts.size() - 1]: draw_string(UI.F, Vector2(X.call(i) - 100, size.y - 12), Ranch.date_text(maxi(0, pts[i][0])).split(",")[0], HORIZONTAL_ALIGNMENT_CENTER, 200, UI.fs(18), UI.DIM)
		if hov >= 0 and hov < pts.size(): var q: Vector2 = L[hov]; draw_line(Vector2(q.x, 20), Vector2(q.x, size.y - 44), Color(1, 1, 1, .35), 2); draw_circle(q, 6, UI.CREAM); var tx := "%s: %s" % [Ranch.date_text(maxi(0, pts[hov][0])).split(",")[0], Db.money(pts[hov][1])]; var bx := Rect2(clampf(q.x - 110, 0, size.x - 220), maxf(4, q.y - 54), 220, 38); draw_style_box(UI.box("card_sel", 9, 0), bx); draw_string(UI.F, bx.position + Vector2(0, 27), tx, HORIZONTAL_ALIGNMENT_CENTER, 220, UI.fs(20), UI.CREAM)
