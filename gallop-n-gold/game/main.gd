extends Node
## The shell: owns the current scene (title, ranch, race) and every window or moment shown over it.
const PANELS := {"horses": "horses_panel", "racing": "racing_panel", "market": "market_panel", "breeding": "breeding_panel", "finance": "finance_panel", "staff": "staff_panel", "silks": "silks_panel", "settings": "settings_panel", "notes": "notes_panel"}
var ranch: RanchView; var hud: Hud; var panel: Control; var modal: Control; var race: RaceView; var title: Control; var layer: Control; var fade: ColorRect; var playing := false; var starters: Array = []; var queue: Array = []; var locked_panel := false; var mood_t := 0.0; var asleep := false
func _ready() -> void:
	randomize(); layer = Control.new(); layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); layer.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.theme = UI.theme(); add_child(layer); fade = ColorRect.new(); fade.color = Color("140c18"); fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); fade.mouse_filter = Control.MOUSE_FILTER_IGNORE; fade.modulate.a = 0; fade.z_index = 100; add_child(fade)
	Input.set_custom_mouse_cursor(Art.ui("cursor")); Input.set_custom_mouse_cursor(Art.ui("cursor"), Input.CURSOR_POINTING_HAND); Settings.changed.connect(_scale); Game.race_due.connect(func(_r): _due.call_deferred()); Game.notified.connect(func(n): if playing: toast(n.text, n.icon, not n.urgent)); Game.event.connect(func(k, d): queue.append([k, d]); _moments.call_deferred()); Game.day_started.connect(_dawn)
	if OS.has_environment("GNG_SHOT"): var s: Node = load("res://game/shot.gd").new(); s.shell = self; add_child(s); return
	to_title()
func _scale() -> void: UI._theme = null; layer.theme = UI.theme()
func _put(c: Control) -> void: layer.add_child(c)
func fade_do(f: Callable) -> void:
	var t := create_tween(); fade.mouse_filter = Control.MOUSE_FILTER_STOP; t.tween_property(fade, "modulate:a", 1.0, .22); t.tween_callback(f); t.tween_interval(.08); t.tween_property(fade, "modulate:a", 0.0, .35); t.tween_callback(func(): fade.mouse_filter = Control.MOUSE_FILTER_IGNORE)
func _clear() -> void:
	close(); for x in [ranch, hud, race, title, modal]: if x and is_instance_valid(x): x.queue_free()
	ranch = null; hud = null; race = null; title = null; modal = null

# ------------------------------------------------------------------ title and new game
func to_title() -> void:
	_clear(); playing = false; Game.new_game(7); Game.time = 18.7; var r := RandomNumberGenerator.new(); r.seed = 4
	for b in ["paint", "thoroughbred", "appaloosa"]: var h := Horse.generate(r, 40, b, 4); h.turnout = b != "thoroughbred"; Game.own(h)
	for b in [["pen", 29, 22, 0], ["feed", 28, 14, 0], ["staff", 22, 10, 0], ["windmill", 11, 14, 0], ["oak0", 20, 12, 0], ["maple0", 13, 18, 0], ["breeding", 30, 11, 0], ["lamp", 28, 20, 0], ["lamp", 20, 24, 0], ["flowers0", 20, 17, 0]]: Game.buildings.append({"id": Game.new_id(), "type": b[0], "x": b[1], "y": b[2], "rot": b[3], "ready": 0})
	Game.silks = {"design": "sash", "a": "3c60bc", "b": "f4c840", "cap": "f4c840"}; ranch = RanchView.new(); ranch.idle = true; ranch.mouse_filter = Control.MOUSE_FILTER_IGNORE; _put(ranch); Audio.play_music("ranch"); Audio.ambience({"night": .5, "day": .3}); title = Control.new(); title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); title.mouse_filter = Control.MOUSE_FILTER_IGNORE; _put(title)
	var g := Shade.new(); g.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); g.mouse_filter = Control.MOUSE_FILTER_IGNORE; title.add_child(g)
	var a := UI.big("Gallop n' Gold", 150, UI.GOLD); a.add_theme_font_override("font", UI.T); a.position = Vector2(0, 96); a.size = Vector2(1920, 170); title.add_child(a); var s := UI.big("Raise them. Race them. Build a line of champions.", 38); s.position = Vector2(0, 262); s.size = Vector2(1920, 50); title.add_child(s)
	var v := UI.col([], 12); if Game.has_save(): v.add_child(UI.button("Continue", func(): fade_do(_continue), "gold", 34))
	v.add_child(UI.button("New ranch", _new, "gold" if not Game.has_save() else "btn", 34)); v.add_child(UI.button("Settings", func(): open("settings"), "btn", 30)); v.add_child(UI.button("Quit", func(): get_tree().quit(), "btn", 30)); var c := UI.card(v, "panel", 34); c.position = Vector2(760, 560); c.custom_minimum_size.x = 400; title.add_child(c); _first_focus(c)
