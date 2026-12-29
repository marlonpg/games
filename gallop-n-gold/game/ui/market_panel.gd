extends GamePanel
var idx := 0; var log_: Array = []; var beat := 0.0
func _init() -> void: title = "Market"; ic = "market"; tabs = ["Horses", "Auction", "Supplies", "Tack"]
func _ready() -> void:
	if arg == "auction": tab = "Auction"
	elif arg == "supplies": tab = "Supplies"
	super()
func build() -> void:
	match tab:
		"Horses": _horses()
		"Auction": _auction()
		"Supplies": _shop(["feed", "treat", "care"])
		"Tack": _shop(["tack"])
static func band(v: float) -> String: return ["Very low", "Low", "Modest", "Fair", "Good", "Very good", "Excellent", "Superb"][clampi(int(v / 12.5), 0, 7)]
static func sheet(h: Horse, known: bool) -> Control:   ## what a buyer may see: bands, or numbers after a pre-purchase check
	var c := UI.col([], 6)
	for k in Db.ATTRS: var n := UI.label(Db.ATTR_NAME[k], 23); n.custom_minimum_size.x = 150; var b := UI.bar(h.attrs[k] if known else floorf(h.attrs[k] / 12.5) * 12.5 + 6, 100, UI.BLUE if known else Color("7c7094"), 200, 20); b.size_flags_vertical = SIZE_SHRINK_CENTER; var v := UI.label("%d" % roundi(h.attrs[k]) if known else band(h.attrs[k]), 22, UI.CREAM, true); v.custom_minimum_size.x = 104; c.add_child(UI.row([n, UI.grow(b), v], 10))
	return c
func _horses() -> void:
	if Game.market.is_empty(): body.add_child(UI.label("No horses for sale today. New sellers arrive every three days.", 26, UI.DIM)); return
	idx = clampi(idx, 0, Game.market.size() - 1); var g := UI.grid(2, [], 10)
	for i in Game.market.size(): var m: Dictionary = Game.market[i]; var h := Horse.from_dict(m.horse); var c := UI.click_card(UI.row([Portrait.make(h, Vector2(96, 96), true), UI.grow(UI.col([UI.label(h.name, 24, UI.CREAM, true), UI.label("%s, %s" % [Db.breeds[h.breed].name, h.age_text(Game.day)], 20, UI.DIM), UI.label(Db.money(m.price), 26, UI.GOLD if Game.can_pay(int(m.price)) else UI.BAD, true)], 0))], 12), func(): idx = i; refresh(), i == idx); c.custom_minimum_size.x = 390; g.add_child(c)
	var m: Dictionary = Game.market[idx]; var h := Horse.from_dict(m.horse); var v := UI.col([Portrait.make(h, Vector2(700, 330)), UI.row([UI.label(h.name, 34, UI.CREAM, true), tag(h.coat_text(Game.day), UI.BLUE), tag(h.sex.capitalize(), UI.DIM), tag(h.temperament, UI.DIM)], 10), UI.label(h.hint, 23, UI.GOLD), sheet(h, m.inspected)], 10); UI.grow(v)
	if m.inspected: v.add_child(UI.label("Vet's note: could grow to around %d overall. Health %d%%." % [roundi(h.potential_overall() / 5) * 5, roundi(h.cond.health)], 22, UI.GOOD))
	var i := idx; var r := UI.row([UI.gap(), UI.button("Buy for %s" % Db.money(m.price), func(): _buy(i), "gold", 26, "coin")], 10)
	if not m.inspected: var b := UI.button("Have it checked, %s" % Db.money(Db.econ.inspect_fee), func(): act(Market.inspect(i), "", "good"), "btn", 24, "medkit"); r.add_child(b); r.move_child(b, 0)
	v.add_child(r); var row := UI.row([g, v], 24); body.add_child(UI.label("%d of %d stalls used. Asking prices vary, so a check can find a bargain." % [Game.horses.size(), Ranch.capacity()], 22, UI.DIM)); body.add_child(row)
func _buy(i: int) -> void:
	var r := Market.buy(i); if r.has("err"): act(r.err); return
	Audio.sfx("coin"); shell.reveal(r.horse)
