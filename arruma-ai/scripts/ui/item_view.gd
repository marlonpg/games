class_name ItemView
extends Sprite2D
## One interactive object: sprite, pixel-accurate hit test and visual states.

const PAD := 2
static var _cache := {}
var data: Dictionary
var _hit: BitMap
var _home: Vector2
var _tween: Tween

static func padded(item: String) -> Dictionary:
	if not _cache.has(item):
		var src: Image = (load("res://assets/art/items/%s.png" % item) as Texture2D).get_image()
		if src.is_compressed():
			src.decompress()
		src.convert(Image.FORMAT_RGBA8)
		var img := Image.create_empty(src.get_width() + PAD * 2, src.get_height() + PAD * 2, false, Image.FORMAT_RGBA8)
		img.blit_rect(src, Rect2i(Vector2i.ZERO, src.get_size()), Vector2i(PAD, PAD))
		var bm := BitMap.new()
		bm.create_from_image_alpha(img, 0.5)
		_cache[item] = {"tex": ImageTexture.create_from_image(img), "hit": bm}
	return _cache[item]

func setup(object: Dictionary) -> void:
	data = object
	var p := padded(object.item)
	texture = p.tex
	_hit = p.hit
	_home = Vector2(object.position[0], object.position[1])
	position = _home
	z_index = int(object.layer)
	material = ShaderMaterial.new()
	material.shader = load("res://shaders/outline.gdshader")

## Distance in art pixels from a point to the nearest opaque pixel (999 when beyond `reach`).
func distance_to(art: Vector2, reach: int) -> float:
	var size := _hit.get_size()
	var local := Vector2i((art - position + Vector2(size) / 2.0).floor())
	if Rect2i(Vector2i.ZERO, size).has_point(local) and _hit.get_bitv(local):
		return 0.0
	var best := 999.0
	for y in range(maxi(0, local.y - reach), mini(size.y, local.y + reach + 1), 2):
		for x in range(maxi(0, local.x - reach), mini(size.x, local.x + reach + 1), 2):
			if _hit.get_bit(x, y):
				best = minf(best, Vector2(x, y).distance_to(Vector2(local)))
	return best if best <= reach else 999.0

func is_opaque_at(art: Vector2) -> bool:
	return distance_to(art, 0) == 0.0

func set_outline(color: Color) -> void:
	(material as ShaderMaterial).set_shader_parameter("line_color", color)

func _restart() -> Tween:
	if _tween:
		_tween.kill()
	position = _home
	scale = Vector2.ONE
	_tween = create_tween()
	return _tween

func show_state(accessible: bool, selected: bool) -> void:
	modulate = Color.WHITE if accessible else Color(0.66, 0.62, 0.74)
	set_outline(Color(1, 1, 1, 1) if selected else Color(1, 0.86, 0.5, 0.55 if accessible else 0.0))
	var t := _restart()
	if selected:
		t.tween_property(self, "position", _home + Vector2(0, -6), 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		if not Game.setting("reduce_motion"):
			t.parallel().tween_property(self, "scale", Vector2(1.12, 1.12), 0.12)
	else:
		t.tween_interval(0.01)

func wiggle() -> void:
	var t := _restart()
	for dx in [-2, 2, -1, 0]:
		t.tween_property(self, "position", _home + Vector2(dx, 0), 0.05)

func pulse(times := 2) -> void:
	var t := _restart()
	for i in times:
		t.tween_method(set_outline, Color(1, 0.95, 0.6, 0.2), Color(1, 1, 0.85, 1), 0.22)
		if not Game.setting("reduce_motion"):
			t.parallel().tween_property(self, "scale", Vector2(1.1, 1.1), 0.22)
		t.tween_method(set_outline, Color(1, 1, 0.85, 1), Color(1, 0.86, 0.5, 0.55), 0.28)
		t.parallel().tween_property(self, "scale", Vector2.ONE, 0.28)
