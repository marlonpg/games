extends GamePanel
func _init() -> void: title = "Notices"; ic = "bell"
func build() -> void:
	if Game.notes.is_empty(): body.add_child(UI.label("Nothing to report. A quiet day on the ranch.", 26, UI.DIM)); return
	var l := UI.col([], 6); var fresh := Game.notes.filter(func(n): return not n.read)
	for n in Game.notes:
		var r := UI.row([UI.icon(n.icon, 40), UI.grow(UI.col([UI.label(n.text, 24, UI.CREAM if n in fresh else UI.DIM, false, true), UI.label("%s, %02d:00" % [Ranch.date_text(int(n.day)), int(n.time)], 19, UI.DIM)], 0))], 14); if n.target != "": r.add_child(UI.button("Open", func(): shell.go(n.target), "btn", 21))
		l.add_child(UI.card(r, "card_sel" if n in fresh and n.urgent else "card", 12))
	body.add_child(UI.scroll(l)); for n in Game.notes: n.read = true
