class_name Kit
## Dresses an athlete: replaces the plain exported materials by mesh name.

static var _jersey: Shader = preload("res://shaders/jersey.gdshader")
static var _digits: Texture2D = preload("res://assets/players/digits.png")

static func plain(c: Color, rough := 0.8) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic_specular = 0.3
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

static func dress(rig: AthleteRig, colors: Dictionary, number: int) -> void:
	for mesh: MeshInstance3D in rig.skeleton.find_children("*", "MeshInstance3D", true, false):
		mesh.extra_cull_margin = 1.0
		var src: BaseMaterial3D = mesh.mesh.surface_get_material(0)
		var m: Material
		match String(mesh.name):
			"Jersey":
				var j := ShaderMaterial.new()
				j.shader = _jersey
				j.set_shader_parameter("main_color", colors.jersey)
				j.set_shader_parameter("trim_color", colors.trim)
				j.set_shader_parameter("number_color", colors.number)
				j.set_shader_parameter("digits", _digits)
				j.set_shader_parameter("number", number)
				j.set_shader_parameter("hip", rig._rest_pos["pelvis"].y)
				m = j
			"Shorts":
				m = plain(colors.shorts)
			"Pad_l", "Pad_r":
				m = plain(colors.pads, 0.9)
			"Body":
				var b: StandardMaterial3D = src.duplicate()
				b.roughness = 0.52
				b.metallic = 0.0
				b.metallic_specular = 0.42
				b.subsurf_scatter_enabled = true
				b.subsurf_scatter_strength = 0.12
				b.subsurf_scatter_skin_mode = true
				b.cull_mode = BaseMaterial3D.CULL_BACK
				m = b
			"Hair", "Brows", "Lashes":
				var h: StandardMaterial3D = src.duplicate()
				h.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				h.alpha_scissor_threshold = 0.35
				h.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_ALPHA_TO_COVERAGE
				h.cull_mode = BaseMaterial3D.CULL_DISABLED
				h.roughness = 0.65
				m = h
			"Eyes":
				var e: StandardMaterial3D = src.duplicate()
				e.roughness = 0.12
				e.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
				m = e
			_:
				var o: StandardMaterial3D = src.duplicate()
				o.roughness = 0.6
				m = o
		mesh.material_override = m
