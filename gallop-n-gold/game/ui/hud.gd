class_name Hud extends Control
## Always-on ranch interface: purse, clock, goals, next event, navigation and toasts.
var shell: Node; var w := {}; var toasts: Container; var goals: Container; var nextc: Container; var tip: Label; var speeds: Array = []; var last := ""
const NAV := [["horses", "Horses", "horse"], ["racing", "Racing", "race"], ["market", "Market", "market"], ["breeding", "Breeding", "breeding"], ["build", "Build", "build"], ["staff", "Staff", "staff"], ["finance", "Finance", "finance"], ["silks", "Silks", "silks"]]
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; w.name = UI.label("", 26, UI.CREAM, true); w.money = UI.label("", 38, UI.GOLD, true); w.rep = UI.label("", 24, UI.CREAM); w.stalls = UI.label("", 24, UI.CREAM)
	var tl := UI.card(UI.row([UI.icon("coin", 50), w.money, UI.gap(), UI.icon("star", 34, "Reputation opens bigger races."), w.rep, UI.icon("horse", 38, "Stalls in use."), w.stalls], 10), "panel", 22); tl.position = Vector2(20, 14); tl.custom_minimum_size.x = 520; add_child(tl)
	w.date = UI.label("", 24, UI.DIM); w.time = UI.label("", 38, UI.CREAM, true); w.time.custom_minimum_size.x = 104; var sp := UI.row([], 4)
	for q in [["II", 0], ["1x", 1], ["2x", 2], ["4x", 4]]: var b := UI.button(q[0], func(): shell.set_speed(q[1]), "btn", 22); b.custom_minimum_size.x = 58; b.tooltip_text = "Pause" if q[1] == 0 else "Speed " + q[0]; b.focus_mode = FOCUS_NONE; sp.add_child(b); speeds.append([b, q[1]])
	w.sleep = UI.button("Next day", func(): shell.sleep(), "gold", 22, "moon"); w.sleep.tooltip_text = "Skip to tomorrow morning. Stops if one of your races is due."; w.sleep.focus_mode = FOCUS_NONE; var tc := UI.card(UI.row([w.time, w.date, sp, w.sleep], 14), "panel", 20); tc.position = Vector2(560, 14); add_child(tc); w.clock = tc
	w.bell = UI.button("", func(): shell.open("notes"), "btn", 24, "bell"); w.gear = UI.button("", func(): shell.open("settings"), "btn", 24, "settings"); var tr := UI.card(UI.row([w.bell, w.gear], 8), "panel", 18); tr.resized.connect(func(): tr.position = Vector2(1900 - tr.size.x, 14)); add_child(tr); tr.position.x = 1690; w.tr = tr
	var nav := UI.row([], 8); for n in NAV: var b := UI.button(n[1], func(): shell.open(n[0]), "btn", 24, n[2]); b.custom_minimum_size = Vector2(176, 66); nav.add_child(b)
	var nc := UI.card(nav, "panel", 16); add_child(nc); w.nav = nc; nc.position = Vector2(192, 972); goals = UI.col([], 6); var gc := UI.card(goals, "hud", 18); gc.position = Vector2(20, 112); gc.custom_minimum_size.x = 380; add_child(gc); w.goals = gc
	nextc = UI.col([], 6); var x := UI.card(nextc, "hud", 18); x.position = Vector2(1480, 112); x.custom_minimum_size.x = 420; add_child(x); w.next = x
	toasts = UI.col([], 8); toasts.position = Vector2(660, 108); toasts.custom_minimum_size.x = 600; toasts.mouse_filter = MOUSE_FILTER_IGNORE; toasts.z_index = 50; add_child(toasts)
	tip = UI.label("", 24, UI.CREAM, true); tip.add_theme_color_override("font_outline_color", Color("1c1028")); tip.add_theme_constant_override("outline_size", 10); tip.mouse_filter = MOUSE_FILTER_IGNORE; add_child(tip); Game.changed.connect(refresh); refresh()
const GOALS := [["Enter a race", "racing"], ["Finish a race", "racing"], ["Win a race", "racing"], ["Add a building", "build"], ["Own three horses", "market"], ["Reach 60 reputation", "racing"], ["Hire someone", "staff"], ["Raise a foal", "breeding"], ["Win a Regional Cup", "racing"], ["Reach 560 reputation", "racing"], ["Win the Gold Cup", "racing"]]
func done(i: int) -> bool:
	match i:
		0: return Game.flags.get("entered", false)
		1: return Game.flags.get("raced", false)
		2: return Game.stats.wins > 0
		3: return Game.buildings.size() > 7
		4: return Game.horses.size() >= 3
		5: return Game.rep >= 60
		6: return not Game.staff.is_empty()
		7: return Game.stats.foals > 0
		8: return Game.horses.any(func(h): return h.history.any(func(e): return e.tier == "regional" and int(e.place) == 1))
		9: return Game.rep >= 560
	return not Game.trophies.is_empty()
