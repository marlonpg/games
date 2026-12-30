class_name AthleteRig
extends Node3D
## Puts a captured pose on a skinned athlete. Only directions are taken from the capture; bone lengths are
## the athlete's own, so every body type keeps its proportions. Feet are set on the floor exactly.

const J = Motion.J
const SOLE := 0.085            # ankle height above the floor when standing

var skeleton: Skeleton3D
var height_scale := 1.0

# Goals, all in world space. Weight 0 leaves the captured pose alone.
var wrist_goal: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var wrist_weight: Array[float] = [0.0, 0.0]
var palm: Array[Vector3] = [Vector3.FORWARD, Vector3.FORWARD]
var fingers: Array[Vector3] = [Vector3.UP, Vector3.UP]
var palm_weight: Array[float] = [0.0, 0.0]
var ankle_goal: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var ankle_weight := 0.0
var foot_pitch: Array[float] = [0.0, 0.0]
var pelvis_height := 0.0       # used with ankle goals
var look_target := Vector3.ZERO
var look_weight := 0.0
var curl: Array[float] = [0.25, 0.25]

var pos := {}                  # joint positions of the last pose, skeleton space
var _b := {}
var _rest := {}
var _rest_pos := {}
var _delta := {}
var _finger: Array[Dictionary] = []
var _curl_done: Array[float] = [-9.0, -9.0]
var _hand_rest: Array[Basis] = [Basis(), Basis()]
var _look := Vector3(0, 0, 1)

const BONES := ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01", "head",
	"clavicle_l", "upperarm_l", "lowerarm_l", "hand_l", "clavicle_r", "upperarm_r", "lowerarm_r", "hand_r",
	"thigh_l", "calf_l", "foot_l", "ball_l", "thigh_r", "calf_r", "foot_r", "ball_r"]

func setup(model: PackedScene) -> void:
	var n: Node3D = model.instantiate()
	add_child(n)
	skeleton = n.find_children("*", "Skeleton3D", true, false)[0]
	for name: String in BONES + ["Root"]:
		var i := skeleton.find_bone(name)
		_b[name] = i
		_rest[name] = skeleton.get_bone_global_rest(i).basis.orthonormalized()
		_rest_pos[name] = skeleton.get_bone_global_rest(i).origin
	for s in 2:
		var x: String = ["_l", "_r"][s]
		var h: Vector3 = _rest_pos["hand" + x]
		var idx := skeleton.get_bone_global_rest(skeleton.find_bone("index_01" + x)).origin - h
		var pin := skeleton.get_bone_global_rest(skeleton.find_bone("pinky_01" + x)).origin - h
		var mid := (skeleton.get_bone_global_rest(skeleton.find_bone("middle_01" + x)).origin - h).normalized()
		var p := idx.cross(pin).normalized() * (-1.0 if s == 0 else 1.0)
		_hand_rest[s] = frame(mid, p)
		for f: String in ["index", "middle", "ring", "pinky", "thumb"]:
			for k in 3:
				var i := skeleton.find_bone("%s_0%d%s" % [f, k + 1, x])
				var axis := mid.cross(p).normalized()
				if f == "thumb":
					axis = (axis * 0.4 + p.cross(axis) * 0.3).normalized()
				var local := (skeleton.get_bone_global_rest(i).basis.orthonormalized().inverse() * axis).normalized()
				_finger.append({bone = i, side = s, axis = local, rest = skeleton.get_bone_rest(i).basis.get_rotation_quaternion(),
					gain = 0.35 if f == "thumb" else [0.8, 1.0, 0.7][k]})

## Basis whose Y runs along dir and whose Z leans towards pole.
static func frame(dir: Vector3, pole: Vector3) -> Basis:
	var y := dir.normalized()
	var z := pole - y * pole.dot(y)
	if z.length_squared() < 1e-8:
		z = y.cross(Vector3.RIGHT if absf(y.x) < 0.9 else Vector3.UP)
	z = z.normalized()
	return Basis(y.cross(z), y, z)

static func trunk_frame(up: Vector3, side: Vector3) -> Basis:
	var y := up.normalized()
	var x := (side - y * side.dot(y)).normalized()
	return Basis(x, y, x.cross(y))

func _length(a: String, b: String) -> float:
	return _rest_pos[a].distance_to(_rest_pos[b])

func apply(p: PackedVector3Array, lift: float) -> void:
	var inv := global_transform.affine_inverse()
	var trunk := (p[J.CHEST] - p[J.PELVIS]).normalized()
	var thighs := -((p[J.KN_L] - p[J.HIP_L]).normalized() + (p[J.KN_R] - p[J.HIP_R]).normalized())
	var pelvis_d := trunk_frame(trunk * 0.72 + thighs * 0.14, p[J.HIP_L] - p[J.HIP_R])
	var chest_d := trunk_frame(trunk, p[J.SH_L] - p[J.SH_R])
	var qa := pelvis_d.get_rotation_quaternion()
	var qb := chest_d.get_rotation_quaternion()
	_delta["pelvis"] = pelvis_d
	_delta["spine_01"] = Basis(qa.slerp(qb, 0.3))
	_delta["spine_02"] = Basis(qa.slerp(qb, 0.65))
	_delta["spine_03"] = chest_d
	pos["pelvis"] = Vector3.ZERO
	_chain("pelvis", "spine_01"); _chain("spine_01", "spine_02"); _chain("spine_02", "spine_03"); _chain("spine_03", "neck_01")
	_legs(p, lift, inv)
	_head(p, chest_d, inv)
	for s in 2:
		_arm(p, s, chest_d, inv)
	_write()

