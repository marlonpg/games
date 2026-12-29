extends SceneTree
## Writes the level layouts for the painter: godot --headless --path . -s tools/export_levels.gd

const Levels := preload("res://sim/level_data.gd")

func plain(v):
	if v is Rect2: return [v.position.x, v.position.y, v.size.x, v.size.y]
	if v is Vector2: return [v.x, v.y]
	if v is Array: return v.map(plain)
	if v is Dictionary:
		var d := {}
		for k in v: d[k] = plain(v[k])
		return d
	return v

func _init() -> void:
	var f := FileAccess.open("res://art/levels.json", FileAccess.WRITE)
	var all := {"village": plain(Levels.village())}
	for id in range(1, Levels.LAST + 1):
		all["floor%d" % id] = plain(Levels.get_floor(id))
	f.store_string(JSON.stringify(all, " "))
	quit()