func refresh() -> void:
	if not is_inside_tree(): return
	w.money.text = Db.money(Game.money); w.money.add_theme_color_override("font_color", UI.GOLD if Game.money >= 0 else UI.BAD); w.rep.text = str(Game.rep); w.stalls.text = "%d/%d" % [Game.horses.size(), Ranch.capacity()]; var n := Game.notes.filter(func(x): return not x.read).size(); w.bell.text = str(n) if n > 0 else ""
	var key := ""; var show_ := []; for i in GOALS.size(): if not done(i) and show_.size() < 3: show_.append(i); key += str(i) + ","
	var up := {}; for r in Game.races: if int(r.entry) != 0 and not r.done and (up.is_empty() or int(r.day) < int(up.day)): up = r
	key += str(up.get("id", 0)) + str(Game.day) + str(Game.auction.get("done", true)) + str(Game.time >= 14); if key == last: return
	last = key; UI.clear(goals); goals.add_child(UI.label("Next goals", 24, UI.GOLD, true))
	for i in show_: var g: Array = GOALS[i]; var b := UI.button(g[0], func(): shell.open(g[1]), "btn", 22); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; goals.add_child(b)
	if show_.is_empty(): goals.add_child(UI.label("Every goal met. The ranch is yours to enjoy.", 22, UI.CREAM, false, true))
	w.goals.reset_size(); UI.clear(nextc); nextc.add_child(UI.label("Coming up", 24, UI.GOLD, true))
	if not up.is_empty(): var h := Game.horse(int(up.entry)); nextc.add_child(UI.click_card(UI.row([Portrait.make(h, Vector2(66, 66), true), UI.grow(UI.col([UI.label(up.name, 24, UI.CREAM, true), UI.label("%s, %s at 14:00" % [h.name, Races.when(int(up.day))], 20, UI.DIM)], 0))], 10), func(): shell.open("racing", str(up.id))))
	else: nextc.add_child(UI.label("No race entered.", 22, UI.DIM))
	if not Game.auction.is_empty() and not Game.auction.done: nextc.add_child(UI.button("Auction today until 20:00", func(): shell.open("market", "auction"), "gold", 22, "bell"))
	var due := 7 - Game.day % 7; nextc.add_child(UI.label("Bills of %s in %d day%s" % [Db.money(Game.upcoming_costs().total), due, "" if due == 1 else "s"], 21, UI.DIM)); w.next.reset_size()
func _process(_d: float) -> void:
	if not Game.active: return
	w.time.text = "%02d:%02d" % [int(Game.time), int(fposmod(Game.time, 1.0) * 6) * 10]; w.date.text = Ranch.date_text(Game.day)
	for s in speeds: var on: bool = s[1] == (0 if Game.paused else Game.speed); if not s[0].has_meta("on") or s[0].get_meta("on") != on: s[0].set_meta("on", on); s[0].add_theme_stylebox_override("normal", UI.box("gold" if on else "btn", 9, 14, 10)); s[0].add_theme_color_override("font_color", UI.INK if on else UI.CREAM)
	var v: RanchView = shell.ranch; tip.text = ""
	if v and v.build.is_empty() and shell.panel == null and shell.modal == null and get_viewport().gui_get_hovered_control() == v:
		var x: Variant = v.world.hover
		if x is Actor and is_instance_valid(x) and x.horse: tip.text = "%s  (%d%% ready)" % [x.horse.name, roundi(x.horse.readiness() * 100)]
		elif x is Dictionary: tip.text = Db.buildings[x.type].name + ("" if Ranch.is_ready(x) else "  (ready tomorrow)")
		tip.position = v.hover_pos + Vector2(22, -34)
func toast(s: String, ic := "star", bad := false) -> void:
	while toasts.get_child_count() > 3: var o := toasts.get_child(0); toasts.remove_child(o); o.queue_free()
	var c := UI.card(UI.row([UI.icon(ic, 38), UI.label(s, 24, UI.CREAM, false, true)], 12), "card_sel" if not bad else "card_hover", 14); c.mouse_filter = MOUSE_FILTER_IGNORE; toasts.add_child(c); var t := c.create_tween(); if not Settings.data.reduced_motion: c.modulate.a = 0; t.tween_property(c, "modulate:a", 1.0, .15)
	t.tween_interval(3.6 + s.length() * .03); t.tween_property(c, "modulate:a", 0.0, .4); t.tween_callback(c.queue_free)
