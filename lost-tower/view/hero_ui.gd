extends Control
## The screens about the hero: main menu, characters, new character, and his status with the points.
## It only asks the service and shows the result. main.gd listens to its signals.

signal play          # enter the Village with this character
signal settings
signal help
signal quit
signal changed       # points were spent: the hero is different now
signal closed

const Text := preload("res://view/pixel_text.gd")
const Frames := preload("res://view/frames.gd")
const Sound := preload("res://view/sound.gd")
const Doll := preload("res://view/doll.gd")
const Items := preload("res://sim/items.gd")
const Rules := preload("res://sim/rules.gd")
const Hero := preload("res://sim/hero.gd")
const SKILLS := preload("res://assets/sprites/skills.png")
const BONE := Color("e0d3b4")
const DIM := Color("99846f")
const FAINT := Color("60534b")
const GOLD := Color("eeb76e")
const RED := Color("e0533c")
const BLUE := Color("7fa8e0")
const NAMES := ["Agnes", "Ansel", "Berta", "Corvin", "Edda", "Gudrun", "Hob", "Isolde", "Maud", "Odo", "Osric", "Tilda", "Wulf", "Ysra"]
const LETTERS := " -'"
const CARD := Vector2(116, 214)

var service
var screen := ""     # title, heroes, create, status
var sel := 0
var row := 0         # status: which stat, 4 is "forget"
var cls := "knight"
var name_text := ""
var sure := 0        # ticks in which a second press deletes him
var note := ""
var note_t := 0
var time := 0
var opened := 0
var held := 0        # ticks a + was held
var mouse := Vector2(-9, -9)
var test_pointer := Vector2.INF
var was_down := true
var dolls := []
var shown := {}      # what each doll wears

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for i in 5:
		var d := Doll.new()
		d.visible = false
		dolls.append(d)
		add_child(d)
	visible = false

func open(p_screen: String) -> void:
	screen = p_screen
	visible = true
	opened = 0
	sure = 0
	note_t = 0
	was_down = true
	if screen == "title":
		sel = 0
	elif screen == "heroes":
		sel = maxi(0, service.who)
	elif screen == "create":
		sel = 0
		name_text = _free_name()
	elif screen == "status":
		row = 0
	_dress()

func close() -> void:
	visible = false
	screen = ""
	closed.emit()

func _free_name() -> String:
	var used: Array = service.heroes.map(func(h): return h.hero.name)
	var free := NAMES.filter(func(n): return not n in used)
	return free.pick_random()

func say(text: String) -> void:
	note = text
	note_t = 170
	Sound.play("ui_no")

## Typing a name: the letters must not be commands.
func typing() -> bool:
	return visible and screen == "create"

func _dress() -> void:
	for d: Doll in dolls:
		d.visible = false
	match screen:
		"heroes":
			for i in service.heroes.size():
				var h: Dictionary = service.heroes[i] if i != service.who else service._pack()
				dolls[i].dress(Items.look(h.get("gear", {}), h.hero.cls))
				dolls[i].scale = Vector2(1, 1)
				dolls[i].position = _card(i).position + Vector2(56, 122)
				dolls[i].visible = true
		"create":
			for i in 2:
				var c: String = Hero.CALLINGS.keys()[i]
				var g: Dictionary = Items.start_gear(c)
				if c == "knight": g.weapon = Items.make("weapon", "sword")
				dolls[i].dress(Items.look(g, c))
				dolls[i].scale = Vector2(2, 2)
				dolls[i].position = Vector2(200 + 236 * i, 186)
				dolls[i].visible = true
		"status":
			dolls[0].dress(Items.look(service.gear, service.hero.cls))
			dolls[0].scale = Vector2(2, 2)
			dolls[0].position = Vector2(98, 208)
			dolls[0].visible = true

# --- input ---------------------------------------------------------------------------

func _titles() -> Array:
	var l := []
	if service.who >= 0:
		l.append(["Continue", "%s, %s of level %d" % [service.hero.name, Hero.CALLINGS[service.hero.cls].name, service.hero.level]])
		l.append(["Characters", "%d of %d. They share one vault" % [service.heroes.size(), service.HEROES]])
	else:
		l.append(["New game", "Who goes up?"])
	l.append_array([["Sound and picture", ""], ["How to fight", ""], ["Quit", ""]])
	return l

