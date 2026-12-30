class_name Hud
extends Control
## Scoreboard, timing ring, aim marker, prompts and menu, all drawn in code.

signal chosen(mode: String)

const INK := Color(0.03, 0.045, 0.09, 0.88)
const GOLD := Color(1.0, 0.78, 0.16)
var game: Match
var cam: Camera3D
var menu := true
var paused := false
var result := ""
var power := -1.0
var cam_name := ""
var _big := ""
var _small := ""
var _big_t := 0.0
var _font: Font
var _bold: Font
var _pick := 0
var _items: Array[String] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	var f := SystemFont.new(); f.font_names = ["Bahnschrift", "Segoe UI", "Arial"]; f.font_weight = 500
	var b := SystemFont.new(); b.font_names = ["Bahnschrift", "Segoe UI", "Arial"]; b.font_weight = 700
	_font = f
	_bold = b

func shout(big: String, small: String) -> void:
	_big = big; _small = small; _big_t = 1.7

func _process(dt: float) -> void:
	_big_t = maxf(_big_t - dt, 0.0)
	queue_redraw()

func _text(at: Vector2, s: String, size: int, c := Color.WHITE, align := 0, bold := false) -> void:
	var f := _bold if bold else _font
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	draw_string(f, at - Vector2(w * align * 0.5, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)

func menu_input(e: InputEvent) -> void:
	if not (menu or paused or result != ""):
		return
	if e.is_action_pressed("ui_down"): _pick = (_pick + 1) % _items.size()
	if e.is_action_pressed("ui_up"): _pick = (_pick + _items.size() - 1) % _items.size()
	if e is InputEventMouseMotion:
		for i in _items.size():
			if _row(i).has_point(get_local_mouse_position()): _pick = i
	var click: bool = e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT and _row(_pick).has_point(get_local_mouse_position())
	if e.is_action_pressed("ui_accept") or click:
		chosen.emit(_items[_pick])
		get_viewport().set_input_as_handled()

func _row(i: int) -> Rect2:
	return Rect2(110, 500 + i * 74, 520, 60)

func _draw() -> void:
	if menu or paused or result != "":
		_menu()
		return
	if game == null:
		return
	_score()
	_court_marks()
	if _big_t > 0.0:
		var a := minf(_big_t * 3.0, 1.0)
		var y := 250.0
		_text(Vector2(size.x / 2, y), _big, 78, Color(1, 1, 1, a), 1, true)
		_text(Vector2(size.x / 2, y + 44), _small, 30, Color(GOLD, a), 1)
	_prompts()

func _menu() -> void:
	draw_rect(Rect2(0, 0, size.x, size.y), Color(0.01, 0.015, 0.04, 0.45))
	draw_rect(Rect2(0, 0, 740, size.y), Color(0.02, 0.03, 0.07, 0.80))
	draw_rect(Rect2(740, 0, 5, size.y), GOLD)
	_text(Vector2(106, 300), "VOLI", 190, Color.WHITE, 0, true)
	_text(Vector2(112, 352), "Movement captured from professional matches", 27, GOLD)
	if result != "":
		_items = ["Play again", "Main menu"]
		_text(Vector2(112, 440), result, 44, Color.WHITE, 0, true)
	elif paused:
		_items = ["Resume", "Main menu", "Quit"]
	else:
		_items = ["Play match", "Quick set to 15", "Watch CPU match", "Quit"]
	_pick = mini(_pick, _items.size() - 1)
	for i in _items.size():
		var r := _row(i)
		draw_rect(r, GOLD if i == _pick else Color(1, 1, 1, 0.07))
		_text(r.position + Vector2(22, 42), _items[i], 32, Color(0.04, 0.05, 0.1) if i == _pick else Color.WHITE, 0, true)
	var y := 500.0 + _items.size() * 74 + 40
	for l in ["Mouse  aim serves and attacks", "Space  time every touch as the ring closes", "Hold Space  serve power      F  float / jump serve", "1 2 3 4  set left, middle, right, back row", "Shift  tip      A D  shift the block      C  camera"]:
		_text(Vector2(112, y), l, 22, Color(1, 1, 1, 0.72))
		y += 32

func _score() -> void:
	var o := Vector2(56, 46)
	var names := ["AURORA", "NORDICA"]
	var cols := [Color(0.05, 0.25, 0.75), Color(0.75, 0.05, 0.08)]
	draw_rect(Rect2(o, Vector2(430, 108)), INK)
	for t in 2:
		var y := o.y + t * 54
		draw_rect(Rect2(o.x, y, 8, 54), cols[t])
		_text(Vector2(o.x + 26, y + 37), names[t], 28, Color.WHITE, 0, true)
		if game.server == t:
			draw_circle(Vector2(o.x + 212, y + 27), 7, GOLD)
		_text(Vector2(o.x + 290, y + 37), str(game.sets[t]), 26, Color(1, 1, 1, 0.65), 1)
		draw_rect(Rect2(o.x + 340, y + 4, 84, 46), Color(1, 1, 1, 0.10))
		_text(Vector2(o.x + 382, y + 41), str(game.score[t]), 38, Color.WHITE, 1, true)
	draw_line(o + Vector2(0, 54), o + Vector2(430, 54), Color(1, 1, 1, 0.12))

func _at(p: Vector3) -> Vector2:
	return cam.unproject_position(p)

func _ring3(p: Vector3, r: float, c: Color, w := 3.0) -> void:
	var pts := PackedVector2Array()
	for i in 33:
		var q := p + Vector3(cos(i * TAU / 32) * r, 0.02, sin(i * TAU / 32) * r)
		if cam.is_position_behind(q):
			return
		pts.append(_at(q))
	draw_polyline(pts, c, w, true)

func _court_marks() -> void:
	var mine := game.human
	if mine < 0:
		return
	var n := game.next
	if not n.is_empty() and n.team == mine:
		var p: Player = n.player
		_ring3(p.position, 0.5, GOLD, 4.0)
		var left: float = n.t - game.now
		var c := _at(n.p)
		if left < 1.1 and not cam.is_position_behind(n.p):
			left -= Match.PRESS_LEAD
			var good := absf(left) < 0.07
			draw_arc(c, 22, 0, TAU, 40, Color(1, 1, 1, 0.9), 3.0, true)
			draw_arc(c, 22 + maxf(left, 0.0) * 120.0, 0, TAU, 48, Color(0.3, 1.0, 0.5) if good else GOLD, 5.0, true)
	var attacking: bool = game._hitters.size() > 0 and game.holder == mine
	if attacking or (game.server == mine and game.phase in [Match.Phase.READY, Match.Phase.SERVING]):
		_ring3(game.aim, 0.42, Color(1, 0.3, 0.2), 4.0)
		_ring3(game.aim, 0.10, Color(1, 0.3, 0.2), 4.0)
	if game.holder == mine and not n.is_empty() and n.kind == "set":
		var keys := {left = "1", middle = "2", right = "3", back = "4"}
		var calls := ["", "left", "middle", "right", "back"]
		for o: String in game._hitters:
			var h: Dictionary = game._hitters[o]
			var q := _at(h.player.position + Vector3(0, 2.35, 0))
			var on: bool = calls[game.set_call] == o
			draw_circle(q, 21, GOLD if on else INK)
			_text(q + Vector2(0, 9), keys[o], 26, Color(0.05, 0.05, 0.1) if on else Color.WHITE, 1, true)

func _prompts() -> void:
	var mine := game.human
	var s := "C  camera: %s      Esc  menu" % cam_name
	_text(Vector2(size.x - 40, size.y - 30), s, 20, Color(1, 1, 1, 0.55), 2)
	if mine < 0:
		return
	var tip := ""
	var n := game.next
	if game.server == mine and game.phase == Match.Phase.READY:
		tip = "Aim with the mouse, hold SPACE for power, release to toss      F: %s" % ("float serve" if game.float_serve else "jump serve")
	elif game.server == mine and game.phase == Match.Phase.SERVING:
		tip = "SPACE as you strike the ball"
	elif not n.is_empty() and n.team == mine:
		tip = {spike = "SPACE to hit      Shift: tip", set = "1-4 choose the hitter, SPACE to set"}.get(n.kind, "SPACE to pass")
	elif not game._blocks.is_empty() and game.holder != mine:
		tip = "SPACE to time the block"
	if tip != "":
		var w := _font.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 26).x
		draw_rect(Rect2(size.x / 2 - w / 2 - 26, size.y - 112, w + 52, 52), INK)
		_text(Vector2(size.x / 2, size.y - 77), tip, 26, Color.WHITE, 1)
	if power >= 0.0:
		var r := Rect2(size.x / 2 - 220, size.y - 160, 440, 24)
		draw_rect(r, INK)
		draw_rect(Rect2(r.position, Vector2(440 * power, 24)), Color(0.3, 0.9, 0.5).lerp(Color(1.0, 0.25, 0.15), smoothstep(0.6, 1.0, power)))
