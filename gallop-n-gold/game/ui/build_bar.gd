class_name BuildBar extends Control
## Build drawer. Choosing a card hands over to the ranch view for placement.
var shell: Node; var cat := "main"; var frame: PanelContainer; var hint: Control
const CATS := [["main", "Buildings"], ["decor", "Decor"]]
class Thumb extends Control:
	var type := ""
	func _draw() -> void:
		var n := type if Db.sprites.has(type) else type + "_r0"; if type == "paddock": n = "fence_r0"
		var tx := Art.sprite(n); var z := minf(size.x / tx.get_width(), size.y / tx.get_height()); z = floorf(z) if z >= 1 else z; var s := tx.get_size() * z; draw_texture_rect(tx, Rect2((size - s) / 2, s), false)
func _ready() -> void: set_anchors_and_offsets_preset(PRESET_FULL_RECT); mouse_filter = MOUSE_FILTER_IGNORE; Game.changed.connect(refresh); refresh()
func _choose(k: String, afford: bool) -> void:
	if afford: shell.ranch.start_build(k); refresh()
	else: Audio.sfx("bad"); shell.toast("Not enough money.", "coin", true)
func refresh() -> void:
	for c in get_children(): remove_child(c); c.queue_free()
	var v: RanchView = shell.ranch
	if not v.build.is_empty():
		var d: Dictionary = Db.buildings[v.build.type]; var r := UI.row([UI.label(("Moving the %s." if not v.build.move.is_empty() else "Placing: %s.") % d.name, 26, UI.GOLD, true), UI.label("Click a green spot.  %s turns it.  Right-click or %s stops." % [Settings.key_name("rotate"), Settings.key_name("back")], 24), UI.button("Turn", v.rotate_ghost, "btn", 22), UI.button("Stop", func(): v.stop_build(); refresh(), "red", 22)], 18); var c := UI.card(r, "panel", 22); add_child(c); c.position = Vector2(960 - c.get_combined_minimum_size().x / 2, 976); return
	var tabs := UI.row([UI.label("Build", 32, UI.CREAM, true)], 8); for c in CATS: tabs.add_child(UI.button(c[1], func(): cat = c[0]; refresh(), "gold" if c[0] == cat else "btn", 22))
	tabs.add_child(UI.label("Pick something, then place it on your land. Click a building on the ranch to move, upgrade or sell it.", 21, UI.DIM)); tabs.add_child(UI.gap()); tabs.add_child(UI.button("Done", func(): shell.close(), "red", 22)); var g := UI.row([], 10)
	for k in Db.buildings:
		var d: Dictionary = Db.buildings[k]; if (d.cat == "decor") != (cat == "decor") or d.get("fixed", false) or d.get("from_upgrade", false): continue
		var t := Thumb.new(); t.type = k; t.custom_minimum_size = Vector2(190, 118); var afford: bool = Game.can_pay(int(d.cost)); var c := UI.click_card(UI.col([t, UI.label(d.name, 22, UI.CREAM, true), UI.label(Db.money(d.cost), 24, UI.GOLD if afford else UI.BAD, true), UI.label(d.desc, 18, UI.DIM, false, true)], 2), _choose.bind(k, afford)); c.custom_minimum_size = Vector2(236, 250); g.add_child(c)
	var s := ScrollContainer.new(); s.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED; s.custom_minimum_size = Vector2(1780, 272); s.add_child(g); frame = UI.card(UI.col([tabs, s], 10), "panel", 24); frame.position = Vector2(46, 684); add_child(frame)