func press(action: String) -> void:
	if opened < 6:
		return
	if action != "ok" and action != "drop":
		sure = 0
	match screen:
		"title": _press_title(action)
		"heroes": _press_heroes(action)
		"create": _press_create(action)
		"status": _press_status(action)
	queue_redraw()

func _press_title(action: String) -> void:
	var l := _titles()
	match action:
		"up", "down":
			sel = posmod(sel + (1 if action == "down" else -1), l.size())
			Sound.play("ui_move")
		"ok":
			Sound.play("ui_ok")
			match l[sel][0]:
				"Continue": play.emit()
				"Characters": open("heroes")
				"New game": open("create")
				"Sound and picture": settings.emit()
				"How to fight": help.emit()
				"Quit": quit.emit()

func _press_heroes(action: String) -> void:
	var n: int = service.heroes.size()
	match action:
		"left", "right":
			sel = posmod(sel + (1 if action == "right" else -1), mini(service.HEROES, n + 1))
			Sound.play("ui_move")
		"ok":
			if sel < n:
				Sound.play("ui_ok")
				service.choose(sel)
				play.emit()
			else:
				Sound.play("ui_ok")
				open("create")
		"drop":
			if sel < n:
				if sure == 0:
					sure = 240
					Sound.play("ui_warn")
				else:
					service.remove(sel)
					Sound.play("dig")
					sure = 0
					sel = mini(sel, maxi(0, service.heroes.size()))
					_dress()
		"cancel", "bag":
			Sound.play("ui_back")
			open("title")

func _press_create(action: String) -> void:
	match action:
		"left", "right":
			cls = "mage" if cls == "knight" else "knight"
			Sound.play("ui_move")
		"ok":
			var why: String = service.create(cls, name_text)
			if why != "":
				say(why)
			else:
				Sound.play("ui_ok")
				play.emit()
		"cancel":
			Sound.play("ui_back")
			open("heroes" if service.who >= 0 else "title")

func _press_status(action: String) -> void:
	match action:
		"up", "down":
			row = posmod(row + (1 if action == "down" else -1), 5)
			Sound.play("ui_move")
		"right", "ok":
			if row == 4: _forget() if action == "ok" else null
			else: _spend(row, 1 if action == "ok" else _many())
		"cancel", "bag", "sort":
			Sound.play("ui_close")
			close()

## Holding the key spends faster and faster.
func _many() -> int:
	return 1 if held < 50 else (5 if held < 130 else 20)

func _spend(i: int, n: int) -> void:
	if service.spend_point(Hero.STATS[i], n) > 0:
		Sound.play("point")
		changed.emit()
	else:
		Sound.play("ui_no")

func _forget() -> void:
	if service.floor_now != 0:
		say("Only in the Village.")
	elif service.coins < service.reset_cost():
		say("You need %d coins." % service.reset_cost())
	elif sure == 0:
		sure = 240
		Sound.play("ui_warn")
	elif service.reset_points():
		sure = 0
		Sound.play("jewel_break")
		changed.emit()
		_dress()
	else:
		sure = 0
		say("There is nothing to forget.")

## The keys of a name. Everything else goes through press().
func _input(e: InputEvent) -> void:
	if not typing() or opened < 6 or not e is InputEventKey or not e.pressed:
		return
	match e.keycode:
		KEY_LEFT, KEY_RIGHT, KEY_TAB:
			if not e.echo: press("right")
		KEY_ENTER, KEY_KP_ENTER:
			if not e.echo: press("ok")
		KEY_ESCAPE:
			if not e.echo: press("cancel")
		KEY_BACKSPACE:
			name_text = name_text.left(-1)
			Sound.play("key")
		_:
			type(char(e.unicode) if e.unicode >= 32 else "")
	get_viewport().set_input_as_handled()

