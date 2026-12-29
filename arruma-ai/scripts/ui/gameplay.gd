class_name Gameplay
extends Control
## Plays one level (either mode): input, feedback, tutorial, hints and saving.

signal finished(level: Dictionary)
signal pause_requested

enum State { IDLE, OBJECT_SELECTED, PAUSED, LEVEL_COMPLETE }
const HEADER := 150.0
const TRAY := 384.0
const TOUCH_SLACK := 14 # art px around a sprite that still count as a tap (48dp targets)

var level: Dictionary
var state := State.IDLE
var organize: OrganizeSession
var find: FindSession
var room: RoomView
var _views := {}
var _slots := {}
var _cards := {}
var _bar: ProgressBar
var _progress: Label
var _toast: PanelContainer
var _toast_label: Label
var _toast_tween: Tween
var _header: PanelContainer
var _tray: PanelContainer
var _fx := Control.new()
var result := {}
var _clock: Label
var _score: Label
var _started := false # the stopwatch waits for the first touch
var _seconds := 0.0
var _flying := 0
var _tutorial := 0 # 0 off, 1 pick object, 2 pick destination, 3 one free move
var _resumed := false

func _init(level_data: Dictionary) -> void:
	level = level_data

func is_organize() -> bool:
	return level.mode == "organize"

func session() -> RefCounted:
	return organize if is_organize() else find

func _ready() -> void:
	Kit.full(self)
	var active: Dictionary = Game.save.active.get(level.level_id, {})
	var ids: Array = active.get("ids", [])
	_seconds = active.get("seconds", 0.0)
	_started = _seconds > 0.0
	room = RoomView.new(level.time_of_day, level.get("flashlight", false))
	if is_organize():
		organize = OrganizeSession.new(level, ids, active)
	else:
		find = FindSession.new(level, ids, active)
	_resumed = session().done_count() > 0
	add_child(room)
	_build_items()
	_build_header()
	_build_tray()
	_build_toast()
	Kit.full(_fx)
	_fx.mouse_filter = MOUSE_FILTER_IGNORE
	_fx.z_index = 95
	add_child(_fx)
	resized.connect(_layout)
	_layout()
	_refresh()
	room.set_tidiness(_tidiness(), false)
	_save()
	Game.track("level_started", {"level_id": level.level_id, "mode_id": level.mode})
	if session().is_complete():
		_complete.call_deferred()
	elif _resumed:
		toast(tr("MSG_RESUMED"))
	elif level.get("tutorial", false) and not Game.save.tutorial_done:
		_tutorial = 1
		var first := _first_hint()
		toast(tr("TUT_START") % _item_name(first).to_lower(), 0.0)
		_views[first].pulse(4)
	elif room.has_flashlight():
		toast(tr("MSG_FLASHLIGHT"), 3.0)
	elif is_organize() and not organize.locks().is_empty():
		toast(tr("MSG_LOCK_INTRO"), 3.0)
	else:
		toast(tr("GOAL_ORGANIZE" if is_organize() else "GOAL_FIND"))

func _process(delta: float) -> void:
	if state != State.PAUSED and state != State.LEVEL_COMPLETE and _started:
		_seconds += delta
		_clock.text = Game.clock(_seconds)

func _save() -> void:
	var data: Dictionary = session().progress_data()
	data.seconds = _seconds
	Game.save_active(level.level_id, data)

func _mistakes() -> int:
	return organize.mistakes if is_organize() else find.hints

func _tidiness() -> float:
	return 0.6 * session().done_count() / session().total()

func _item_name(id: String) -> String:
	return Game.localized(Game.catalog.items[_views[id].data.item].name)

# --- layout ------------------------------------------------------------------

func _layout() -> void:
	var inset := Kit.safe_insets(self)
	_header.position = Vector2(0, 0)
	_header.size = Vector2(size.x, HEADER + inset.x)
	(_header.get_theme_stylebox("panel") as StyleBoxTexture).content_margin_top = 14 + inset.x
	_tray.size = Vector2(size.x, TRAY + inset.y)
	_tray.position = Vector2(0, size.y - _tray.size.y)
	var top := _header.size.y
	var bottom := _tray.position.y
	# Keep the play area (art y 50..506) centred between header and tray, on whole pixels.
	var y := (top + bottom) / 2.0 - 834.0
	y = clampf(y, minf(top, bottom - RoomView.ART.y * RoomView.S), top)
	room.position = Vector2(roundf((size.x - room.size.x) / 2.0), roundf(y))
	_toast.position.y = top + 22

