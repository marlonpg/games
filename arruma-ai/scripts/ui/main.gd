extends Control
## Screen flow: title -> mode -> levels -> gameplay, plus pause, settings and completion overlays.

var _screen: Control
var _overlay: Control
var _overlay_close := Callable()
var _back := Callable()
var game: Gameplay

func _ready() -> void:
	Kit.full(self)
	show_title()

func _notification(what: int) -> void:
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_WM_GO_BACK_REQUEST:
			go_back()
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			if OS.has_feature("mobile") and game and not _overlay and game.state != Gameplay.State.LEVEL_COMPLETE:
				show_pause()

func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		go_back()

func go_back() -> void:
	if _overlay:
		if _overlay_close.is_valid():
			_overlay_close.call()
	elif _back.is_valid():
		_back.call()

func _swap(screen: Control, back: Callable) -> void:
	_close_overlay()
	if _screen:
		_screen.queue_free()
	game = screen as Gameplay
	_screen = screen
	_back = back
	add_child(screen)
	screen.modulate.a = 0
	create_tween().tween_property(screen, "modulate:a", 1.0, 0.2)

func _close_overlay() -> void:
	if _overlay:
		_overlay.queue_free()
		_overlay = null

func _show_overlay(content: Control, close: Callable, dim := Kit.DIM) -> void:
	_close_overlay()
	_overlay_close = close
	_overlay = Kit.full(Control.new())
	_overlay.z_index = 100
	add_child(_overlay)
	var shade := ColorRect.new()
	shade.color = dim
	_overlay.add_child(Kit.full(shade))
	var center := CenterContainer.new()
	_overlay.add_child(Kit.full(center))
	center.add_child(content)
	_overlay.modulate.a = 0
	create_tween().tween_property(_overlay, "modulate:a", 1.0, 0.15)

## Menu backdrop: the room itself, softly dimmed.
func _backdrop(tidy: float, dim: float) -> Control:
	var root := Kit.full(Control.new())
	var room := RoomView.new(Game.time_of_day())
	root.add_child(room)
	var place := func():
		var k := maxf(1.0, maxf(root.size.y / room.size.y, root.size.x / room.size.x))
		room.scale = Vector2(k, k)
		room.position = (root.size - room.size * k) / 2.0
	root.resized.connect(place)
	room.set_tidiness(tidy, false)
	var shade := ColorRect.new()
	shade.color = Color(0.11, 0.07, 0.13, dim)
	shade.mouse_filter = MOUSE_FILTER_IGNORE
	root.add_child(Kit.full(shade))
	return root

func _column(root: Control, gap := 36) -> VBoxContainer:
	var m := MarginContainer.new()
	var inset := Kit.safe_insets(self)
	m.add_theme_constant_override("margin_left", 80)
	m.add_theme_constant_override("margin_right", 80)
	m.add_theme_constant_override("margin_top", 60 + int(inset.x))
	m.add_theme_constant_override("margin_bottom", 90 + int(inset.y))
	root.add_child(Kit.full(m))
	var v := Kit.vbox(gap)
	m.add_child(v)
	return v

func _spacer(v: BoxContainer, ratio := 1.0) -> void:
	var s := Control.new()
	s.size_flags_vertical = SIZE_EXPAND_FILL
	s.size_flags_stretch_ratio = ratio
	s.mouse_filter = MOUSE_FILTER_IGNORE
	v.add_child(s)

func _title_bar(v: VBoxContainer, text: String, back: Callable) -> void:
	var row := Kit.hbox(28)
	row.add_child(Kit.button("", back, "btn_wood", "ic_back"))
	var l := Kit.label(text, 64, Kit.CREAM)
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.autowrap_mode = TextServer.AUTOWRAP_WORD
	row.add_child(l)
	v.add_child(row)

# --- screens ---------------------------------------------------------------------