func _chain(parent: String, child: String) -> void:
	pos[child] = pos[parent] + _delta[parent] * (_rest_pos[child] - _rest_pos[parent])

func _head(p: PackedVector3Array, chest_d: Basis, inv: Transform3D) -> void:
	var up := (p[J.HEAD] - p[J.CHEST]).normalized().lerp(chest_d.y, 0.5).normalized()
	var want := chest_d.z
	if look_weight > 0.0:
		var to: Vector3 = (inv * look_target - (pos["neck_01"] + chest_d.y * 0.2)).normalized()
		# A neck turns about 75 degrees each way and tips back about 55.
		var l: Vector3 = chest_d.inverse() * to
		var yaw := clampf(atan2(l.x, l.z), -1.3, 1.3)
		var pitch := clampf(asin(clampf(l.y, -1, 1)), -0.7, 0.95)
		want = chest_d.z.lerp(chest_d * Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)), look_weight)
	_look = _look.lerp(want, 0.2).normalized()
	var side := (chest_d.y.lerp(up, 0.5)).cross(_look).normalized()
	var head_d := Basis(side, _look.cross(side), _look)
	_delta["neck_01"] = Basis(chest_d.get_rotation_quaternion().slerp(head_d.get_rotation_quaternion(), 0.45))
	_delta["head"] = head_d
	_chain("neck_01", "head")

func _arm(p: PackedVector3Array, s: int, chest_d: Basis, inv: Transform3D) -> void:
	var x: String = ["_l", "_r"][s]
	var o := s * 3
	var u := (p[J.EL_L + o] - p[J.SH_L + o]).normalized()
	var f := (p[J.WR_L + o] - p[J.EL_L + o]).normalized()
	var sign := 1.0 if s == 0 else -1.0
	# The shoulder girdle follows the arm: up when reaching, forward when passing.
	var rise := clampf(u.dot(chest_d.y) + 0.25, 0.0, 1.25) * 0.36
	var fore := clampf(u.dot(chest_d.z), -0.6, 1.0) * 0.24
	_delta["clavicle" + x] = chest_d * Basis(Vector3.BACK, rise * sign) * Basis(Vector3.UP, -fore * sign)
	_chain("spine_03", "clavicle" + x); _chain("clavicle" + x, "upperarm" + x)
	var sh: Vector3 = pos["upperarm" + x]
	var la := _length("upperarm" + x, "lowerarm" + x)
	var lb := _length("lowerarm" + x, "hand" + x)
	var w := wrist_weight[s]
	if w > 0.001:
		var el := sh + u * la
		var goal := (el + f * lb).lerp(inv * wrist_goal[s], w)
		var r := two_bone(sh, el, goal, la, lb)
		u = (r - sh).normalized()
		f = (_reach(sh, goal, la, lb) - r).normalized()
	pos["lowerarm" + x] = sh + u * la
	pos["hand" + x] = pos["lowerarm" + x] + f * lb
	var u0: Vector3 = (_rest_pos["lowerarm" + x] - _rest_pos["upperarm" + x]).normalized()
	var f0: Vector3 = (_rest_pos["hand" + x] - _rest_pos["lowerarm" + x]).normalized()
	var axis0 := u0.cross(f0).normalized()
	var swing: Vector3 = Basis(Quaternion(chest_d * u0, u)) * chest_d * axis0
	var axis := (swing * 0.12 + u.cross(f)).normalized()
	_delta["upperarm" + x] = frame(u, axis) * frame(u0, axis0).inverse()
	var fd := frame(f, axis) * frame(f0, axis0).inverse()
	var hand_d := fd
	var pw := palm_weight[s]
	if pw > 0.001:
		var local := inv.basis
		var goal_d := frame(local * fingers[s], local * palm[s]) * _hand_rest[s].inverse()
		hand_d = Basis(fd.get_rotation_quaternion().slerp(goal_d.get_rotation_quaternion(), pw))
		# The forearm shares the wrist's twist.
		var rel := (hand_d * fd.inverse()).get_rotation_quaternion()
		var twist := 2.0 * atan2(Vector3(rel.x, rel.y, rel.z).dot(f), rel.w)
		fd = Basis(f, wrapf(twist, -PI, PI) * 0.6) * fd
	_delta["lowerarm" + x] = fd
	_delta["hand" + x] = hand_d

