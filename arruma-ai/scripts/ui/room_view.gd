class_name RoomView
extends Control
## The living bedroom: parallax sky, two light states, cat, foliage, dust. 1 art pixel = 3 units.

const S := 3.0
const ART := Vector2(360, 640)
var items := Node2D.new()
var _root := Node2D.new()
var _tidy: Sprite2D
var _clouds: Array[Sprite2D] = []
var _cat: Sprite2D
var _front: Sprite2D
var _glow: Sprite2D
var _dust: CPUParticles2D
var _t := 0.0
var _tween: Tween
var _time: String
var _dark: Sprite2D
var light := Vector2(180, 440) # flashlight centre, art pixels
const LIGHT_RADIUS := 62.0
# lantern glow strength, tint for loose objects
const MOOD := {"morning": [0.45, Color(1, 1, 1)], "afternoon": [0.9, Color(1, 1, 1)], "evening": [1.2, Color(1, 0.92, 0.88)], "night": [1.7, Color(0.80, 0.83, 1.0)]}

func _init(time_of_day := "afternoon", flashlight := false) -> void:
	_time = time_of_day
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	custom_minimum_size = ART * S
	size = ART * S
	_root.scale = Vector2(S, S)
	add_child(_root)
	_sprite("room/sky_" + _time, Vector2(212, 90))
	for i in 2:
		_clouds.append(_sprite("room/clouds_" + _time, Vector2(212 + i * 300, 106)))
	_sprite("room/hills_" + _time, Vector2(212, 90))
	_sprite("room/room_messy_" + _time, Vector2.ZERO)
	_tidy = _sprite("room/room_tidy_" + _time, Vector2.ZERO)
	_tidy.modulate.a = 0.0
	_cat = _sprite("props/cat_sleep", Vector2(142, 256))
	_cat.hframes = 4
	_glow = Sprite2D.new()
	var g := GradientTexture2D.new()
	g.gradient = Gradient.new()
	g.gradient.colors = PackedColorArray([Color(1, 0.75, 0.35, 0.30), Color(1, 0.6, 0.3, 0.0)])
	g.fill = GradientTexture2D.FILL_RADIAL
	g.fill_from = Vector2(0.5, 0.5)
	g.fill_to = Vector2(1.0, 0.5)
	g.width = 220
	g.height = 220
	_glow.texture = g
	_glow.position = Vector2(53, 122)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_glow.material = add
	_root.add_child(_glow)
	items.y_sort_enabled = false
	_root.add_child(items)
	_dust = CPUParticles2D.new()
	_dust.amount = 22
	_dust.lifetime = 7.0
	_dust.preprocess = 7.0
	_dust.position = Vector2(200, 330)
	_dust.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	_dust.emission_rect_extents = Vector2(110, 90)
	_dust.gravity = Vector2(-1.5, 1.0)
	_dust.initial_velocity_max = 3.0
	_dust.spread = 180
	_dust.color = Color(1, 0.93, 0.7, 0.75)
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0, 0.3, 0.7, 1])
	fade.colors = PackedColorArray([Color(1, 1, 1, 0), Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	_dust.color_ramp = fade
	_root.add_child(_dust)
	_front = _sprite("room/front_foliage", Vector2(0, 420))
	for n in [_cat, items, _front]:
		n.modulate = MOOD[_time][1]
	if _time == "night":
		_dust.color = Color(0.85, 1.0, 0.45, 0.9) # fireflies
	if flashlight:
		_dark = Sprite2D.new()
		var white := Image.create_empty(1, 1, false, Image.FORMAT_RGBA8)
		white.fill(Color.WHITE)
		_dark.texture = ImageTexture.create_from_image(white)
		_dark.scale = ART
		_dark.centered = false
		_dark.z_index = 90 # above every loose object, below the interface
		_dark.material = ShaderMaterial.new()
		_dark.material.shader = load("res://shaders/flashlight.gdshader")
		_dark.material.set_shader_parameter("radius", LIGHT_RADIUS)
		_root.add_child(_dark)
		move_light(light)

func _ready() -> void:
	_dust.emitting = not Game.setting("reduce_motion")
	_dust.visible = _dust.emitting

func _sprite(path: String, pos: Vector2) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = load("res://assets/art/%s.png" % path)
	s.centered = false
	s.position = pos
	_root.add_child(s)
	return s

func _process(delta: float) -> void:
	_glow.modulate.a = MOOD[_time][0]
	if Game.setting("reduce_motion"):
		return
	_t += delta
	var x := fmod(_t * 2.5, 300.0)
	_clouds[0].position.x = roundf(212 - x)
	_clouds[1].position.x = roundf(512 - x)
	_cat.frame = int(_t * 1.6) % 4
	_front.position.x = roundf(sin(_t * 0.8) * 1.2)
	_glow.modulate.a *= 0.92 + sin(_t * 1.7) * 0.08

func has_flashlight() -> bool:
	return _dark != null

func move_light(art: Vector2) -> void:
	light = art.clamp(Vector2(10, 60), Vector2(350, 520))
	_dark.material.set_shader_parameter("center", light.round())

func is_lit(art: Vector2) -> bool:
	return _dark == null or art.distance_to(light) <= LIGHT_RADIUS

func lights_on() -> void:
	if _dark:
		create_tween().tween_property(_dark, "modulate:a", 0.0, 0.8)

func set_tidiness(amount: float, animate := true) -> void:
	if _tween:
		_tween.kill()
	if animate and is_inside_tree():
		_tween = create_tween()
		_tween.tween_property(_tidy, "modulate:a", amount, 0.7)
	else:
		_tidy.modulate.a = amount

func to_art(global: Vector2) -> Vector2:
	return (global - global_position) / S

func to_ui(art: Vector2) -> Vector2:
	return global_position + art * S
