class_name RaceHorse extends Node2D
## Side-view runner. Frames follow ground covered, so hooves stay planted while the sim owns the speed.
const STRIDE := {"walk": 1.75, "trot": 2.6, "canter_l": 3.4, "canter_r": 3.4, "gallop_l": 6.0, "gallop_r": 6.0}
const CONTACT := {"walk": [0, .25, .5, .75], "trot": [0, .5], "canter_l": [0, .24, .47], "canter_r": [0, .24, .47], "gallop_l": [0, .12, .36, .5], "gallop_r": [0, .12, .36, .5]}
var gait := "idle"; var phase := 0.0; var sheet := ""; var sp: Array[Sprite2D] = []; var mat: ShaderMaterial; var shadow: Sprite2D; var scale_h := 1.0; var lead := "l"; var horse: Horse
signal hoof(k: int)
func setup(h: Horse, rider := true) -> RaceHorse:
	horse = h; sheet = h.breed + "_race"; mat = Art.horse_material(h); shadow = Sprite2D.new(); shadow.texture = Art.ui("shadow"); shadow.modulate = Color(1, 1, 1, .42); shadow.scale = Vector2(1.45, .9); shadow.position = Vector2(2, 1); add_child(shadow)
	for l in ["body", "tack", "rider"]:
		if l != "body" and not rider: continue
		var s := Sprite2D.new(); s.texture = Art.sheet(sheet, l); s.material = mat; s.region_enabled = true; s.centered = false; s.offset = Vector2(-76, -101); add_child(s); sp.append(s)
	show_frame(); return self
func set_speed(v: float, dt: float, bend := false) -> void:
	var want := "idle" if v < .25 else ("walk" if v < 2.4 else ("trot" if v < 4.6 else ("canter_" if v < 9.5 else "gallop_") + lead))
	if want != gait:   # change gait only near a matching support phase, so no pose jumps
		if gait == "idle" or want == "idle" or absf(fposmod(phase + .12, 1.0) - .12) < .13 or v < .3: gait = want; if gait != "idle": phase = fposmod(phase, 1.0)
	if bend: lead = "r"
	else: lead = "l"
	var p0 := phase
	if gait == "idle": phase = fposmod(phase + dt * .45, 1.0)
	else:
		phase += v * dt / (STRIDE[gait] * float(1.0))
		var c: Array = CONTACT[gait]
		for i in c.size(): if (p0 < c[i] and phase >= c[i]) or (phase >= 1.0 and phase - 1.0 >= c[i]): hoof.emit(i)
		phase = fposmod(phase, 1.0)
	show_frame()
func show_frame() -> void:
	var r := Art.region(sheet, gait, phase)
	for s in sp: s.region_rect = r
	var air := gait.begins_with("gallop") and phase > .72; shadow.modulate.a = .30 if air else .42; shadow.scale.x = 1.3 if air else 1.45
