extends Control
## Bars, menus and the gamble. It shows results that the service already decided.

const Text := preload("res://view/pixel_text.gd")
const Rules := preload("res://sim/rules.gd")
const Items := preload("res://sim/items.gd")
const ItemsUI := preload("res://view/items_ui.gd")
const SHOVEL := preload("res://assets/sprites/last_shovel.png")
const SYMBOLS := preload("res://assets/sprites/symbols.png")
const Hero := preload("res://sim/hero.gd")
const HeroUI := preload("res://view/hero_ui.gd")
const Frames := preload("res://view/frames.gd")
const Sound := preload("res://view/sound.gd")
const COINS_AT := Vector2(608, 22) # where coins fly to
const TORCH := preload("res://assets/sprites/torch.png")
const SZ := 40.0
const ORDER := ["skull", "coins", "flask", "jewel", "gear"]
const BONE := Color("d8cdaa")
const DIM := Color("8d8574")
const RED := Color("e0533c")
const GOLD := Color("e8c65a")

var world
var service
var mode := "" # "", menu, reels, wheel, items, hero
var shelf: ItemsUI
var hero_ui: HeroUI
var bare := false  # the main menu: nothing of the game is shown
var no_mana := 0   # flashes the mana bar
var skill_used := ["", 0]
var exp_shown := 0.0
var view_x := 0.0 # where the camera is
var swapped := 0 # shows the second weapon for a moment
var title := ""
var lines := []
var options := [] # {text, call, off}
var sel := 0
var icons := []
var result := {}
var then := Callable()
var clock := 0
var toasts := []
var prompt := ""
var banner := ""
var banner_sub := ""
var banner_t := 0
var banner_color := RED
var fade := 0.0
var opening := -1.0 # 0 to 1 during the opening shot: how visible the title is
var story := 0.0 # how visible the words at the top of the tower are
var boss = null
var opened := 0
var shaken := 0 # the chosen line shakes its head
var tired := 0 # flashes the stamina bar
var trail := 1.0      # your health a moment ago
var trail_wait := 0
var life_before := 1.0
var hurt := 0         # red edges after a hit
var coins_shown := -1 # the number rolls to the real one
var coins_change := 0
var coins_t := 0
var coins_pop := 0 # a coin just landed
var flask_empty := 0 # you reached for a flask that is not there
var prompt_before := ""
var prompt_t := 0
var wipe := 0.0 # the black that covers the change of a floor
var flasks_before := -1
var drank := 0
var boss_before := -1.0
var boss_trail := 1.0
var boss_hit := 0.0   # damage of your last blows on the boss
var boss_hit_t := 0
var cross := 1.0      # how visible the four slots are: they fade when you stand behind them
var edges: GradientTexture2D

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func toast(text: String, color := BONE) -> void:
	toasts.append([text, color, 260])
	if toasts.size() > 5:
		toasts.pop_front()

func big(text: String, sub := "", time := 170, color := RED) -> void:
	banner_color = color
	banner = text
	banner_sub = sub
	banner_t = time

func menu(p_title: String, p_lines: Array, p_options: Array, p_icons := [], p_sel := 0) -> void:
	var mode_before := mode
	mode = "menu"
	title = p_title
	lines = p_lines
	options = p_options
	icons = p_icons
	sel = clampi(p_sel, 0, options.size() - 1)
	opened = 0
	if mode_before == "":
		Sound.play("ui_open")

func reels(r: Dictionary, p_then: Callable) -> void:
	mode = "reels"
	result = r
	then = p_then
	clock = 0

func wheel(power: int, p_then: Callable) -> void:
	mode = "wheel"
	result = {"power": power}
	then = p_then
	clock = 0

const LAST_WORDS := ["The throne is empty.", "You look at it for a long time.", "", "Then you pick up his shovel. It is still warm.", "You have buried everybody else.", "Somebody has to dig."]
## The last door. A few words, one after the other, then the Village.
func ending(p_then: Callable) -> void:
	mode = "ending"
	then = p_then
	clock = 0
	Sound.play("king_bell")