class Shade extends Control:   ## stepped darkening behind the logo
	func _draw() -> void: for i in 12: draw_rect(Rect2(0, i * 36, size.x, 36), Color(.07, .04, .16, .74 * (1 - i / 12.0)))
func _first_focus(n: Node) -> void: _grab.call_deferred(n)
func _grab(n: Node) -> void:
	if not is_instance_valid(n): return
	var q := n.find_children("*", "BaseButton", true, false)
	if not q.is_empty() and not get_viewport().gui_get_focus_owner() is LineEdit: q[-1 if n.get_parent() == modal else 0].grab_focus()
func _continue() -> void:
	var e := Game.load_game(); if e != "" and e != "backup": to_title(); message("Save problem", e); return
	enter_ranch(); if e == "backup": message("Recovered from backup", "The latest save could not be read, so the one before it was loaded. The damaged file was left where it is.")
	_due.call_deferred()
func _new() -> void:
	if Game.has_save(): confirm("Start a new ranch?", "Your current ranch is replaced the next time the game saves.", "Start new", func(): fade_do(_choose))
	else: fade_do(_choose)
func _choose() -> void:   ## four horses, looks and character known, ability unknown
	_clear(); Game.new_game(); ranch = RanchView.new(); ranch.idle = true; ranch.mouse_filter = Control.MOUSE_FILTER_IGNORE; _put(ranch); starters.clear(); var kinds := ["quarter", "thoroughbred", "arabian", "appaloosa", "paint", "mustang"]
	for i in int(Db.econ.starter_choices): var b: String = kinds.pop_at(Game.rng.randi() % kinds.size()); var h := Horse.generate(Game.rng, 34 + Game.rng.randf_range(-2, 2), b, Game.rng.randf_range(2.4, 3.6)); h.id = Game.new_id(); h.hint = Market.hint(h); starters.append(h)
	title = Control.new(); title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); _put(title); var name_ := LineEdit.new(); name_.text = Game.ranch_name; name_.max_length = 26; name_.custom_minimum_size = Vector2(460, 56); name_.add_theme_font_size_override("font_size", 28); name_.text_changed.connect(func(s): Game.ranch_name = s.strip_edges() if s.strip_edges() != "" else "Gallop n' Gold Ranch")
	var row := UI.row([], 16)
	for h in starters: var c := UI.click_card(UI.col([Portrait.make(h, Vector2(368, 330)), UI.label(h.name, 32, UI.CREAM, true), UI.label("%s %s" % [h.coat_text(0), Db.breeds[h.breed].name], 23, UI.BLUE), UI.label("%s, %s, %s" % [h.sex.capitalize(), h.age_text(0), h.temperament.to_lower()], 22, UI.DIM), UI.label(Db.breeds[h.breed].blurb, 21, UI.CREAM, false, true), UI.label("Speed, stamina and the rest: unknown", 20, UI.GOLD)], 6), func(): _chosen(h)); c.custom_minimum_size = Vector2(404, 580); row.add_child(c)
	var v := UI.col([UI.row([UI.label("Ranch name", 26, UI.DIM), name_, UI.gap(), UI.button("Back", func(): fade_do(to_title), "btn", 24)], 14), UI.label("Choose your first horse", 46, UI.CREAM, true), UI.label("Four horses, one free stall for the right one. You will learn what they can do once they are home.", 25, UI.DIM), row], 12); var f := UI.card(v, "panel", 34); f.position = Vector2(90, 90); title.add_child(f)
