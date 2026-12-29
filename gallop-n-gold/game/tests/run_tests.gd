extends SceneTree
## godot --headless --path . -s game/tests/run_tests.gd [-- filter]
var fails := 0; var n := 0
func ok(c: bool, m: String) -> void:
	n += 1
	if not c: fails += 1; printerr("FAIL ", m)
func _initialize() -> void: _go.call_deferred()
func _go() -> void:
	await process_frame
	var S = load("res://game/tests/suite.gd")
	if S == null or not S.can_instantiate() or not root.has_node("Game"): printerr("suite did not load"); quit(1); return
	var T = S.new(); T.t = self; var a := OS.get_cmdline_user_args()
	var shard: PackedStringArray = a[0].split("/") if not a.is_empty() and a[0].contains("/") else PackedStringArray(); var i := -1
	for m in T.get_method_list():
		if m.name.begins_with("test_"):
			i += 1
			if shard.size() == 2 and i % int(shard[1]) != int(shard[0]): continue
			if shard.is_empty() and not a.is_empty() and not m.name.contains(a[0]): continue
			var t := Time.get_ticks_msec(); T.call(m.name); print("%-34s %d ms" % [m.name, Time.get_ticks_msec() - t])
	print("%d checks, %d failed" % [n, fails]); quit(1 if fails else 0)
