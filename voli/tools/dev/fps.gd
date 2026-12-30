extends SceneTree
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var main: Node = load("res://main.tscn").instantiate(); root.add_child(main); await process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); main.start("watch")
	await create_timer(4.0).timeout
	var v: Array[float] = []; var last := Time.get_ticks_usec()
	while v.size() < 100000:
		await process_frame
		var n := Time.get_ticks_usec(); v.append((n - last) / 1000.0); last = n
		if v.size() % 50 == 0 and Time.get_ticks_msec() > 22000: break
	v.sort(); print("size ", root.size, " frames ", v.size(), " median ms ", snappedf(v[v.size() / 2], 0.01), " p99 ", snappedf(v[int(v.size() * 0.99)], 0.01), " max ", snappedf(v[-1], 0.1)); quit()
