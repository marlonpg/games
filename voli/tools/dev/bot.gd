extends SceneTree
## Plays as a person would, through real input events: -s tools/dev/bot.gd -- <seed> <error_seconds> <seconds>
func _init() -> void:
	_go.call_deferred()
func _key(k: Key, down: bool) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = down
	root.push_input(e)
func _go() -> void:
	var a := OS.get_cmdline_user_args()
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); await process_frame; await process_frame
	seed(int(a[0]))
	_key(KEY_ENTER, true); _key(KEY_ENTER, false)          # first menu item
	await process_frame
	print("mode after Enter: ", main.mode, "  human ", main.game.human)
	main.start("quick"); main.game.points_to_win = int(a[3]); main.set_physics_process(false); main.set_process(false)
	var g: Match = main.game; var said := {}; var serves := 0; var over := [-1]; var held := 0.0; var pressed := {}
	g.said.connect(func(b: String, s: String) -> void: if b in ["PERFECT", "ACE!", "OUT", "FAULT"]: said[b] = said.get(b, 0) + 1)
	g.over.connect(func(t: int) -> void: over[0] = t)
	var plays := [0, 0]; g.point_won.connect(func(t: int, _h: String) -> void: plays[t] += 1)
	var t0 := Time.get_ticks_msec(); var aim_ok := 0; var aim_n := 0; var aim_err := 0.0
	while over[0] < 0 and Time.get_ticks_msec() - t0 < 1000 * float(a[2]):
		var mine := g.server == 0
		if g.phase == Match.Phase.READY and mine and g._wait > 0.3 and g.serve_power <= 0.0:
			if held == 0.0: _key(KEY_SPACE, true); serves += 1
			held += 1.0 / 60.0
			if held > 0.85: _key(KEY_SPACE, false); held = 0.0
		elif g.phase != Match.Phase.READY: held = 0.0
		var due := -1.0
		if g.phase == Match.Phase.SERVING and mine: due = g._serve_t
		elif not g.next.is_empty() and g.next.team == 0: due = g.next.t
		elif not g._blocks.is_empty() and g._blocks[0].player.team == 0: due = g._blocks[0].t
		if due > 0.0 and g.now >= due - float(a[1]) and not pressed.has(snappedf(due, 0.1)):
			pressed[snappedf(due, 0.1)] = true; _key(KEY_SPACE, true); _key(KEY_SPACE, false)
		if Engine.get_process_frames() >= 0 and int(g.now * 60.0) % 20 == 0:
			var goal := Vector3(randf_range(-3.5, 3.5), 0, -7.0)
			if not g.next.is_empty() and g.next.kind == "spike" and g.next.team == 0: goal = g._open_court(g.next.player, g.next.p)
			var mm := InputEventMouseMotion.new(); mm.position = main.cam.unproject_position(goal); mm.global_position = mm.position; root.push_input(mm, true)
			main._aim(); aim_err = maxf(aim_err, Vector2(g.aim.x - goal.x, g.aim.z - goal.z).length())
		main._physics_process(1.0 / 60.0); main._process(1.0 / 60.0)
		aim_n += 1
		if g.aim.is_finite() and g.aim.z < 0.0: aim_ok += 1
	print("points ", plays, " score ", g.score, " sets ", g.sets, " winner ", over[0], " serves by me ", serves, " said ", said, " ends ", g.stats.ends, " aces ", g.stats.aces, " worst aim error ", snappedf(aim_err, 0.01), " aim ok ", aim_ok, "/", aim_n)
	_key(KEY_C, true); print("view after C: ", main.view)
	if over[0] < 0:
		_key(KEY_ESCAPE, true); print("paused after Esc: ", main.hud.paused)
	else: print("result: ", main.hud.result)
	quit()