func _build_items() -> void:
	for o in level.objects:
		if is_organize() and organize.is_stored(o.object_id):
			continue
		var v := ItemView.new()
		v.setup(o)
		room.items.add_child(v)
		_views[o.object_id] = v

func _build_header() -> void:
	_header = Kit.panel("panel_wood", 14)
	_header.z_index = 92
	add_child(_header)
	var row := Kit.hbox(20)
	_header.add_child(row)
	row.add_child(Kit.button("", func(): pause_requested.emit(), "btn_wood", "ic_pause"))
	var mid := Kit.vbox(8)
	mid.size_flags_horizontal = SIZE_EXPAND_FILL
	mid.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_child(mid)
	var stats := Kit.hbox(12)
	mid.add_child(stats)
	_score = Kit.label("0", 44, Color("fbe28e"))
	_clock = Kit.label(Game.clock(_seconds), 44, Kit.CREAM)
	var timer_icon := _icon("ic_clock")
	stats.add_child(timer_icon)
	stats.add_child(_clock)
	var gap := Control.new()
	gap.size_flags_horizontal = SIZE_EXPAND_FILL
	stats.add_child(gap)
	stats.add_child(_icon("ic_star"))
	stats.add_child(_score)
	timer_icon.visible = Game.setting("show_timer")
	_clock.visible = Game.setting("show_timer")
	Game.settings_changed.connect(func():
		timer_icon.visible = Game.setting("show_timer")
		_clock.visible = Game.setting("show_timer"))
	var line := Kit.hbox(18)
	mid.add_child(line)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.size_flags_horizontal = SIZE_EXPAND_FILL
	_bar.size_flags_vertical = SIZE_SHRINK_CENTER
	_bar.custom_minimum_size.y = 36
	_bar.max_value = session().total()
	_bar.step = 0.01
	_bar.add_theme_stylebox_override("background", Kit.box("bar_bg", 12, 0))
	_bar.add_theme_stylebox_override("fill", Kit.box("bar_fill", 12, 0))
	line.add_child(_bar)
	_progress = Kit.label("", 40, Kit.CREAM)
	line.add_child(_progress)
	row.add_child(Kit.button("", use_hint, "btn_wood", "ic_hint"))

func _icon(name: String) -> TextureRect:
	var t := TextureRect.new()
	t.texture = Kit.tex(name)
	t.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	t.mouse_filter = MOUSE_FILTER_IGNORE
	return t

func _build_tray() -> void:
	_tray = Kit.panel("panel_wood", 18)
	_tray.z_index = 92
	add_child(_tray)
	var row := Kit.hbox(12)
	_tray.add_child(row)
	if is_organize():
		for d in level.destinations:
			var slot := BinSlot.new()
			slot.setup(d, organize.total_for(d), organize.count_for(d))
			slot.tapped.connect(_on_bin)
			row.add_child(slot)
			_slots[d] = slot
		return
	for id in level.targets:
		var card := Kit.panel("slot", 10)
		card.size_flags_horizontal = SIZE_EXPAND_FILL
		card.mouse_filter = MOUSE_FILTER_IGNORE
		var v := Kit.vbox(4)
		v.alignment = BoxContainer.ALIGNMENT_CENTER
		card.add_child(v)
		var pic := TextureRect.new()
		var crop := AtlasTexture.new() # small objects fill the card so they are easy to recognise
		crop.atlas = ItemView.padded(_views[id].data.item).tex
		crop.region = crop.atlas.get_image().get_used_rect()
		pic.texture = crop
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size = Vector2(174, 156)
		v.add_child(pic)
		var l := Kit.label(_item_name(id), 34)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD
		v.add_child(l)
		var check := TextureRect.new()
		check.texture = Kit.tex("ic_check")
		check.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		check.custom_minimum_size.y = 52
		v.add_child(check)
		row.add_child(card)
		_cards[id] = {"card": card, "check": check, "pic": pic}

