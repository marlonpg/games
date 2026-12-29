extends Node
## Developer capture: GNG_SHOT=<script name> renders scenes to PNG and quits. Not reachable in normal play.
var shell: Node; var dir := OS.get_environment("GNG_OUT")
func snap(n: String) -> void: await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png(dir + "/" + n + ".png")
func wait(s: float) -> void: await get_tree().create_timer(s).timeout
func _ready() -> void: get_window().size = Vector2i(1920, 1080); await get_tree().process_frame; await call(OS.get_environment("GNG_SHOT")); get_tree().quit()
func newg(s := 42) -> void:
	Game.new_game(s); var r := RandomNumberGenerator.new(); r.seed = 7; Game.own(Horse.generate(r, 40, "quarter", 3, 0)); Game.own(Horse.generate(r, 38, "appaloosa", 4, 0)); Game.own(Horse.generate(r, 38, "paint", 4, 0))
func race() -> void:
	newg(); var R: Dictionary = {}; var want := OS.get_environment("GNG_COURSE")
	R = Races.make("local", 1); R.course = want if want != "" else "highland"; R.surface = Db.course(R.course).surface; R.distance = 600; R.entry = Game.horses[int(OS.get_environment("GNG_H"))].id; Game.races.append(R); var v := RaceView.new().setup(R); add_child(v)
	await wait(2.6); await snap("race_gate"); await wait(3.4); await snap("race_start"); v.sim.command(v.me, "pace_up"); await wait(5); await snap("race_mid"); v.sim.command(v.me, "burst", 1.0); await wait(1); await snap("race_burst")
	while v.sim.order[0].finish < 0: await get_tree().process_frame
	await wait(.25); await snap("race_finish")
func ranch() -> void:
	newg(); for h: Horse in Game.horses: h.turnout = h.id % 2 == 0
	var f := Breeding.make_foal(Game.horses[0], Game.horses[1], Game.rng, 0); Game.own(f); f.turnout = true; f.dam = Game.horses[0].id; Game.horses[0].turnout = true; Game.money = 90000
	for b in [["pen", 29, 22, 0], ["feed", 28, 14, 0], ["vet", 13, 22, 1], ["breeding", 30, 10, 0], ["windmill", 11, 14, 0], ["staff", 22, 10, 0], ["oak0", 20, 12, 0], ["flowers0", 20, 17, 0], ["flowers2", 21, 17, 0], ["lamp", 27, 21, 0], ["tack", 33, 16, 0], ["water_tower", 10, 19, 0]]: var e := Ranch.build(b[0], b[1], b[2], b[3]); if e != "": print("ERROR ", b[0], e)
	Game.staff.append({"role": "hand", "name": "x", "wage": 1, "capacity": 3, "id": 5}); Game.day = int(OS.get_environment("GNG_DAY")) if OS.has_environment("GNG_DAY") else 1; var v := RanchView.new(); add_child(v)
	for q in [[10.0, 1, "day"], [18.6, 1, "dusk"], [22.0, 1, "night"], [11.0, 2, "wide"], [9.0, 0, "close"]]: Game.time = q[0]; v.world.rain = 0; v.set_zoom(q[1]); await wait(1.5); await snap("ranch_" + q[2])
func portraits() -> void:
	Game.new_game(5); var g := UI.grid(4, [], 10); add_child(g); var r := RandomNumberGenerator.new(); r.seed = 3
	for b in Db.breeds: var h := Horse.generate(r, 40, b); h.id = r.randi() % 99; g.add_child(Portrait.make(h, Vector2(408, 336))); g.add_child(Portrait.make(h, Vector2(140, 140), true))
	var f := Horse.generate(r, 40, "paint", 0.1); g.add_child(Portrait.make(f, Vector2(408, 336))); g.add_child(Portrait.make(f, Vector2(140, 140), true)); await wait(.3); await snap("portraits")
func rich() -> void:
	newg(); Game.money = 24500; Game.rep = 130
	for b in [["pen", 29, 22, 0], ["feed", 28, 14, 0], ["breeding", 30, 10, 0], ["windmill", 11, 14, 0], ["staff", 22, 10, 0], ["tack", 33, 16, 0], ["stable1", 13, 10, 0]]: Ranch.build(b[0], b[1], b[2], b[3])
	Game.horses[1].sex = "mare"; Game.horses[0].sex = "stallion"; Game.horses[1].turnout = true
	for i in 6: Game.advance(24.0); Game.paused = false; for h in Game.horses: h.cond.fed = 80; h.cond.clean = 70
	var f := Breeding.make_foal(Game.horses[0], Game.horses[1], Game.rng, Game.day); Game.own(f); f.turnout = true; Game.time = 9.5; Market.hire(0); Market.new_auction()
	for r in Game.races: if r.tier == "local" and int(r.day) == Game.day + 1: Races.enter(r, Game.horses[2])
	Game.paused = true
func ui() -> void:
	shell.to_title(); await wait(1.2); await snap("title"); shell._choose(); await wait(.6); await snap("choose"); var st: Horse = shell.starters[0]; Game.own(st); shell.enter_ranch(); shell.reveal(st); await wait(3.0); await snap("reveal"); shell.unmodal()