func _chosen(h: Horse) -> void: confirm("Take %s home?" % h.name, h.hint.replace("Seller says", "The breeder says"), "Yes, this one", func(): Game.own(h); enter_ranch(); Audio.play_music("reveal", false); reveal(h, func(): Game.save_game(); Audio.play_music("ranch"); message("Welcome to %s" % Game.ranch_name, "Click a horse or building to begin. Feed and groom in the morning, train once a day, and enter the free Village Dash for tomorrow at 14:00. The clock is paused until you press 1x.")))
func enter_ranch() -> void:
	_clear(); playing = true; ranch = RanchView.new(); _put(ranch); ranch.picked.connect(_picked); ranch.placed.connect(_placed); hud = Hud.new(); hud.shell = self; _put(hud); mood_t = 0

func _placed(ok: bool, m: String) -> void:
	if m != "": toast(m, "build", true)
	if ok: toast("Done.", "build")
	if panel is BuildBar: panel.refresh()

# ------------------------------------------------------------------ windows
func open(id: String, arg := "") -> void:
	if modal: return
	close(); if id == "build":
		if hud: hud.w.nav.visible = false
		var b := BuildBar.new(); b.shell = self; panel = b; _put(b); return
	var p: GamePanel = load("res://game/ui/%s.gd" % PANELS[id]).new(); p.shell = self; p.arg = arg; panel = p; Audio.sfx("open"); if Settings.data.pause_menus: Game.lock(); locked_panel = true
	_put(p); if hud: hud.toasts.get_parent().move_to_front(); hud.w.nav.visible = false; hud.w.goals.visible = false; hud.w.next.visible = false
	if hud: layer.move_child(p, hud.get_index()); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
func close() -> void:
	if ranch and is_instance_valid(ranch): ranch.stop_build()
	if panel: panel.queue_free(); panel = null
	if locked_panel: Game.unlock(); locked_panel = false
	if hud and is_instance_valid(hud): for k in ["nav", "goals", "next"]: hud.w[k].visible = true
func go(target: String) -> void: var p := target.split(":"); open("horses" if p[0] == "horse" else p[0], p[1] if p.size() > 1 else "")
func toast(s: String, ic := "star", bad := false) -> void: if hud and is_instance_valid(hud): hud.toast(s, ic, bad)
func pop(id: int, ic: String) -> void: if ranch: ranch.world.pop(id, ic)
func _modal(kids: Array, width := 760, y := 300.0) -> Control:
	if modal: modal.queue_free(); Game.unlock()
	Game.lock(); var m := Control.new(); m.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var d := ColorRect.new(); d.color = Color(.05, .03, .1, .62); d.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); m.add_child(d); var c := UI.card(UI.col(kids, 16), "panel", 36); c.custom_minimum_size.x = width; m.add_child(c); modal = m; m.z_index = 60; _put(m); c.reset_size()
	var place := func(): if is_instance_valid(c): c.position = Vector2(960 - c.size.x / 2, clampf(540 - c.size.y / 2, 20, maxf(20, y)))
	c.resized.connect(place); place.call(); _fit(c); UI.pop(c); _first_focus(c); return c
func _fit(c: Control) -> void:   # wrapped labels only know their height once laid out
	for i in 3:
		await get_tree().process_frame
		if not is_instance_valid(c): return
		c.reset_size()
	c.pivot_offset = c.size / 2
func unmodal() -> void: if modal: modal.queue_free(); modal = null; Game.unlock(); _moments.call_deferred()
func message(t: String, s: String) -> void: _modal([UI.label(t, 38, UI.GOLD, true), UI.label(s, 26, UI.CREAM, false, true), UI.row([UI.gap(), UI.button("All right", unmodal, "gold", 26)])])
func confirm(t: String, s: String, yes: String, cb: Callable) -> void: _modal([UI.label(t, 38, UI.GOLD, true), UI.label(s, 26, UI.CREAM, false, true), UI.row([UI.gap(), UI.button("Cancel", unmodal, "btn", 26), UI.button(yes, func(): unmodal(); cb.call(), "gold", 26)])])
func ask(t: String, v: String, cb: Callable) -> void:
	var e := LineEdit.new(); e.text = v; e.max_length = 22; e.add_theme_font_size_override("font_size", 30); var ok := func(): var s := e.text.strip_edges(); unmodal(); if s != "": cb.call(s)
	e.text_submitted.connect(func(_s): ok.call()); _modal([UI.label(t, 38, UI.GOLD, true), e, UI.row([UI.gap(), UI.button("Cancel", unmodal, "btn", 26), UI.button("Save", ok, "gold", 26)])]); e.grab_focus.call_deferred(); e.select_all()