func close() -> void:
	if mode == "items":
		shelf.close()
	if mode == "hero":
		hero_ui.close()
	mode = ""

func busy() -> bool:
	return mode != ""

func press(action: String) -> void:
	if mode == "items":
		shelf.press(action)
	elif mode == "hero":
		hero_ui.press(action)
	elif mode == "menu" and opened > 6:
		match action:
			"up", "down":
				sel = posmod(sel + (1 if action == "down" else -1), options.size())
				Sound.play("ui_move")
			"left", "right":
				if options[sel].has("change"):
					options[sel].change.call(1 if action == "right" else -1)
					Sound.play("ui_ok")
			"cancel":
				if options[-1].get("back", false):
					Sound.play("ui_back")
					close()
					options[-1].call.call()
			"ok":
				var o: Dictionary = options[sel]
				if o.get("off", false):
					Sound.play("ui_no")
					shaken = 14
				elif o.has("change"):
					o.change.call(1)
					Sound.play("ui_ok")
				else:
					Sound.play("ui_back" if o.get("back", false) else "ui_ok")
					close()
					o.call.call()
	elif mode == "ending" and action == "ok" and clock > 90 + LAST_WORDS.size() * 70:
		mode = ""
		then.call()
	elif mode in ["reels", "wheel"] and action == "ok" and clock > stop_time() + 25:
		Sound.play("ui_ok")
		close()
		then.call()

func stop_time() -> int:
	return 150 if mode == "reels" else 80

func step() -> void:
	clock += 1
	opened += 1
	shelf.step()
	hero_ui.step()
	no_mana = maxi(0, no_mana - 1)
	skill_used[1] = maxi(0, skill_used[1] - 1)
	shaken = maxi(0, shaken - 1)
	coins_pop = maxi(0, coins_pop - 1)
	flask_empty = maxi(0, flask_empty - 1)
	prompt_t = prompt_t + 1 if prompt == prompt_before else 0
	prompt_before = prompt
	if mode == "reels":
		_reel_sounds()
	elif mode == "wheel" and clock <= stop_time():
		if clock == stop_time():
			Sound.play("wheel_stop")
		elif clock % (4 + clock / 16) == 0:
			Sound.play("reel_tick")
	swapped = maxi(0, swapped - 1)
	tired = maxi(0, tired - 1)
	banner_t = maxi(0, banner_t - 1)
	_follow()
	if banner_t == 0 or mode != "": # they wait for the big words
		for t: Array in toasts:
			t[2] -= 1
	toasts = toasts.filter(func(t): return t[2] > 0)
	queue_redraw()

func _reel_sounds() -> void:
	for i in 3:
		if clock == 60 + i * 45:
			Sound.play("reel_skull" if result.symbols[i] == "skull" else "reel_stop", 0.0, 1.0 + i * 0.06)
	if clock < stop_time() and clock % (5 if clock < 100 else 7) == 0:
		Sound.play("reel_tick")
	elif clock == stop_time() + 6:
		Sound.play("reel_win" if result.win else "reel_lose")