func _legs(p: PackedVector3Array, lift: float, inv: Transform3D) -> void:
	var low := 1e9
	for s in 2:
		var x: String = ["_l", "_r"][s]
		var o := s * 4
		_chain("pelvis", "thigh" + x)
		var u := (p[J.KN_L + o] - p[J.HIP_L + o]).normalized()
		var f := (p[J.AN_L + o] - p[J.KN_L + o]).normalized()
		var t := (p[J.TO_L + o] - p[J.AN_L + o]).normalized()
		var la := _length("thigh" + x, "calf" + x)
		var lb := _length("calf" + x, "foot" + x)
		var hip: Vector3 = pos["thigh" + x]
		if ankle_weight > 0.001:
			var kn := hip + u * la
			var goal := (kn + f * lb).lerp(inv * ankle_goal[s] - Vector3(0, pelvis_height, 0), ankle_weight)
			kn = two_bone(hip, kn, goal, la, lb)
			u = (kn - hip).normalized()
			f = (_reach(hip, goal, la, lb) - kn).normalized()
			var flat := Vector3(sin((0.16 if s == 0 else -0.16)), 0, 1).normalized()
			var step := flat * cos(foot_pitch[s]) + Vector3.UP * sin(foot_pitch[s])
			t = t.lerp(Vector3(step.x, step.y - 0.45, step.z).normalized(), ankle_weight).normalized()
		pos["calf" + x] = hip + u * la
		pos["foot" + x] = pos["calf" + x] + f * lb
		var u0: Vector3 = (_rest_pos["calf" + x] - _rest_pos["thigh" + x]).normalized()
		var f0: Vector3 = (_rest_pos["foot" + x] - _rest_pos["calf" + x]).normalized()
		var t0: Vector3 = (_rest_pos["ball" + x] - _rest_pos["foot" + x]).normalized()
		# Knees point where the thigh and foot agree, which keeps nearly straight legs from spinning.
		var knee: Vector3 = (u - f) + (_delta["pelvis"].z * 0.25 + t * 0.2)
		_delta["thigh" + x] = frame(u, knee) * frame(u0, Vector3(0, 0, 1)).inverse()
		_delta["calf" + x] = frame(f, knee) * frame(f0, Vector3(0, 0, 1)).inverse()
		_delta["foot" + x] = frame(t, -f) * frame(t0, -f0).inverse()
		_chain("foot" + x, "ball" + x)
		_delta["ball" + x] = _delta["foot" + x]
		var heel: Vector3 = pos["foot" + x] + _delta["foot" + x] * Vector3(0, -SOLE, -0.06)
		low = minf(low, minf(heel.y, pos["ball" + x].y - 0.012))
		low = minf(low, pos["calf" + x].y - 0.07)
	low = minf(low, minf(-0.13, pos["spine_03"].y - 0.12))
	var h := lift - low
	if ankle_weight > 0.001:
		h = lerpf(h, pelvis_height, ankle_weight)
	for k: String in pos:
		if k in ["pelvis", "spine_01", "spine_02", "spine_03", "neck_01"] or k.begins_with("thigh") or k.begins_with("calf") or k.begins_with("foot") or k.begins_with("ball"):
			pos[k] = pos[k] + Vector3(0, h, 0)

static func _reach(a: Vector3, goal: Vector3, la: float, lb: float) -> Vector3:
	var d := goal - a
	return a + d.normalized() * clampf(d.length(), absf(la - lb) + 0.02, (la + lb) * 0.997)

## Middle joint position for a two-bone chain, bending the way it already bends.
static func two_bone(a: Vector3, mid: Vector3, goal: Vector3, la: float, lb: float) -> Vector3:
	var g := _reach(a, goal, la, lb) - a
	var d := g.length()
	var n := g / d
	var pole := (mid - a) - n * (mid - a).dot(n)
	if pole.length_squared() < 1e-6:
		pole = n.cross(Vector3.RIGHT)
	var c := (la * la + d * d - lb * lb) / (2.0 * d)
	return a + n * c + pole.normalized() * sqrt(maxf(la * la - c * c, 0.0))

func _write() -> void:
	var globals := {"Root": _rest["Root"]}
	for name: String in BONES:
		var i: int = _b[name]
		var g: Basis = _delta[name] * _rest[name]
		globals[name] = g
		var parent := skeleton.get_bone_name(skeleton.get_bone_parent(i))
		skeleton.set_bone_pose_rotation(i, (globals[parent].inverse() * g).get_rotation_quaternion())
	var root := skeleton.get_bone_global_rest(_b["Root"])
	skeleton.set_bone_pose_position(_b["pelvis"], root.affine_inverse() * pos["pelvis"])
	for s in 2:
		if absf(curl[s] - _curl_done[s]) > 0.02:
			_curl_done[s] = curl[s]
			for f in _finger:
				if f.side == s:
					skeleton.set_bone_pose_rotation(f.bone, f.rest * Quaternion(f.axis, curl[s] * f.gain))

func world(joint: String) -> Vector3:
	return global_transform * pos[joint]

## Contact point of a hand: the middle of the palm and fingers.
func hand_point(s: int) -> Vector3:
	var x: String = ["_l", "_r"][s]
	return global_transform * (pos["hand" + x] + _delta["hand" + x] * _hand_rest[s].y * 0.10)