func reveal(h: Horse, then := Callable()) -> void:   ## ability bars fill one by one
	var bars := UI.col([], 10); var kids := []
	for k in Db.ATTRS: var n := UI.label(Db.ATTR_NAME[k], 26, UI.CREAM, true); n.custom_minimum_size.x = 190; var b := UI.bar(0, 100, UI.heat(h.attrs[k] * 1.5), 300, 28); b.size_flags_vertical = Control.SIZE_SHRINK_CENTER; var v := UI.label("?", 30, UI.GOLD, true); v.custom_minimum_size.x = 50; bars.add_child(UI.row([n, UI.grow(b), v], 12)); kids.append([b, v, h.attrs[k]])
	_modal([UI.label("Meet %s" % h.name, 46, UI.GOLD, true), UI.row([Portrait.make(h, Vector2(560, 430)), UI.grow(UI.col([UI.label("%s %s" % [h.coat_text(Game.day), Db.breeds[h.breed].name], 25, UI.BLUE), bars, UI.label(h.best_at(), 23, UI.CREAM, false, true)], 14))], 26), UI.row([UI.gap(), UI.button("Rename", func(): ask("Name your horse", h.name, func(s): h.name = s; Game.register(h); Game.changed.emit(); if then.is_valid(): then.call()), "btn", 26), UI.button("Welcome home", func(): unmodal(); if then.is_valid(): then.call(), "gold", 28)], 10)], 1240)
	var t := modal.create_tween(); t.tween_interval(.35)
	for q in kids: t.tween_callback(func(): Audio.sfx("star", -6)); t.tween_method(func(x: float): q[0].value = x; q[1].text = str(roundi(x)), 0.0, float(q[2]), .05 if Settings.data.reduced_motion else .32)
func _picked(x: Variant) -> void:
	if modal: return
	if panel is BuildBar and x is Actor: return
	if x is Actor: open("horses", str(x.horse.id)); return
	var b: Dictionary = x; var d: Dictionary = Db.buildings[b.type]; var acts := UI.row([], 8); var up: String = d.get("upgrade", "")
	var link: Array = {"home": ["Sleep until morning", func(): sleep()], "stable": ["See horses", func(): open("horses")]}.get(d.cat, {"feed": ["Order feed", func(): open("market", "supplies")], "breeding": ["Breeding", func(): open("breeding")], "staff": ["Staff", func(): open("staff")], "paddock": ["See horses", func(): open("horses")], "pen": ["See horses", func(): open("horses")]}.get(b.type, []))
	if not link.is_empty() and Ranch.is_ready(b): acts.add_child(UI.button(link[0], func(): unmodal(); link[1].call(), "gold", 24))
	if up != "": acts.add_child(UI.button("Upgrade, %s" % Db.money(Db.buildings[up].cost), func(): unmodal(); _did(Ranch.upgrade(b), "Upgraded to a %s." % Db.buildings[up].name), "green", 24))
	acts.add_child(UI.button("Move, %s" % Db.money(Db.econ.move_fee), func(): unmodal(); open("build"); ranch.start_build(b.type, b); panel.refresh(), "btn", 24))
	if not d.get("fixed", false): acts.add_child(UI.button("Sell, %s" % Db.money(int(d.cost) * 4 / 10), func(): unmodal(); _did(Ranch.demolish(b), "Sold the %s." % d.name), "red", 24))
	acts.add_child(UI.button("Close", unmodal, "btn", 24)); var facts := d.desc as String; if d.has("capacity"): facts += " Your ranch has %d of %d stalls in use." % [Game.horses.size(), Ranch.capacity()]
	_modal([UI.row([UI.icon(d.icon, 60), UI.label(d.name, 40, UI.GOLD, true)], 14), UI.label(facts, 26, UI.CREAM, false, true), acts], 820)
func _did(e: String, ok: String) -> void: Audio.sfx("hammer" if e == "" else "bad"); toast(ok if e == "" else e, "build", e != "")

# ------------------------------------------------------------------ time
func set_speed(s: int) -> void: Audio.sfx("click", -4); Game.paused = s == 0; if s > 0: Game.speed = s
func sleep() -> void:
	if modal or race: return
	close(); fade_do(func(): asleep = true; Game.paused = false; Game.advance((31.0 if Game.time >= 7 else 7.0) - Game.time); asleep = false; if Game.time < 8 and not Game.paused: Game.paused = Settings.data.auto_pause)