func _build_toast() -> void:
	_toast = Kit.panel("panel_paper", 26)
	_toast.mouse_filter = MOUSE_FILTER_IGNORE
	_toast.z_index = 94
	_toast_label = Kit.label("", 42)
	_toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_label.custom_minimum_size.x = 820
	_toast.add_child(_toast_label)
	_toast.modulate.a = 0
	add_child(_toast)

## seconds = 0 keeps the message until the next one.
func toast(text: String, seconds := 1.8) -> void:
	_toast_label.text = text
	_toast.reset_size()
	_toast.position.x = (size.x - _toast.size.x) / 2.0
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 1.0, 0.12)
	if seconds > 0:
		_toast_tween.tween_interval(seconds)
		_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.3)

func hide_toast() -> void:
	if _toast_tween:
		_toast_tween.kill()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, 0.2)

func _refresh() -> void:
	_progress.text = "%d/%d" % [session().done_count(), session().total()]
	_bar.value = session().done_count()
	_score.text = str(session().score)
	if is_organize():
		for id in _views:
			_views[id].show_state(organize.is_accessible(id), organize.selected == id)
		for d in _slots:
			_slots[d].set_ready(organize.selected != "")
			_slots[d].set_locked(organize.is_locked(d))
	else:
		for id in _views:
			_views[id].set_outline(Color(0.85, 1, 0.5, 1) if find.found.has(id) else Color.TRANSPARENT)
		for id in _cards:
			var ok := find.found.has(id)
			_cards[id].check.modulate.a = 1.0 if ok else 0.0
			_cards[id].pic.modulate = Color(1, 1, 1, 0.55) if ok else Color.WHITE
			_cards[id].card.add_theme_stylebox_override("panel", Kit.box("slot_ready" if ok else "slot", 15, 10))

# --- input ---------------------------------------------------------------------

func _gui_input(event: InputEvent) -> void:
	if room.has_flashlight() and event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
		if state == State.IDLE:
			room.move_light(room.to_art(event.global_position))
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if state == State.IDLE or state == State.OBJECT_SELECTED:
			_started = true
			tap(room.to_art(event.global_position))

## Topmost object under the finger, preferring reachable ones when the tap is ambiguous.
func pick(art: Vector2) -> String:
	var direct := ""
	var direct_z := -1
	var near := ""
	var near_score := 999.0
	for id in _views:
		var v: ItemView = _views[id]
		var d := v.distance_to(art, TOUCH_SLACK)
		if d >= 999.0:
			continue
		if d == 0.0 and v.z_index > direct_z:
			direct = id
			direct_z = v.z_index
		var reachable: bool = organize.is_accessible(id) if is_organize() else find.is_target(id) and not find.found.has(id)
		if reachable and d < near_score:
			near = id
			near_score = d
	if direct != "":
		if is_organize() and not organize.is_accessible(direct) and near_score <= 5.0:
			return near
		# Small targets next to a distractor: forgive a tap that misses by a hair.
		if not is_organize() and not find.remaining().has(direct) and near_score <= 3.0:
			return near
		return direct
	return near

func tap(art: Vector2) -> void:
	# In the dark a tap outside the light only points the flashlight there.
	if not room.is_lit(art):
		room.move_light(art)
		return
	var id := pick(art)
	if not is_organize():
		_tap_find(id)
		return
	if id == "":
		if organize.selected != "" and _tutorial != 2:
			organize.cancel()
			state = State.IDLE
			_refresh()
		return
	if not organize.is_accessible(id):
		Audio.play("reject", 1.2)
		_views[id].wiggle()
		toast(tr("MSG_BLOCKED"))
		return
	if organize.select(id):
		state = State.OBJECT_SELECTED
		Audio.play("select")
		Game.track("object_selected", {"object_id": id, "category_id": Game.catalog.items[_views[id].data.item].category})
		if _tutorial == 1:
			_tutorial = 2
			Game.track("tutorial_step_completed", {"step_id": "select_object"})
		if _tutorial == 2:
			toast(tr("TUT_DEST"), 0.0)
	else:
		state = State.IDLE
		Audio.play("tap")
	_refresh()

