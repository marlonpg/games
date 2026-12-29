extends Node
## Content, progress, settings, localisation and the local (never uploaded) event log.

signal settings_changed

const LEVEL_DIR := "res://data/levels/"
const LOG_LIMIT := 512 * 1024

var catalog: Dictionary
var levels := {"organize": [], "find": []}
var save := {"done": {}, "records": {}, "active": {}, "last_level": "", "tutorial_done": false,
	"settings": {"music": 0.7, "sfx": 0.9, "haptics": true, "reduce_motion": false, "show_timer": true, "locale": "pt_BR"}}
var _store: SaveStore
var _log_path := "user://analytics.jsonl"

func _ready() -> void:
	var path := "user://save.json"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--save="):
			path = arg.trim_prefix("--save=")
			_log_path = path + ".log"
	_store = SaveStore.new(path)
	catalog = _json("res://data/catalog.json")
	var files := Array(DirAccess.get_files_at(LEVEL_DIR))
	files.sort()
	for f in files:
		if f.ends_with(".json"):
			var level: Dictionary = _json(LEVEL_DIR + f)
			var errors := LevelValidator.validate(level, catalog)
			if errors.is_empty():
				levels[level.mode].append(level)
			else:
				push_error("%s: %s" % [f, ", ".join(errors)])
	var strings: Dictionary = _json("res://data/strings.json")
	for locale in strings:
		var t := Translation.new()
		t.locale = locale
		for k in strings[locale]:
			t.add_message(k, strings[locale][k])
		TranslationServer.add_translation(t)
	var data := _store.read()
	for k in save:
		if data.has(k) and typeof(data[k]) == typeof(save[k]):
			if save[k] is Dictionary:
				save[k].merge(data[k], true)
			else:
				save[k] = data[k]
	TranslationServer.set_locale(save.settings.locale)
	track("session_started", {"app_version": ProjectSettings.get_setting("application/config/version"), "platform": OS.get_name()})

func _json(path: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(path))

func localized(d: Dictionary) -> String:
	return d.get(save.settings.locale, d.pt_BR)

func persist() -> void:
	if not _store.write(save):
		push_warning("could not write save file")

func set_setting(key: String, value: Variant) -> void:
	save.settings[key] = value
	if key == "locale":
		TranslationServer.set_locale(value)
	persist()
	settings_changed.emit()

func setting(key: String) -> Variant:
	return save.settings[key]

func find_level(id: String) -> Dictionary:
	for m in levels:
		for l in levels[m]:
			if l.level_id == id:
				return l
	return {}

func is_done(id: String) -> bool:
	return save.done.has(id)

func is_unlocked(level: Dictionary) -> bool:
	var list: Array = levels[level.mode]
	var i := list.find(level)
	return i == 0 or is_done(list[i].level_id) or is_done(list[i - 1].level_id)

func done_in(mode: String) -> int:
	return levels[mode].filter(func(l): return is_done(l.level_id)).size()

func next_level(level: Dictionary) -> Dictionary:
	var list: Array = levels[level.mode]
	var i := list.find(level)
	return list[i + 1] if i + 1 < list.size() else {}

## Level that "Continuar" opens: the one in progress, else the first unfinished.
func continue_level() -> Dictionary:
	if save.last_level != "" and save.active.has(save.last_level):
		var l := find_level(save.last_level)
		if not l.is_empty():
			return l
	for m in ["organize", "find"]:
		for l in levels[m]:
			if not is_done(l.level_id):
				return l
	return {}

func save_active(id: String, progress: Dictionary) -> void:
	save.last_level = id
	save.active[id] = progress
	persist()

func clear_active(id: String) -> void:
	save.active.erase(id)
	persist()

func record(id: String) -> Dictionary:
	return save.records.get(id, {})

func stars_in(mode: String) -> int:
	return levels[mode].reduce(func(sum, l): return sum + int(record(l.level_id).get("stars", 0)), 0)

static func clock(seconds: float) -> String:
	return "%d:%02d" % [int(seconds) / 60, int(seconds) % 60]

## Real-world time of day, used by the menus.
static func time_of_day() -> String:
	var h: int = Time.get_datetime_dict_from_system().hour
	return "night" if h < 5 or h >= 19 else ("morning" if h < 12 else ("afternoon" if h < 17 else "evening"))

## Stores each personal best separately. Returns which ones were beaten (never on a first clear).
func mark_done(id: String, stars: int, score: int, seconds: float) -> Dictionary:
	var old := record(id)
	var beaten := {"time": old.has("time") and seconds < old.time, "score": old.has("score") and score > old.score}
	save.records[id] = {"stars": maxi(stars, int(old.get("stars", 0))), "score": maxi(score, int(old.get("score", 0))), "time": minf(seconds, float(old.get("time", INF)))}
	save.done[id] = true
	save.active.erase(id)
	save.last_level = ""
	persist()
	return beaten

func buzz(ms: int) -> void:
	if save.settings.haptics:
		Input.vibrate_handheld(ms)

func track(event: String, props := {}) -> void:
	var f := FileAccess.open(_log_path, FileAccess.READ_WRITE if FileAccess.file_exists(_log_path) else FileAccess.WRITE)
	if f == null:
		return
	if f.get_length() > LOG_LIMIT:
		f.close()
		f = FileAccess.open(_log_path, FileAccess.WRITE)
	f.seek_end()
	f.store_line(JSON.stringify({"t": int(Time.get_unix_time_from_system()), "e": event, "p": props}))