func show_title() -> void:
	var root := _backdrop(1.0, 0.12)
	var v := _column(root)
	_spacer(v, 0.10)
	for part in [["TITLE_1", 215, "fffbee"], ["TITLE_2", 215, "f3c55c"]]:
		var l := Kit.label(tr(part[0]), part[1], Color(part[2]))
		l.add_theme_color_override("font_outline_color", Kit.INK)
		l.add_theme_constant_override("outline_size", 48)
		v.add_child(l)
	v.add_theme_constant_override("separation", -70)
	_spacer(v, 2.0)
	var buttons := Kit.vbox(30)
	v.add_child(buttons)
	var next: Dictionary = Game.continue_level()
	if not next.is_empty() and (Game.save.done.size() > 0 or Game.save.active.size() > 0):
		buttons.add_child(Kit.button(tr("CONTINUE"), func(): play(next), "btn_green", "", 60))
		buttons.add_child(Kit.button(tr("PLAY"), show_modes, "btn_cream", "", 60))
	else:
		# First session goes straight into the tutorial level.
		buttons.add_child(Kit.button(tr("PLAY"), func(): play(Game.levels.organize[0]) if Game.save.done.is_empty() else show_modes(), "btn_green", "", 60))
	buttons.add_child(Kit.button(tr("SETTINGS"), show_settings, "btn_wood", "ic_gear"))
	_swap(root, func(): get_tree().quit())

func show_modes() -> void:
	var root := _backdrop(0.5, 0.55)
	var v := _column(root, 48)
	_title_bar(v, tr("CHOOSE_MODE"), show_title)
	_spacer(v)
	for m in [["organize", "MODE_ORGANIZE", "bins/toys", 4], ["find", "MODE_FIND", "items/camera", 1]]:
		var p := Kit.panel("panel_paper", 44)
		var col := Kit.vbox(18)
		p.add_child(col)
		var pic := TextureRect.new()
		var at := AtlasTexture.new()
		at.atlas = load("res://assets/art/%s.png" % m[2])
		var w := at.atlas.get_width() / int(m[3])
		at.region = Rect2(w * (int(m[3]) - 1), 0, w, at.atlas.get_height())
		pic.texture = at
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size.y = at.region.size.y * (3 if m[3] == 4 else 5)
		col.add_child(pic)
		col.add_child(Kit.label(tr(m[1] + "_DESC"), 42))
		col.add_child(_star_line(m[0]))
		col.add_child(Kit.button(tr(m[1]), show_levels.bind(m[0]), "btn_green", "ic_box" if m[0] == "organize" else "ic_search", 56))
		v.add_child(p)
	_spacer(v)
	_swap(root, show_title)

func _stars_row(count: int, scale_by: float) -> HBoxContainer:
	var row := Kit.hbox(int(6 * scale_by))
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter = MOUSE_FILTER_IGNORE
	for i in 3:
		var t := TextureRect.new()
		t.texture = Kit.tex("ic_star" if i < count else "ic_star_off")
		t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		t.custom_minimum_size = Vector2(48, 48) * scale_by
		t.mouse_filter = MOUSE_FILTER_IGNORE
		row.add_child(t)
	return row

