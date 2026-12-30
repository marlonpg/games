class_name Arena
extends Node3D
## The hall: court, net, officials' stand, LED boards, stands with a crowd, trusses and lights.

var net_mat: ShaderMaterial
var crowd_mat: ShaderMaterial
var hype := 0.0
var _push := 0.0

func _mat(c: Color, rough := 0.7, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c; m.roughness = rough; m.metallic = metal
	return m

func _box(size: Vector3, at: Vector3, m: Material, shadow := true) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var b := BoxMesh.new(); b.size = size
	n.mesh = b; n.position = at; n.material_override = m
	if not shadow: n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	return n

func _tube(r: float, h: float, at: Vector3, m: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	var c := CylinderMesh.new(); c.top_radius = r; c.bottom_radius = r; c.height = h; c.radial_segments = 20
	n.mesh = c; n.position = at; n.material_override = m
	add_child(n)
	return n

func build() -> void:
	_environment()
	var floor := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(26, 36)
	floor.mesh = pm
	var fm := ShaderMaterial.new(); fm.shader = preload("res://shaders/court.gdshader")
	floor.material_override = fm
	add_child(floor)
	_box(Vector3(80, 0.1, 80), Vector3(0, -0.07, 0), _mat(Color(0.05, 0.055, 0.065), 0.9))
	_net()
	_boards()
	_stands()
	_roof()

func _environment() -> void:
	var w := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.012, 0.014, 0.02)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.80, 0.87, 1.0)
	e.ambient_light_energy = 0.34
	e.tonemap_mode = Environment.TONE_MAPPER_AGX
	e.tonemap_exposure = 1.12
	e.ssao_enabled = true
	e.ssao_radius = 0.7
	e.ssao_intensity = 2.2
	e.ssr_enabled = true
	e.ssr_max_steps = 48
	e.ssr_fade_in = 0.1
	e.ssr_fade_out = 2.5
	e.glow_enabled = true
	e.glow_intensity = 0.35
	e.glow_bloom = 0.03
	e.glow_hdr_threshold = 1.2
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.06
	e.adjustment_saturation = 1.0
	w.environment = e
	add_child(w)
	var sun := DirectionalLight3D.new()          # the lamp rig seen as one soft key light
	sun.rotation_degrees = Vector3(-68, 28, 0)
	sun.light_energy = 1.05
	sun.light_specular = 0.35
	sun.light_color = Color(1.0, 0.97, 0.92)
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.light_angular_distance = 1.5
	sun.directional_shadow_max_distance = 45.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	add_child(sun)
	for q in [[Vector3(-9, 11, 10), 2.4], [Vector3(9, 11, -10), 2.4], [Vector3(-9, 11, -10), 1.5], [Vector3(9, 11, 10), 1.5]]:
		var s := SpotLight3D.new()
		s.position = q[0]
		s.spot_range = 30.0; s.spot_angle = 48.0; s.spot_attenuation = 0.6
		s.light_energy = q[1]; s.light_color = Color(0.93, 0.96, 1.0)
		s.shadow_enabled = q[1] > 2.0
		add_child(s)
		s.look_at(Vector3(q[0].x * -0.12, 0.5, q[0].z * 0.15), Vector3.FORWARD)

func _net() -> void:
	var n := MeshInstance3D.new()
	var pm := PlaneMesh.new(); pm.size = Vector2(9.5, 1.0); pm.orientation = PlaneMesh.FACE_Z; pm.subdivide_width = 40; pm.subdivide_depth = 8
	n.mesh = pm; n.position = Vector3(0, 1.93, 0)
	net_mat = ShaderMaterial.new(); net_mat.shader = preload("res://shaders/net.gdshader")
	n.material_override = net_mat
	add_child(n)
	var steel := _mat(Color(0.75, 0.77, 0.8), 0.3, 0.9)
	var pad := _mat(Color(0.02, 0.09, 0.32), 0.6)
	var white := _mat(Color(0.95, 0.95, 0.95), 0.4)
	var red := _mat(Color(0.8, 0.03, 0.04), 0.4)
	for s: float in [-1.0, 1.0]:
		_tube(0.05, 2.55, Vector3(5.45 * s, 1.275, 0), steel)
		_tube(0.15, 1.9, Vector3(5.45 * s, 0.95, 0), pad)
		for y: float in [2.40, 1.46]:
			var c := _tube(0.006, 0.7, Vector3(5.10 * s, y, 0), steel)
			c.rotation.z = PI / 2
		for k in 18:
			_tube(0.006, 0.1, Vector3(4.55 * s, 1.48 + k * 0.1, 0.0), red if k % 2 else white)
		_box(Vector3(0.05, 1.0, 0.012), Vector3(4.5 * s, 1.93, 0), white)
	# First referee's stand.
	for x: float in [-6.5, -5.95]:
		for z: float in [-0.35, 0.35]:
			_tube(0.022, 1.3, Vector3(x, 0.65, z), steel)
	_box(Vector3(0.62, 0.05, 0.78), Vector3(-6.22, 1.30, 0), pad)
	for z: float in [-0.35, 0.35]:
		_tube(0.018, 1.0, Vector3(-6.5, 1.8, z), steel)
	_box(Vector3(0.03, 0.03, 0.72), Vector3(-6.5, 2.3, 0), steel)
	for k in 4:
		_box(Vector3(0.05, 0.03, 0.6), Vector3(-6.62, 0.28 + k * 0.28, 0), steel)