## Numbers and bars that run behind the real ones.
func _follow() -> void:
	if world == null:
		return
	var p = world.player
	var life: float = clampf(p.hp / p.gear.hp, 0.0, 1.0)
	if life < life_before - 0.004:
		trail_wait = 34
		hurt = 24
	life_before = life
	trail_wait = maxi(0, trail_wait - 1)
	hurt = maxi(0, hurt - 1)
	trail = maxf(life, trail - (0.012 if trail_wait == 0 else 0.0))
	if coins_shown < 0:
		coins_shown = service.coins
	if service.coins != coins_shown:
		var step := maxi(1, absi(service.coins - coins_shown) / 9)
		if coins_t == 0:
			coins_change = 0
		var next := int(move_toward(coins_shown, service.coins, step))
		if coins_change * (next - coins_shown) < 0: # first it went down, now it goes up
			coins_change = 0
		coins_change += next - coins_shown
		coins_shown = next
		coins_t = 110
	coins_t = maxi(0, coins_t - 1)
	if p.flasks < flasks_before:
		drank = 24
	flasks_before = p.flasks
	drank = maxi(0, drank - 1)
	if boss != null:
		if boss_before > boss.hp:
			boss_hit = (boss_hit if boss_hit_t > 0 else 0.0) + boss_before - boss.hp
			boss_hit_t = 110
		elif boss_before < 0.0:
			boss_trail = 1.0
			boss_hit_t = 0
		boss_before = boss.hp
		if boss_hit_t < 76:
			boss_trail = maxf(boss.hp / boss.max_hp, boss_trail - 0.01)
	else:
		boss_before = -1.0
	boss_hit_t = maxi(0, boss_hit_t - 1)
	var x: float = p.x - view_x
	cross = move_toward(cross, 0.3 if x < 146.0 and mode == "" else 1.0, 0.06)

func _draw() -> void:
	if world == null:
		return
	if opening >= 0.0:
		Text.draw(self, 320, 118, "LOST TOWER", Color(BONE, opening), 5, 1)
		return
	if story > 0.0:
		_draw_story(["The tower rises far beyond the clouds.", "No one knows what lies above the 100th floor."])
		return
	if bare: # the main menu is hero_ui. Here are only the menus it opens
		if mode == "menu":
			_draw_menu()
		if wipe > 0.0:
			draw_rect(Rect2(0, 0, 640, 360), Color(0.01, 0.0, 0.01, wipe))
		return
	if mode in ["items", "hero"]:
		return
	var p = world.player
	var life: float = clampf(p.hp / p.gear.hp, 0.0, 1.0)
	_draw_edges(life)
	_draw_life(p, life)
	_draw_coins()
	_draw_slots(p)
	_draw_skills(p)
	if boss != null and boss.hp > 0.0:
		_draw_boss()
	if banner_t == 0:
		_draw_toasts()
	if prompt != "" and mode == "":
		var w := Frames.rich_width(prompt) + 26
		var y := (290.0 if boss != null else 318.0) + maxi(0, 5 - prompt_t) # it pops up
		Frames.draw(self, "small", Rect2(floorf(320 - w * 0.5), y, w, 25))
		Frames.rich(self, 320, y + 8, prompt, BONE, 1)
	match mode:
		"menu": _draw_menu()
		"reels": _draw_reels()
		"wheel": _draw_wheel()
		"ending": _draw_ending()
	if maxf(fade, wipe) > 0.0:
		draw_rect(Rect2(0, 0, 640, 360), Color(0.01, 0.0, 0.01, maxf(fade, wipe)))
	if banner_t > 0 and mode == "":
		_draw_banner()

## Red edges when you are hit, and slowly beating ones when you are almost dead.
func _draw_edges(life: float) -> void:
	if edges == null:
		var g := Gradient.new()
		g.offsets = [0.55, 1.0]
		g.colors = [Color(1, 1, 1, 0), Color.WHITE]
		edges = GradientTexture2D.new()
		edges.gradient = g
		edges.fill = GradientTexture2D.FILL_RADIAL
		edges.fill_from = Vector2(0.5, 0.5)
		edges.fill_to = Vector2(1.02, 0.98)
		edges.width = 160
		edges.height = 90
	var a := hurt / 24.0 * 0.4
	if life < 0.3 and life > 0.0:
		a = maxf(a, 0.24 + 0.14 * sin(clock * 0.1))
	if a > 0.0:
		draw_texture_rect(edges, Rect2(0, 0, 640, 360), false, Color(0.42, 0.02, 0.03, a))