func type(c: String) -> void:
	if c.length() == 1 and c.unicode_at(0) < 127 and (c.to_lower() != c.to_upper() or c.is_valid_int() or c in LETTERS) and name_text.length() < service.NAME_MAX:
		name_text += c.to_upper() if name_text == "" or name_text.ends_with(" ") else c
		Sound.play("key")

func step() -> void:
	time += 1
	opened += 1
	sure = maxi(0, sure - 1)
	note_t = maxi(0, note_t - 1)
	if not visible:
		return
	held = held + 1 if Input.is_action_pressed("right") or Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) else 0
	for i in dolls.size():
		if dolls[i].visible:
			var on: bool = screen in ["status"] or (screen == "heroes" and i == sel) or (screen == "create" and Hero.CALLINGS.keys()[i] == cls)
			dolls[i].show_pose(int(time / 9.0) % 8 if on else 0)
			dolls[i].modulate = Color(1.25, 1.22, 1.25) if on else Color(0.42, 0.42, 0.5)
	_mouse()
	queue_redraw()

func pointer() -> Vector2:
	return get_viewport().get_mouse_position() if test_pointer == Vector2.INF else test_pointer

## Everything you can click: [rect, what a click does, what being over it does]
func _places() -> Array:
	var l := []
	match screen:
		"title":
			for i in _titles().size():
				l.append([Rect2(200, _title_y(i) - 5, 240, 19), func(): press("ok"), func(): sel = i])
		"heroes":
			for i in mini(service.HEROES, service.heroes.size() + 1):
				l.append([_card(i), func(): press("ok"), func(): sel = i])
		"create":
			for i in 2:
				l.append([Rect2(92 + 236 * i, 62, 220, 190), func(): pass, func(): pass, i])
			l.append([Rect2(260, 312, 120, 20), func(): press("ok"), func(): pass])
		"status":
			for i in 4:
				l.append([Rect2(366, _row_y(i) - 2, 22, 22), func(): _spend(i, 1), func(): row = i])
			l.append([Rect2(196, 294, 192, 18), func(): press("ok"), func(): row = 4])
	return l

func _mouse() -> void:
	var now := pointer()
	var moved := now.distance_to(mouse) > 0.5
	mouse = now
	var down := Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	for q: Array in _places():
		if q[0].has_point(mouse):
			if moved:
				q[2].call()
			if down and not was_down:
				if q.size() > 3: # a calling
					cls = Hero.CALLINGS.keys()[q[3]]
					Sound.play("ui_move")
				else:
					q[2].call()
					q[1].call()
			elif down and screen == "status" and row < 4 and held > 24 and held % 5 == 0:
				_spend(row, _many())
			break
	was_down = down

# --- drawing -----------------------------------------------------------------------------

func _draw() -> void:
	match screen:
		"title": _draw_title()
		"heroes": _draw_heroes()
		"create": _draw_create()
		"status": _draw_status()
	if note_t > 0:
		Text.draw(self, 320, 344, note, Color(RED, minf(1.0, note_t / 30.0)), Text.SMALL, 1)

func _title_y(i: int) -> float:
	return 186.0 + i * 21

func _draw_title() -> void:
	var a := minf(1.0, opened / 50.0)
	for i in 5:
		Frames.band(self, Rect2(60, 60 + i * 6, 520, 96 - i * 12), Color(0.0, 0.0, 0.02, 0.15 * a))
	Text.draw(self, 320, 82, "LOST TOWER", Color(BONE, a), Text.HUGE, 1)
	Frames.line(self, 320, 140, a)
	var l := _titles()
	for i in 4:
		Frames.band(self, Rect2(150 + i * 8, 172 + i * 3, 340 - i * 16, 134 - i * 6), Color(0.0, 0.0, 0.02, 0.2 * a))
	for i in l.size():
		var y := _title_y(i)
		var on := i == sel
		if on:
			Frames.band(self, Rect2(190, y - 5, 260, 19), Color(0.45, 0.2, 0.09, 0.55 * a))
			var half := Text.width(l[i][0], Text.BOLD) * 0.5 + 16 + sin(time * 0.1)
			Frames.piece(self, Frames.POINTER, 320 - half - 6, y - 1, Color(1, 1, 1, a))
			Frames.piece(self, Frames.POINTER, 320 + half - 6, y - 1, Color(1, 1, 1, a))
		Text.draw(self, 320, y, l[i][0], Color(GOLD if on else BONE, a), Text.BOLD, 1)
	if l[sel][1] != "":
		Text.draw(self, 320, 304, l[sel][1], Color(DIM.lightened(0.2), a), Text.SMALL, 1)
	Frames.rich(self, 320, 336, "[W] [S] Choose    [E] Take", Color(DIM, a), 1)