func ui2() -> void:
	rich(); shell.enter_ranch(); await wait(.8); await snap("hud"); var part := int(OS.get_environment("GNG_H")); var n := -1
	for p in [["horses", ["Overview", "Training", "Tack", "Record", "Pedigree"]], ["racing", ["Races", "Calendar", "Results"]], ["market", ["Horses", "Auction", "Supplies", "Tack"]], ["breeding", [""]], ["finance", ["Overview", "Ledger"]], ["staff", [""]], ["silks", [""]], ["settings", ["General", "Controls", "How to play"]], ["notes", [""]]]:
		n += 1; if n / 3 != part: continue
		shell.open(p[0]); await wait(.3)
		for t in p[1]:
			if t != "": shell.panel.tab = t; shell.panel.refresh()
			await wait(.4); await snap("p_%s_%s" % [p[0], t.to_lower().replace(" ", "")])
func ui3() -> void:
	rich(); shell.enter_ranch(); await wait(.5)
	shell.close(); shell.open("build"); await wait(.4); await snap("p_build"); shell.ranch.start_build("windmill"); shell.panel.refresh(); await wait(.4); await snap("p_place"); shell.close()
	shell._picked(Game.buildings[1]); await wait(.5); await snap("m_building"); shell.unmodal(); shell.queue.append(["foal", {"id": Game.horses[-1].id, "dam": Game.horses[1].id}]); shell._moments(); await wait(.5); await snap("m_foal"); shell.unmodal()
	Game.day += 1; Game.time = 14.02; shell._due(); await wait(.6); await snap("m_due"); shell.unmodal(); var r := Races.pending(); shell._result(shell._settle(r, Races.sim(r).run_all())); await wait(.6); await snap("m_result")
func play() -> void:   ## real flow, real input: new ranch, first race ridden through the controls, result, next days
	var log_ := func(s): print("PLAY ", s)
	shell._choose(); await wait(.3); shell._chosen(shell.starters[1]); await wait(.2); await press(shell.modal, "Yes, this one"); await wait(.6); await snap("f_reveal"); await press(shell.modal, "Welcome home"); await wait(.4); await snap("f_welcome"); await press(shell.modal, "All right")
	var h: Horse = Game.horses[0]; log_.call("horse %s %d" % [h.name, h.overall()]); shell.open("racing"); await wait(.3); var v: Dictionary = {}
	for r in Game.races: if r.tier == "village" and int(r.day) == 1: v = r
	shell.panel.race = v; shell.panel.refresh(); await wait(.3); await press(shell.panel, "Enter "); shell.close(); log_.call("entered %s" % (int(v.entry) == h.id)); shell.sleep(); await wait(1.5); log_.call("day %d time %.1f paused %s" % [Game.day, Game.time, Game.paused])
	shell.open("horses"); await wait(.2); await press(shell.panel, "Hay"); await press(shell.panel, "Groom"); shell.close(); shell.set_speed(4); var g := 0
	while shell.modal == null and g < 4000: g += 1; await get_tree().process_frame
	await wait(.5); await snap("f_due"); log_.call("due at %.1f" % Game.time); await press(shell.modal, "Ride "); await wait(1.0); var rv: RaceView = shell.race; g = 0
	while rv.state == "gate": await get_tree().process_frame
	key(KEY_SPACE); while is_instance_valid(rv) and rv.state != "over" and g < 9000:
		g += 1; await get_tree().process_frame
		if rv.me and rv.state == "run":
			if g == 60: key(KEY_S)
			if rv.power() == 1.0 and rv.me.cool <= 0 and rv.me.burst <= 0 and rv.me.st > .5: key(KEY_SPACE)
			if rv.sim.distance - rv.me.s < 260 and rv.me.pace < 2: key(KEY_D)
			if rv.me.st < .2 and rv.me.pace == 2: key(KEY_A)
		if g == 500: await snap("f_race")
	await wait(1.0); await snap("f_result"); log_.call("place %d, money %d, bursts %d perfect %d" % [Game.horses[0].history[0].place if not h.history.is_empty() else -1, Game.money, rv.me.bursts, rv.me.perfect]); await press(shell.modal, "Back to the ranch"); await wait(1.2); await snap("f_back"); log_.call("ranch visible %s locks %d paused %s" % [shell.ranch.visible, Game.locks, Game.paused])
	for i in 12: shell.sleep(); await wait(1.0)
	log_.call("day %d money %d locks %d" % [Game.day, Game.money, Game.locks]); await snap("f_late")
	log_.call("save %s load '%s'" % [Game.save_game("user://t_play.json"), Game.load_game("user://t_play.json")]); for x in ["", ".bak"]: if FileAccess.file_exists("user://t_play.json" + x): DirAccess.remove_absolute("user://t_play.json" + x)
func key(k: int) -> void: for p in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = p; Input.parse_input_event(e)
func press(n: Node, t: String) -> void:
	for b in n.find_children("*", "BaseButton", true, false): if b.text.begins_with(t) and not b.disabled: b.pressed.emit(); await get_tree().process_frame; return
	print("ERROR no button ", t)
func perf() -> void:
	rich(); shell.enter_ranch(); await wait(1); await measure("ranch"); shell.ranch.set_zoom(2); Game.time = 22; await wait(.5); await measure("ranch wide, night")
	var r := Races.make("elite", Game.day); r.entry = Game.horses[0].id; shell._race(r, false); await wait(8); await measure("race, %d runners" % shell.race.sim.runners.size())
func measure(n: String) -> void:
	var a: Array = []; for i in 240: var t := Time.get_ticks_usec(); await get_tree().process_frame; a.append(Time.get_ticks_usec() - t)
	a.sort(); print("PLAY %s: median %.1f ms, 99th %.1f ms, draw calls %d" % [n, a[120] / 1000.0, a[237] / 1000.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)])