func _star_line(mode: String) -> Control:
	var row := Kit.hbox(14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(Kit.label(tr("PROGRESS") % [Game.done_in(mode), Game.levels[mode].size()], 40, Color("8d2f39")))
	var t := TextureRect.new()
	t.texture = Kit.tex("ic_star")
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(t)
	row.add_child(Kit.label("%d/%d" % [Game.stars_in(mode), Game.levels[mode].size() * 3], 40, Color("8d2f39")))
	return row

func show_levels(mode: String) -> void:
	var root := _backdrop(float(Game.done_in(mode)) / Game.levels[mode].size(), 0.55)
	var v := _column(root, 40)
	_title_bar(v, tr("MODE_ORGANIZE" if mode == "organize" else "MODE_FIND"), show_modes)
	var p := Kit.panel("panel_paper", 40)
	v.add_child(p)
	var col := Kit.vbox(30)
	p.add_child(col)
	col.add_child(Kit.label(tr("BEDROOM"), 60))
	col.add_child(_star_line(mode))
	p.size_flags_vertical = SIZE_EXPAND_FILL
	p.size_flags_stretch_ratio = 12.0
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.scroll_deadzone = 24
	col.add_child(scroll)
	var grid := GridContainer.new()
	grid.columns = 3
	grid.size_flags_horizontal = SIZE_EXPAND_FILL
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 26)
	scroll.add_child(grid)
	var current: Control
	var list: Array = Game.levels[mode]
	for i in list.size():
		var l: Dictionary = list[i]
		var open := Game.is_unlocked(l)
		var done := Game.is_done(l.level_id)
		var here := open and not done and current == null
		var cell := Kit.vbox(4)
		cell.size_flags_horizontal = SIZE_EXPAND_FILL
		var b := Kit.button(str(i + 1) if open else "", play.bind(l), "btn_green" if here else ("btn_cream" if done else "btn_wood"), "" if open else "ic_lock", 64)
		b.custom_minimum_size.y = 150
		b.disabled = not open
		b.mouse_filter = MOUSE_FILTER_PASS # lets a drag that starts on a button scroll the list
		cell.add_child(b)
		var best: Dictionary = Game.record(l.level_id)
		cell.add_child(_stars_row(int(best.get("stars", 0)), 1.0) if open else Control.new())
		var time := Kit.label(Game.clock(best.time) if best.has("time") else " ", 36)
		cell.add_child(time)
		grid.add_child(cell)
		if here:
			current = cell
	if current:
		(func(): scroll.scroll_vertical = int(current.position.y - 260)).call_deferred()
	_swap(root, show_modes)

func play(level: Dictionary) -> void:
	var g := Gameplay.new(level)
	g.pause_requested.connect(show_pause)
	g.finished.connect(show_complete)
	_swap(g, show_pause)

func _leave_level() -> void:
	Game.track("level_exited", {"level_id": game.level.level_id, "progress": game.session().done_count()})
	show_levels(game.level.mode)

func _restart_level() -> void:
	var level := game.level
	Game.track("level_restarted", {"level_id": level.level_id, "reason": "pause_menu"})
	Game.clear_active(level.level_id)
	play(level)

# --- overlays ----------------------------------------------------------------------

func show_pause() -> void:
	if game == null or game.state == Gameplay.State.LEVEL_COMPLETE:
		return
	game.set_paused(true)
	var resume := func(): _close_overlay(); game.set_paused(false)
	var p := Kit.panel()
	var v := Kit.vbox(28)
	v.custom_minimum_size.x = 700
	p.add_child(v)
	v.add_child(Kit.label(tr("PAUSE"), 72))
	v.add_child(Kit.label(Game.localized(game.level.name), 42, Color("8d2f39")))
	v.add_child(Kit.button(tr("RESUME"), resume, "btn_green"))
	v.add_child(Kit.button(tr("RESTART"), _restart_level, "btn_cream"))
	v.add_child(Kit.button(tr("SETTINGS"), show_settings, "btn_wood", "ic_gear"))
	v.add_child(Kit.button(tr("QUIT_LEVEL"), _leave_level, "btn_red"))
	_show_overlay(p, resume)

