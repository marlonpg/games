extends Node
## Player preferences and remappable controls, stored apart from save games.
static var PATH := "user://settings.cfg" if not Db.sandbox() else "user://shot_settings.cfg"
const ACTIONS := {"pace_up": ["Raise pace", KEY_D, KEY_RIGHT, JOY_BUTTON_DPAD_RIGHT], "pace_down": ["Ease pace", KEY_A, KEY_LEFT, JOY_BUTTON_DPAD_LEFT], "lane_out": ["Move out (away from rail)", KEY_W, KEY_UP, JOY_BUTTON_DPAD_UP], "lane_in": ["Move in (toward rail)", KEY_S, KEY_DOWN, JOY_BUTTON_DPAD_DOWN],
	"burst": ["Burst", KEY_SPACE, KEY_ENTER, JOY_BUTTON_A], "pause_time": ["Pause / resume time", KEY_P, KEY_NONE, JOY_BUTTON_START], "speed_1": ["Speed 1x", KEY_1, KEY_NONE, -1], "speed_2": ["Speed 2x", KEY_2, KEY_NONE, -1], "speed_4": ["Speed 4x", KEY_3, KEY_NONE, -1], "rotate": ["Rotate building", KEY_R, KEY_NONE, JOY_BUTTON_X], "back": ["Back / menu", KEY_ESCAPE, KEY_NONE, JOY_BUTTON_B]}
var data := {"master": .9, "music": .7, "sfx": .9, "ambience": .8, "fullscreen": false, "reduced_motion": false, "text_scale": 1.0, "pause_menus": true, "auto_pause": true, "keys": {}}
signal changed

func _ready() -> void:
	var c := ConfigFile.new()
	if c.load(PATH) == OK: for k in data: data[k] = c.get_value("s", k, data[k])
	for a in ACTIONS:
		if not InputMap.has_action(a): InputMap.add_action(a)
		bind(a, int(data.keys.get(a, ACTIONS[a][1])), false)
	apply()

func bind(a: String, key: int, store := true) -> void:
	InputMap.action_erase_events(a)
	for k in [key, ACTIONS[a][2]]: if k != KEY_NONE: var e := InputEventKey.new(); e.physical_keycode = k; InputMap.action_add_event(a, e)
	if ACTIONS[a][3] >= 0: var j := InputEventJoypadButton.new(); j.button_index = ACTIONS[a][3]; InputMap.action_add_event(a, j)
	if store: data.keys[a] = key; save()
func key_of(a: String) -> int: return int(data.keys.get(a, ACTIONS[a][1]))
func key_name(a: String) -> String: return OS.get_keycode_string(key_of(a))
func put(k: String, v: Variant) -> void: data[k] = v; apply(); save()
func apply() -> void:
	for b in [["Master", "master", 0.0], ["Music", "music", -5.0], ["SFX", "sfx", -1.0], ["Ambience", "ambience", -7.0]]:
		var i := AudioServer.get_bus_index(b[0])
		if i >= 0: AudioServer.set_bus_volume_db(i, linear_to_db(maxf(.0001, data[b[1]])) + b[2]); AudioServer.set_bus_mute(i, data[b[1]] < .01)
	if DisplayServer.get_name() != "headless" and not OS.has_environment("GNG_SHOT"):
		var m := DisplayServer.WINDOW_MODE_FULLSCREEN if data.fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		if (DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN) != data.fullscreen: DisplayServer.window_set_mode(m)
	changed.emit()
func save() -> void:
	var c := ConfigFile.new()
	for k in data: c.set_value("s", k, data[k])
	c.save(PATH)
