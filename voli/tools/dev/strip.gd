extends SceneTree
## Renders clips on a real athlete as film strips: -s tools/dev/strip.gd -- out_dir clip [clip...]
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var args := OS.get_cmdline_user_args()
	root.size = Vector2i(2000, 620)
	var world := Node3D.new(); root.add_child(world)
	var env := WorldEnvironment.new(); env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR; env.environment.background_color = Color(0.55, 0.6, 0.66)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color.WHITE; env.environment.ambient_light_energy = 0.5
	env.environment.tonemap_mode = Environment.TONE_MAPPER_ACES
	world.add_child(env)
	var sun := DirectionalLight3D.new(); sun.rotation_degrees = Vector3(-55, 35, 0); sun.shadow_enabled = true; world.add_child(sun)
	var floor := MeshInstance3D.new(); floor.mesh = PlaneMesh.new(); floor.mesh.size = Vector2(60, 60); floor.material_override = Kit.plain(Color(0.75, 0.45, 0.25)); world.add_child(floor)
	var cam := Camera3D.new(); cam.projection = Camera3D.PROJECTION_ORTHOGONAL; cam.size = 3.9; world.add_child(cam)
	cam.look_at_from_position(Vector3(0, 2.4, 14), Vector3(0, 1.55, 0)); cam.current = true
	var n := 9
	var rigs: Array[AthleteRig] = []
	for i in n:
		var r := AthleteRig.new(); world.add_child(r)
		r.setup(load("res://assets/players/player_%s.glb" % ["a", "b", "c", "d"][i % 4]))
		Kit.dress(r, {jersey = Color(0.06, 0.16, 0.5), trim = Color(0.95, 0.95, 0.95), number = Color.WHITE, shorts = Color(0.04, 0.06, 0.18), pads = Color(0.03, 0.03, 0.04)}, 3 + i * 2)
		r.position.x = (i - (n - 1) / 2.0) * 1.36; r.rotation.y = deg_to_rad(65)
		rigs.append(r)
	for id in args.slice(1):
		var c := Motion.clip(id)
		for i in n:
			rigs[i].apply(c.sample(c.length * i / (n - 1.0)), c.lift_at(c.length * i / (n - 1.0)))
		for k in 4: await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("%s/strip_%s.png" % [args[0], id])
	quit()