func _draw_life(p, life: float) -> void:
	var red := Color("c4322b")
	if life < 0.3:
		red = red.lerp(Color("ff6a4a"), 0.3 + 0.3 * sin(clock * 0.2))
	Frames.bar(self, 58, 14, floorf(110 + p.gear.hp * 0.4), false, life, trail, red)
	Frames.bar(self, 58, 30, floorf(78 + p.gear.stamina * 0.4), true, p.stamina / p.gear.stamina, 0.0, Color("e0533c") if tired / 4 % 2 else (Color("7d8054") if p.tired else Color("6f9a4a")))
	Frames.bar(self, 58, 43, floorf(66 + minf(300.0, p.gear.mana) * 0.4), true, p.mana / maxf(1.0, p.gear.mana), 0.0, Color("e0533c") if no_mana / 4 % 2 else Color("4f7fc8"))
	Frames.piece(self, Frames.RING, 2, 2)
	if life > 0.0: # a flame that shrinks with your health
		var size := 0.42 + 0.58 * life
		draw_circle(Vector2(34, 38), 15.0, Color(0.85, 0.3, 0.08, 0.13 + 0.03 * sin(clock * 0.2)))
		draw_texture_rect_region(TORCH, Rect2(34 - 16 * size, 50 - 34 * size, 32 * size, 34 * size), Rect2((clock / 5 % 8) * 32, 0, 32, 34))
	var badge := Text.width(str(service.hero.level), Text.BOLD) + 12.0
	Frames.draw(self, "small", Rect2(34 - badge * 0.5, 55, badge, 17))
	Text.draw(self, 35, 58, str(service.hero.level), GOLD if service.hero.points > 0 else BONE, Text.BOLD, 1)
	if service.hero.points > 0 and mode == "":
		var glow := 0.75 + 0.25 * sin(clock * 0.08)
		Frames.rich(self, 60, 61, "[C] %d points" % service.hero.points, Color(GOLD, glow))
	var x := 66.0 if service.hero.points == 0 else 146.0
	if not service.grave.is_empty(): # what waits for you, and for how long
		var left: int = maxi(0, int(service.grave.until) - int(Time.get_unix_time_from_system()))
		x = _state(x, Frames.GRAVE, "Floor %d  %d min%s" % [service.grave.floor, ceili(left / 60.0), "  %d coins" % service.grave_coins() if service.grave_coins() > 0 else ""], RED if left < 600 else BONE)
	if service.stats().load > Items.HEAVY:
		_state(x, Frames.HEAVY, "Too heavy", RED)

func _state(x: float, i: int, text: String, color: Color) -> float:
	Frames.draw(self, "small", Rect2(x, 56, 24, 24))
	Frames.piece(self, i, x + 2, 58)
	Text.draw(self, x + 28, 63, text, color)
	return x + 38 + Text.width(text)

func _draw_coins() -> void:
	var text := str(coins_shown)
	var w := maxf(74, Text.width(text, Text.BOLD) + 46)
	Frames.draw(self, "small", Rect2(630 - w, 10, w, 26))
	Frames.piece(self, Frames.COINS, 635 - w, 12 - (2 if coins_pop > 5 else 0))
	Text.draw(self, 620, 17, text, BONE.lerp(GOLD, coins_pop / 10.0), Text.BOLD, 2)
	if coins_t > 0 and coins_change != 0:
		Text.draw(self, 624 - w, 18, "%+d" % coins_change, Color(GOLD if coins_change > 0 else RED, minf(1.0, coins_t / 30.0)), Text.SMALL, 2)
	var place := "Floor %d" % world.level.get("of", world.level.id)
	if world.level.id == 0:
		place = "Dark Forest" if world.player.x > world.level.forest_x else "Village"
	Text.draw(self, 628, 41, place, DIM, Text.SMALL, 2)