func _dark(title: String) -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color(0.01, 0.0, 0.02, 0.72))
	Text.draw(self, 320, 18, title, BONE, Text.HEAD, 1)
	Frames.line(self, 320, 42)

func _card(i: int) -> Rect2:
	return Rect2(Vector2(14 + i * 124, 62), CARD)

func _draw_heroes() -> void:
	_dark("Characters")
	for i in service.HEROES:
		var r := _card(i)
		var on: bool = i == sel
		var there: bool = i < service.heroes.size()
		Frames.draw(self, "pane", r, Color.WHITE if on else (Color(0.55, 0.53, 0.58) if i <= service.heroes.size() else Color(0.28, 0.27, 0.3)))
		if on:
			Frames.draw(self, "pane_open", r.grow(2 + sin(time * 0.1)), GOLD)
		var x := r.get_center().x
		if not there:
			if i == service.heroes.size():
				Text.draw(self, x, r.position.y + 82, "+", GOLD if on else DIM, Text.BIG, 1)
				Text.draw(self, x, r.position.y + 122, "New character", GOLD if on else DIM, Text.SMALL, 1)
			continue
		var d: Dictionary = service.heroes[i] if i != service.who else service._pack()
		var h: Dictionary = d.hero
		for k in 5: # a cold light behind him
			draw_circle(r.position + Vector2(58, 92), 40.0 - k * 7.0, Color(0.42, 0.33, 0.5, 0.05 if on else 0.02))
		draw_rect(Rect2(r.position + Vector2(24, 122), Vector2(68, 1)), Color("3a2c22"))
		Text.draw(self, x, r.position.y + 132, h.name, GOLD if on else BONE, Text.BOLD, 1)
		Text.draw(self, x, r.position.y + 150, "%s, level %d" % [Hero.CALLINGS[h.cls].name, h.level], BONE if on else DIM, Text.SMALL, 1)
		Text.draw(self, x, r.position.y + 164, "Floor %d" % d.get("deepest", 1), DIM, Text.SMALL, 1)
		Text.draw(self, x, r.position.y + 178, "%d coins" % d.get("coins", 0), DIM, Text.SMALL, 1)
		if not d.get("grave", {}).is_empty():
			Text.draw(self, x, r.position.y + 192, "Grave on floor %d" % d.grave.floor, RED, Text.SMALL, 1)
	if sure > 0:
		Frames.rich(self, 320, 292, "Bury %s for ever, and everything in the bag?  [X] Yes" % service.heroes[sel].hero.name, RED, 1)
	else:
		Text.draw(self, 320, 292, "Everybody has his own level, coins and gear. The vault belongs to all of them.", DIM, Text.SMALL, 1)
	Frames.rich(self, 320, 322, "[A] [D] Choose    [E] %s    [Esc] Back" % ("Play    [X] Delete" if sel < service.heroes.size() else "New character"), DIM, 1)

