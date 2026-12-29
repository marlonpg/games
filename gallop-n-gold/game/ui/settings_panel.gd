extends GamePanel
var waiting := ""
func _init() -> void: title = "Settings"; ic = "settings"; tabs = ["General", "Controls", "How to play", "Credits"]
func build() -> void:
	match tab:
		"General": _general()
		"Controls": _controls()
		"How to play": _text(HELP)
		"Credits": _text(CREDITS)
func _slider(k: String, n: String) -> Control: var s := HSlider.new(); s.max_value = 1; s.step = .05; s.value = Settings.data[k]; s.custom_minimum_size = Vector2(420, 40); s.focus_mode = FOCUS_ALL; var p := UI.label("%d%%" % roundi(s.value * 100), 24); p.custom_minimum_size.x = 80; s.value_changed.connect(func(v): Settings.put(k, v); p.text = "%d%%" % roundi(v * 100); Audio.sfx("hover")); var l := UI.label(n, 26); l.custom_minimum_size.x = 260; return UI.row([l, s, p], 14)
func _toggle(k: String, n: String, d: String) -> Control: var b := UI.button("On" if Settings.data[k] else "Off", func(): Settings.put(k, not Settings.data[k]); refresh(), "green" if Settings.data[k] else "btn", 24); b.custom_minimum_size.x = 110; return UI.card(UI.row([UI.grow(UI.col([UI.label(n, 25, UI.CREAM, true), UI.label(d, 20, UI.DIM)], 0)), b], 14), "card", 14)
func _general() -> void:
	var a := UI.col([UI.label("Sound", 28, UI.GOLD, true), _slider("master", "Overall"), _slider("music", "Music"), _slider("sfx", "Effects"), _slider("ambience", "Ambience"), UI.label("Text size", 28, UI.GOLD, true)], 12); var r := UI.row([], 8)
	for z in [[.9, "Small"], [1.0, "Normal"], [1.12, "Large"]]: r.add_child(UI.button(z[1], func(): Settings.put("text_scale", z[0]); refresh(), "gold" if is_equal_approx(Settings.data.text_scale, z[0]) else "btn", 24))
	a.add_child(r); var b := UI.col([UI.label("Play", 28, UI.GOLD, true), _toggle("fullscreen", "Full screen", "Fill the whole display."), _toggle("reduced_motion", "Reduced motion", "No screen shake, slow motion or streaks."), _toggle("pause_menus", "Pause while a window is open", "The clock waits for you."), _toggle("auto_pause", "Pause at dawn", "Stop each morning so you can plan the day.")], 10); UI.grow(b); body.add_child(UI.row([a, b], 40))
	if Game.active and shell.playing: body.add_child(UI.gap(8)); body.add_child(UI.row([UI.button("Save now", func(): act("" if Game.save_game() else "Could not save.", "Ranch saved."), "green"), UI.button("Save and return to title", func(): Game.save_game(); shell.to_title(), "btn")], 12))
func _controls() -> void:
	body.add_child(UI.label("Choose an action, then press a key. Arrow keys and a gamepad always work too." if waiting == "" else "Press a key for: %s  (Esc cancels)" % Settings.ACTIONS[waiting][0], 25, UI.GOLD if waiting != "" else UI.DIM)); var g := UI.grid(2, [], 10)
	for a in Settings.ACTIONS: var b := UI.button("..." if waiting == a else Settings.key_name(a), func(): waiting = a; refresh(), "gold" if waiting == a else "btn", 24); b.custom_minimum_size.x = 170; var c := UI.card(UI.row([UI.grow(UI.label(Settings.ACTIONS[a][0], 25)), b]), "card", 14); c.custom_minimum_size.x = 740; g.add_child(c)
	body.add_child(g); body.add_child(UI.row([UI.button("Reset all", func(): _reset(), "btn", 22)]))
func _reset() -> void:
	for a in Settings.ACTIONS: Settings.bind(a, Settings.ACTIONS[a][1])
	refresh()
func _input(e: InputEvent) -> void:
	if waiting == "" or not e is InputEventKey or not e.pressed: return
	get_viewport().set_input_as_handled(); var a := waiting; waiting = ""; var k: int = e.physical_keycode
	if k != KEY_ESCAPE:
		for o in Settings.ACTIONS: if o != a and Settings.key_of(o) == k: act("%s is already used for: %s." % [OS.get_keycode_string(k), Settings.ACTIONS[o][0].to_lower()]); refresh(); return
		Settings.bind(a, k)
	refresh()
func _text(t: Array) -> void:
	var v := UI.col([], 8)
	for p in t: v.add_child(UI.label(p[0], 27, UI.GOLD, true)); v.add_child(UI.label(p[1], 23, UI.CREAM, false, true))
	body.add_child(UI.scroll(v))
const HELP := [["The day", "Days run from dawn to dawn. Races start at 14:00. Feed, groom and train in the morning, then race. Click the farmhouse to sleep until the next morning. The game saves itself every night."],
	["Horses", "Each horse has six traits and a hidden ceiling for each. Training closes the gap to the ceiling, a little less each time. A rested, fed, clean and happy horse learns faster and runs closer to its best."],
	["Racing", "You choose the pace, the lane and when to burst. Pushing burns stamina fast. Tucking in behind another horse saves stamina. Inside lanes are shorter on the bends. Press burst as the marker crosses the gold zone for a perfect one, and keep some stamina for the home straight."],
	["The course map", "The map in the corner shows every runner in its silks. Gold ring: the leader. White ring: your horse."],
	["Money", "Bills are due every seventh day. The Village Dash is always free to enter, so there is always a way back."],
	["Breeding", "A foal draws on both parents, then drifts back toward the average. It is grown after 56 days. Close relatives cannot be paired."],
	["Betting", "On race day you can bet ranch money on races you have no runner in. It is pretend money, and the odds favour the house."]]
const CREDITS := [["Gallop n' Gold", "Design, code, art and sound made for this project. All horses, people, stables and races are invented."], ["Fonts", "Jersey 15 and Pixelify Sans, both under the SIL Open Font License."], ["Engine", "Made with Godot Engine, under the MIT license (godotengine.org/license)."], ["A note on care", "Horse care here is a game. For a real horse, ask a vet, a farrier or an experienced keeper."]]
