extends GamePanel
func _init() -> void: title = "Staff"; ic = "staff"
class Face extends Control:
	var role := "hand"
	func _draw() -> void: draw_style_box(UI.box("well", 9, 0), Rect2(Vector2.ZERO, size)); draw_texture_rect_region(Art.sheet(role), Rect2(size.x / 2 - 48, 2, 96, 156), Art.region(role, "idle_s", 0))
func _face(r: String) -> Control: var f := Face.new(); f.role = r; f.custom_minimum_size = Vector2(110, 150); return f
func _card(p: Dictionary, b: Control) -> Control:
	var s: Dictionary = Db.staff[p.role]; var c := UI.card(UI.row([_face(p.role), UI.grow(UI.col([UI.label(p.name, 27, UI.CREAM, true), UI.label("%s, %s" % [s.name, "seasoned" if p.skill > .66 else ("capable" if p.skill > .33 else "learning")], 22, UI.GOLD), UI.label(s.does.replace("{cap}", str(int(p.capacity))), 21, UI.DIM, false, true), UI.row([UI.label("%s a week" % Db.money(p.wage), 23, UI.CREAM, true), UI.gap(), b], 8)], 4))], 14), "card", 14); c.custom_minimum_size = Vector2(760, 0); return c
func build() -> void:
	body.add_child(UI.label("%d of %d beds filled. Weekly wages: %s." % [Game.staff.size(), Market.staff_cap(), Db.money(Game.upcoming_costs().wages)], 24, UI.DIM)); var a := UI.col([UI.label("On your team", 28, UI.GOLD, true)], 10); var c := UI.col([UI.label("Looking for work", 28, UI.GOLD, true)], 10)
	for i in Game.staff.size(): var p: Dictionary = Game.staff[i]; a.add_child(_card(p, UI.button("Let go", func(): shell.confirm("Let %s go?" % p.name, "They leave today. This week's wage is not refunded.", "Let go", func(): Market.fire(i)), "red", 20)))
	if Game.staff.is_empty(): a.add_child(UI.label("Just you for now. A stable hand takes care of feeding and grooming.", 23, UI.DIM, false, true))
	for i in Game.hire_pool.size(): var p: Dictionary = Game.hire_pool[i]; var need := int(Db.staff[p.role].get("rep", 0)); var b := UI.button("Hire" if Game.rep >= need else "Needs %d rep" % need, func(): act(Market.hire(i), "%s joins the ranch." % p.name), "green", 22); b.disabled = Game.rep < need; c.add_child(_card(p, b))
	var r := UI.row([UI.grow(UI.scroll(a)), UI.grow(UI.scroll(c))], 16); UI.grow(r, true); body.add_child(r)