func _draw_create() -> void:
	_dark("Who goes up?")
	for i in 2:
		var c: String = Hero.CALLINGS.keys()[i]
		var k: Dictionary = Hero.CALLINGS[c]
		var on := c == cls
		var r := Rect2(92 + 236 * i, 58, 220, 214)
		Frames.draw(self, "pane", r, Color.WHITE if on else Color(0.45, 0.44, 0.48))
		if on:
			Frames.draw(self, "pane_open", r.grow(2 + sin(time * 0.1)), GOLD)
		var x := r.get_center().x
		for q in 6:
			draw_circle(Vector2(x, 128), 58.0 - q * 8.0, Color(0.42, 0.33, 0.5, 0.05 if on else 0.015))
		draw_rect(Rect2(x - 50, 187, 100, 1), Color("3a2c22"))
		Text.draw(self, x, 193, k.name, GOLD if on else DIM, Text.BOLD, 1)
		for n in 3:
			Text.draw(self, x, 211 + n * 13, k.about[n], BONE if on else FAINT, Text.SMALL, 1)
		Text.draw(self, x, 254, "STR %d   AGI %d   VIT %d   ENE %d" % [k.str, k.agi, k.vit, k.ene], DIM if on else FAINT, Text.SMALL, 1)
	Text.draw(self, 250, 289, "Name", DIM, Text.SMALL, 2)
	Frames.draw(self, "small", Rect2(258, 280, 150, 25))
	Text.draw(self, 268, 287, name_text + ("_" if time / 24 % 2 else ""), BONE, Text.BOLD)
	var over := Rect2(260, 312, 120, 20).has_point(mouse)
	Frames.band(self, Rect2(240, 312, 160, 18), Color(0.45, 0.2, 0.09, 0.6 if over else 0.35))
	Text.draw(self, 320, 315, "Begin", GOLD, Text.BOLD, 1)
	if note_t == 0:
		Frames.rich(self, 320, 341, "[Left] [Right] Calling    Type a name    [Enter] Begin    [Esc] Back", DIM, 1)

func _row_y(i: int) -> float:
	return 88.0 + i * 51

