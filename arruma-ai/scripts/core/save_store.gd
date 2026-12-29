class_name SaveStore
extends RefCounted
## Atomic JSON save: write to a temp file, then swap, keeping a backup of the last good save.

var path: String

func _init(save_path: String) -> void:
	path = save_path

func read() -> Dictionary:
	for p in [path, path + ".bak"]:
		if FileAccess.file_exists(p):
			var json := JSON.new()
			if json.parse(FileAccess.get_file_as_string(p)) == OK and json.data is Dictionary:
				return json.data
	return {}

func write(data: Dictionary) -> bool:
	var f := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data))
	f.close()
	if FileAccess.file_exists(path):
		if FileAccess.file_exists(path + ".bak"):
			DirAccess.remove_absolute(path + ".bak")
		DirAccess.rename_absolute(path, path + ".bak")
	return DirAccess.rename_absolute(path + ".tmp", path) == OK