func _dawn(_d: int) -> void: if playing and not asleep and Settings.data.auto_pause: Game.paused = true
func _moments() -> void:
	if modal or race or queue.is_empty() or not playing: return
	var q: Array = queue.pop_front()
	if q[0] == "foal":
		var f := Game.horse(int(q[1].id)); var dam := Game.horse(int(q[1].dam)); if f == null: return
		Audio.sfx("whinny", -4, 1.5); Audio.play_music("foal", false); _modal([UI.label("A new arrival", 46, UI.GOLD, true), Portrait.make(f, Vector2(760, 470)), UI.label("%s has had a %s, %s and already on shaky legs." % [dam.name if dam else "The mare", "filly" if f.sex == "mare" else "colt", f.coat_text(Game.day).to_lower()], 27, UI.CREAM, false, true), UI.label("Say hello to %s." % f.name, 27, UI.BLUE, true), UI.row([UI.gap(), UI.button("Choose a name", func(): ask("Name the foal", f.name, func(s): f.name = s; Game.register(f); Game.changed.emit()), "btn", 26), UI.button("Lovely", func(): unmodal(); mood_t = 0, "gold", 28)], 10)], 840)

# ------------------------------------------------------------------ race day
func _due() -> void:
	if race or not playing: return
	var r := Races.pending(); if r.is_empty(): return
	close(); Game.paused = true; var h := Game.horse(int(r.entry)); var t := Db.tier(r.tier); var top := []; var o := Races.odds(r); var f := UI.grid(2, [], 6); Audio.play_music("paddock")
	for x: Horse in Races.field(r): var c := UI.card(UI.row([UI.swatch(Art.silks_of(x), 34), UI.grow(UI.label(x.name, 23, UI.GOLD if x == h else UI.CREAM, true)), UI.label("%.1f" % o[x.id], 23, UI.GOLD)], 10), "card", 10); c.custom_minimum_size.x = 380; f.add_child(c)
	if h: top = [Portrait.make(h, Vector2(420, 340))]
	var bet := ""; for b in Game.bets: if int(b.race) == int(r.id): bet = "Your bet: %s on %s." % [Db.money(b.amount), b.name]
	var acts := UI.row([UI.gap(), UI.button("Instant result", func(): unmodal(); var s := Races.sim(r).run_all(); _result(_settle(r, s)), "btn", 25)], 10)
	if h: acts.add_child(UI.button("Let the jockey ride", func(): unmodal(); _race(r, true), "btn", 25)); acts.add_child(UI.button("Ride %s" % h.name, func(): unmodal(); _race(r, false), "gold", 30, "race"))
	else: acts.add_child(UI.button("Watch the race", func(): unmodal(); _race(r, true), "gold", 30, "race"))
	_modal([UI.label(r.name, 48, Color(t.color).lightened(.25), true), UI.label("%d m on %s at %s.  Purse %s.  %s" % [r.distance, r.surface, Db.course(r.course).name, Db.money(r.purse), bet], 25, UI.DIM), UI.row(top + [UI.grow(UI.col([UI.label("The field", 25, UI.CREAM, true), f, UI.label("%s is %d%% ready. %s" % [h.name, roundi(h.readiness() * 100), h.condition_note()] if h else "", 23, UI.CREAM, false, true)], 8))], 22), acts], 1300)
func _settle(r: Dictionary, s: RaceSim) -> Dictionary:
	var x := Races.settle(r, s.result()); x["info"] = {}; for q in s.runners: if q.hid == int(r.entry): x.info = {"why": s.explain(q), "me": q.hid}
	return x
func _race(r: Dictionary, jockey: bool) -> void:
	fade_do(func(): Game.lock(); ranch.visible = false; ranch.process_mode = Node.PROCESS_MODE_DISABLED; ranch.vp.render_target_update_mode = SubViewport.UPDATE_DISABLED; hud.visible = false; race = RaceView.new().setup(r, jockey); _put(race); race.finished.connect(_result))
