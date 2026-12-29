class_name RanchView extends Control
## Camera, input and build placement for the ranch. Emits what was clicked; the shell decides what opens.
signal picked(what: Variant)
signal placed(ok: bool, message: String)
const ZOOM := [Vector2i(640, 360), Vector2i(960, 540), Vector2i(1280, 720)]
var vp: SubViewport; var world: RanchWorld; var post: ShaderMaterial; var zoom := 1; var cam := Vector2(80, 620); var want := Vector2(80, 620); var drag := false; var moved := 0.0; var build := {}; var hover_pos := Vector2.ZERO; var idle := false
func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT); vp = SubViewport.new(); vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS; vp.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST; add_child(vp); world = RanchWorld.new(); vp.add_child(world)
	var r := TextureRect.new(); r.set_anchors_and_offsets_preset(PRESET_FULL_RECT); r.texture = vp.get_texture(); r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.texture_filter = TEXTURE_FILTER_LINEAR; post = ShaderMaterial.new(); post.shader = load("res://game/shaders/post.gdshader"); r.material = post; r.mouse_filter = MOUSE_FILTER_IGNORE; add_child(r); set_zoom(zoom); Game.changed.connect(world.sync)
func set_zoom(z: int) -> void: zoom = clampi(z, 0, 2); vp.size = ZOOM[zoom]; post.set_shader_parameter("res", Vector2(ZOOM[zoom])); post.set_shader_parameter("bloom", .30); world.view = Vector2(ZOOM[zoom])
func scale_px() -> float: return size.x / float(ZOOM[zoom].x)
func to_world(p: Vector2) -> Vector2: return (p - size / 2) / scale_px() + cam
func to_ui(p: Vector2) -> Vector2: return (p - cam) * scale_px() + size / 2
func focus(p: Vector2) -> void: want = p
func start_build(type: String, move := {}) -> void: build = {"type": type, "rot": int(move.get("rot", 0)), "move": move}; _ghost(size / 2)
func stop_build() -> void: build = {}; world.ghost = {}
func rotate_ghost() -> void: if not build.is_empty(): build.rot = (build.rot + 1) % 2; Audio.sfx("hover"); _ghost(hover_pos)
func _ghost(p: Vector2) -> void:
	if build.is_empty(): return
	var s := Ranch.size_of(build.type, build.rot); var q := RanchWorld.uniso(to_world(p)) - Vector2(s) / 2.0; var x := roundi(q.x); var y := roundi(q.y); world.ghost = {"type": build.type, "rot": build.rot, "x": x, "y": y, "err": Ranch.blocked(build.type, x, y, build.rot, int(build.move.get("id", 0)))}
func _place() -> void:
	var g := world.ghost; var e: String = Ranch.build(g.type, g.x, g.y, g.rot) if build.move.is_empty() else Ranch.move(build.move, g.x, g.y, g.rot)
	if e == "":
		Audio.sfx("hammer"); world.sync()
		if not build.move.is_empty() or Db.buildings[build.type].cat != "decor": stop_build()
	else: Audio.sfx("bad")
	placed.emit(e == "", e)
func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		if e.button_index == MOUSE_BUTTON_WHEEL_UP and e.pressed: set_zoom(zoom - 1)
		elif e.button_index == MOUSE_BUTTON_WHEEL_DOWN and e.pressed: set_zoom(zoom + 1)
		elif e.button_index == MOUSE_BUTTON_RIGHT and e.pressed and not build.is_empty(): stop_build(); placed.emit(false, "")
		elif e.pressed: drag = true; moved = 0
		else:
			drag = false
			if moved < 8 and e.button_index == MOUSE_BUTTON_LEFT:
				if not build.is_empty(): _ghost(e.position); _place()
				else: var w: Variant = world.pick(to_world(e.position)); if w != null: Audio.sfx("click"); picked.emit(w)
	elif e is InputEventMouseMotion:
		hover_pos = e.position
		if drag:
			moved += e.relative.length()
			if moved > 8: want -= e.relative / scale_px(); cam = want
		elif build.is_empty(): world.hover = world.pick(to_world(e.position)); mouse_default_cursor_shape = CURSOR_POINTING_HAND if world.hover != null else CURSOR_ARROW
		_ghost(e.position)
func _process(dt: float) -> void:
	if world.hover is Actor and not is_instance_valid(world.hover): world.hover = null
	if idle: want = Vector2(60 + sin(world.t * .05) * 190, 610 + cos(world.t * .037) * 70)
	else:
		var v := Vector2(Input.get_joy_axis(0, JOY_AXIS_LEFT_X), Input.get_joy_axis(0, JOY_AXIS_LEFT_Y)); if v.length() < .25: v = Vector2.ZERO
		if get_viewport().gui_get_focus_owner() == null or not get_viewport().gui_get_focus_owner() is LineEdit: v += Vector2(float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)), float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
		if v != Vector2.ZERO: want += v.limit_length(1) * dt * 620; if not build.is_empty(): _ghost(hover_pos)
	var t := RanchWorld.uniso(want).clamp(Vector2(5, 5), Vector2(38, 38)); want = RanchWorld.iso(t); cam = cam.lerp(want, 1 - exp(-dt * 11)); var c := (cam * 2).round() / 2; world.cam = c; vp.canvas_transform.origin = (world.view / 2 - c).round()