## Shield, weapon, second weapon and flask, like a cross.
func _draw_slots(p) -> void:
	var tint := Color(1, 1, 1, cross)
	var gear: Dictionary = service.gear
	var now: Dictionary = service.weapon()
	for q: Array in [["shield", 6, 290], ["weapon2", 46, 268], ["flask", 46, 313], ["weapon", 86, 290]]:
		var at := Vector2(q[1], q[2])
		var item: Dictionary = now if q[0] == "weapon" else gear.get(q[0], {})
		draw_rect(Rect2(at + Vector2(3, 3), Vector2(34, 38)), Color(0.045, 0.035, 0.06, 0.8 * cross))
		var glow := Color("a8261f") if q[0] == "flask" else (ItemsUI.color_of(item) if not item.is_empty() and Items.rarity(item) > 0 else Color("6b6270"))
		for i in 12:
			draw_rect(Rect2(at + Vector2(3, 40 - i * 2), Vector2(34, 2)), Color(glow, (0.2 - i * 0.0166) * cross))
		if q[0] == "flask":
			var k := drank / 24.0
			Frames.icon(self, "flask" if p.flasks > 0 else "empty", at.x + 3, at.y + 4 - 3.0 * sin(k * PI), tint)
			if flask_empty > 0:
				draw_rect(Rect2(at + Vector2(3, 3), Vector2(34, 38)), Color(RED, 0.5 * flask_empty / 30.0))
		elif not item.is_empty() or q[0] == "shield":
			var id: String = item.get("id", "coffin") # everybody has the lid of a coffin
			Frames.icon(self, id, at.x + 3, at.y + 4, tint if q[0] != "weapon2" else Color(0.62, 0.6, 0.66, cross))
		Frames.piece(self, Frames.SLOT_GOLD if q[0] == "weapon" else Frames.SLOT, at.x, at.y, tint)
		if q[0] == "weapon" and swapped > 60:
			draw_rect(Rect2(at + Vector2(3, 3), Vector2(34, 38)), Color(1, 0.9, 0.7, (swapped - 60) / 30.0 * 0.5))
	Text.draw(self, 81, 342, str(p.flasks), Color(BONE if p.flasks > 0 else RED, cross), Text.BOLD, 2)
	if boss == null or boss.hp <= 0.0: # the bar of a boss needs the place
		Text.draw(self, 92, 339, Items.title(now), Color(ItemsUI.color_of(now), cross))

## The four skills, bottom right, and the thin line of experience at the edge.
func _draw_skills(p) -> void:
	var h: Dictionary = service.hero
	var goal: float = 1.0 if h.level >= Hero.TOP else float(h.exp) / Hero.need(h.level)
	exp_shown = lerpf(exp_shown, goal, 0.12) if goal >= exp_shown else 0.0
	draw_rect(Rect2(0, 357, 640, 3), Color(0.03, 0.02, 0.05, 0.85))
	draw_rect(Rect2(0, 358, 640.0 * exp_shown, 1), Color("c4923d"))
	draw_rect(Rect2(maxf(0.0, 640.0 * exp_shown - 2.0), 357, 2, 3), Color("f4dc9a"))
	for name: String in Hero.skills(h.cls):
		var q: Dictionary = Hero.SKILLS[name]
		var at := Vector2(520 + (q.key - 1) * 29, 321)
		var known: bool = h.level >= q.level
		var can: bool = known and p.mana >= q.mana
		draw_rect(Rect2(at + Vector2(2, 2), Vector2(22, 22)), Color(0.045, 0.035, 0.06, 0.85))
		if known:
			HeroUI.skill(self, name, at.x + 1, at.y + 1, Color.WHITE if can else Color(0.34, 0.36, 0.5))
			var left: float = {"iron": p.iron / 600.0, "barrier": p.barrier / 900.0}.get(name, 0.0)
			if left > 0.0:
				draw_rect(Rect2(at + Vector2(2, 22), Vector2(22.0 * left, 2)), GOLD)
			if skill_used[0] == name and skill_used[1] > 0:
				draw_rect(Rect2(at + Vector2(2, 2), Vector2(22, 22)), Color(1, 0.95, 0.8, skill_used[1] / 24.0 * 0.6))
		else:
			Text.draw(self, at.x + 13, at.y + 8, str(q.level), DIM.darkened(0.3), Text.SMALL, 1)
		Frames.draw(self, "small", Rect2(at, Vector2(26, 26)), Color(1, 1, 1, 0.0))
		for e: Array in [[0, 0, 26, 1], [0, 25, 26, 1], [0, 0, 1, 26], [25, 0, 1, 26]]:
			draw_rect(Rect2(at + Vector2(e[0], e[1]), Vector2(e[2], e[3])), Color("6f625b") if known else Color("352c33"))
		if known:
			Text.draw(self, at.x + 14, at.y - 9, str(q.key), DIM if can else DIM.darkened(0.4), Text.SMALL, 1)

