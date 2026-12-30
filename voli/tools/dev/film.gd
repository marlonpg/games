extends SceneTree
## A strip of frames following one play: -s tools/dev/film.gd -- out.png seed event frames step_seconds lead [close]
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var a := OS.get_cmdline_user_args()
	root.size = Vector2i(480, 400)
	var main: Node = load("res://main.tscn").instantiate()
	root.add_child(main); await process_frame
	seed(int(a[1])); main.start("watch"); main.set_physics_process(false); main.set_process(false); main.hud.visible = false
	var g: Match = main.game; var who: Player; var at := -1.0; var n := 0; var out: Image
	var frames := int(a[3]); var step := float(a[4]); var lead := float(a[5]); var cols := 6
	var t0 := Time.get_ticks_msec()
	while n < frames and Time.get_ticks_msec() - t0 < 45000:
		g.tick(1.0 / 60.0)
		if at < 0.0:
			if a[2] == "serve" and g.phase == Match.Phase.SERVING: at = g._serve_t; who = g._serving
			elif a[2] == "block" and not g._blocks.is_empty(): at = g._blocks[0].t; who = g._blocks[0].player
			elif a[2] == "run":
				for p: Player in g.team[0]:
					if g.phase == Match.Phase.RALLY and p.vel.length() > 2.0 and not p.busy(): at = g.now + lead; who = p
			elif not g.next.is_empty() and g.next.kind == a[2] and g.next.t - g.now >= minf(lead, 0.5): at = g.next.t; who = g.next.player
		if at < 0.0 or g.now < at - lead + n * step: continue
		var b: Vector3 = who.position + Vector3(0, 1.45, 0)
		main.cam.fov = 40; main.cam.position = b + Vector3(4.6, 0.5, who.side * 2.2); main.cam.look_at(b)
		for k in 2: await process_frame
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8)
		if out == null: out = Image.create_empty(480 * cols, 400 * ceili(frames / float(cols)), false, Image.FORMAT_RGB8)
		if im.get_size() != Vector2i(480, 400): im.resize(480, 400)
		out.blit_rect(im, Rect2i(0, 0, 480, 400), Vector2i(480 * (n % cols), 400 * (n / cols))); n += 1
	if out: out.save_png(a[0])
	print("frames ", n)
	quit()
