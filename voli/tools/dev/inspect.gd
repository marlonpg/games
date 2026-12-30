extends SceneTree
func _init() -> void:
	var n: Node = load("res://assets/players/player_a.glb").instantiate()
	n.print_tree_pretty()
	var s: Skeleton3D = n.find_children("*", "Skeleton3D", true, false)[0]
	for i in s.get_bone_count():
		print(i, " ", s.get_bone_name(i), " <", s.get_bone_name(s.get_bone_parent(i)) if s.get_bone_parent(i) >= 0 else "-", " ", s.get_bone_global_rest(i).origin.snappedf(.001))
	quit()