func _draw_boss() -> void:
	var w := 320.0 if boss.role == "boss" else 230.0
	var x := floorf(348 - w * 0.5)
	Frames.band(self, Rect2(x - 40, 311, w + 90, 43), Color(0.01, 0.0, 0.02, 0.6))
	Text.draw(self, x + 12, 317, boss.title(), BONE, Text.BOLD)
	if boss_hit_t > 0:
		Text.draw(self, x + w, 317, "%d" % roundf(boss_hit), Color(GOLD, minf(1.0, boss_hit_t / 30.0)), Text.BOLD, 2)
	Frames.bar(self, x, 333, w, false, boss.hp / boss.max_hp, boss_trail, Color("b3282a"))
	Frames.piece(self, Frames.SKULL, x - 24, 323)

func _draw_toasts() -> void:
	for i in toasts.size():
		var t: Array = toasts[i]
		var a := minf(1.0, t[2] / 40.0) * clampf((264 - t[2]) / 10.0, 0.0, 1.0)
		var x := 14.0 - 12.0 * clampf((t[2] - 248) / 12.0, 0.0, 1.0)
		var y := 84.0 + i * 17
		Frames.band(self, Rect2(8, y, Frames.rich_width(t[0]) * 1.25 + 40, 16), Color(0.02, 0.015, 0.03, 0.78 * a), true)
		draw_rect(Rect2(8, y, 1, 16), Color(t[1], 0.8 * a))
		Frames.rich(self, x, y + 4, t[0], Color(t[1], a))

func _draw_ending() -> void:
	draw_rect(Rect2(0, 0, 640, 360), Color(0.012, 0.008, 0.016, clampf(clock / 60.0, 0.0, 1.0)))
	var a := clampf((clock - 50) / 60.0, 0.0, 1.0)
	draw_texture(SHOVEL, Vector2(200, 8), Color(1, 1, 1, a))
	for i in LAST_WORDS.size():
		Text.draw(self, 320, 218 + i * 17, LAST_WORDS[i], Color(GOLD if i == LAST_WORDS.size() - 1 else BONE, clampf((clock - 80 - i * 70) / 50.0, 0.0, 1.0)), 1, 1)
	if clock > 90 + LAST_WORDS.size() * 70:
		Frames.rich(self, 320, 334, "[Enter] Put it over your shoulder", DIM, 1)

func _draw_banner() -> void:
	var a := minf(1.0, banner_t / 40.0)
	for i in 8: # soft above and below too
		Frames.band(self, Rect2(0, 116 + i * 4, 640, 108 - i * 8), Color(0.0, 0.0, 0.01, 0.17 * a))
	Text.draw(self, 320, 137, banner, Color(banner_color, a), 3, 1)
	Frames.line(self, 320, 171, a)
	Text.draw(self, 320, 188, banner_sub, Color(BONE, a), 1, 1)

## A few quiet words between two old lines.
func _draw_story(words: Array) -> void:
	var h := 22.0 + words.size() * 16
	var y := 336.0 - h
	for i in 6:
		Frames.band(self, Rect2(60, y - 9 + i * 3, 520, h + 18 - i * 6), Color(0.0, 0.0, 0.01, 0.2 * story))
	for at: float in [y, y + h]:
		draw_rect(Rect2(178, at, 284, 1), Color(0.44, 0.36, 0.27, story))
		for x: float in [172.0, 456.0]:
			Frames.piece(self, Frames.POINTER, x, at - 6, Color(1, 1, 1, story))
	Frames.line(self, 320, y - 4, story)
	for i in words.size():
		Text.draw(self, 320, y + 14 + i * 16, words[i], Color(BONE, story), 1, 1)

