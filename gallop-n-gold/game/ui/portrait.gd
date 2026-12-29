class_name Portrait extends Control
## Large animated horse portrait. `head` crops to the face for list cards. Unrevealed horses show as a silhouette.
var h: Horse; var head := false; var t := 0.0; var sheet := ""; var foal := false; var bg := Color("3b5f8a"); var inner: Control
static func make(horse: Horse, sz: Vector2, head_ := false) -> Portrait: var p := Portrait.new(); p.h = horse; p.head = head_; p.custom_minimum_size = sz; return p
func _ready() -> void:
	foal = h.stage(Game.day) == "Foal"; sheet = "foal_portrait" if foal else h.breed + "_portrait"; t = (h.id % 7) * .3; clip_contents = true; mouse_filter = MOUSE_FILTER_PASS
	inner = Control.new(); inner.set_anchors_and_offsets_preset(PRESET_FULL_RECT); inner.mouse_filter = MOUSE_FILTER_IGNORE; inner.material = Art.horse_material(h); inner.draw.connect(_horse); add_child(inner)
func _process(d: float) -> void: t += d; inner.queue_redraw()
func _draw() -> void:   ## paddock backdrop: sky bands, hills, grass
	var r := Rect2(Vector2.ZERO, size); for i in 7: draw_rect(Rect2(0, size.y * i / 9.0, size.x, size.y / 9.0 + 1), Color("5c9cdc").lerp(Color("fbe6bc"), i / 7.0))
	var g := size.y * .74; var u := 6.0 if not head else 4.0; var x := 0.0
	while x < size.x: var k := x / size.x; draw_rect(Rect2(x, roundf((g - size.y * .17 - sin(k * 5 + h.id) * size.y * .06) / u) * u, u, size.y), Color("6c9cac")); draw_rect(Rect2(x, roundf((g - size.y * .06 - sin(k * 8 + 2 + h.id) * size.y * .03) / u) * u, u, size.y), Color("4a8c58")); x += u
	draw_rect(Rect2(0, g, size.x, size.y - g), Color("58a450")); draw_rect(Rect2(0, g + (size.y - g) * .5, size.x, size.y), Color("489448")); draw_rect(r, Color("140c18"), false, 6)
static var ears := {}
static func ear(s: String) -> Vector2:   ## topmost pixel of the first frame anchors the head crop, whatever the breed's height
	if not ears.has(s):
		var im := Art.sheet(s).get_image(); ears[s] = Vector2(200, 50); var hit := false
		for y in 200:
			for x in range(100, 250): if im.get_pixel(x, y).a > .3: ears[s] = Vector2(x, y); hit = true; break
			if hit: break
	return ears[s]
func _horse() -> void:
	var f := Art.region(sheet, "idle", t * .38); var c := Rect2(20, 40, 196, 176) if not foal else Rect2(60, 90, 134, 120); var z := 1.0; var e := ear(sheet)
	if head: c = Rect2(e.x - 38, e.y - 10, 70, 70) if not foal else Rect2(e.x - 34, e.y - 8, 56, 56); z = maxf(size.x / c.size.x, size.y / c.size.y)
	else: z = minf(size.x / c.size.x, size.y / c.size.y)
	var d := c.size * z; var at := Vector2((size.x - d.x) / 2, size.y - d.y); var src := Rect2(f.position + c.position, c.size)
	for l in ["body", "tack"]: if l == "body" or not foal and h.is_adult(Game.day) and not head: inner.draw_texture_rect_region(Art.sheet(sheet, l), Rect2(at, d), src)