func _tap_find(id: String) -> void:
	if id == "":
		return
	if find.try_find(id):
		Audio.play("find")
		Game.buzz(25)
		Game.track("object_found", {"object_id": id})
		_save()
		_float_points(room.to_ui(_views[id].position), FindSession.POINTS)
		_refresh()
		_views[id].pulse(1)
		_sparkle(room.to_ui(_views[id].position))
		room.set_tidiness(_tidiness())
		if find.is_complete():
			_complete()
	elif not find.is_target(id):
		Audio.play("tap")
		_views[id].wiggle()
		toast(tr("MSG_NOT_LISTED"), 1.0)

func _on_bin(destination_id: String) -> void:
	if state == State.PAUSED or state == State.LEVEL_COMPLETE:
		return
	Game.track("destination_selected", {"destination_id": destination_id})
	var outcome := organize.store_in(destination_id)
	match outcome.result:
		OrganizeSession.Result.NONE:
			toast(tr("MSG_PICK_FIRST"))
		OrganizeSession.Result.REJECTED:
			Audio.play("reject")
			Game.buzz(12)
			_slots[destination_id].reject()
			toast(tr("MSG_WRONG"))
			_float_points(_slots[destination_id].drop_point(), outcome.points)
			_save()
			_refresh()
			Game.track("destination_rejected", {"object_id": outcome.object_id, "attempted_destination_id": destination_id})
		OrganizeSession.Result.LOCKED:
			Audio.play("reject", 0.8)
			_slots[destination_id].reject()
			toast(tr("MSG_LOCKED"))
		OrganizeSession.Result.STORED:
			if organize.is_key(outcome.object_id):
				toast(tr("MSG_UNLOCKED"))
			elif organize.streak in [5, 10, 15]:
				toast(tr("MSG_STREAK") % organize.streak, 1.2)
			# Rules and save are committed before any animation, so an interruption is always consistent.
			_save()
			_float_points(_slots[destination_id].drop_point(), outcome.points)
			state = State.LEVEL_COMPLETE if organize.is_complete() else State.IDLE
			Game.track("object_stored", {"object_id": outcome.object_id, "destination_id": destination_id, "correct": true})
			_fly(outcome.object_id, _slots[destination_id])
			_refresh()
			room.set_tidiness(_tidiness())
			for id in outcome.revealed:
				Game.track("object_revealed", {"object_id": id})
				_views[id].pulse(1)
			if not outcome.revealed.is_empty():
				Audio.play("reveal")
			_advance_tutorial()

func _advance_tutorial() -> void:
	if _tutorial == 0:
		return
	if _tutorial == 2:
		_tutorial = 3
		Game.track("tutorial_step_completed", {"step_id": "choose_destination"})
		toast(tr("TUT_REVEAL"), 0.0)
	elif _tutorial == 3:
		_tutorial = 0
		Game.save.tutorial_done = true
		Game.persist()
		Game.track("tutorial_step_completed", {"step_id": "second_object"})
		toast(tr("TUT_FREE"))

func _fly(id: String, slot: BinSlot) -> void:
	var v: ItemView = _views[id]
	_views.erase(id)
	var ghost := Sprite2D.new()
	ghost.texture = v.texture
	ghost.scale = Vector2(3.3, 3.3)
	ghost.position = room.to_ui(v.position)
	v.queue_free()
	_fx.add_child(ghost)
	_flying += 1
	Audio.play("store", 1.0 + 0.05 * mini(organize.streak - 1, 6)) # pitch climbs with the streak
	Game.buzz(25)
	var from := ghost.position
	var to := slot.drop_point()
	var top := Vector2((from.x + to.x) / 2.0, minf(from.y, to.y) - 150.0)
	var t := create_tween()
	t.tween_method(func(k: float): ghost.position = from.lerp(top, k).lerp(top.lerp(to, k), k), 0.0, 1.0, 0.36).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(ghost, "scale", Vector2(1.6, 1.6), 0.36)
	t.tween_callback(func():
		ghost.queue_free()
		_flying -= 1
		slot.set_count(organize.count_for(slot.id))
		slot.bounce()
		_sparkle(to)
		if organize.is_complete() and _flying == 0:
			_complete())