func _panel(w: float, h: float, name := "") -> Vector2:
	var at := Vector2(floorf(320 - w / 2), floorf(174 - h / 2) + maxi(0, 6 - opened))
	draw_rect(Rect2(0, 0, 640, 360), Color(0.01, 0.0, 0.02, 0.62))
	Frames.draw(self, "panel", Rect2(at, Vector2(w, h)))
	if name != "":
		Text.draw(self, 320, at.y + 16, name, BONE, 2, 1)
		Frames.line(self, 320, at.y + 38)
	return at

func _draw_menu() -> void:
	var first := clampi(sel - 6, 0, maxi(0, options.size() - 9))
	var shown := mini(9, options.size())
	var w := maxf(260, Text.width(title, 2) + 90)
	for l: String in lines:
		w = maxf(w, Frames.rich_width(l) + 60)
	for o: Dictionary in options:
		w = maxf(w, Text.width(o.text) + 90)
	w = floorf(w * 0.5) * 2.0
	var row := 15.0 if lines.size() > 8 else 14.0
	var h := 54 + lines.size() * row + (44 if icons.size() else 0) + shown * 17 + 24
	var at := _panel(w, h, title)
	var y := at.y + 54
	if icons.size():
		for i in icons.size():
			var x := 320 - icons.size() * 24 + i * 48 + 4
			Frames.draw(self, "small", Rect2(x - 2, y - 3, 44, 44))
			_symbol(icons[i], x, y - 1)
		y += 44
	for l: String in lines:
		Frames.rich(self, 320, y, l, DIM.lightened(0.12), 1)
		y += row
	y += 6
	for i in range(first, first + shown):
		var o: Dictionary = options[i]
		var c: Color = DIM.darkened(0.4) if o.get("off", false) else (GOLD if i == sel else BONE)
		if i == sel:
			Frames.band(self, Rect2(at.x + 14, y - 4, w - 28, 17), Color(0.45, 0.2, 0.09, 0.55))
			var half := (w * 0.5 - 30.0 if o.has("value") else Text.width(o.text) * 0.5 + 16) + sin(clock * 0.1)
			Frames.piece(self, Frames.POINTER, 320 - half - 6, y - 1)
			Frames.piece(self, Frames.POINTER, 320 + half - 6, y - 1)
		var push := roundf(sin(shaken * 1.4) * shaken * 0.3) if i == sel else 0.0
		if o.has("value"): # a row of small blocks, left and right change it
			Text.draw(self, at.x + 44, y, o.text, c)
			var n: int = o.value.call()
			for k in 10:
				draw_rect(Rect2(at.x + w - 146 + k * 10, y + 2, 8, 7), (GOLD if i == sel else Color("a5794e")) if k < n else Color("2a2026"))
		else:
			Text.draw(self, 320 + push, y, o.text, c, 1, 1)
		y += 17
	if first > 0:
		Text.draw(self, at.x + w - 24, at.y + 54 + lines.size() * row, "...", DIM)
	if first + shown < options.size():
		Text.draw(self, at.x + w - 24, y - 17, "...", DIM)
	_hints("[W] [S] Choose    " + ("[A] [D] Change" if options[sel].has("value") else "[E] Take") + ("    [Esc] Back" if options[-1].get("back", false) else ""), at.y + h)

func _hints(text: String, y: float) -> void:
	Frames.rich(self, 320, minf(342, y + 9), text, DIM, 1)

func _symbol(s: String, x: float, y: float, off := 0.0, size := SZ) -> void:
	# clipped to its window, so reels can scroll
	var top := maxf(0.0, -off)
	var bottom := minf(size, size - off)
	if bottom > top:
		draw_texture_rect_region(SYMBOLS, Rect2(x, y + off + top, size, bottom - top), Rect2(ORDER.find(s) * SZ, top, SZ, bottom - top))

