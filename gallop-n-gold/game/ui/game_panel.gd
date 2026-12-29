class_name GamePanel extends Control
## Base window: dim, frame, title, tabs, and a body that rebuilds itself while keeping scroll and focus.
var shell: Node; var title := ""; var ic := "star"; var tabs: Array = []; var tab := ""; var body: Container; var arg := ""; var tabrow: Container; var frame: PanelContainer; var scrolls := {}; var busy := false
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); var dim := ColorRect.new(); dim.color = Color(.05, .03, .1, .55); dim.set_anchors_and_offsets_preset(PRESET_FULL_RECT); add_child(dim); dim.gui_input.connect(func(e): if e is InputEventMouseButton and e.pressed: shell.close())
	frame = PanelContainer.new(); frame.position = Vector2(150, 104); frame.size = Vector2(1620, 862); frame.custom_minimum_size = frame.size; add_child(frame); var v := UI.col([], 14); frame.add_child(v); tabrow = UI.row([], 6)
	v.add_child(UI.row([UI.icon(ic, 56), UI.label(title, 42, UI.CREAM, true), UI.gap(), tabrow, UI.button("Close", func(): shell.close(), "red", 24)], 16)); body = UI.col([], 12); UI.grow(body, true); v.add_child(body)
	if tab == "" and not tabs.is_empty(): tab = tabs[0]
	refresh(); Game.changed.connect(_later); if not Settings.data.reduced_motion: UI.pop(frame)
	(func(): if is_inside_tree(): _focus(tabs.find(tab))).call_deferred()
func _later() -> void: if not busy: busy = true; refresh.call_deferred()
func _focusables(n: Node, o: Array) -> Array:
	for c in n.get_children():
		if c is Control and c.focus_mode == FOCUS_ALL and c.is_visible_in_tree(): o.append(c)
		_focusables(c, o)
	return o
func _focus(i: int) -> void: var f := _focusables(frame, []); if not f.is_empty(): f[clampi(i, 0, f.size() - 1)].grab_focus()
func refresh() -> void:
	busy = false; if not is_inside_tree(): return
	var f := get_viewport().gui_get_focus_owner(); var at := -1
	if f and frame.is_ancestor_of(f): at = _focusables(frame, []).find(f)
	_store(body, []); UI.clear(tabrow)
	for t in tabs: var b := UI.button(t, func(): tab = t; Audio.sfx("open", -8); refresh(), "gold" if t == tab else "btn", 24); tabrow.add_child(b)
	UI.clear(body); build(); _restore.call_deferred(at)
func _store(n: Node, _o: Array) -> void:
	for c in n.get_children():
		if c is ScrollContainer: scrolls[tab + str(c.get_index())] = c.scroll_vertical
		else: _store(c, _o)
func _restore(at: int) -> void:
	if not is_inside_tree(): return
	await get_tree().process_frame
	if not is_inside_tree(): return
	_apply(body); if at >= 0: _focus(at)
func _apply(n: Node) -> void:
	for c in n.get_children():
		if c is ScrollContainer: c.scroll_vertical = scrolls.get(tab + str(c.get_index()), 0)
		else: _apply(c)
func build() -> void: pass
## Runs a rule that returns "" or a reason; reports either way.
func act(e: String, done := "", snd := "good") -> bool:
	if e == "":
		Audio.sfx(snd); _later()
		if done != "": shell.toast(done, "star")
		return true
	Audio.sfx("bad"); shell.toast(e, "settings", true); return false
static func stat(k: String, v: String, c := UI.CREAM) -> Control: var a := UI.label(k, 22, UI.DIM); return UI.row([UI.grow(a), UI.label(v, 24, c, true)], 8)
static func well(kids: Array, sep := 8, pad := 18) -> PanelContainer: return UI.card(UI.col(kids, sep), "well", pad)
static func tag(s: String, c := UI.GOLD) -> Control: var l := UI.label(s, 20, c, true); return UI.card(l, "well", 10)