func _boards() -> void:
	var tex: Texture2D = load("res://assets/led.png")
	var frame := _mat(Color(0.03, 0.03, 0.035), 0.5)
	for q in [[Vector3(-11.4, 0.45, 0), 30.0, PI / 2, 5.0], [Vector3(11.4, 0.45, 0), 30.0, -PI / 2, 5.0], [Vector3(0, 0.45, -16.6), 21.0, 0.0, 3.5], [Vector3(0, 0.45, 16.6), 21.0, PI, 3.5]]:
		var m := ShaderMaterial.new(); m.shader = preload("res://shaders/led.gdshader")
		m.set_shader_parameter("art", tex); m.set_shader_parameter("repeat", q[3] / 1.7)
		var n := MeshInstance3D.new(); var pm := QuadMesh.new(); pm.size = Vector2(q[1], 0.86)
		n.mesh = pm; n.material_override = m; n.position = q[0]; n.rotation.y = q[2]
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(n)
		var b := _box(Vector3(q[1] + 0.1, 0.95, 0.14), q[0] - Basis(Vector3.UP, q[2]) * Vector3(0, 0, 0.09), frame)
		b.rotation.y = q[2]

## One seated spectator: about 90 triangles. UV.x marks the arms for the shader.
func _spectator() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var add := func(size: Vector3, at: Vector3, c: Color, arm: float) -> void:
		var x := size.x / 2; var y := size.y / 2; var z := size.z / 2
		for face: Array in [[Vector3.RIGHT, Vector3.UP], [Vector3.LEFT, Vector3.UP], [Vector3.UP, Vector3.BACK], [Vector3.BACK, Vector3.UP], [Vector3.FORWARD, Vector3.UP]]:
			var n: Vector3 = face[0]; var u: Vector3 = face[1]; var r := u.cross(n); var e := Vector3(x, y, z)
			var p: Array[Vector3] = []
			for q: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
				p.append((n + r * q.x + u * q.y) * e * Vector3(0.82 if n.y == 0 and q.y > 0 else 1.0, 1, 1) + at)
			for i: int in [0, 2, 1, 0, 3, 2]:
				st.set_normal((n * 0.7 + (p[i] - at).normalized() * 0.6).normalized()); st.set_color(c); st.set_uv(Vector2(arm, 0)); st.add_vertex(p[i])
	var skin := Color(1.0, 0.72, 0.55)
	add.call(Vector3(0.40, 0.52, 0.24), Vector3(0, 0.62, 0), Color.WHITE, 0.0)
	add.call(Vector3(0.36, 0.16, 0.46), Vector3(0, 0.38, 0.2), Color(0.12, 0.13, 0.18), 0.0)
	add.call(Vector3(0.34, 0.38, 0.14), Vector3(0, 0.16, 0.42), Color(0.10, 0.11, 0.15), 0.0)
	add.call(Vector3(0.17, 0.22, 0.19), Vector3(0, 1.0, 0.02), skin, 0.0)
	add.call(Vector3(0.19, 0.12, 0.21), Vector3(0, 1.10, -0.01), Color(0.10, 0.07, 0.05), 0.0)
	for s: float in [-1.0, 1.0]:
		add.call(Vector3(0.10, 0.34, 0.12), Vector3(0.25 * s, 0.66, 0.05), Color.WHITE, 0.6)
		add.call(Vector3(0.08, 0.10, 0.20), Vector3(0.21 * s, 0.50, 0.2), skin, 1.0)
	return st.commit()