func _draw_reels() -> void:
	var done := clock > stop_time()
	var skulls := 0
	for i in 3:
		skulls += 1 if clock >= 60 + i * 45 and result.symbols[i] == "skull" else 0
	var at := _panel(300, 190, "The Reliquary")
	if skulls >= 2 and not result.win:
		at.x += roundf(sin(clock * 1.9)) * (2.0 if clock < stop_time() + 20 else 0.0)
	Frames.piece(self, Frames.SKULL, 304, at.y - 20)
	for i in 3:
		var x := at.x + 57 + i * 66
		var y := at.y + 60
		var stop := 60 + i * 45
		var stopped := clock >= stop
		var skull: bool = stopped and result.symbols[i] == "skull"
		draw_rect(Rect2(x, y, 54, 54), Color("3f0f12") if skull else Color("16110f"))
		if stopped:
			_symbol(result.symbols[i], x + 7, y + 7 + maxi(0, 4 - (clock - stop)))
		else:
			var roll := clock * (9 if clock < stop - 20 else 5) + i * 13
			var off := float(roll % 54) - 7.0
			for k in 2: # the strip runs through the window
				_reel_symbol(ORDER[(roll / 54 + k) % 5], x + 7, y, off - k * 54.0 + 7.0)
		for k in 14: # round, like a drum
			var a := 0.9 * pow(1.0 - k / 14.0, 1.6)
			draw_rect(Rect2(x, y + k, 54, 1), Color(0.02, 0.01, 0.02, a))
			draw_rect(Rect2(x, y + 53 - k, 54, 1), Color(0.02, 0.01, 0.02, a))
		if stopped and clock < stop + 10:
			draw_rect(Rect2(x, y, 54, 54), Color(1.0, 0.35, 0.25, 0.5 - (clock - stop) * 0.05) if skull else Color(1.0, 0.9, 0.7, 0.4 - (clock - stop) * 0.04))
		Frames.draw(self, "pane_open", Rect2(x - 4, y - 4, 62, 62))
	Frames.piece(self, Frames.POINTER, at.x + 34, at.y + 81)
	Frames.piece(self, Frames.POINTER, at.x + 254, at.y + 81)
	if done:
		Text.draw(self, 320, at.y + 134, "The lock gives way" if result.win else "It wakes up", GOLD if result.win else RED, Text.BOLD, 1)
		Frames.rich(self, 320, at.y + 157, "[E]", DIM, 1)
	else:
		Text.draw(self, 320, at.y + 136, "This chest is safe" if result.safe else "Two skulls wake the Elite", DIM, 1, 1)

func _reel_symbol(s: String, x: float, y: float, off: float) -> void:
	var top := maxf(0.0, -off)
	var bottom := minf(SZ, 54.0 - off)
	if bottom > top:
		draw_texture_rect_region(SYMBOLS, Rect2(x, y + off + top, SZ, bottom - top), Rect2(ORDER.find(s) * SZ, top, SZ, bottom - top))

func _draw_wheel() -> void:
	var at := _panel(280, 168, "How strong is it?")
	var done := clock > stop_time()
	var n: int = result.power if done else [2, 3, 4][(clock / (4 + clock / 16)) % 3]
	for i in 3:
		var x := at.x + 46 + i * 66
		var on := n == i + 2
		draw_rect(Rect2(x, at.y + 60, 56, 50), Color("4a1a10") if on else Color("120e13"))
		Frames.draw(self, "pane_open", Rect2(x - 4, at.y + 56, 64, 58), Color.WHITE if on else Color(0.5, 0.48, 0.52))
		Text.draw(self, x + 29, at.y + 71, "%dx" % (i + 2), (GOLD if done else BONE) if on else DIM.darkened(0.45), 3, 1)
	if done:
		Text.draw(self, 320, at.y + 122, "It grows to %dx" % n, GOLD, 1, 1)
		Frames.rich(self, 320, at.y + 140, "[E]", DIM, 1)
