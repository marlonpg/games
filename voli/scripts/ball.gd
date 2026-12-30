class_name Ball
extends Node3D
## FIVB ball with real aerodynamics: speed-dependent drag, Magnus lift from spin, and the wobble of a float serve.

const RADIUS := 0.105
const MASS := 0.27
const AREA := PI * RADIUS * RADIUS
const AIR := 1.2
const G := 9.81
const NET_TOP := 2.43
const NET_BOTTOM := 1.43
const STEP := 1.0 / 240.0

signal hit_floor(at: Vector3, speed: float)
signal hit_net(at: Vector3)

class State:
	var p := Vector3.ZERO
	var v := Vector3.ZERO
	var w := Vector3.ZERO      # spin, rad/s
	var wobble := 0.0          # float-serve strength
	var seed := 0.0
	var t := 0.0
	var net := false
	var floor := false

	func copy() -> State:
		var s := State.new()
		s.p = p; s.v = v; s.w = w; s.wobble = wobble; s.seed = seed; s.t = t
		return s

var s := State.new()
var live := false              # moving under physics
var mesh: MeshInstance3D
var _acc := 0.0
var _trail: Array[Vector3] = []

func _ready() -> void:
	mesh = MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = RADIUS; m.height = RADIUS * 2; m.radial_segments = 48; m.rings = 24
	mesh.mesh = m
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://shaders/ball.gdshader")
	mesh.material_override = mat
	add_child(mesh)

## Drag coefficient. Below about 12 m/s the wake is wide; past the drag crisis it collapses.
static func drag(speed: float) -> float:
	return lerpf(0.44, 0.19, smoothstep(10.0, 17.0, speed))

static func advance(s: State, dt: float) -> void:
	var speed := s.v.length()
	var a := Vector3(0, -G, 0)
	if speed > 0.05:
		var q := 0.5 * AIR * AREA * speed * speed / MASS
		var dir := s.v / speed
		a -= dir * q * drag(speed)
		var spin := s.w.length()
		if spin > 0.5:
			a += s.w.cross(s.v).normalized() * q * minf(0.95 * spin * RADIUS / speed, 0.34)
		if s.wobble > 0.0:
			var side := dir.cross(Vector3.UP).normalized()
			var amp := s.wobble * q * 0.16 * smoothstep(8.0, 13.0, speed)
			a += side * amp * sin(s.t * 7.3 + s.seed) + Vector3.UP * amp * 0.8 * sin(s.t * 5.1 + s.seed * 2.7)
	var before := s.p
	s.v += a * dt
	s.p += s.v * dt
	s.t += dt
	s.net = false
	s.floor = false
	if before.z * s.p.z < 0.0 and absf(s.p.x) < 4.95 and s.p.y > NET_BOTTOM - RADIUS and s.p.y < NET_TOP + RADIUS * 0.75:
		s.net = true
		var over := (s.p.y - (NET_TOP - 0.04)) / (RADIUS + 0.04)
		if over > 0.0:         # clips the tape and rolls over
			s.v = Vector3(s.v.x * 0.6, maxf(s.v.y, 0.0) * 0.5 + 1.2 + over, s.v.z * 0.35)
		else:
			s.p.z = signf(before.z) * 0.03
			s.v = Vector3(s.v.x * 0.35, s.v.y * 0.4, -s.v.z * 0.14)
		s.w *= 0.3
	if s.p.y < RADIUS and s.v.y < 0.0:
		s.floor = true
		s.p.y = RADIUS
		s.v = Vector3(s.v.x * 0.72, -s.v.y * 0.68, s.v.z * 0.72)
		s.w *= 0.5
		s.wobble = 0.0
		if s.v.y < 0.4:
			s.v.y = 0.0

func launch(velocity: Vector3, spin := Vector3.ZERO, wobble := 0.0) -> void:
	s.v = velocity
	s.w = spin
	s.wobble = wobble
	s.seed = randf() * TAU
	s.t = 0.0
	live = true

func tick(dt: float) -> void:
	if live:
		_acc += dt
		while _acc >= STEP:
			_acc -= STEP
			advance(s, STEP)
			if s.net:
				hit_net.emit(s.p)
			if s.floor:
				hit_floor.emit(s.p, s.v.length())
	position = s.p
	if s.w.length() > 0.1:
		mesh.rotate(s.w.normalized(), s.w.length() * dt)

## Path from now on: [{t, p, v}] every 1/60 s until just after the first floor contact.
func predict(limit := 4.0) -> Array[Dictionary]:
	var c := s.copy()
	var out: Array[Dictionary] = [{t = 0.0, p = c.p, v = c.v, floor = false}]
	var n := 0
	while n * STEP < limit:
		var hit := false
		for k in 4:
			advance(c, STEP); n += 1
			if c.floor:
				hit = true
				break
		out.append({t = n * STEP, p = c.p, v = c.v, floor = hit})
		if hit:
			break
	return out

## Launch velocity that carries the ball from a to b in a given time, by shooting and correcting.
static func aim(a: Vector3, b: Vector3, time: float, spin := Vector3.ZERO) -> Vector3:
	var v := (b - a) / time + Vector3(0, 0.5 * G * time, 0)
	for i in 7:
		var c := State.new()
		c.p = a; c.v = v; c.w = spin
		var n := maxi(int(time / (STEP * 2)), 1)
		for k in n:
			_free(c, time / n)
		v += (b - c.p) / time * 0.95
	return v

## As advance, but without net or floor.
static func _free(s: State, dt: float) -> void:
	var speed := s.v.length()
	var q := 0.5 * AIR * AREA * speed * speed / MASS
	var a := Vector3(0, -G, 0) - s.v / maxf(speed, 0.01) * q * drag(speed)
	var spin := s.w.length()
	if spin > 0.5:
		a += s.w.cross(s.v).normalized() * q * minf(0.95 * spin * RADIUS / maxf(speed, 0.1), 0.34)
	s.v += a * dt
	s.p += s.v * dt

## Height at which a launch crosses the net plane, or -1.
static func net_height(a: Vector3, v: Vector3, spin: Vector3) -> float:
	var c := State.new()
	c.p = a; c.v = v; c.w = spin
	for k in 400:
		var z := c.p.z
		_free(c, STEP * 2)
		if z * c.p.z <= 0.0:
			return c.p.y
	return -1.0

## Fastest launch up to a speed that reaches the target and clears the net.
static func drive(a: Vector3, b: Vector3, speed: float, topspin: float, clear := 0.18) -> Dictionary:
	var flat := Vector3(b.x - a.x, 0, b.z - a.z).normalized()
	var spin := Vector3.UP.cross(flat) * topspin
	var time := a.distance_to(b) / speed
	for i in 40:
		var v := aim(a, b, time, spin)
		if v.length() <= speed * 1.03 and net_height(a, v, spin) > NET_TOP + RADIUS + clear:
			return {v = v, spin = spin, time = time}
		time *= 1.045
	return {v = aim(a, b, time, spin), spin = spin, time = time}