func _auction() -> void:
	var a := Game.auction
	if a.is_empty(): body.add_child(UI.label("The next auction is on %s. One promising horse goes under the hammer each week, and closes at 20:00." % Ranch.date_text(Game.day + posmod(5 - Game.day % 7, 7)), 26, UI.DIM, false, true)); return
	var h := Horse.from_dict(a.horse); var left := UI.col([Portrait.make(h, Vector2(720, 380)), UI.row([UI.label(h.name, 34, UI.CREAM, true), tag("%s %s" % [h.coat_text(Game.day), Db.breeds[h.breed].name], UI.BLUE), tag(h.sex.capitalize(), UI.DIM), tag(h.age_text(Game.day), UI.DIM)], 10), UI.label(h.hint, 23, UI.GOLD), sheet(h, false)], 10)
	var lead := UI.label("High bidder: %s" % (a.leader if a.leader != "" else "nobody yet"), 26, UI.GOOD if a.leader == "You" else UI.CREAM, true); var lines := UI.col([], 2); for s in log_.slice(-8): lines.add_child(UI.label(s, 23, UI.DIM))
	var right := UI.col([UI.label("Current bid", 24, UI.DIM), UI.label(Db.money(a.bid if a.bid > 0 else a.open), 76, UI.GOLD, true), lead, UI.label("You have %s." % Db.money(Game.money), 23, UI.DIM), well([lines])], 10); lines.custom_minimum_size.y = 260; UI.grow(right)
	if a.done: right.add_child(UI.label("Sold. Come back next week.", 28, UI.GOLD, true))
	else: var b := UI.button("Bid %s" % Db.money(Market.next_bid()), _bid, "gold", 34, "bell"); b.disabled = a.leader == "You"; right.add_child(b); right.add_child(UI.label("Rivals stop at a private limit. Decide yours before you start.", 21, UI.DIM, false, true))
	body.add_child(UI.row([left, right], 30))
func _bid() -> void: if act(Market.bid(), "", "bell"): log_.append("You bid %s" % Db.money(Game.auction.bid)); beat = 1.3
func _process(d: float) -> void:
	if beat <= 0: return
	beat -= d; if beat > 0: return
	var s := Market.room(); if s == "": return
	log_.append(s); Audio.sfx("hammer" if s.begins_with("Going") or s.begins_with("Sold") else "bell", -4); beat = 0.0 if Game.auction.done else 1.2; _later()
	if Game.auction.get("won", 0): var id: int = Game.auction.won; Game.auction.won = 0; shell.reveal(Game.horse(id))
func _exit_tree() -> void: if not log_.is_empty(): Market.resolve_auction_if_ignored()
func _shop(cats: Array) -> void:
	var tack := "tack" in cats; body.add_child(UI.label(("Looks only. Tack never changes a race." if Ranch.has("tack") else "Build a Tack Room to order custom tack.") if tack else ("Your Feed Store saves 20% on every order." if Ranch.has("feed") else "A Feed Store would make all of this 20% cheaper."), 23, UI.DIM)); var g := UI.grid(3, [], 12)
	for i in Db.items:
		if i.cat not in cats: continue
		var p := Market.item_price(i.id); var r := UI.row([], 6)
		if tack:
			if Game.owned.has(i.id): r.add_child(UI.label("Owned", 24, UI.GOOD, true))
			else: r.add_child(UI.button("Buy %s" % Db.money(p), func(): act(Market.buy_item(i.id), "Bought %s." % i.name, "coin"), "gold", 22))
		else:
			for n in [1, 5, 20]: r.add_child(UI.button("%d for %s" % [n, Db.money(p * n)], func(): act(Market.buy_item(i.id, n), "", "coin"), "gold" if n == 5 else "btn", 20))
		var cap := UI.label("" if tack else "In store: %d" % int(Game.items.get(i.id, 0)), 22, UI.GOLD); var c := UI.card(UI.col([UI.row([UI.icon(i.icon, 72), UI.grow(UI.col([UI.label(i.name, 26, UI.CREAM, true), cap], 0))], 12), UI.label(i.desc, 21, UI.DIM, false, true), r], 8), "card", 18); c.custom_minimum_size = Vector2(500, 190); g.add_child(c)
	body.add_child(UI.scroll(g))