func show_settings() -> void:
	var close := func():
		if game:
			show_pause()
		else:
			show_title()
	var p := Kit.panel()
	var v := Kit.vbox(30)
	v.custom_minimum_size.x = 800
	p.add_child(v)
	v.add_child(Kit.label(tr("SETTINGS"), 72))
	for k in [["music", "MUSIC"], ["sfx", "SFX"]]:
		var row := Kit.hbox(30)
		var l := Kit.label(tr(k[1]), 48)
		l.custom_minimum_size.x = 260
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		row.add_child(l)
		var set_volume := func(step: float, meter: ProgressBar):
			Game.set_setting(k[0], clampf(snappedf(float(Game.setting(k[0])) + step, 0.1), 0.0, 1.0))
			meter.value = Game.setting(k[0])
		var meter := ProgressBar.new()
		meter.show_percentage = false
		meter.max_value = 1.0
		meter.step = 0.01
		meter.value = Game.setting(k[0])
		meter.custom_minimum_size.y = 42
		meter.size_flags_horizontal = SIZE_EXPAND_FILL
		meter.size_flags_vertical = SIZE_SHRINK_CENTER
		meter.add_theme_stylebox_override("background", Kit.box("bar_bg", 12, 0))
		meter.add_theme_stylebox_override("fill", Kit.box("bar_fill", 12, 0))
		row.add_child(Kit.button("−", func(): set_volume.call(-0.2, meter), "btn_wood", "", 60))
		row.add_child(meter)
		row.add_child(Kit.button("+", func(): set_volume.call(0.2, meter), "btn_wood", "", 60))
		v.add_child(row)
	for k in [["show_timer", "SHOW_TIMER"], ["haptics", "HAPTICS"], ["reduce_motion", "REDUCE_MOTION"]]:
		var on: bool = Game.setting(k[0])
		v.add_child(_setting_row(tr(k[1]), tr("ON" if on else "OFF"), "btn_green" if on else "btn_cream", func():
			Game.set_setting(k[0], not on)
			show_settings()))
	v.add_child(_setting_row(tr("LANGUAGE"), "Português" if Game.setting("locale") == "pt_BR" else "English", "btn_cream", func():
		Game.set_setting("locale", "en" if Game.setting("locale") == "pt_BR" else "pt_BR")
		show_settings()))
	v.add_child(Kit.button(tr("BACK"), close, "btn_wood", "ic_back"))
	_show_overlay(p, close)

func _setting_row(text: String, value: String, style: String, on_press: Callable) -> Control:
	var row := Kit.hbox(30)
	var l := Kit.label(text, 48)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	l.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(l)
	var b := Kit.button(value, on_press, style, "", 44)
	b.custom_minimum_size = Vector2(300, 130)
	row.add_child(b)
	return row

func show_complete(level: Dictionary) -> void:
	var organize: bool = level.mode == "organize"
	var next: Dictionary = Game.next_level(level)
	var to_levels := show_levels.bind(level.mode)
	var p := Kit.panel()
	var v := Kit.vbox(26)
	v.custom_minimum_size.x = 760
	p.add_child(v)
	v.add_child(Kit.label(tr("DONE_TITLE" if organize else "DONE_FIND"), 84, Color("2d5c35")))
	v.add_child(Kit.label(Game.localized(level.name), 44))
	var r: Dictionary = game.result
	var best: Dictionary = Game.record(level.level_id)
	v.add_child(_stars_row(r.stars, 2.6))
	if r.stars < 3:
		v.add_child(Kit.label(tr("STARS_TIP" if organize else "STARS_TIP_FIND"), 38, Color("8d2f39")))
	for line in [["SCORE", str(r.score), str(best.score), r.beaten.score], ["TIME", Game.clock(r.time), Game.clock(best.time), r.beaten.time]]:
		var stat := Kit.hbox(20)
		var a := Kit.label(tr(line[0]) + "  " + line[1], 54)
		a.size_flags_horizontal = SIZE_EXPAND_FILL
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		stat.add_child(a)
		stat.add_child(Kit.label(tr("NEW_BEST") if line[3] else tr("BEST") % line[2], 42, Color("2d5c35") if line[3] else Color("8d2f39")))
		v.add_child(stat)
	if next.is_empty():
		var l := Kit.label(tr("ALL_DONE"), 42)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
	else:
		v.add_child(Kit.button(tr("NEXT"), play.bind(next), "btn_green", "", 58))
	var row := Kit.hbox(24)
	for b in [Kit.button(tr("REPLAY"), play.bind(level), "btn_cream", "ic_restart", 44), Kit.button(tr("LEVELS"), to_levels, "btn_wood", "ic_box", 44)]:
		b.size_flags_horizontal = SIZE_EXPAND_FILL
		row.add_child(b)
	v.add_child(row)
	_show_overlay(p, to_levels, Color(0.08, 0.05, 0.1, 0.25))
