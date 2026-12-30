class_name Player
extends AthleteRig
## One athlete: planted-foot movement between plays, captured actions when playing the ball.
## An action is warped so that the hand arrives at the contact point at the contact time.

signal step(at: Vector3, hard: bool)
signal landed(at: Vector3)

const MAX_SPEED := 5.4
const ACCEL := 13.0
enum Stance { IDLE, READY, NET }

var team := 0
var side := 1.0                # +1: own court at +Z
var number := 1
var role := "OH"
var player_name := ""
var skill := {serve = 0.8, receive = 0.8, set = 0.8, spike = 0.8, block = 0.8, speed = 1.0}
var lefty := false
var tall := 1.0

var vel := Vector3.ZERO
var yaw := 0.0
var target := Vector3.ZERO
var face := Vector3.ZERO       # world point to face; zero = the net
var hurry := 1.0
var stance := Stance.READY
var ball_pos := Vector3.ZERO
var act := {}                  # current or waiting action
var jump_peak := 0.0

var _pose: PackedVector3Array
var _from: PackedVector3Array
var _from_lift := 0.0
var _fade := 0.0
var _fade_time := 0.25
var _phase := 0.0
var _plant: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _lift_off: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _swing: Array[bool] = [false, false]
var _stance_mix := [0.0, 1.0, 0.0]
var _lift_now := 0.0
var _hip := 1.13
var _time := randf() * 10.0
var _celebrate := 0.0
var _reach_of := {}
var _held := Vector3.ZERO
var _holding := false
var _toss_at := Vector3.ZERO
var _toss_w := 0.0
var _mood := 0
static var _base: Array[PackedVector3Array] = []

func init_player(at: Vector3) -> void:
	_hip = _rest_pos["pelvis"].y
	scale = Vector3.ONE * tall
	position = at
	target = at
	yaw = PI if side > 0 else 0.0
	rotation.y = yaw
	if _base.is_empty():
		_base = [_even(Motion.clip("net_ready").sample(0.03), 0.8), _even(Motion.clip("pass").sample(0.72), 0.85), _even(Motion.clip("net_ready").sample(0.62), 0.7)]
		# Waiting to receive: hands apart and relaxed in front of the knees.
		for s in 2:
			var x := 1.0 if s == 0 else -1.0
			var o := s * 3
			_base[1][J.EL_L + o] = _base[1][J.EL_L + o].lerp(_base[1][J.SH_L + o] + Vector3(0.10 * x, -0.25, 0.10), 0.6)
			_base[1][J.WR_L + o] = _base[1][J.WR_L + o].lerp(_base[1][J.EL_L + o] + Vector3(-0.04 * x, -0.08, 0.26), 0.7)
	_pose = _base[1]
	for f in 2:
		_plant[f] = _home(f)

