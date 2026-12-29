class_name Minimap extends Control
## The whole course from above, one dot per horse in its silks colour. Leader ringed in gold, player with a halo.
var sim: RaceSim; var focus: RaceSim.Runner; var t := 0.0
func _process(d: float) -> void: t += d; queue_redraw()
func point(s: float, lane: float) -> Vector2:   ## metres run -> position on the oval; the finish sits on the lower straight
	var C: Dictionary = Db.race; var st: float = C.straight; var rad := sim.radius(); var p := fposmod(s - sim.distance + st * .85, float(C.loop)); var half: float = C.loop / 2.0; var side := p >= half
	if side: p -= half
	var r := rad + lane * 3.2; var q: Vector2
	if p < st: q = Vector2(-st / 2 + p, r)
	else: var a := (p - st) / rad; q = Vector2(st / 2 + sin(a) * r, cos(a) * r)
	if side: q = -q
	var k := minf((size.x - 44) / (st + 2 * rad + 52), (size.y - 74) / (2 * rad + 52)); return Vector2(size.x / 2, size.y / 2 + 16) + q * k
func _path(lane: float, a := 0.0, b := -1.0) -> PackedVector2Array:
	var o := PackedVector2Array(); var e: float = b if b >= 0 else float(Db.race.loop); var n := maxi(2, int((e - a) / 12)); for i in n + 1: o.append(point(lerpf(a, e, i / float(n)), lane))
	return o
func _draw() -> void:
	if sim == null: return
	draw_style_box(UI.box("hud", 9, 0), Rect2(Vector2.ZERO, size)); draw_string(UI.H, Vector2(18, 32), "COURSE MAP", HORIZONTAL_ALIGNMENT_LEFT, -1, UI.fs(22), UI.GOLD); draw_string(UI.F, Vector2(size.x - 178, 32), "%d m" % int(sim.distance), HORIZONTAL_ALIGNMENT_RIGHT, 160, UI.fs(22), UI.DIM)
	draw_polyline(_path(3.5), Color("140c18"), 34); draw_polyline(_path(3.5), Color("9c6c44") if sim.surface == "dirt" else Color("48944a"), 26); draw_polyline(_path(-.6), Color(1, 1, 1, .7), 3); draw_polyline(_path(7.6), Color(1, 1, 1, .4), 2)
	var lead: RaceSim.Runner = sim.order[0]; draw_polyline(_path(3.5, maxf(0, lead.s - 1100), maxf(1, minf(lead.s, sim.distance))), Color(1, .9, .4, .20), 26)
	for i in 6: draw_line(point(sim.distance, -.6 + i * 1.4), point(sim.distance, .1 + i * 1.4), Color.WHITE if i % 2 == 0 else Color("1c1830"), 7)
	draw_line(point(0, -.6), point(0, 7.6), Color("8cb8f0"), 3)
	for i in range(sim.order.size() - 1, -1, -1):
		var r: RaceSim.Runner = sim.order[i]; var p := point(r.s, r.lane); var s := Art.silks_of(r.horse); var me := r == focus
		if me: draw_circle(p, 15 + sin(t * 6) * 2, Color(1, 1, 1, .35)); draw_circle(p, 12, Color.WHITE)
		elif i == 0: draw_circle(p, 11, UI.GOLD)
		draw_circle(p, 9 if me else 8, Color("140c18")); draw_circle(p, 7.5 if me else 6.5, Color(s.a)); draw_circle(p, 3, Color(s.b))
		if i == 0 or me: draw_string(UI.H, p + Vector2(-20, -17), str(i + 1), HORIZONTAL_ALIGNMENT_CENTER, 40, UI.fs(22), UI.GOLD if i == 0 else Color.WHITE)