func _draw_status() -> void:
	var h: Dictionary = service.hero
	var s: Dictionary = service.stats()
	var magic: bool = Rules.WEAPONS[service.weapon().id].get("magic", false)
	draw_rect(Rect2(0, 0, 640, 360), Color(0.02, 0.01, 0.03, 0.72))
	for r: Rect2 in [Rect2(8, 32, 176, 296), Rect2(190, 32, 204, 296), Rect2(400, 32, 232, 296)]:
		Frames.draw(self, "pane", r.grow(3))
		draw_rect(Rect2(r.position + Vector2(4, 2), Vector2(r.size.x - 8, 18)), Color("241006"))
		draw_rect(Rect2(r.position + Vector2(4, 20), Vector2(r.size.x - 8, 1)), Color("745234"))
	# who he is
	Text.draw(self, 96, 36, h.name, GOLD, Text.BOLD, 1)
	for i in 7:
		draw_circle(Vector2(96, 148), 70.0 - i * 9.0, Color(0.42, 0.33, 0.5, 0.05))
	draw_rect(Rect2(46, 208, 102, 1), Color("2a1f17"))
	Text.draw(self, 96, 218, "%s, level %d" % [Hero.CALLINGS[h.cls].name, h.level], BONE, Text.BOLD, 1)
	var need: int = Hero.need(h.level)
	var k: float = 1.0 if h.level >= Hero.TOP else float(h.exp) / need
	Frames.bar(self, 18, 236, 139, false, k, 0.0, GOLD.darkened(0.15))
	Text.draw(self, 96, 254, "The highest level" if h.level >= Hero.TOP else "Experience %d of %d" % [h.exp, need], DIM, Text.SMALL, 1)
	Text.draw(self, 96, 274, "Highest floor %d" % service.deepest, DIM, Text.SMALL, 1)
	Text.draw(self, 96, 288, "Armor %d   Critical %+d%%" % [s.armor, s.crit], DIM, Text.SMALL, 1)
	Text.draw(self, 96, 302, "Load %d%%" % roundi(s.load * 100.0), RED if s.load > Items.HEAVY else DIM, Text.SMALL, 1)
	# what he can do
	Text.draw(self, 292, 36, "Points to spend: %d" % h.points if h.points > 0 else "Strength and mind", GOLD if h.points > 0 else BONE, Text.BOLD, 1)
	var hit := roundf(Rules.damage_of(service.weapon()) * (1.0 + s.dmg / 100.0))
	var say := {
		"str": ["Damage %d" % hit if not magic else "Damage of blades %+d%%" % roundi(Hero.above(h, "str") * Hero.PER.dmg), "Can carry %d" % s.carry],
		"agi": ["Blows %d%% faster" % roundi(s.speed), "Stamina %d   Armor +%d" % [s.stamina, floori(Hero.above(h, "agi") * Hero.PER.armor)]],
		"vit": ["Health %d" % s.hp, ""],
		"ene": ["Mana %d" % s.mana, "Damage %d" % hit if magic else "Damage of skills %+d%%" % roundi(s.magic)],
	}
	for i in 4:
		var y := _row_y(i)
		var stat: String = Hero.STATS[i]
		var on := i == row
		if on:
			Frames.band(self, Rect2(194, y - 7, 196, 48), Color(0.45, 0.2, 0.09, 0.36))
		Text.draw(self, 202, y, Hero.STAT[stat].name, GOLD if on else BONE, Text.BOLD)
		Text.draw(self, 352, y, str(h[stat]), GOLD if on else BONE, Text.BOLD, 2)
		var can: bool = h.points > 0
		Frames.draw(self, "small", Rect2(366, y - 5, 22, 22), Color.WHITE if can else Color(0.4, 0.38, 0.42))
		Text.draw(self, 378, y, "+", GOLD if can else FAINT, Text.BOLD, 1)
		Text.draw(self, 206, y + 14, say[stat][0], DIM.lightened(0.15), Text.SMALL)
		Text.draw(self, 206, y + 26, say[stat][1], DIM.lightened(0.15), Text.SMALL)
	if row == 4:
		Frames.band(self, Rect2(194, 293, 196, 18), Color(0.45, 0.2, 0.09, 0.45))
	Text.draw(self, 292, 296, "Press again to forget" if sure > 0 else "Forget all points, %d coins" % service.reset_cost(), RED if sure > 0 else (GOLD if row == 4 else DIM), Text.SMALL, 1)
	Text.draw(self, 292, 313, Hero.STAT[Hero.STATS[row]].about if row < 4 else "You get every point back. Only in the Village", FAINT.lightened(0.2), Text.SMALL, 1)
	# skills
	Text.draw(self, 516, 36, "Skills", BONE, Text.BOLD, 1)
	for name: String in Hero.skills(h.cls):
		var q: Dictionary = Hero.SKILLS[name]
		var y: float = 62.0 + (q.key - 1) * 66
		var known: bool = h.level >= q.level
		Frames.draw(self, "small", Rect2(408, y, 32, 32), Color.WHITE if known else Color(0.45, 0.43, 0.48))
		skill(self, name, 412, y + 4, Color.WHITE if known else Color(0.3, 0.3, 0.34))
		if known:
			Text.draw(self, 437, y + 20, str(q.key), GOLD, Text.BOLD, 2)
		Text.draw(self, 448, y, q.name, GOLD if known else DIM, Text.BOLD)
		Text.draw(self, 626, y + 1, "%d mana" % q.mana if known else "Level %d" % q.level, BLUE if known else RED, Text.SMALL, 2)
		for i in _wrap_text(q.about, 178).size():
			Text.draw(self, 448, y + 15 + i * 12, _wrap_text(q.about, 178)[i], DIM.lightened(0.1) if known else FAINT, Text.SMALL)
	Frames.rich(self, 320, 341, "[W] [S] Choose    [E] One point    [D] Hold for more    [C] Close", DIM, 1) if note_t == 0 else null

static func skill(c: CanvasItem, name: String, x: float, y: float, tint := Color.WHITE) -> void:
	c.draw_texture_rect_region(SKILLS, Rect2(x, y, 24, 24), Rect2(["whirl", "wave", "iron", "burial", "pillar", "blink", "barrier", "frost"].find(name) * 24, 0, 24, 24), tint)

static func _wrap_text(text: String, w: float) -> Array:
	var l := [""]
	for word in text.split(" "):
		if Text.width(l[-1] + " " + word) > w and l[-1] != "":
			l.append(word)
		else:
			l[-1] = word if l[-1] == "" else l[-1] + " " + word
	return l
