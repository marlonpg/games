class_name Actor extends Node2D
## A horse, person or animal that wanders inside its zone. Steps follow distance, like the race horses.
const DIRS := ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
var world: RanchWorld; var kind := "person"; var sheet := ""; var horse: Horse; var tile := Vector2.ZERO; var target := Vector2.ZERO; var dir := "s"; var state := "idle"; var phase := 0.0; var wait := 0.0; var pace := .75
var body: Sprite2D; var zone := Rect2(); var penned := false; var follow: Actor; var off := Vector2(-16, -44); var stride := .72; var ring := false; var ang := 0.0; var hop := 0.0; var home := false
func setup(w: RanchWorld, s: String, at: Vector2, k := "person", h: Horse = null) -> Actor:
	world = w; sheet = s; tile = at; target = at; kind = k; horse = h; wait = randf_range(0, 3); phase = randf(); var sh := Sprite2D.new(); sh.texture = Art.ui("shadow"); sh.modulate = Color(1, 1, 1, .36); add_child(sh)
	body = Sprite2D.new(); body.texture = Art.sheet(s); body.region_enabled = true; body.centered = false; add_child(body)
	match k:
		"horse":
			off = Vector2(-48, -64); stride = .875; pace = .72; sh.scale = Vector2(.8, .85); body.material = Art.horse_material(h); var st := h.stage(Game.day)
			if st == "Foal": sh.scale = Vector2(.5, .6); stride = .5
			elif st == "Yearling": body.scale = Vector2(.86, .86); off *= .86
		"hen": off = Vector2(-10, -16); stride = .16; pace = .3; sh.scale = Vector2(.16, .3)
		"dog": off = Vector2(-18, -24); stride = .5; pace = 1.1; sh.scale = Vector2(.34, .42)
		_: sh.scale = Vector2(.26, .5)
	body.position = off; place(); return self
func place() -> void: position = RanchWorld.iso(tile)
func head() -> Vector2: return position + Vector2(0, -58 if kind == "horse" else -46)
static func dir_of(v: Vector2) -> String: return DIRS[posmod(roundi((rad_to_deg(v.angle()) + 45) / 45.0), 8)]
func choose() -> void:
	if follow and is_instance_valid(follow) and follow.visible:
		target = follow.tile + Vector2(randf_range(-1.1, 1.1), randf_range(-1.1, 1.1))
		if penned: target = target.clamp(zone.position, zone.end)
	else:
		for i in 8:
			var q := zone.position + Vector2(randf() * zone.size.x, randf() * zone.size.y)
			if penned or world.clear_line(tile, q): target = q; break
	state = "trot" if kind == "horse" and randf() < (.45 if horse.stage(Game.day) == "Foal" else .14) else "walk"
func step(dt: float) -> void:
	hop = maxf(0, hop - dt)
	if ring:   # lunging in the round training pen
		ang += dt * 1.05 / 2.1; var c := zone.get_center(); tile = c + Vector2(cos(ang), sin(ang)) * 2.1; dir = dir_of(Vector2(-sin(ang), cos(ang))); state = "trot"; phase += dt * 1.6; _show(); return
	if state in ["walk", "trot"]:
		var v := target - tile; var sp := pace * (1.9 if state == "trot" else 1.0); var m := sp * dt
		if v.length() <= m:
			tile = target; state = "graze" if kind == "horse" and randf() < .62 else "idle"; wait = randf_range(3, 10) if kind == "horse" else randf_range(1, 5)
			if kind == "hen": state = "peck"; wait = randf_range(1, 3)
		else: tile += v.normalized() * m; dir = dir_of(v); phase += m / (stride * (1.35 if state == "trot" else 1.0))
	else:
		wait -= dt; phase += dt * (.34 if state == "graze" else .5)
		if wait <= 0: choose()
	_show()
func _show() -> void:
	var d := dir; var st := state
	if kind in ["hen", "dog"]: d = {"e": "se", "s": "se", "w": "nw", "n": "ne"}.get(dir, dir); if st == "idle": st = "peck" if kind == "hen" else "walk"
	if kind == "dog": d = d if Db.sheets.dog.clips.has("walk_" + d) else "se"; st = "walk"; if state == "idle": phase = 0
	if kind == "person" and st != "walk": st = "idle"
	body.region_rect = Art.region(sheet, st + "_" + d, phase); body.position = off - Vector2(0, absf(sin(hop * 9)) * 6 if hop > 0 else 0.0); place()
