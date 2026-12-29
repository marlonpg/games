extends SceneTree
## Compiles every game script and reports parse errors: godot --headless --path . -s game/check.gd
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	await process_frame
	var n := 0
	for d in ["core", "race", "ranch", "ui", "tests", "."]:
		var p: String = "res://game/" + d
		if DirAccess.dir_exists_absolute(p):
			for f in DirAccess.get_files_at(p): if f.ends_with(".gd"): n += 1; var s: GDScript = load(p + "/" + f); if s == null or not s.can_instantiate(): print("BROKEN ", d, "/", f)
	print("checked ", n); quit()
