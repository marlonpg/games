extends Node
## Drives the real game with touch events and saves screenshots.
## godot --path . res://tests/e2e.tscn -- --save=<temp save> --shots=<dir> --part=<flow|org1..org4|find1|find2>
## Parts are independent: give each its own save file and run them at the same time (tests/run_all.sh).
var main: Control
var shots := ""
var fails := 0
var part := "flow"

func ok(c: bool, what: String) -> void:
	print("ok    " if c else "FAIL  ", what)
	if not c:
		fails += 1

func wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func shot(n: String) -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(shots + "/" + n + ".png")

## Average luminance on screen around a point.
func brightness(p: Vector2) -> float:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var c := Vector2i(get_viewport().get_screen_transform() * p)
	var sum := 0.0
	for y in range(-8, 9):
		for x in range(-8, 9):
			sum += img.get_pixelv(c + Vector2i(x, y)).get_luminance()
	return sum / 289.0

func touch(p: Vector2) -> void:
	for down in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = get_viewport().get_screen_transform() * p
		e.pressed = down
		Input.parse_input_event(e)
		await get_tree().process_frame
	await get_tree().process_frame

func press(text: String) -> void:
	for b in main.find_children("*", "Button", true, false):
		if b.text == tr(text) and b.is_visible_in_tree() and not b.is_queued_for_deletion():
			await touch(b.get_global_rect().get_center())
			await wait(0.4)
			return
	ok(false, "button %s exists" % text)

## A pixel of this object that is really on top of everything else.
func visible_point(id: String) -> Vector2:
	var g: Gameplay = main.game
	var v: ItemView = g._views[id]
	var best := Vector2.INF
	for y in range(-24, 25, 3):
		for x in range(-28, 29, 3):
			var p := v.position + Vector2(x, y)
			if v.is_opaque_at(p) and g.pick(p) == id and (best == Vector2.INF or Vector2(x, y).length() < best.distance_to(v.position)):
				best = p
	return g.room.to_ui(best)

func store_next() -> void:
	var g: Gameplay = main.game
	var id := ""
	for a in g.organize.accessible_ids():
		if g.organize.is_key(a) or not g.organize.is_locked(g._views[a].data.valid_destination_ids[0]):
			id = a
			break
	await touch(visible_point(id))
	ok(g.organize.selected == id, "touch selects " + id)
	await touch(g._slots[g._views[id].data.valid_destination_ids[0]].get_global_rect().get_center())
	ok(g.organize.is_stored(id), "touch stores " + id)

func _ready() -> void:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--shots="):
			shots = a.trim_prefix("--shots=")
		if a.begins_with("--part="):
			part = a.trim_prefix("--part=")
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(1.0)
	match part:
		"flow":
			await flow()
		"org1", "org2", "org3", "org4":
			var n := int(part.right(1)) - 1
			await levels(Game.levels.organize.slice(n * 10, n * 10 + 10))
		"find1", "find2":
			var n := int(part.right(1)) - 1
			await levels(Game.levels.find.slice(n * 10, n * 10 + 10))
	print("E2E %s failures: %d" % [part, fails])
	get_tree().quit(1 if fails else 0)

func flow() -> void:
	await shot("01_title")
	await press("PLAY")
	var g: Gameplay = main.game
	ok(g != null and g.level.level_id == "BED-001", "first session opens BED-001")
	await shot("02_tutorial")
	await touch(visible_point("CLOTH-01"))
	ok(g.organize.selected == "", "blocked object not selectable")
	await touch(visible_point("BOOK-01"))
	await wait(0.4)
	await shot("03_selected")
	await touch(g._slots["BIN-TOYS"].get_global_rect().get_center())
	ok(g.organize.mistakes == 1 and g.organize.selected == "BOOK-01", "wrong bin rejected, object kept")
	await touch(g._slots["BIN-BOOKS"].get_global_rect().get_center())
	await wait(0.15)
	await shot("04_flying")
	await wait(0.8)
	for i in 4:
		await store_next()
	await wait(0.6)
	await shot("05_midway")
	await touch(g._header.find_children("*", "Button", true, false)[0].get_global_rect().get_center())
	await wait(0.4)
	ok(g.state == Gameplay.State.PAUSED, "pause")
	await shot("06_pause")
	await press("SETTINGS")
	await shot("07_settings")
	# Simulate the process dying: rebuild everything from the file on disk.
	var disk: Dictionary = Game._store.read()
	ok(disk.active["BED-001"].ids.size() == 5, "progress is on disk")
	main.queue_free()
	await get_tree().process_frame
	main = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await wait(0.5)
	await press("CONTINUE")
	g = main.game
	ok(g.organize.stored.size() == 5, "resumed with 5 stored")
	for i in 4:
		await store_next()
	await wait(1.1)
	await shot("08_celebration")
	await wait(1.6)
	await shot("09_complete")
	ok(Game.is_done("BED-001"), "level saved as done")
	ok(Game.record("BED-001").stars == 2 and Game.record("BED-001").time > 0, "stars and best time recorded")
	ok(Game.mark_done("BED-001", 3, 99999, 0.5).time, "faster run beats the record")
	ok(not Game.mark_done("BED-001", 1, 1, 900.0).time and Game.record("BED-001").time == 0.5 and Game.record("BED-001").stars == 3, "worse run keeps the record")
	await press("NEXT")
	ok(main.game.level.level_id == "BED-002", "next level")
	main.show_levels("organize")
	await wait(0.4)
	await shot("10_levels")
	main.show_modes()
	await wait(0.4)
	await shot("11_modes")

func levels(list: Array) -> void:
	var g: Gameplay
	for l in list:
		main.play(l)
		await wait(0.45)
		await shot("L_" + l.level_id)
		if l.mode == "find":
			g = main.game
			if l.level_id == "FIND-002":
				g.use_hint()
				await wait(0.3)
				await shot("12_find_hint")
			if g.room.has_flashlight():
				var spot := Vector2(200, 445)
				g.room.move_light(spot)
				await wait(0.1)
				var lit := await brightness(g.room.to_ui(spot))
				await shot("D_" + l.level_id)
				g.room.move_light(Vector2(60, 200))
				await wait(0.1)
				ok(lit > 2.0 * await brightness(g.room.to_ui(spot)), "%s flashlight really lights the room" % l.level_id)
			for t in l.targets:
				var p := visible_point(t)
				if not g.room.is_lit(g.room.to_art(p)):
					await touch(p)
					ok(not g.find.found.has(t), "dark tap only moves the light")
				await touch(p)
				ok(g.find.found.has(t), "%s touch finds %s" % [l.level_id, t])
			await wait(1.9)
			if l.level_id == "FIND-002":
				await shot("13_find_done")
		else:
			g = main.game
			while not g.organize.is_complete():
				await store_next()
			await wait(2.3)
			ok(Game.is_done(l.level_id), l.level_id + " completed by touch")