func _stands() -> void:
	var concrete := _mat(Color(0.075, 0.08, 0.095), 0.95)
	var spots: Array[Transform3D] = []
	for q in [[Vector3(-13.2, 0, 0), PI / 2, 40.0, 14], [Vector3(13.2, 0, 0), -PI / 2, 40.0, 14], [Vector3(0, 0, -19.0), 0.0, 25.0, 12], [Vector3(0, 0, 19.0), PI, 25.0, 12]]:
		var b := Basis(Vector3.UP, q[1])
		for r in q[3]:
			var h: float = 0.55 + r * 0.42
			var step := _box(Vector3(q[2], h, 0.86), q[0] + b * Vector3(0, h / 2, -r * 0.86), concrete, false)
			step.rotation.y = q[1]
			var n := int(q[2] / 0.56)
			for i in n:
				var x: float = (i - (n - 1) / 2.0) * 0.56
				if absf(fmod(absf(x) + 1.0, 9.0) - 1.0) < 0.55 or randf() < 0.10:
					continue
				spots.append(Transform3D(b * Basis(Vector3.UP, randf_range(-0.25, 0.25)).scaled(Vector3.ONE * randf_range(0.9, 1.06)), q[0] + b * Vector3(x + randf_range(-0.05, 0.05), h - 0.02, -r * 0.86 + 0.05)))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_colors = true
	mm.mesh = _spectator()
	mm.instance_count = spots.size()
	var fans := [Color(0.03, 0.12, 0.45), Color(0.85, 0.65, 0.08), Color(0.7, 0.7, 0.72), Color(0.45, 0.04, 0.06), Color(0.06, 0.06, 0.08), Color(0.2, 0.25, 0.3), Color(0.5, 0.45, 0.4)]
	for i in spots.size():
		mm.set_instance_transform(i, spots[i])
		mm.set_instance_color(i, (fans[randi() % fans.size()] as Color) * randf_range(0.7, 1.2) + Color(0.06, 0.05, 0.05))
	var n := MultiMeshInstance3D.new()
	n.multimesh = mm
	crowd_mat = ShaderMaterial.new(); crowd_mat.shader = preload("res://shaders/crowd.gdshader")
	n.material_override = crowd_mat
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func _roof() -> void:
	var dark := _mat(Color(0.05, 0.055, 0.065), 0.6, 0.4)
	var lamp := StandardMaterial3D.new()
	lamp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lamp.albedo_color = Color(4.2, 4.3, 4.6)
	for z: float in [-15.0, -9.0, -3.0, 3.0, 9.0, 15.0]:
		for y: float in [13.0, 14.0]:
			_box(Vector3(46, 0.12, 0.12), Vector3(0, y, z), dark, false)
		for k in 24:
			var d := _box(Vector3(0.07, 1.4, 0.07), Vector3(-22 + k * 1.9, 13.5, z), dark, false)
			d.rotation.z = 0.75 if k % 2 else -0.75
		for x: float in [-9.0, -6.0, 6.0, 9.0]:
			_box(Vector3(1.0, 0.06, 0.45), Vector3(x, 12.85, z), lamp, false)
	_box(Vector3(90, 0.2, 90), Vector3(0, 16.5, 0), _mat(Color(0.03, 0.032, 0.04), 0.95), false)
	for s: float in [-1.0, 1.0]:
		_box(Vector3(0.3, 17, 90), Vector3(30 * s, 8, 0), _mat(Color(0.05, 0.055, 0.075), 0.9), false)
		_box(Vector3(90, 17, 0.3), Vector3(0, 8, 32 * s), _mat(Color(0.05, 0.055, 0.075), 0.9), false)

func shake_net(at: Vector3, dir: float) -> void:
	_push = 0.28 * dir
	net_mat.set_shader_parameter("push_at", Vector2(at.x, at.y - 1.93))

func _process(dt: float) -> void:
	_push = lerpf(_push, 0.0, dt * 5.0)
	net_mat.set_shader_parameter("push", _push * cos(Time.get_ticks_msec() * 0.018))
	hype = move_toward(hype, 0.0, dt * 0.16)
	crowd_mat.set_shader_parameter("hype", clampf(hype, 0.0, 1.0))