func _float_points(at: Vector2, points: int) -> void:
	if points == 0:
		return
	var l := Kit.label("%+d" % points, 60, Color("fbe28e") if points > 0 else Color("ec9670"))
	l.add_theme_color_override("font_outline_color", Kit.INK)
	l.add_theme_constant_override("outline_size", 18)
	_fx.add_child(l)
	l.reset_size()
	l.position = at - l.size / 2.0
	var t := create_tween()
	t.tween_property(l, "position:y", l.position.y - 130.0, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	t.parallel().tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.5)
	t.tween_callback(l.queue_free)

func _sparkle(at: Vector2, amount := 14) -> void:
	if Game.setting("reduce_motion"):
		return
	var p := CPUParticles2D.new()
	p.position = at
	p.one_shot = true
	p.explosiveness = 0.9
	p.amount = amount
	p.lifetime = 0.7
	p.spread = 180
	p.gravity = Vector2(0, 420)
	p.initial_velocity_min = 140
	p.initial_velocity_max = 330
	p.scale_amount_min = 6
	p.scale_amount_max = 12
	p.color_initial_ramp = Gradient.new()
	p.color_initial_ramp.colors = PackedColorArray([Color("f3c55c"), Color("fffbe2")])
	_fx.add_child(p)
	p.emitting = true
	p.finished.connect(p.queue_free)

# --- help, pause, end --------------------------------------------------------------

func _first_hint() -> String:
	return organize.accessible_ids()[0] if is_organize() else str(find.remaining()[0])

func use_hint() -> void:
	if state == State.LEVEL_COMPLETE or state == State.PAUSED or session().is_complete():
		return
	Audio.play("hint")
	Game.track("hint_used", {"hint_type": "object" if is_organize() else "region"})
	var v: ItemView = _views[_first_hint()]
	if is_organize():
		v.pulse(3)
		return
	_float_points(Vector2(size.x / 2.0, _header.size.y + 190.0), find.use_hint())
	_save()
	_refresh()
	if room.has_flashlight():
		room.move_light(v.position + Vector2(24 if v.position.x < 180 else -24, 14))
	# Region only: the circle is deliberately off-centre from the target.
	toast(tr("MSG_HINT_AREA"))
	var ring := Line2D.new()
	ring.width = 9
	ring.closed = true
	ring.default_color = Color("fff0b8")
	for i in 24:
		ring.add_point(Vector2.from_angle(TAU * i / 24.0) * 185.0)
	ring.position = room.to_ui(v.position + Vector2(18 if v.position.x < 180 else -18, 12))
	_fx.add_child(ring)
	var t := create_tween()
	t.tween_interval(1.4)
	t.tween_property(ring, "modulate:a", 0.0, 0.5)
	t.tween_callback(ring.queue_free)

func set_paused(paused: bool) -> void:
	if state == State.LEVEL_COMPLETE:
		return
	if paused:
		state = State.PAUSED
		_save()
	else:
		state = State.OBJECT_SELECTED if is_organize() and organize.selected != "" else State.IDLE

func _complete() -> void:
	state = State.LEVEL_COMPLETE
	hide_toast()
	room.lights_on()
	result = {"stars": session().stars(), "score": session().score, "time": _seconds}
	result.beaten = Game.mark_done(level.level_id, result.stars, result.score, _seconds)
	Game.track("level_completed", {"level_id": level.level_id, "duration": roundi(_seconds), "mistakes": _mistakes(), "score": result.score, "stars": result.stars})
	room.set_tidiness(1.0)
	Audio.play("complete")
	Game.buzz(60)
	for i in 5:
		_sparkle(Vector2(size.x * (0.15 + 0.175 * i), size.y * 0.4 + 60 * (i % 2)), 20)
	await get_tree().create_timer(1.5).timeout
	finished.emit(level)
