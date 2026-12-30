extends SceneTree
## Screenshots of a running match: -s tools/dev/shots.gd -- out_dir mode view seed event[:offset] ...
## Events: serve, pass, set, spike, block, dive, point, or a time in seconds.
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var a := OS.get_cmdline_user_args()
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main)
	await process_frame
	seed(int(a[3]))
	if a[1] != "demo": main.start(a[1])
	main.view = int(a[2]); main.set_physics_process(false)
	var g: Match = main.game
	var seen := {}
	var t0 := Time.get_ticks_msec()
	for want: String in a.slice(4):
		var id := want.split(":")[0]; var off := float(want.split(":")[1]) if ":" in want else 0.0
		var end := -1.0
		while Time.get_ticks_msec() - t0 < 45000:
			if g.human >= 0 and g.phase == Match.Phase.READY and g.server == g.human and g._wait > 0.5: g.serve_power = 0.8
			main._physics_process(1.0 / 60.0); main._process(1.0 / 60.0)
			if end < 0.0:
				if id.is_valid_float(): end = float(id)
				elif id == "serve" and g.phase == Match.Phase.SERVING: end = g._serve_t + off
				elif id == "point" and g.phase == Match.Phase.DEAD: end = g.now + 0.5 + off
				elif id == "block" and not g._blocks.is_empty() and not g.next.is_empty(): end = g.next.t + off
				elif not g.next.is_empty() and g.next.kind == id and g.next.t > g.now: end = g.next.t + off
			if end >= 0.0 and g.now >= end: break
		main._look = main._look; for k in 5: main._process(0.3)
		for k in 3: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/%s_%s_%s.png" % [a[0], a[1], a[2], want.replace(":", "")])
	quit()
