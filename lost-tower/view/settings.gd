extends RefCounted
## What the player chose. It stays on this computer and is not part of a saved game.

static var path := "user://settings.json" # the tests make it empty
## Volumes and how much the picture shakes go from 0 to 10. full: the whole screen.
static var now := {"all": 8, "music": 7, "effects": 9, "shake": 10, "full": false}

static func load_file() -> void:
	if path == "" or not FileAccess.file_exists(path):
		return
	var d = JSON.parse_string(FileAccess.get_file_as_string(path))
	if d is Dictionary:
		for k: String in now:
			if d.has(k):
				now[k] = bool(d[k]) if k == "full" else clampi(int(d[k]), 0, 10)

static func change(key: String, by: int) -> void:
	now[key] = clampi(now[key] + by, 0, 10)
	save()

static func save() -> void:
	if path == "":
		return
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(now))
