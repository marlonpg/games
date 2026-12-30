class_name Motion
## Captured motion clips. Joint positions are relative to the pelvis, in metres, facing +Z with the left side on +X.

enum J { PELVIS, CHEST, HEAD, SH_L, EL_L, WR_L, SH_R, EL_R, WR_R, HIP_L, KN_L, AN_L, TO_L, HIP_R, KN_R, AN_R, TO_R }
const COUNT := 17
const MIRROR: PackedInt32Array = [0, 1, 2, 6, 7, 8, 3, 4, 5, 13, 14, 15, 16, 9, 10, 11, 12]

class Clip:
	var name: String
	var fps := 60.0
	var frames := 0
	var length := 0.0
	var events := {}
	var joints: Array[PackedVector3Array] = []
	var root: PackedVector3Array = []
	var lift: PackedFloat32Array = []

	func event(id: String) -> float:
		return events.get(id, 0.0)

	func sample(t: float, mirror := false) -> PackedVector3Array:
		var f := clampf(t * fps, 0.0, frames - 1.001)
		var i := int(f)
		var a := joints[i]
		var b := joints[i + 1]
		var out := PackedVector3Array()
		out.resize(COUNT)
		for j in COUNT:
			var p := a[j].lerp(b[j], f - i)
			if mirror:
				out[MIRROR[j]] = Vector3(-p.x, p.y, p.z)
			else:
				out[j] = p
		return out

	func root_at(t: float, mirror := false) -> Vector3:
		var f := clampf(t * fps, 0.0, frames - 1.001)
		var p := root[int(f)].lerp(root[int(f) + 1], f - int(f))
		return Vector3(-p.x if mirror else p.x, 0, p.z)

	func lift_at(t: float) -> float:
		var f := clampf(t * fps, 0.0, frames - 1.001)
		return lerpf(lift[int(f)], lift[int(f) + 1], f - int(f))

static var clips := {}

static func clip(id: String) -> Clip:
	if clips.is_empty():
		_load()
	return clips[id]

static func _load() -> void:
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/motion/clips.json"))
	for c: Dictionary in data.clips:
		var k := Clip.new()
		k.name = c.name
		k.fps = c.fps
		k.frames = c.joints.size()
		k.length = (k.frames - 1) / k.fps
		k.events = c.events
		for row: Array in c.joints:
			var p := PackedVector3Array()
			for j in COUNT:
				p.append(Vector3(row[j * 3], row[j * 3 + 1], row[j * 3 + 2]))
			k.joints.append(p)
		for r: Array in c.root:
			k.root.append(Vector3(r[0], r[1], r[2]))
		for l: float in c.lift:
			k.lift.append(l)
		clips[k.name] = k

static func blend(a: PackedVector3Array, b: PackedVector3Array, w: float) -> PackedVector3Array:
	if w <= 0.0:
		return a
	if w >= 1.0:
		return b
	var out := PackedVector3Array()
	out.resize(COUNT)
	for j in COUNT:
		out[j] = a[j].lerp(b[j], w)
	return out