func _result(s: Dictionary) -> void:
	var r: Dictionary = s.race; var mine: bool = s.place > 0; var h := Game.horse(int(r.entry)) if mine else null; var pod := UI.row([], 14); pod.alignment = BoxContainer.ALIGNMENT_CENTER; var F := {}; for x in Races.field(r): F[x.id] = x
	if race == null: Audio.play_music("win" if s.place == 1 else "paddock", s.place != 1)
	for i in [1, 0, 2]:
		if i >= s.result.size(): continue
		var x: Dictionary = s.result[i]; var hh: Horse = F.get(int(x.hid)); if hh == null: continue
		var c := UI.card(UI.col([UI.label(UI.ordinal(i + 1), 34, [UI.GOLD, Color("d0d6e0"), Color("e0a070")][i], true), Portrait.make(hh, Vector2(300, 250 if i == 0 else 200)), UI.label(hh.name, 25, UI.GOLD if h == hh else UI.CREAM, true), UI.label("%.2f s" % x.time, 22, UI.DIM)], 2), "card_sel" if i == 0 else "card", 14); c.size_flags_vertical = Control.SIZE_SHRINK_END; pod.add_child(c)
	var why := UI.col([], 4); var tot := UI.row([], 10)
	if mine:
		for q in s.info.get("why", []): why.add_child(UI.row([UI.label({"good": "+", "bad": "-", "info": ""}[q[0]], 26, UI.GOOD if q[0] == "good" else UI.BAD, true), UI.label(q[1], 23, UI.CREAM)], 8))
		for q in [["Prize", Db.money(s.prize)], ["Reputation", "+%d" % s.rep], ["Career", "Won %d of %d" % [h.record.wins, h.record.runs]]]: tot.add_child(UI.grow(GamePanel.well([UI.label(q[0], 20, UI.DIM), UI.label(q[1], 30, UI.GOLD, true)], 0, 14)))
	if not s.bet.is_empty(): tot.add_child(UI.grow(GamePanel.well([UI.label("Your bet on %s" % s.bet.name, 20, UI.DIM), UI.label("Won %s" % Db.money(s.bet.pay) if s.bet.won else "Lost %s" % Db.money(s.bet.amount), 30, UI.GOOD if s.bet.won else UI.BAD, true)], 0, 14)))
	var head := "%s wins the %s!" % [h.name, r.name] if s.place == 1 else ("%s finishes %s" % [h.name, UI.ordinal(s.place)] if mine else "%s wins the %s" % [s.result[0].name, r.name])
	_modal([UI.label(head, 46, UI.GOLD if s.place in [0, 1, 2, 3] else UI.CREAM, true), pod, tot, why, UI.row([UI.gap(), UI.button("Back to the ranch", _after, "gold", 28)])], 1120)
func _after() -> void:
	if race: unmodal(); fade_do(func(): race.queue_free(); race = null; Game.unlock(); ranch.visible = true; ranch.process_mode = Node.PROCESS_MODE_INHERIT; ranch.vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; hud.visible = true; _next())
	else: unmodal(); _next()
func _next() -> void:
	mood_t = 0; hud.refresh(); if not Races.pending().is_empty(): _due()
	else: Game.paused = false; _moments()
func _process(d: float) -> void:
	mood_t -= d; if mood_t > 0 or not playing or race or modal: return
	mood_t = 1.5; var n := Game.time > 20 or Game.time < 5; var rn := RanchWorld.raining(Game.day, Game.time); Audio.play_music("night" if n else "ranch"); Audio.ambience({"night": .7} if n else ({"rain": .8, "wind": .3} if rn else {"day": .75, "wind": .12}))
func _unhandled_input(e: InputEvent) -> void:
	if e.is_echo() or race: return
	if e.is_action_pressed("back"):
		if modal: return
		if ranch and not ranch.build.is_empty():
			ranch.stop_build()
			if panel is BuildBar: panel.refresh()
		elif panel: close()
		elif playing: open("settings")
		get_viewport().set_input_as_handled(); return
	if not playing or modal: return
	if e.is_action_pressed("rotate") and ranch: ranch.rotate_ghost()
	elif e.is_action_pressed("pause_time"): Game.paused = not Game.paused
	for q in [["speed_1", 1], ["speed_2", 2], ["speed_4", 4]]: if e.is_action_pressed(q[0]): set_speed(q[1])
func _notification(w: int) -> void: if w == NOTIFICATION_WM_CLOSE_REQUEST and playing and not race: Game.save_game()
func _exit_tree() -> void: Art._tex.clear(); UI._theme = null; UI.F = null; UI.H = null; UI.T = null; Audio.cache.clear(); Input.set_custom_mouse_cursor(null); Input.set_custom_mouse_cursor(null, Input.CURSOR_POINTING_HAND)
