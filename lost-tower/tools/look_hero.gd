extends SceneTree
## Pictures of the character that plays in this save: characters, bag, and its highest floor. Give it a COPY of the save.

func _initialize() -> void:
	_run()

func _wait(n: int) -> void:
	for i in n: await physics_frame

func _shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://shots/hero_%s.png" % name)
	print("shots/hero_%s.png" % name)

func _run() -> void:
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await process_frame
	load("res://view/settings.gd").path = ""
	var main = load("res://view/main.tscn").instantiate()
	main.service.path = OS.get_cmdline_user_args()[0]
	root.add_child(main)
	await _wait(60)
	main.hero_ui.open("heroes"); await _wait(30); await _shot("list")
	main.ui.close(); main.arrival = 0.0; await _wait(5)
	Input.action_press("bag"); await _wait(3); Input.action_release("bag"); await _wait(30); await _shot("bag")
	main.ui.close(); main.go(main.service.deepest); await _wait(90); await _shot("floor")
	quit()