## Evens out a one-off captured stance by averaging it with its mirror image.
static func _even(p: PackedVector3Array, w: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(Motion.COUNT)
	for j in Motion.COUNT:
		var q := p[Motion.MIRROR[j]]
		out[j] = p[j].lerp(Vector3(-q.x, q.y, q.z), 0.5 * w)
	return out

func busy() -> bool:
	return not act.is_empty()

func acting() -> bool:
	return busy() and act.t >= 0.0

func _home(f: int) -> Vector3:
	var w: float = 0.13 * _stance_mix[0] + 0.25 * _stance_mix[1] + 0.19 * _stance_mix[2]
	var b := Basis(Vector3.UP, yaw)
	var stagger := 0.07 if f == 0 else -0.07
	return Vector3(position.x, 0, position.z) + b * Vector3(w if f == 0 else -w, 0, stagger * _stance_mix[1])

## Where this clip puts the playing point at contact, relative to the floor under the pelvis.
## Measured once on this athlete's own body with both feet on the floor.
func _contact_offset(c: Motion.Clip, kind: String, mirror: bool, tc: float) -> Vector3:
	if _reach_of.has(c.name):
		return _reach_of[c.name]
	var keep: Array = [wrist_weight.duplicate(), palm_weight.duplicate(), ankle_weight, look_weight]
	wrist_weight = [0.0, 0.0]
	palm_weight = [0.0, 0.0]
	ankle_weight = 0.0
	look_weight = 0.0
	apply(c.sample(tc, mirror), 0.0)
	var to_local := global_transform.affine_inverse()
	var l := to_local * hand_point(0)
	var r := to_local * hand_point(1)
	var out: Vector3
	match kind:
		"spike", "serve":
			out = l if mirror else r
		"set":
			out = (l + r) * 0.5 + Vector3(0, 0.03, 0.05)
		"block":
			out = (l + r) * 0.5
		"dive":
			out = pos["spine_03"] + Vector3(0, 0, 0.75)
		_:
			out = pos["spine_03"] + Vector3(0, 0, 0.52)
	wrist_weight = [keep[0][0], keep[0][1]]
	palm_weight = [keep[1][0], keep[1][1]]
	ankle_weight = keep[2]
	look_weight = keep[3]
	_reach_of[c.name] = out * tall
	return _reach_of[c.name]

## Schedule a captured action so that contact happens in `time` seconds at `point`, facing `heading` (radians).
func play(kind: String, clip_id: String, time: float, point: Vector3, heading: float, opts := {}) -> void:
	var c := Motion.clip(clip_id)
	var tc := c.event("contact")
	var mirror: bool = lefty and kind in ["spike", "serve"]
	var off := _contact_offset(c, kind, mirror, tc)
	var b := Basis(Vector3.UP, heading)
	var flat := b * Vector3(off.x, 0, off.z)
	var at := Vector3(point.x, 0, point.z) - flat
	var up := c.lift_at(tc) * tall
	var gain := 1.0
	if up > 0.05:
		gain = clampf((point.y - off.y) / up, 0.15, 1.5)
	act = {kind = kind, clip = c, tc = tc, t = tc - time, mirror = mirror, yaw = heading, point = point, at = at, gain = gain,
		started = false, err = Vector3.ZERO, dir = opts.get("dir", b * Vector3(0, 0, 1)), hands = opts.get("hands", true), over = c.length - opts.get("cut", 0.0)}
	if act.t < 0.0:
		target = _root(0.0)
		face = target + b * Vector3(0, 0, 4)
		hurry = 1.0

func cancel() -> void:
	if busy():
		if act.t >= 0.0:
			_leave()
		act = {}

func _root(t: float) -> Vector3:
	var c: Motion.Clip = act.clip
	var d := c.root_at(t, act.mirror) - c.root_at(act.tc, act.mirror)
	return act.at + Basis(Vector3.UP, act.yaw) * d * tall

## Rest the ball on the front hand while waiting to serve. Lasts one tick.
func hold_ball(at: Vector3) -> void:
	_held = at
	_holding = true

## The tossing arm follows the ball up for a moment. Lasts one tick.
func follow_toss(at: Vector3, w: float) -> void:
	_toss_at = at
	_toss_w = w

func cheer(mood: int, seconds: float) -> void:
	_mood = mood
	_celebrate = seconds

func tick(dt: float) -> void:
	_time += dt
	for k in 3:
		_stance_mix[k] = move_toward(_stance_mix[k], 1.0 if k == stance else 0.0, dt * 3.5)
	var sum: float = _stance_mix[0] + _stance_mix[1] + _stance_mix[2]
	if sum > 0.0:
		for k in 3:
			_stance_mix[k] /= sum
	look_target = ball_pos
	look_weight = 0.85
	for f in 2:
		wrist_weight[f] = 0.0
		palm_weight[f] = 0.0
		curl[f] = lerpf(curl[f], 0.3, 0.2)
	if _holding:
		var b := Basis(Vector3.UP, yaw)
		for f in 2:
			var x := b.x * (0.02 if f == 0 else -0.09)
			wrist_goal[f] = _held - b.z * 0.09 + x + Vector3(0, -0.03 if f == 0 else 0.10, 0)
			wrist_weight[f] = 0.95
			fingers[f] = b.z
			palm[f] = Vector3.UP if f == 0 else (b.x * 0.6 + b.z * 0.2 - Vector3.UP * 0.5).normalized()
			palm_weight[f] = 0.9
		_holding = false
	if _toss_w > 0.0:
		var up := Basis(Vector3.UP, yaw)
		wrist_goal[0] = Vector3(position.x, minf(_toss_at.y - 0.1, 2.35 * tall), position.z) + up * Vector3(0.10, 0, 0.42)
		wrist_weight[0] = _toss_w
		fingers[0] = (Vector3.UP + up.z).normalized()
		palm[0] = Vector3.UP
		palm_weight[0] = _toss_w * 0.7
		_toss_w = 0.0
	if busy():
		act.t += dt
	if acting():
		_act(dt)
	else:
		_move(dt)
	_celebrate = maxf(_celebrate - dt, 0.0)

func _act(dt: float) -> void:
	var c: Motion.Clip = act.clip
	var t: float = act.t
	if not act.started:
		act.started = true
		act.err = position - _root(t)
		act.err.y = 0.0
		act.err_yaw = wrapf(yaw - act.yaw, -PI, PI)
		act.t0 = t
		_from = _pose
		_from_lift = _lift_now
		_fade = 1.0
		_fade_time = clampf((act.tc - t) * 0.6, 0.08, 0.2)
	var settle: float = maxf(c.event("takeoff") if c.events.has("takeoff") else act.tc - 0.08, act.t0 + 0.12)
	var k := 1.0 - smoothstep(act.t0, settle, t)
	var old := position
	position = _root(t) + act.err * k
	vel = (position - old) / dt
	yaw = act.yaw + act.err_yaw * k
	rotation.y = yaw
	_fade = maxf(_fade - dt / _fade_time, 0.0)
	var pose := c.sample(t, act.mirror)
	var lift: float = c.lift_at(t) * act.gain
	_pose = Motion.blend(pose, _from, smoothstep(0.0, 1.0, _fade)) if _fade > 0.0 else pose
	var was := _lift_now
	_lift_now = lerpf(lift, _from_lift, _fade)
	jump_peak = maxf(jump_peak, _lift_now)
	if was > 0.06 and _lift_now <= 0.06:
		landed.emit(position)
	ankle_weight = 0.0
	if act.hands:
		_hands(t - act.tc)
	apply(_pose, _lift_now / tall)
	if t >= act.over:
		_leave()
		act = {}

func _leave() -> void:
	_from = _pose
	_from_lift = _lift_now
	_fade = 1.0
	_fade_time = 0.6 if act.kind == "dive" else 0.32
	for f in 2:
		var p := world(["foot_l", "foot_r"][f])
		_plant[f] = Vector3(p.x, 0, p.z)
		_swing[f] = false
	target = position
	vel = vel.limit_length(2.0)

func _hands(d: float) -> void:
	var p: Vector3 = act.point
	var b := Basis(Vector3.UP, act.yaw)
	var fwd := b.z
	var right := -b.x
	match act.kind:
		"spike", "serve":
			var s := 0 if act.mirror else 1
			var w := smoothstep(-0.13, -0.02, d) * (1.0 - smoothstep(0.02, 0.10, d))
			var dir: Vector3 = act.dir
			wrist_goal[s] = p - dir * 0.10 - Vector3(0, 0.13, 0) - dir * 0.02
			wrist_weight[s] = w
			fingers[s] = (Vector3.UP + dir * 0.45).normalized()
			palm[s] = dir
			palm_weight[s] = smoothstep(-0.16, -0.03, d) * (1.0 - smoothstep(0.05, 0.22, d))
			curl[s] = lerpf(0.35, 0.12, palm_weight[s])
		"set":
			var w := smoothstep(-0.30, -0.05, d) * (1.0 - smoothstep(0.05, 0.22, d))
			var push := clampf(d * 2.0, -0.12, 0.14)
			for s in 2:
				var x := -right if s == 0 else right
				wrist_goal[s] = p + x * 0.115 - Vector3(0, 0.135 - push, 0) - fwd * 0.05
				wrist_weight[s] = w
				fingers[s] = (Vector3.UP * 0.9 + fwd * 0.25 - x * 0.25).normalized()
				palm[s] = (-x * 0.75 + fwd * 0.45 + Vector3.UP * 0.35).normalized()
				palm_weight[s] = w
				curl[s] = 0.4
		"pass", "dive":
			var w := smoothstep(-0.42, -0.08, d) * (1.0 - smoothstep(0.10, 0.38, d))
			var rise := clampf(d, -0.1, 0.12) * 0.9
			for s in 2:
				var x := -right if s == 0 else right
				wrist_goal[s] = p + fwd * 0.10 + x * 0.035 - Vector3(0, Ball.RADIUS + 0.09 - rise, 0)
				wrist_goal[s].y = maxf(wrist_goal[s].y, 0.05)
				wrist_weight[s] = w
				fingers[s] = (fwd * 0.75 - Vector3.UP * 0.65 - x * 0.15).normalized()
				palm[s] = (Vector3.UP * 0.35 - x * 0.9).normalized()
				palm_weight[s] = w
				curl[s] = lerpf(0.3, 0.95, w)
		"block":
			var w := smoothstep(-0.20, -0.04, d) * (1.0 - smoothstep(0.10, 0.28, d))
			for s in 2:
				var x := -right if s == 0 else right
				wrist_goal[s] = p + x * 0.16 - Vector3(0, 0.08, 0)
				wrist_weight[s] = w
				fingers[s] = (Vector3.UP * 0.95 + fwd * 0.3 + x * 0.12).normalized()
				palm[s] = (fwd - Vector3.UP * 0.25).normalized()
				palm_weight[s] = maxf(w, smoothstep(-0.35, -0.15, d) * (1.0 - smoothstep(0.2, 0.4, d)))
				curl[s] = 0.1

func _move(dt: float) -> void:
	var to := Vector3(target.x - position.x, 0, target.z - position.z)
	var dist := to.length()
	var top: float = MAX_SPEED * hurry * skill.speed
	var want := Vector3.ZERO
	if dist > 0.04:
		want = to / dist * minf(top, sqrt(2.0 * ACCEL * 0.55 * maxf(dist - 0.02, 0.0)))
	vel = vel.move_toward(want, ACCEL * dt)
	position += vel * dt
	position.y = 0.0
	var speed := vel.length()
	var at := face if face != Vector3.ZERO else Vector3(position.x * 0.6, 0, -side * 3.0)
	var look := Vector3(at.x - position.x, 0, at.z - position.z)
	var goal := yaw
	if look.length() > 0.3:
		goal = atan2(look.x, look.z)
	if speed > 2.6 and dist > 1.0:     # long runs: turn and run instead of shuffling
		var run := atan2(vel.x, vel.z)
		goal = lerp_angle(goal, run, smoothstep(2.6, 4.2, speed) * 0.8)
	yaw += clampf(wrapf(goal - yaw, -PI, PI), -7.5 * dt, 7.5 * dt)
	rotation.y = yaw
	_feet(dt, speed)
	var pose := _stand(speed)
	_fade = maxf(_fade - dt / _fade_time, 0.0)
	_pose = Motion.blend(pose, _from, smoothstep(0.0, 1.0, _fade)) if _fade > 0.0 and not _from.is_empty() else pose
	_lift_now = _from_lift * _fade
	ankle_weight = 1.0 - smoothstep(0.35, 1.0, _fade)
	var crouch: float = 0.965 * _stance_mix[0] + 0.80 * _stance_mix[1] + 0.90 * _stance_mix[2]
	crouch = lerpf(crouch, 0.90, smoothstep(1.5, 4.0, speed))
	var bob := cos(_phase * TAU * 2.0) * 0.022 * smoothstep(0.3, 3.5, speed) + sin(_time * 1.9) * 0.004
	if _celebrate > 0.0 and _mood > 0:
		bob += absf(sin(_time * 7.0)) * 0.05 * minf(_celebrate, 1.0)
	pelvis_height = _hip * (crouch + bob)
	for f in 2:
		ankle_goal[f] = _plant[f] + Vector3(0, SOLE * tall, 0)
	apply(_pose, _lift_now / tall)

func _feet(dt: float, speed: float) -> void:
	var off := maxf(_plant[0].distance_to(_home(0)), _plant[1].distance_to(_home(1)))
	var going := speed > 0.18 or off > 0.16 or _swing[0] or _swing[1]
	var n := clampf(speed / 5.4, 0.0, 1.0)
	var cadence := lerpf(1.45, 2.45, n)
	var contact := lerpf(0.60, 0.36, n)
	if going:
		_phase = fmod(_phase + cadence * dt, 1.0)
	for f in 2:
		var ph := fmod(_phase + f * 0.5, 1.0)
		if not going or ph < contact:
			if _swing[f]:
				_swing[f] = false
				_plant[f].y = 0.0
				step.emit(_plant[f], speed > 3.2 or (vel - _last_vel).length() > 1.2)
				_last_vel = vel
			foot_pitch[f] = -0.55 * smoothstep(0.6, 1.0, ph / contact) * n if going else 0.0
			# A foot dragged too far behind has to let go.
			if _plant[f].distance_to(_home(f)) > 0.75:
				_plant[f] = _plant[f].move_toward(_home(f), dt * 5.0)
		else:
			if not _swing[f]:
				_swing[f] = true
				_lift_off[f] = _plant[f]
			var u := (ph - contact) / (1.0 - contact)
			var land := _home(f) + vel * ((1.0 - u) * (1.0 - contact) + contact * 0.5) / cadence
			var q := _lift_off[f].lerp(land, smoothstep(0.0, 1.0, u))
			q.y = sin(PI * u) * lerpf(0.05, 0.20, n)
			_plant[f] = q
			foot_pitch[f] = lerpf(-0.7, 0.3, u) * n

var _last_vel := Vector3.ZERO

func _stand(speed: float) -> PackedVector3Array:
	var out := PackedVector3Array()
	out.resize(Motion.COUNT)
	for j in Motion.COUNT:
		out[j] = _base[0][j] * _stance_mix[0] + _base[1][j] * _stance_mix[1] + _base[2][j] * _stance_mix[2]
	# Nobody stands still: weight shifts and the hands drift, each player at their own rhythm.
	var sway := sin(_time * 1.3 + number) * 0.018
	for j: int in [J.CHEST, J.HEAD, J.SH_L, J.EL_L, J.WR_L, J.SH_R, J.EL_R, J.WR_R]:
		out[j].x += sway
	out[J.WR_L] += Vector3(sin(_time * 1.7 + number * 2.0), sin(_time * 2.1 + number), 0) * 0.02
	out[J.WR_R] += Vector3(sin(_time * 1.5 + number * 3.0), sin(_time * 1.9 + number * 1.7), 0) * 0.02
	var n := smoothstep(0.8, 4.5, speed)
	# Lean the trunk into the movement and swing the arms against the legs.
	var local := Basis(Vector3.UP, -yaw) * vel
	var lean := Vector3(local.x, 0, local.z) * 0.022
	for j: int in [J.CHEST, J.HEAD, J.SH_L, J.EL_L, J.WR_L, J.SH_R, J.EL_R, J.WR_R]:
		out[j] += lean * (1.0 if j != J.HEAD else 1.3)
	var swing := sin(_phase * TAU)
	for s in 2:
		var o := s * 3
		var a := (swing if s == 0 else -swing) * n
		var sh := out[J.SH_L + o]
		var x := 0.10 if s == 0 else -0.10
		var el := sh + Vector3(x, -0.27, -0.10 + a * 0.20)
		var wr := el + Vector3(-x * 0.7, 0.04 + a * 0.10, 0.25)
		var m := n * 0.85
		out[J.EL_L + o] = out[J.EL_L + o].lerp(el, m)
		out[J.WR_L + o] = out[J.WR_L + o].lerp(wr, m)
		out[J.SH_L + o] += Vector3(0, 0, a * 0.05)
		if _celebrate > 0.0:
			var c := minf(_celebrate * 2.0, 1.0)
			var up := sin(_time * 6.0 + number) * 0.06
			var ce := sh + (Vector3(x * 1.6, 0.14 + up, 0.12) if _mood > 0 else Vector3(x * 1.2, -0.26, -0.04))
			var cw := ce + (Vector3(x * 0.3, 0.27, 0.06) if _mood > 0 else Vector3(-x * 0.8, -0.10, 0.22))
			out[J.EL_L + o] = out[J.EL_L + o].lerp(ce, c)
			out[J.WR_L + o] = out[J.WR_L + o].lerp(cw, c)
			if _mood > 0:
				curl[s] = 1.1
	return out
