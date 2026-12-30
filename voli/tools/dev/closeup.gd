extends SceneTree
## Close-ups of waiting players: -s tools/dev/closeup.gd -- out.png
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	root.size = Vector2i(560, 640)
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); await process_frame
	seed(2); main.start("watch"); main.set_physics_process(false); main.set_process(false); main.hud.visible = false
	var g: Match = main.game
	while g.phase != Match.Phase.READY: g.tick(1.0 / 60.0)
	for k in 40: g.tick(1.0 / 60.0)
	var out := Image.create_empty(560 * 4, 1280, false, Image.FORMAT_RGB8); var i := 0
	for q: Array in [[0, 1, 2.6, 0.0, 1.2], [0, 2, 1.0, 0.0, 1.75], [1, 1, 1.0, 0.3, 1.6], [1, 3, 2.6, PI, 1.2], [0, 0, 2.3, 0.5, 1.2], [0, 4, 0.9, 0.5, 1.6], [1, 2, 2.6, 0.7, 1.2], [1, 4, 2.6, 0.0, 1.2]]:
		var p: Player = g.team[q[0]][q[1]]
		var eye := p.position + Basis(Vector3.UP, p.yaw + q[3]) * Vector3(0, 0, q[2]) + Vector3(0, q[4] + 0.1, 0)
		var at := p.position + Vector3(0, q[4], 0)
		if q[2] < 1.5: at = p.world("head") + Vector3(0, 0.06, 0); eye = at + Basis(Vector3.UP, p.yaw + q[3]) * Vector3(0, 0.05, q[2])
		main.cam.fov = 45; main.cam.position = eye; main.cam.look_at(at)
		for k in 3: await process_frame
		await RenderingServer.frame_post_draw
		var im := root.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(560, 640)
		out.blit_rect(im, Rect2i(0, 0, 560, 640), Vector2i(560 * (i % 4), 640 * (i / 4))); i += 1
	out.save_png(OS.get_cmdline_user_args()[0]); quit()
