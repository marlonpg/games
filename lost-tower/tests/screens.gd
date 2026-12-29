extends SceneTree
## Plays part of the game in a real window and saves pictures in shots/.
## godot --path . -s tests/screens.gd -- village|items|jewels|menus|loot|floor|elite|death|light|tower|walk|tour|foes|boss|moves

const Bot := preload("res://tests/bot.gd")
const Items := preload("res://sim/items.gd")
var main
var bot := Bot.new()

func _init() -> void:
	run()

func check(ok: bool, what: String) -> void:
	print(("  ok    " if ok else "  FAIL  ") + what)

func ticks(n: int) -> void:
	for i in n:
		await physics_frame

## Waits for something, but never longer than n ticks.
func until(what: Callable, n: int) -> void:
	while n > 0 and not what.call():
		n -= 1
		await ticks(1)

## A place on a floor as it was drawn first, before the wings were built into it.
func old(x: float) -> float:
	for w: Dictionary in main.world.level.get("wings", []):
		if x >= w.x:
			x += w.w
	return x

func shot(name: String) -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("res://shots/%s.png" % name)

func tap(action: String, wait := 10) -> void:
	Input.action_press(action)
	await ticks(2)
	Input.action_release(action)
	await ticks(wait)

func to(x: float) -> void:
	main.world.player.x = x
	main.world.player.vx = 0.0
	await ticks(50)

## The simulation counts ticks, so running more of them per second changes nothing in it.
func fast(on: bool) -> void:
	Engine.physics_ticks_per_second = 480 if on else 60
	Engine.max_fps = 480 if on else 0
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED if on else DisplayServer.VSYNC_ENABLED)

func _cook_gear(s) -> void:
	s.hero.merge(load("res://sim/hero.gd").grown("knight", 117), true)
	s.gear.merge({"weapon": Items.make("weapon", "cleaver", 9), "armor": Items.make("armor", "apron", 9), "helm": Items.make("helm", "cinder", 9), "shield": Items.make("shield", "pot", 9), "cloak": Items.make("cloak", "soot", 9), "boots": Items.make("boots", "nailed", 9), "gloves": Items.make("gloves", "hide", 9)}, true)

func _war_gear(s) -> void:
	s.hero.merge(load("res://sim/hero.gd").grown("knight", 157), true)
	s.gear.merge({"weapon": Items.make("weapon", "saber", 9), "armor": Items.make("armor", "brigand", 9), "helm": Items.make("helm", "sallet", 9), "shield": Items.make("shield", "pot", 9), "cloak": Items.make("cloak", "banner", 9), "boots": Items.make("boots", "march", 9), "gloves": Items.make("gloves", "mailed", 9), "ring": Items.make("ring", "signet")}, true)
	s.gear.armor.mods = {"hp": 50}; s.gear.ring.mods = {"dmg": 34, "hp": 36}; s.gear.boots.mods = {"stamina": 36}; s.gear.cloak.mods = {"hp": 26, "regen": 12}

func _glass_gear(s) -> void:
	_war_gear(s)
	s.hero.merge(load("res://sim/hero.gd").grown("knight", 197), true)
	s.gear.merge({"weapon": Items.make("weapon", "rapier", 9), "armor": Items.make("armor", "mirror", 9), "helm": Items.make("helm", "mask", 9), "shield": Items.make("shield", "glass", 9), "cloak": Items.make("cloak", "silk", 9), "boots": Items.make("boots", "silver", 9), "gloves": Items.make("gloves", "silver", 9), "ring": Items.make("ring", "glass")}, true)
	s.gear.armor.mods = {"hp": 70}; s.gear.ring.mods = {"dmg": 48, "hp": 50}; s.gear.boots.mods = {"stamina": 46}; s.gear.cloak.mods = {"hp": 36, "regen": 14}

func _garden_gear(s) -> void:
	_glass_gear(s)
	s.hero.merge(load("res://sim/hero.gd").grown("knight", 237), true)
	s.gear.merge({"weapon": Items.make("weapon", "scythe", 9), "armor": Items.make("armor", "bark", 9), "helm": Items.make("helm", "beak", 9), "shield": Items.make("shield", "hedge", 9), "cloak": Items.make("cloak", "moth", 9), "boots": Items.make("boots", "root", 9), "gloves": Items.make("gloves", "root", 9), "ring": Items.make("ring", "seed")}, true)
	s.gear.armor.mods = {"hp": 90}; s.gear.ring.mods = {"dmg": 60, "hp": 60}; s.gear.boots.mods = {"stamina": 50}; s.gear.cloak.mods = {"hp": 44, "regen": 16}

func _forge_gear(s) -> void:
	_garden_gear(s)
	s.hero.merge(load("res://sim/hero.gd").grown("knight", 277), true)
	s.gear.merge({"weapon": Items.make("weapon", "maul", 9), "armor": Items.make("armor", "plate", 9), "helm": Items.make("helm", "weld", 9), "shield": Items.make("shield", "door", 9), "cloak": Items.make("cloak", "scorch", 9), "boots": Items.make("boots", "soles", 9), "gloves": Items.make("gloves", "mitts", 9), "ring": Items.make("ring", "slag")}, true)
	s.gear.armor.mods = {"hp": 98}; s.gear.ring.mods = {"dmg": 72, "hp": 74}; s.gear.boots.mods = {"stamina": 72}; s.gear.cloak.mods = {"hp": 62, "regen": 18}

func _library_gear(s) -> void:
	_forge_gear(s)
	s.hero.merge(load("res://sim/hero.gd").grown("knight", 317), true)
	s.gear.merge({"weapon": Items.make("weapon", "quill", 9), "armor": Items.make("armor", "vellum", 9), "helm": Items.make("helm", "fold", 9), "shield": Items.make("shield", "book", 9), "cloak": Items.make("cloak", "pages", 9), "boots": Items.make("boots", "felt", 9), "gloves": Items.make("gloves", "ink", 9), "ring": Items.make("ring", "seal")}, true)
	s.gear.armor.mods = {"hp": 110}; s.gear.ring.mods = {"dmg": 84, "hp": 86}; s.gear.boots.mods = {"stamina": 80}; s.gear.cloak.mods = {"hp": 72, "regen": 20}

func _holy_gear(s) -> void:
	_library_gear(s)
	s.hero.merge(load("res://sim/hero.gd").grown("knight", 357), true)
	s.gear.merge({"weapon": Items.make("weapon", "nail", 9), "armor": Items.make("armor", "reliquary", 9), "helm": Items.make("helm", "cone", 9), "shield": Items.make("shield", "rose", 9), "cloak": Items.make("cloak", "altar", 9), "boots": Items.make("boots", "pilgrim", 9), "gloves": Items.make("gloves", "pierced", 9)}, true)
	s.gear.armor.mods = {"hp": 125}; s.gear.boots.mods = {"stamina": 90}; s.gear.cloak.mods = {"hp": 82, "regen": 22}

func _dead_gear(s) -> void:
	_holy_gear(s)
	s.hero.merge(load("res://sim/hero.gd").grown("knight", 397), true)
	s.gear.merge({"weapon": Items.make("weapon", "regent", 9), "armor": Items.make("armor", "barrow", 9), "helm": Items.make("helm", "digger", 9), "shield": Items.make("shield", "headstone", 9), "cloak": Items.make("cloak", "pall", 9), "boots": Items.make("boots", "clay", 9), "gloves": Items.make("gloves", "bonehand", 9), "ring": Items.make("ring", "royal", 0)}, true)
	s.gear.armor.mods = {"hp": 140}; s.gear.boots.mods = {"stamina": 100}

## The special moves of the people of the cathedral.
func _holy_rest(gw, gp, put: Callable) -> void:
	var v = await put.call("votary", 150.0, "normal"); var t = gw.spawn("templar", v.x - 60.0, 304.0, "idle", "normal", 3); t.facing = -1; t.cooldown = 900; v.set_state("sing"); await ticks(60); await shot("112_sings"); t.take_hit(gw, 100.0, 1); await ticks(5); await shot("112_warded"); await ticks(40)
	v = await put.call("votary", 130.0, "normal"); v.set_state("voice"); await ticks(40); await shot("112_voice"); await ticks(20); await shot("112_notes"); await ticks(60)
	v = await put.call("votary", 60.0, "normal"); v.start(gw, "scream"); await ticks(30); await shot("112_scream_up"); await ticks(9); await shot("112_scream"); await ticks(60)
	t = await put.call("templar", 60.0, "normal"); t.set_state("oath"); await ticks(50); await shot("113_oath"); t.take_hit(gw, 100.0, 1); await ticks(12); await shot("113_struck"); await ticks(10); await shot("113_answers"); await ticks(60)
	var b = await put.call("bishop", 130.0, "normal"); b.set_state("lances"); await ticks(36); await shot("114_casts"); await ticks(16); await shot("114_lance"); await ticks(60); b.hp = b.max_hp * 0.4; b.set_state("drinks"); await ticks(40); await shot("114_drinks"); b.take_hit(gw, 20.0, 1); await ticks(8); await shot("114_cup_falls"); await ticks(50)
	var a = await put.call("seraph", 40.0, "normal"); a.y = 200.0; a.set_state("beam"); await ticks(24); await shot("115_aims"); await ticks(26); await shot("115_stays"); await ticks(12); await shot("115_burns"); await ticks(50)
	var p = await put.call("penitent", 60.0, "normal"); p.take_hit(gw, p.max_hp * 0.7, 1); await ticks(30); p.cooldown = 900; await shot("116_mad")
	gw.cathedral.verse(gp.x - 40.0, 110.0, 304.0, 1.0); await ticks(40); await shot("117_verse"); await ticks(24); await shot("117_verse_burns")

## The special moves of the people of the library.
func _book_rest(gw, gp, put: Callable) -> void:
	var c = await put.call("scribe", 120.0, "normal"); c.set_state("write"); await ticks(34); await shot("92_writes"); await ticks(26); await shot("92_burns"); await ticks(14); await shot("92_blaze"); await ticks(50)
	var o = await put.call("folio", 110.0, "normal"); o.y = 240.0; o.set_state("spit"); await ticks(26); await shot("93_opens"); await ticks(14); await shot("93_pages"); await ticks(40)
	var l = await put.call("lector", 130.0, "normal"); l.set_state("reads"); await ticks(40); await shot("94_reads"); l.set_state("word"); await ticks(30); await shot("94_word_up"); await ticks(24); await shot("94_words"); await ticks(60)
	l.set_state("name"); await ticks(50); await shot("94_seal_follows"); await ticks(30); await shot("94_seal_stops"); await ticks(26); await shot("94_seal_falls"); await ticks(60)
	var b = await put.call("binder", 140.0, "normal"); b.set_state("needle"); await ticks(34); await shot("95_aims"); await ticks(9); await shot("95_needle"); await ticks(12); await shot("95_thread"); await ticks(20); await shot("95_pulls"); await ticks(90)
	var n = await put.call("snuffer", 90.0, "normal"); gw.library.lamps[0].merge({"x": n.x - 30.0, "y": 304.0, "lit": 900}, true); n.set_state("snuff"); await ticks(26); await shot("96_snuffs"); await ticks(14); await shot("96_dark"); await ticks(20)
	n.set_state("fade"); await ticks(14); await shot("96_fades"); await ticks(20); await shot("96_gone"); await until(func(): return n.state == "windup", 80); await ticks(8); await shot("96_behind")
	var i = await put.call("inkling", 60.0, "normal"); i.die(gw, 1, false); await ticks(12); await shot("97_melts"); await ticks(30); await shot("97_puddle")

## The special moves of the people of the forge.
func _forge_rest(gw, gp, put: Callable) -> void:
	var t = await put.call("thrall", 170.0, "normal"); t.set_state("throw"); await ticks(26); await shot("72_whirls"); await ticks(24); await shot("72_flies"); await ticks(30); await shot("72_drags")
	var b = await put.call("bellows", 120.0, "normal"); b.set_state("breathe"); await ticks(40); await shot("73_in"); await ticks(36); await shot("73_out")
	var a = await put.call("ashwing", 60.0, "normal"); a.y = 220.0; await ticks(20); await shot("74_ashwing"); a.set_state("shed"); await ticks(20); await shot("74_sheds")
	var h = await put.call("hollow", 90.0, "normal"); h.set_state("stand"); await ticks(30); await shot("75_stands"); h.set_state("wake"); await ticks(24); await shot("75_wakes"); h.set_state("chase"); h.cooldown = 900; await ticks(20); h.die(gw, 1, false); await ticks(40); await shot("75_dead")

func run() -> void:
	DirAccess.make_dir_recursive_absolute("res://shots")
	# somebody may be working on this computer: their mouse must not touch the test, and the test must not take their focus
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_MOUSE_PASSTHROUGH, true)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_NO_FOCUS, true)
	await process_frame
	load("res://view/settings.gd").path = "" # not the settings of the person who works here
	main = load("res://view/main.tscn").instantiate()
	main.service.path = ""
	main.service.rng.seed = 5
	main.skip_menu = OS.get_cmdline_user_args()[0] != "title"
	root.add_child(main)
	main.hero_ui.test_pointer = Vector2(-99, -99)
	main.shelf.test_pointer = Vector2(-99, -99)
	var part := OS.get_cmdline_user_args()[0]
	if part == "tower":
		main.arrival = main.ARRIVAL
	await ticks(30)
	var s = main.service
	var n0 := 0
	s.coins = 300
	s.gear.weapon = Items.make("weapon", "axe"); s.gear.weapon2 = Items.make("weapon", "sword", 1)
	Items.put(s.items, s.BAG, Items.jewel()); main._hold()
	match part:
		"title": # main menu, characters, status and levels
			var h = main.hero_ui
			await ticks(40); check(main.ui.mode == "hero" and h.screen == "title", "the game starts with the main menu"); await shot("300_title")
			await tap("down"); await tap("ok"); await shot("301_settings"); check(main.ui.mode == "menu" and not h.visible, "the settings open from there, without the main menu behind them"); await tap("cancel"); check(h.screen == "title" and main.ui.mode == "hero", "and Esc leads back")
			main.hero_ui.help.emit(); await ticks(12); await shot("301_help"); check(main.ui.mode == "menu" and not h.visible, "the help stands alone, without the main menu behind it"); await tap("cancel"); check(h.visible and main.ui.mode == "hero", "and Esc leads back to it")
			h.sel = 0; await tap("ok"); await shot("302_create"); check(h.screen == "create", "New game asks who goes up")
			h.name_text = ""
			for c in "alma": h.type(c)
			h.press("right"); await ticks(4); await shot("303_mage"); h.press("ok"); await ticks(3)
			check(s.hero.name == "Alma" and s.hero.cls == "mage" and main.ui.mode == "" and main.arrival > 5.0, "a mage called Alma was made, and the camera comes down"); await ticks(120); await shot("304_down")
			main.arrival = 0.0; await ticks(80); await shot("305_mage_village"); check(main.hero.look.weapon == "branch" and main.hero.look.armor == "robe", "she wears her robe and carries the branch")
			s.coins = 700; s.hero.points = 40; s.hero.level = 9; s.hero.ene = 60
			await tap("sort"); check(h.screen == "status", "C opens the status"); await shot("306_status")
			var hp: float = s.stats().hp; await tap("down"); await tap("down"); await tap("ok"); await tap("ok"); check(s.hero.vit == 17 and s.hero.points == 38, "E spends a point"); await tap("right", 3)
			Input.action_press("right"); await ticks(90); Input.action_release("right"); await ticks(3); check(s.hero.points < 30 and main.world.player.gear.hp > hp, "holding D spends faster (%d left)" % s.hero.points); await shot("307_spent"); await tap("cancel"); check(main.ui.mode == "", "Esc closes it")
			main._pause(); await ticks(10); await shot("308_pause"); main._help(); await ticks(12); await shot("308_pause_help"); main.ui.close(); main._to_menu(); await ticks(40); await shot("309_title_again"); check(h.screen == "title" and s.heroes.size() == 1, "back to the main menu")
			await tap("down"); await tap("ok"); s.create("knight", "Bram"); s.gear.merge({"weapon": Items.make("weapon", "cleaver", 9), "armor": Items.make("armor", "mirror"), "helm": Items.make("helm", "sallet"), "shield": Items.make("shield", "pavise"), "cloak": Items.make("cloak", "banner"), "boots": Items.make("boots", "march")}); s.hero.level = 170; h.open("heroes"); await ticks(20); await shot("310_heroes")
			h.press("left"); h.press("drop"); await ticks(3); await shot("311_delete"); check(s.heroes.size() == 2, "deleting asks first"); h.press("drop"); await ticks(3); check(s.heroes.size() == 1 and s.hero.name == "Bram", "then he is gone")
			h.sel = 0; h.press("ok"); await ticks(5); main.arrival = 0.0; s.hero.points = 0; await ticks(60); await tap("sort"); await shot("312_knight"); await tap("cancel"); await shot("313_hud")
			await tap("bag"); Items.put(s.items, s.BAG, Items.make("weapon", "marrow")); s.hero.str = 20; Items.put(s.items, s.BAG, Items.make("armor", "cinder")); main.shelf._go({"area": "bag", "cell": Vector2i(1, 0)}); await ticks(3); await shot("314_needs"); n0 = s.items.size(); await tap("ok"); await shot("315_refused"); check(s.items.size() == n0, "too weak: %s" % main.shelf.note)
		"magic": # skills and staffs
			main.go(1); await ticks(20)
			for q: Array in [["mage", ["bolt", "orb", 1, 2, 3, 4]], ["knight", [1, 2, 3, 4]]]:
				s.hero = load("res://sim/hero.gd").grown(q[0], 90); s.gear = Items.start_gear(q[0]); s.gear.weapon = Items.make("weapon", "crosier" if q[0] == "mage" else "sword", 5); main._hold(); main.world.command("rest")
				for what in q[1]:
					var w = main.world; w.enemies.clear(); w.spells.clear(); w.player.mana = 400.0; w.player.hp = w.player.gear.hp; w.player.x = 300.0; w.player.facing = 1; w.player.set_state("move")
					for x in [370.0, 410.0]: w.spawn("villager", x, 304.0, "chase"); w.enemies[-1].hp = 400.0; w.enemies[-1].max_hp = 400.0
					var key: String = {"bolt": "attack", "orb": "heavy"}.get(str(what), "skill%s" % what)
					Input.action_press(key); await ticks(3); Input.action_release(key)
					for i in 4: await ticks(10 if i else 7); await shot("32%d_%s_%s_%d" % [0 if q[0] == "mage" else 1, q[0], what, i])
					await ticks(40)
			s.hero.level = 11; s.hero.exp = load("res://sim/hero.gd").need(11) - 1; main.world.enemies.clear(); main.world.player.facing = 1; main.world.player.set_state("move"); main.world.spawn("spider", main.world.player.x + 30.0, 304.0, "chase"); main.world.enemies[-1].hp = 1.0; await ticks(30); await tap("attack", 24); await shot("322_level"); check(s.hero.level > 11, "a kill gives experience and a level")
		"village":
			await shot("01_village")
			await tap("switch"); check(main.world.player.weapon.id == "sword" and main.hero.look.weapon == "sword", "Q takes the second weapon, and he shows it")
			await tap("switch"); check(main.world.player.weapon.id == "axe" and main.hero.look.weapon == "axe", "and back")
			await to(main.world.level.door_x); await tap("use", 60); await shot("05_floor")
			check(main.world.level.id == 1, "the tower door leads to floor 1")
		"items": # every screen where you handle items
			for q: Array in [["helm", "knight", "great"], ["armor", "leather", "chest"], ["weapon", "greatsword", "great"], ["ring", "blood", "great"], ["shield", "kite", "elite"], ["boots", "tower", "elite"], ["cloak", "shadow", "great"]]:
				Items.put(s.items, s.BAG, Items.roll(s.rng, 7, q[2], q[0], q[1]))
			Items.put(s.items, s.BAG, Items.unique("fang"))
			for q: Array in [["armor", "tower"], ["shield", "tower"], ["weapon", "spear"], ["gloves", "tower"], ["ring", "bone"], ["helm", "cap"], ["armor", "iron"], ["cloak", "moss"]]:
				Items.put(s.vault, s.VAULT, Items.roll(s.rng, 9, "great", q[0], q[1]))
			s.deepest = 8; s._stock(); main.ui.toasts.clear()
			s.hero = load("res://sim/hero.gd").grown("knight", 200) # strong enough for all of it
			var shelf = main.shelf
			await tap("bag"); check(main.ui.mode == "items", "Tab opens the inventory"); await shot("02_bag")
			shelf.area = "bag"; shelf.cell = Vector2i(int(s.items[3].x), int(s.items[3].y)); await ticks(3); await shot("02_bag_compare")
			var was: String = s.weapon().id
			await tap("ok"); check(s.weapon().id == "greatsword" and main.hero.look.weapon == "greatsword", "E wears it (%s to %s), and the hero shows it" % [was, s.weapon().id])
			for kind in ["helm", "boots", "cloak", "shield"]:
				for i in s.items.size():
					if s.items[i].type == kind: s.equip({"at": "bag", "i": i}); break
			main._hold(); shelf._refresh(); await ticks(3); await shot("02_bag_worn")
			check(main.hero.look.helm == "knight" and main.hero.look.boots == "tower" and main.hero.look.shield == "kite", "every piece shows on him")
			shelf.held = {"at": "gear", "i": "helm"}; shelf.release(shelf._grid_at("bag") + Vector2(9, 5) * 20.0); check(not s.gear.has("helm") and int(s.items[-1].x) == 8, "drag a helm to the bag")
			shelf.held = {"at": "bag", "i": s.items.size() - 1}; shelf.release(shelf.SLOT_AT.helm.get_center()); check(s.gear.has("helm"), "drag it back on the head")
			shelf._go({"area": "gear", "slot": "helm"}); await tap("cancel"); check(main.ui.mode == "", "Esc closes it"); await shot("02_geared")
			await to(main.world.level.vault_x); await tap("use"); await shot("03_vault")
			var n: int = s.vault.size(); await tap("ok"); check(s.vault.size() == n - 1 or main.shelf.note_t > 0, "taking from the vault"); await tap("switch"); check(main.shelf.page == "vault2", "Q opens the next tab of the vault"); await shot("03_vault_two")
			shelf.held = {"at": "bag", "i": 0}; shelf.release(shelf._tab(2).get_center()); check(s.vault3.size() == 1, "drop an item on a tab and it is stored there")
			shelf._turn_to("vault3"); await ticks(3); await shot("03_vault_three"); shelf._go({"area": "vault3", "cell": Vector2i(int(s.vault3[0].x), int(s.vault3[0].y))}); await tap("ok"); check(s.vault3.is_empty(), "E takes it back")
			await tap("switch"); await shot("03_vault_worn"); await tap("cancel")
			await to(main.world.level.forge_x); await tap("use"); await tap("right"); await tap("right"); await shot("04_smith")
			var coat: Dictionary = s.items.filter(func(i): return i.type == "armor")[0]
			shelf._go({"area": "bag", "cell": Vector2i(int(coat.x), int(coat.y))}); await ticks(3); await shot("04_smith_jewel")
			var it: Dictionary = shelf.item(); await tap("jewel", 34); check(int(it.get("plus", 0)) == 1, "F uses the right jewel on %s" % Items.title(it)); await tap("cancel")
			s.coins = 900; await to(main.world.level.market_x); await tap("use"); await shot("06_market")
			s.items.clear()
			while Items.put(s.items, s.BAG, Items.make("ring", "copper")): pass
			shelf._go({"area": "box"}); await ticks(2); n = s.coins; await tap("ok"); check(s.coins == n and s.items.size() == 60 and s.ground.is_empty(), "no closed box without room for it"); await shot("06_market_full")
			s.items = s.items.filter(func(i): return i.x > 3) # now there is room
			await tap("ok", 45); await shot("06_market_box"); check(s.coins < n, "a closed box costs %d coins" % (n - s.coins)); await tap("cancel")
			await to(main.world.level.tavern_x); await tap("use"); await shot("07_tavern"); await tap("cancel")
		"jewels": # everything about jewels and the anvil
			s.items.clear(); s.gear.weapon = Items.make("weapon", "sword", 5); s.gear.helm = Items.roll(s.rng, 7, "great", "helm", "knight"); s.gear.erase("weapon2")
			for q: Array in [["weapon", "greatsword", 6], ["armor", "tower", 8], ["shield", "kite", 9], ["weapon", "axe", 12], ["boots", "tower", 14]]:
				var one := Items.roll(s.rng, 9, "elite", q[0], q[1]); one.plus = q[2]; one.erase("luck"); Items.put(s.items, s.BAG, one)
			for id in ["bless", "bless", "bless", "soul", "soul", "soul", "soul", "soul", "soul", "chaos", "chaos"]: Items.put(s.items, s.BAG, Items.jewel(id))
			main._hold(); main.ui.toasts.clear(); s.coins = 2500
			var shelf = main.shelf
			var spot := func(it: Dictionary) -> Vector2: return shelf._rect({"at": "bag", "i": s.items.find(it)}).get_center()
			var drag := func(id: String, to: Vector2): # like the mouse does it
				shelf.held = s.find_jewel(id); shelf.by_key = false; shelf.test_pointer = to; await ticks(4)
			await tap("bag"); await drag.call("bless", shelf.SLOT_AT.weapon.get_center()); await shot("110_drag_bless")
			var n: int = s.jewels("bless"); shelf.release(shelf.test_pointer); await ticks(16); await shot("111_cast"); await ticks(16); await shot("112_plus")
			check(int(s.gear.weapon.plus) == 6 and s.jewels("bless") == n - 1, "dropping a Jewel of Bless on the worn sword: +6")
			await drag.call("bless", shelf.SLOT_AT.weapon.get_center()); shelf.release(shelf.test_pointer); await ticks(30)
			check(int(s.gear.weapon.plus) == 6 and s.jewels("bless") == n - 1 and shelf.note_t > 0, "a second one is refused: %s" % shelf.note)
			await drag.call("soul", shelf.SLOT_AT.weapon.get_center()); await shot("113_drag_soul")
			for i in 60: # find a lucky throw
				s.rng.seed = i
				if s.rng.randi_range(1, 100) <= 50: s.rng.seed = i; break
			shelf.release(shelf.test_pointer); await ticks(46); await shot("114_soul"); check(int(s.gear.weapon.plus) == 7 and main.hero.aura.visible and main.hero.look.shine.weapon == 1, "a Jewel of Soul: +7, and now the sword glows")
			var plate: Dictionary = s.items.filter(func(i): return i.type == "armor")[0]
			await drag.call("soul", spot.call(plate)); await shot("115_drag_soul")
			for i in 60:
				s.rng.seed = i
				if s.rng.randi_range(1, 100) > 50: s.rng.seed = i; break
			shelf.release(shelf.test_pointer); await ticks(44); await shot("116_soul_fails"); check(plate.plus == 0, "it fails at +8: back to +0")
			shelf.test_pointer = Vector2(-99, -99); await ticks(3); await tap("cancel"); check(main.ui.mode == "", "Esc closes the bag")
			# with keys
			await tap("bag"); shelf._go({"area": "bag", "cell": Vector2i(int(s.items[s.find_jewel("bless").i].x), int(s.items[s.find_jewel("bless").i].y))}); await tap("ok")
			check(not shelf.held.is_empty() and shelf.by_key, "E takes a jewel in the hand"); shelf._go({"area": "gear", "slot": "helm"}); await ticks(3); await shot("117_by_key"); await tap("ok", 34)
			check(int(s.gear.helm.plus) == 1, "and E drops it on the helm"); await tap("cancel")
			# the anvil
			await to(main.world.level.forge_x); await tap("use"); await tap("switch"); await shot("118_anvil_empty")
			var lid: Dictionary = s.items.filter(func(i): return i.type == "shield")[0]; var at := Vector2i(int(lid.x), int(lid.y))
			shelf._go({"area": "bag", "cell": at}); await tap("ok"); check(is_same(shelf.anvil, lid) and shelf.area == "anvil", "E puts the shield on the anvil"); await shot("119_anvil")
			var money: int = s.coins; await tap("ok"); check(shelf.strike == 0 and s.coins == money, "the first press only asks"); await shot("120_anvil_sure")
			for i in 60:
				s.rng.seed = i
				if s.rng.randi_range(1, 100) <= 60: s.rng.seed = i; break
			await tap("ok", 4); await shot("121_strike"); await ticks(32); await shot("121_strike2")
			for off in [Vector2(-2, -2), Vector2(0, -1), Vector2(2, 1), Vector2.ZERO]: # shaking must not hide the screen
				shelf.jolt = 0.0; await ticks(1); shelf.position = off; await process_frame; await RenderingServer.frame_post_draw
				var c: Color = root.get_texture().get_image().get_pixel(640 + int(off.x) * 2, 78 + int(off.y) * 2); check(c.r > 0.08 and c.r > c.b * 1.5, "the anvil screen is there at %s" % off)
			await tap("cancel", 40); check(main.ui.mode == "items", "nobody leaves while he hammers"); await ticks(34); await shot("122_forged")
			check(lid.plus == 10 and s.coins == money - 300 and s.jewels("chaos") == 1, "the anvil makes it +10")
			for id in ["bless", "bless", "bless", "soul", "soul"]: Items.put(s.items, s.BAG, Items.jewel(id))
			for i in 60:
				s.rng.seed = i
				if s.rng.randi_range(1, 100) > 60: s.rng.seed = i; break
			await ticks(100); await tap("ok"); await tap("ok", 110); await shot("123_destroyed")
			check(not s.items.has(lid) and shelf.anvil.is_empty() and s.jewels("chaos") == 0, "the next try destroys it"); await tap("cancel")
			s.items.clear(); var kept := Items.make("weapon", "headsman", 12); Items.put(s.items, s.BAG, kept) # the talismans
			for q: Array in [["bless", 9], ["soul", 9], ["chaos", 3], ["charm", 2], ["nail", 3]]: Items.put(s.items, s.BAG, Items.jewel(q[0], q[1]))
			s.coins = 9000; await tap("use"); await tap("switch"); shelf._go({"area": "bag", "cell": Vector2i(int(kept.x), int(kept.y))}); await tap("ok"); await shot("123_talismans"); await tap("jewel"); await tap("drop"); check(shelf.beside.size() == 2, "F and X lay the talismans beside the anvil"); await shot("123_talismans_on")
			for i in 60:
				s.rng.seed = i
				if s.rng.randi_range(1, 100) > 65: s.rng.seed = i; break
			await tap("ok"); await tap("ok", 125); await shot("123_nail_holds"); check(s.items.has(kept) and int(kept.plus) == 11 and s.jewels("nail") == 2 and s.jewels("charm") == 1, "the nail holds it: +11"); await tap("cancel")
			for q: Array in [["weapon", "greatsword", 13], ["armor", "tower", 11], ["helm", "knight", 13], ["gloves", "tower", 10], ["boots", "tower", 10]]: s.gear[q[0]] = Items.make(q[0], q[1], q[2])
			main._hold(); await tap("bag"); await ticks(20); await shot("124_worn"); await tap("cancel"); await to(1700); await shot("125_glow")
			# piles, and the jewels that change bonuses
			var blade := Items.roll(s.rng, 50, "great", "weapon", "sword"); blade.erase("unique"); blade.rarity = 4; Items.roll_mods(s.rng, blade)
			s.items.clear(); for q in [blade, Items.jewel("bless", 30), Items.jewel("soul", 17), Items.jewel("chaos", 4), Items.jewel("creation", 3), Items.jewel("harmony", 6)]: Items.put(s.items, s.BAG, q)
			await tap("bag"); shelf._go({"area": "bag", "cell": Vector2i(int(s.items[2].x), int(s.items[2].y))}); Input.action_press("sprint"); await tap("ok"); Input.action_release("sprint"); await ticks(6)
			check(s.items.size() == 7 and int(s.items[2].n) == 9 and shelf.held.is_empty(), "Shift and E split a pile"); await shot("126_piles")
			for id in ["harmony", "creation"]:
				await drag.call(id, spot.call(blade)); await shot("127_drag_" + id); var was: Dictionary = blade.mods.duplicate(); shelf.release(shelf.test_pointer); await ticks(48); await shot("128_" + id); await ticks(40)
				check((blade.mods.keys() == was.keys()) == (id == "harmony") or id == "creation" and blade.mods != was, "a Jewel of %s changes the sword" % id)
			shelf.test_pointer = Vector2(-99, -99); await ticks(3); await tap("cancel")
		"menus": # pause, settings, transitions, coins
			await tap("pause", 12); check(main.ui.mode == "menu", "Esc pauses the game"); await shot("130_pause")
			await tap("ok", 12); await shot("131_settings"); var now: Dictionary = load("res://view/settings.gd").now
			await tap("down"); await tap("left"); await tap("left"); check(now.music == 5 and absf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music")) - linear_to_db(pow(0.5, 1.6))) < 0.01, "music gets softer"); await shot("131_settings_music")
			await tap("cancel", 12); await tap("cancel"); await tap("cancel"); check(main.ui.mode == "", "and back to the game")
			s.deepest = 10; main.go(2); main.ui.banner_t = 0; main.world.enemies.clear(); await to(600); var had: int = s.coins
			main._rewards(s._give({"coins": 24, "items": [], "flasks": 0}, 640.0), 640.0, 270.0); await ticks(24); check(main.coins.size() > 8, "coins jump out"); await shot("132_coins"); await ticks(34); await shot("133_coins_fly"); await ticks(60)
			check(main.coins.is_empty() and s.coins == had + 24, "and fly to your purse")
			main.world.player.flasks = 0; await tap("drink", 4); check(main.ui.flask_empty > 0, "an empty flask says so"); await shot("134_no_flask")
			await to(main.world.level.door_x); main._open("Test"); await tap("use", 12); await tap("ok", 24); check(main.leaving > 0 and main.world.level.id == 2, "it goes dark before the next floor"); await ticks(40); check(main.world.level.id == 3, "and the next floor comes")
			check(main.sound.now_tune == "tower_low" and main.sound.now_air == "air_tower", "the tower has its own music"); main.world.command("elite", 3); main.ui.boss = main.world.enemies[-1]; await ticks(5); check(main.sound.now_tune == "elite", "an Elite too")
		"loot": # things on the ground
			s.deepest = 8; main.go(4); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.enemies.clear(); var here := flat(760.0, 90.0); await to(here - 40.0)
			var drops := []
			for q: Array in [["weapon", "sword", "plain"], ["armor", "iron", "elite"], ["helm", "knight", "great"], ["shield", "buckler", "chest"], ["ring", "bone", "elite"], ["weapon", "greatsword", "great"]]:
				drops.append(s._lay(Items.roll(s.rng, 6, q[2], q[0], q[1]), here))
			drops.append(s._lay(Items.unique("eclipse"), here)); drops.append(s._lay(Items.jewel(), here))
			main.loot.spill(drops, here, 270.0); await ticks(22); await shot("08_loot_jump"); await ticks(130); await shot("08_loot")
			var had: int = s.items.size(); await to(main.loot.list[0].x); await tap("use"); check(s.items.size() == had + 1 and main.loot.list.size() == 7, "E picks one up")
			main.shelf.test_pointer = Vector2(320, 356)
			await tap("bag"); check(main.ui.mode == "items", "the bag stays open with the mouse beside it (%s)" % main.shelf.mouse)
			await tap("drop"); await tap("cancel", 60); check(main.loot.list.size() == 8 and s.ground.size() == 8, "X in the bag drops one"); await shot("08_dropped")
			for i in 60: Items.put(s.items, s.BAG, Items.make("ring", "bone"))
			await to(main.loot.list[0].x); await tap("use"); check(main.loot.list.size() == 8, "a full bag leaves it there")
			await to(main.world.level.door_x); main._open("Test"); await tap("use"); check(main.ui.lines[0].begins_with("You leave"), "the stairs warn about things left behind"); await tap("cancel")
		"floor":
			main.go(1); fast(true)
			main.autopilot = bot.input
			var saw := {}
			for attempt in 3: # it wins about 9 of 10 times, floor1 in run_tests.gd measures that
				if main.world.cleared: break
				main.go(1)
				for i in 60 * 150:
					await physics_frame
					var p = main.world.player
					if not saw.has("a") and p.state == "attack" and main.world.enemies.any(func(e): return e.flash > 0):
						saw.a = true; await shot("06_attack")
					if not saw.has("w") and main.world.enemies.any(func(e): return e.state == "windup" and absf(e.x - p.x) < 100 and e.t > 12):
						saw.w = true; await shot("07_warning")
					if main.world.cleared or p.hp <= 0.0:
						break
			fast(false)
			check(main.world.cleared and s.chest == "ready", "clearing the floor wakes the chest (hp %d, coins %d)" % [main.world.player.hp, s.coins])
			main.autopilot = Callable()
			await to(1400); await shot("08_chest")
			for i in 100:
				s.rng.seed = i
				if [s._reel(), s._reel(), s._reel()].count("skull") < 2:
					s.rng.seed = i
					break
			await tap("use"); await tap("ok", 185); await shot("09_win"); await tap("ok", 20); await shot("10_reward")
			check(main.door_open, "winning opens the door")
		"door": # he may go on without the chest, but not past a boss
			main.go(1); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
			main.world.player.x = main.world.level.door_x; await ticks(20); await shot("16_door_shut"); check(main.ui.prompt == "[E] Open the door", main.ui.prompt)
			await tap("use", 20); await shot("16_door_open"); check(main.door_open and s.deepest == 2 and main.ui.prompt == "[E] Climb", "it opens while monsters live"); await tap("use", 12); await shot("16_door_warns"); await tap("ok", 100); check(main.world.level.id == 2, "and he climbs to floor 2")
			s.deepest = 10; main.go(10); await ticks(30); var lord = main.world.enemies[0]; main.world.player.safe = 1000000; main.world.player.x = main.world.level.door_x; await ticks(20); await shot("16_door_boss"); await tap("use", 10); check(not main.door_open and s.deepest == 10 and main.ui.prompt.begins_with("Locked"), "a boss floor is locked: " + main.ui.prompt)
			lord.lives = 0; lord.set_state("chase"); lord.take_hit(main.world, 999999.0, 1); await ticks(60); check(main.door_open and s.deepest == 11, "it opens when the boss is dead"); await shot("16_door_after_boss")
			main.go(1); s.chest = "ready"; main.door_open = true; main.world.enemies.clear(); main.world.cleared = true; s.chest = "elite"; main._shut(); main.world.player.x = main.world.level.door_x; await ticks(10); await tap("use", 10); check(not main.door_open, "and it falls shut when the Elite wakes: " + main.ui.prompt)
		"ladder": # on a ladder he turns his back to us
			s.deepest = 80; main.go(74); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000; main.world.enemies.clear()
			var rungs: Dictionary = main.world.level.ladders.filter(func(q): return not q.has("far") and q.bottom - q.top > 100.0)[0]; var lp = main.world.player; var wn := 0
			for q: Array in [["sword", "iron", "iron", "red", "coffin"], ["greatsword", "tower", "knight", "shadow", "tower"], ["spear", "leather", "cap", "", "buckler"], ["scythe", "bark", "wreath", "moth", "hedge"], ["axe", "rags", "hood", "", "round"], ["quill", "vellum", "fold", "pages", "book"], ["hammer", "cinder", "cinder", "soot", "door"], ["dagger", "mirror", "crown", "", "glass"], ["nail", "reliquary", "cone", "altar", "rose"], ["cross", "surplice", "halo", "altar", "rose"]]:
				s.gear.weapon = Items.make("weapon", q[0]); s.gear.armor = Items.make("armor", q[1]); s.gear.helm = Items.make("helm", q[2]); s.gear.shield = Items.make("shield", q[4])
				if q[3] == "": s.gear.erase("cloak")
				else: s.gear.cloak = Items.make("cloak", q[3])
				main._hold(); lp.x = rungs.x; lp.y = rungs.bottom - 50.0; lp.ladder = rungs; lp.set_state("climb"); lp.climbed = wn * 4.0; await ticks(6); await shot("17_ladder_%d" % wn); wn += 1
			for i in 8: lp.climbed = i * 4.0; lp.set_state("climb"); await ticks(2); await shot("17_steps_%d" % i)
			lp.swat = lp.SWAT; for i in 4: await ticks(4 if i > 0 else 2); await shot("17_blow_%d" % i)
		"arms": # the axes and spears of the way up: standing, three blows, and on his back
			s.deepest = 96; main.go(94); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.enemies.clear(); var ap = main.world.player; ap.safe = 1000000; s.hero = load("res://sim/hero.gd").grown("knight", 400)
			for id: String in ["headsman", "stake", "furnace", "lance", "splitter"]:
				s.gear.weapon = Items.make("weapon", id); s.gear.armor = Items.make("armor", "barrow"); s.gear.helm = Items.make("helm", "digger"); s.gear.shield = Items.make("shield", "headstone"); main._hold(); ap.x = flat(500.0, 90.0); ap.y = 304.0; ap.facing = 1; ap.set_state("move"); await ticks(20)
				check(main.hero.look.weapon == id, "he holds the %s" % id); await shot("18_%s_a" % id); Input.action_press("attack"); await ticks(3); Input.action_release("attack"); await ticks(11); await shot("18_%s_b" % id); await ticks(60)
				Input.action_press("heavy"); await ticks(30); await shot("18_%s_c" % id); Input.action_release("heavy"); await ticks(8); await shot("18_%s_d" % id); await ticks(80)
		"rungs": # at the end of a ladder he still has it in his hands
			s.deepest = 80
			for id: int in [15, 16, 27, 33, 51, 55, 59, 76, 77, 78]:
				main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000; main.world.enemies.clear(); var p3 = main.world.player; var n := 0
				for l3: Dictionary in main.world.level.ladders.slice(-3):
					for i in 40: p3.x = l3.x; p3.y = l3.top + 3.0; p3.vy = 0.0; p3.ladder = l3; p3.set_state("climb"); p3.climbed = 12.0; await ticks(1)
					await shot("18_rungs_%d_%d" % [id, n]); n += 1
		"elite":
			main.go(1); main.world.enemies.clear()
			for i in 8: s.report_kill("normal")
			await to(1400); await tap("use"); await shot("11_ask")
			for i in 100:
				s.rng.seed = i
				if [s._reel(), s._reel(), s._reel()].count("skull") >= 2:
					s.rng.seed = i
					break
			await tap("ok", 80); await shot("12_reels"); await ticks(110); await shot("13_lost"); await tap("ok"); await shot("14_elite_menu")
			await tap("down"); await tap("ok", 120); await shot("15_wheel"); await tap("ok"); await shot("16_elite_menu2")
			check(s.elite_power in [2, 3, 4], "paying rolls 2x-4x (got %dx)" % s.elite_power)
			s.elite_power = 5
			await tap("ok", 100)
			await tap("switch"); check(main.world.player.weapon.id == "sword", "weapons can be switched during the fight")
			await shot("17_elite")
			fast(true); main.autopilot = bot.input
			for i in 60 * 60:
				await physics_frame
				if i == 200: await shot("18_elite_fight")
				if main.world.player.hp <= 0.0 or not main.world.enemies.any(func(e): return e.alive()): break
			fast(false)
			check(main.door_open == (main.world.player.hp > 0.0), "the door opens only if the Elite dies (hp %d)" % main.world.player.hp)
			await ticks(40); await shot("19_after_elite")
		"death":
			main.go(1); await to(1250)
			main.world.player.hp = 1.0
			main.world.player.take_hit(main.world, 50.0, 1)
			await ticks(24); await shot("20_purse"); check(main.coins.size() > 3, "coins fall out of his purse"); await ticks(46); await shot("20_dead"); check(main.coins.size() > 3 and s.coins == 300, "and stay where they fall"); await ticks(130); await shot("21_back")
			check(main.world.level.id == 0 and s.items.is_empty() and s.gear.size() == 7 and s.coins == 240, "death: Village, empty bag, 20% of coins lost")
			check(s.grave.items.size() == 1 and main.hero.look.armor == "iron", "the grave holds his bag, he still wears his gear")
			main.go(1); await ticks(5); main.world.enemies.clear(); var gx: float = s.grave.x; s.grave.x = 590.0; await ticks(30); check(main.stone.position == Vector2(590, 280), "a grave on a step stands on the step %s" % main.stone.position); s.grave.x = gx; await to(gx - 33.0); await shot("22_grave")
			await tap("use", 20); await shot("23_dug")
			check(s.coins == 300, "the grave gives the lost coins back")
			check(s.items.size() == 1 and s.gear.size() == 7 and main.hero.look.armor == "iron", "digging returns the bag")
			main.world.player.hp = 1.0; main.world.player.safe = 0; main.world.player.take_hit(main.world, 50.0, 1)
			await ticks(200)
			s.grave.until = 0
			main.go(1); await ticks(90)
			check(main.world.enemies.any(func(e): return e.role == "robber"), "an expired grave puts a robber on the floor")
			await to(560); await shot("24_robber")
		"tower":
			check(main.lift > 0.9, "the game opens at the top of the tower")
			await ticks(100); await shot("30_top"); await ticks(230); await shot("31_down"); await ticks(230); await shot("32_down2")
			await ticks(240); await shot("33_ground")
			check(main.lift == 0.0 and main.ui.modulate.a == 1.0, "the opening shot ends on the ground")
			main.service.coins += 250; main.world.player.hp *= 0.5; await ticks(6)
			check(main.ui.trail > main.ui.life_before and main.ui.coins_shown < main.service.coins, "lost health stays visible and coins roll")
			await shot("33_hurt"); await ticks(150)
			check(main.ui.trail == main.ui.life_before and main.ui.coins_shown == main.service.coins, "both reach the real numbers"); main.world.player.hp *= 0.4
			await to(1535); await shot("34_gate"); await to(258); await shot("35_forge")
			Input.action_press("up")
			for q: Array in [["banners", 0.24], ["kings", 0.29], ["chains", 0.39], ["wound", 0.455], ["face", 0.52], ["bridge", 0.59], ["beasts", 0.655], ["hall", 0.72], ["banners2", 0.84], ["storm", 0.93]]:
				for i in 200:
					if main.lift >= q[1]: break
					await ticks(1)
				await shot("36_" + q[0])
			await ticks(50)
			check(main.lift == 1.0 and main.ui.story == 1.0, "holding up reaches the storm that hides the top"); await shot("36_top")
			Input.action_release("up"); await ticks(120)
			check(main.lift == 0.0, "letting go returns to the hero")
			await to(60); await shot("37_left"); await to(3290); await shot("38_right")
			main.arrival = main.ARRIVAL; await ticks(40); Input.action_press("right"); await ticks(100); Input.action_release("right")
			check(main.lift == 0.0, "any button skips the opening shot")
		"walk": # the whole Village, piece by piece
			main.greet = false; main.ui.toasts.clear()
			for q: Array in [["10_smith", 258], ["11_tavern", 784], ["12_market", 1200], ["13_road", 1600], ["14_gate", 2005], ["15_edge", 2400], ["16_forest", 2700], ["17_clearing", 2900], ["18_thorns", 3290]]:
				await to(q[1]); await shot(q[0])
		var wing when wing.begins_with("wing"): # through the high and the deep parts of a floor: wing12
			var id := int(wing.substr(4))
			if id > 90: _dead_gear(s)
			elif id > 80: _holy_gear(s)
			elif id > 70: _library_gear(s)
			elif id > 60: _forge_gear(s)
			elif id > 50: _garden_gear(s)
			elif id > 40: _glass_gear(s)
			elif id > 30: _war_gear(s)
			elif id > 20: _cook_gear(s)
			else: s.gear.merge({"armor": Items.make("armor", "habit", 7), "helm": Items.make("helm", "knight", 7), "boots": Items.make("boots", "eelskin", 5)}, true)
			s.deepest = maxi(50, id); main.go(id); await ticks(20)
			main.autopilot = func(w): w.player.hp = maxf(w.player.hp, w.player.gear.hp * 0.6); return bot.input(w)
			var wings: Array = main.world.level.wings; var n := 0
			for k in wings.size():
				var g: Dictionary = wings[k]
				fast(true); await until(func(): return main.world.player.x > g.x - 30.0, 60 * 240); fast(false)
				for i in 12:
					await shot("wing%d_%02d" % [id, n]); n += 1
					await until(func(): return main.world.player.x > g.x + g.w + 60.0, 95)
					if main.world.player.x > g.x + g.w + 60.0: break
			check(n > 0, "%d pictures of %d wings, the last at x %d" % [n, wings.size(), main.world.player.x]); main.autopilot = Callable()
		"stacks74", "stacks78": # can you see at once which bookcases stand in his way?
			var id := part.right(2).to_int(); _library_gear(s); s.deepest = 80; main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000; main.world.enemies.clear()
			var n := 0
			for r: Rect2 in main.world.level.solids.filter(func(q): return q.size.y > 100.0 and q.end.y == 304.0 and q.position.x > 850.0):
				main.world.player.x = r.position.x - 50.0; main.world.player.y = 304.0; await ticks(60); await shot("stacks%d_%d_below" % [id, n])
				main.world.player.x = r.get_center().x; main.world.player.y = r.position.y; await ticks(60); await shot("stacks%d_%d_top" % [id, n]); n += 1
			check(n > 4, "%d high bookcases" % n)
		"stairs": # down again, at the start of every floor
			s.deepest = 14; main.go(14); await ticks(20); await to(60.0); await shot("330_stairs"); check(main.ui.prompt == "[E] Go down", "stairs lead down: %s" % main.ui.prompt)
			await tap("use", 14); await shot("331_ask"); await tap("ok", 100); await shot("332_below"); check(main.world.level.id == 13 and main.world.player.x > main.world.level.door_x - 80.0 and main.door_open, "he arrives at the upper door of floor 13")
			await to(main.world.level.door_x); await tap("use", 60); await shot("334_door"); await tap("ok", 100); check(main.world.level.id == 14, "and can go up again at once")
			main.go(1); await ticks(20); await to(60.0); await tap("use", 14); await tap("ok", 100); check(main.world.level.id == 0, "from floor 1 they lead to the Village"); await shot("333_village")
		"tour": # one look at every floor
			s.deepest = 11
			for id in range(2, 12):
				main.go(id); main.ui.banner_t = 0; main.ui.toasts.clear()
				main.world.player.safe = 100000
				main.world.player.x = main.world.level.spawns[0][1] - 90.0 if id < 10 else 260.0
				await ticks(45); main.world.player.safe = 100000; await shot("4%s_floor" % (str(id - 1) if id < 11 else "_11"))
				main.world.enemies.clear(); await to(main.world.level.width * 0.62); await shot("5%s_floor" % (str(id - 1) if id < 11 else "_11"))
			check(true, "every floor opens")
			main.go(0); await to(main.world.level.door_x); await tap("use"); await shot("60_floors")
			check(main.ui.options.size() == 12, "the tower door lists all 11 floors")
			await tap("ok", 80)
			check(main.world.level.id == 11, "and takes you there")
		"foes": # every Elite, and each new trick
			s.deepest = 11
			for id in [3, 5, 7, 11]:
				main.go(id); main.ui.banner_t = 0; main.world.enemies.clear(); main.world.level.start = 0
				main.world.player.x = main.world.level.chest_x - 190.0; main.world.player.y = 304.0
				main.world.command("elite", 5); main.ui.boss = main.world.enemies[-1]
				await ticks(70); main.world.player.safe = 100000; fast(true)
				var want: Array = {3: ["windup", "rush"], 5: ["strike", "raise"], 7: ["strike", "dash"], 11: ["strike", "throw", "bash"]}[id]
				for state in want:
					for i in 900:
						await physics_frame
						main.world.player.hp = 100.0; main.world.player.safe = 100000
						if state in ["rush", "raise", "dash"] and main.world.enemies[0].state == "chase" and absf(main.world.enemies[0].x - main.world.player.x) < 125.0: # far apart, on open floor
							var mid := flat(main.world.level.chest_x - 160.0, 110.0); main.world.player.x = mid - 95.0; main.world.enemies[0].x = mid + 95.0; main.world.player.y = 304.0; main.world.enemies[0].y = 304.0
						if state == "bash" and main.world.enemies[0].state == "chase": main.world.player.x = main.world.enemies[0].x - main.world.enemies[0].facing * 30.0
						if state == "throw" and main.world.enemies[0].state == "chase": main.world.player.x = main.world.level.chest_x - 300.0; main.world.enemies[0].x = main.world.level.chest_x - 120.0
						if main.world.enemies[0].state == state and main.world.enemies[0].t >= {"windup": 18, "strike": 3, "rush": 10, "raise": 30, "dash": 8, "throw": 30, "bash": 25}[state]: break
					check(main.world.enemies[0].state == state, "Elite %s: %s" % [main.world.level.elite, state])
					await shot("7%d_%s" % [id, state])
				fast(false)
			main.go(7); main.ui.banner_t = 0; main.world.enemies.resize(1); await to(flat(330.0, 110.0)); main.world.player.facing = 1; main.world.enemies[0].x = main.world.player.x + 42.0; main.world.enemies[0].y = 304.0
			main.world.enemies[0].cooldown = 400; main.world.enemies[0].set_state("chase"); main.world.enemies[0].facing = -1
			await tap("attack", 12); await shot("78_block")
			check(main.world.enemies[0].hp == main.world.enemies[0].max_hp, "a shield stops a light attack")
			Input.action_press("block"); main.world.enemies[0].set_state("chase"); main.world.enemies[0].cooldown = 400; await ticks(26); main.world.enemies[0].facing = -1; main.world.player.x = main.world.enemies[0].x - 34.0; await tap("attack", 11); await shot("79_break")
			check(main.world.enemies[0].state == "open", "a kick opens it")
			Input.action_release("block")
		"bones": # floor 11 and its soldiers
			s.deepest = 11; s.gear.weapon = Items.make("weapon", "sword", 3)
			main.go(11); await ticks(60); await shot("140_stair"); main.ui.banner_t = 0; main.ui.toasts.clear()
			await to(395.0); var b = main.world.enemies[0]; main.world.player.facing = 1
			for e in main.world.enemies.slice(1): e.cooldown = 9999
			main.world.player.x = b.x - 36.0; await tap("attack", 11); await shot("141_back")
			check(b.hp == b.max_hp, "its back is covered (%d of %d)" % [b.hp, b.max_hp])
			await ticks(40); b.set_state("windup"); b.start("cut"); b.facing = -1; main.world.player.x = b.x - 46.0; main.world.player.safe = 1000; await ticks(28); await shot("142_raise"); await ticks(12); await shot("143_cut")
			b.start("thrust"); b.facing = -1; main.world.player.x = b.x - 70.0; await ticks(34); await shot("144_thrust")
			await ticks(70); b.facing = 1; b.set_state("chase"); main.world.player.x = b.x - 36.0; main.world.player.facing = 1; main.world.player.set_state("move"); main.world.player.stamina = 100.0
			await tap("heavy", 24); await shot("145_broken"); check(b.bare, "a heavy attack breaks the shield behind it"); await ticks(24); await shot("146_open")
			main.world.player.safe = 1000; main.world.player.x = 800.0; main.world.player.y = 304.0; await ticks(50); await shot("147_row")
		"water": # the hero wades, jumps in and rolls
			s.deepest = 11; s.gear.weapon = Items.make("weapon", "sword", 3)
			main.go(11); main.ui.banner_t = 0; main.ui.toasts.clear(); await ticks(20)
			var foes: Array = main.world.enemies.duplicate(); main.world.enemies.clear(); var pw = main.world.player
			var way := func(from: float, action: String, n: int) -> float:
				pw.x = old(from); pw.y = 304.0; pw.vx = 0.0; pw.set_state("move"); Input.action_press("right"); await ticks(14); var a: float = pw.x
				if action != "": Input.action_press(action)
				await ticks(n); Input.action_release("right")
				if action != "": Input.action_release(action)
				return pw.x - a
			var dry: float = await way.call(1700.0, "", 40); var shin: float = await way.call(300.0, "", 40); await shot("150_shin"); var deep: float = await way.call(1380.0, "", 40); await shot("151_deep")
			check(absf(shin - dry) < 2.0 and absf(deep / dry - 0.72) < 0.03, "deep water slows the hero, shallow water does not (%d, %d, %d px)" % [dry, shin, deep])
			await ticks(20); check(await way.call(1380.0, "sprint", 40) < deep + 3.0, "nobody sprints in deep water")
			pw.x = old(1420.0); pw.y = 200.0; pw.vy = 0.0; await ticks(33); await shot("152_plunge"); check(main.rings.size() > 0, "jumping in makes waves")
			await ticks(40); await tap("roll", 10); await shot("153_roll"); await ticks(40)
			main.world.enemies.append_array(foes.slice(5)); pw.x = old(1400.0); pw.safe = 1000; await ticks(60); await shot("154_fight")
			pw.x = old(1600.0); pw.y = 200.0; await ticks(60); await shot("155_wall"); check(pw.wet > 0.0, "the wall keeps the water in")
		"bones12": # the Ossuary and the Bone Wretch
			s.deepest = 12; s.gear.weapon = Items.make("weapon", "sword", 6)
			main.go(12); await ticks(70); main.ui.banner_t = 0; main.ui.toasts.clear(); var bw = main.world; bw.player.safe = 1000000
			var others: Array = bw.enemies.duplicate(); var trio: Array = others.filter(func(q): return q.state == "buried" and q.x > 1000.0).slice(0, 3); bw.enemies.assign(trio); var there := func(x: float, y: float): bw.player.x = x; bw.player.y = y - 2.0
			there.call(trio[0].x - 110.0, 304.0); await ticks(50); await shot("160_eyes")
			check(trio.size() == 3 and trio.all(func(e): return e.state == "buried"), "three of them wait in the wall"); there.call(trio[0].x + 25.0, trio[1].y); await ticks(16); await shot("161_out"); await ticks(14); await shot("162_out")
			await ticks(20); var e = trio[0]; bw.enemies.assign([e]); e.x = flat(1500.0) + 50.0; e.y = 304.0; bw.player.y = 304.0; e.set_state("chase"); e.facing = -1; bw.player.x = e.x - 36.0; e.start("claw"); await ticks(17); await shot("163_claw"); await ticks(9); await shot("164_hit"); await ticks(16); await shot("165_again")
			await ticks(40); e.facing = -1; e.cooldown = 900; bw.player.x = e.x - 100.0; bw.player.facing = 1; e.start("jump"); await ticks(20); await shot("166_coil"); await ticks(18); await shot("167_jump"); await ticks(30); await shot("168_prone")
			bw.enemies.clear(); bw.player.x = 1700.0; await ticks(50); await shot("169_hall"); bw.player.x = 2080.0; bw.player.safe = 1000000; var big = bw.spawn("wretch", 2150.0, 304.0, "idle", "elite", 3); big.facing = -1; await ticks(40); big.set_state("frenzy"); await ticks(28); await shot("170_elite"); await ticks(12); await shot("171_frenzy")
		"deep": # the drowned monks, the eels and the black water
			s.deepest = 13; s.gear.weapon = Items.make("weapon", "halberd", 6); s.gear.armor = Items.make("armor", "drowned"); s.gear.helm = Items.make("helm", "bell"); s.gear.shield = Items.make("shield", "round"); s.gear.boots = Items.make("boots", "eelskin"); s.gear.cloak = Items.make("cloak", "weed"); s.gear.gloves = Items.make("gloves", "drowned")
			main.go(13); await ticks(70); main.ui.banner_t = 0; main.ui.toasts.clear(); var dw = main.world; var dp = dw.player; dp.safe = 1000000; var all: Array = dw.enemies.duplicate()
			dw.enemies.assign([all[0], all[-1]]); var m = all[0]; dp.x = 300.0; await ticks(100); check(m.state == "under" and not m.awake, "the monk sleeps under water"); await shot("200_sleeper")
			dp.x = 420.0; dp.y = 304.0; m.awake = true; m.below = 200; await ticks(30); await shot("201_bubbles"); await until(func(): return m.state == "strike", 90); await ticks(6); await shot("202_up")
			await until(func(): return m.state == "chase", 120); m.cooldown = 900; dp.x = m.x - 58.0; await ticks(3); m.face(-1.0); m.start("arm"); await ticks(36); await shot("203_arm"); await ticks(8); await shot("204_arm_hit"); await ticks(40)
			dp.x = m.x - 40.0; m.face(-1.0); m.start("topple"); await ticks(30); await shot("205_topple"); await ticks(12); await shot("206_fallen"); m.take_hit(dw, 999.0, 1); await ticks(30); await shot("207_dead")
			dw.enemies.clear(); dp.x = 960.0; await ticks(50); await shot("208_door"); dp.x = 2160.0; await ticks(30); var big = dw.spawn("drowned", 2250.0, 304.0, "idle", "elite", 3); big.awake = true; await ticks(70); await shot("209_elite"); big.set_state("chase"); big.pull_wait = 900; dp.x = big.x - 150.0; big.face(-1.0); big.start("pull"); await ticks(70); await shot("210_pull")
		"eels": # the locks
			s.deepest = 15; s.gear.weapon = Items.make("weapon", "spit", 6)
			main.go(15); await ticks(70); main.ui.banner_t = 0; main.ui.toasts.clear(); var dw = main.world; var dp = dw.player; dp.safe = 1000000; var all: Array = dw.enemies.duplicate(); var eel = all.filter(func(q): return q.species == "eel")[0]
			dw.enemies.assign([eel]); dp.x = 520.0; dp.y = 304.0; await ticks(60); check(eel.state == "open", "without water the eel lies on the stone"); await shot("211_stranded")
			dw.tide_t = dw.level.tide.low_ticks + dw.level.tide.move; await ticks(40); await shot("212_swims"); await until(func(): return eel.state == "leap", 400); await ticks(12); await shot("213_leap"); check(dp.wet > 25.0, "the tide came in (%d px)" % dp.wet)
			dp.x = old(2300.0); var beel = dw.spawn("eel", old(2400.0), 304.0, "idle", "elite", 3); await ticks(80); await shot("214_elite_eel")
		"tide": # the great bell and the singers
			s.deepest = 16; s.gear.weapon = Items.make("weapon", "mace", 6); s.gear.armor = Items.make("armor", "habit"); s.gear.helm = Items.make("helm", "cowl")
			main.go(14); await ticks(60); main.ui.banner_t = 0; main.ui.toasts.clear(); var tw = main.world; var tp = tw.player; tp.safe = 1000000; tw.enemies.assign(tw.enemies.slice(8, 11)); tp.x = 1090.0; tp.y = 264.0; await ticks(50); await shot("220_bell")
			var foes14: Array = tw.enemies.duplicate(); tw.enemies.clear(); tw.level.basins[1].y = 296.0; tp.x = 1112.0; tp.vx = 0.0; tp.facing = 1; var low14: float = tw.tide_depth(); await tap("jump", 12); await tap("attack", 14); await shot("221_ring"); check(tw.bell_wait > 0, "a jump attack reaches the great bell"); await ticks(260); check(tw.tide_depth() > low14 + 15.0, "and the water rises (%d to %d px)" % [low14, tw.tide_depth()]); await shot("222_high")
		"choir": # the singers and the last floors
			s.deepest = 19; s.gear.weapon = Items.make("weapon", "mace", 6); s.gear.armor = Items.make("armor", "habit"); s.gear.helm = Items.make("helm", "cowl")
			main.go(16); await ticks(60); main.ui.banner_t = 0; main.ui.toasts.clear(); var tw = main.world; var tp = tw.player; tp.safe = 1000000; var all16: Array = tw.enemies.duplicate(); var singer = all16.filter(func(q): return q.species == "cantor")[0]; var dead = all16[1]
			tw.enemies.assign([singer, dead]); tp.x = 330.0; tp.y = 304.0; singer.raise_wait = 0; singer.light_wait = 900; dead.take_hit(tw, 999.0, -1); await until(func(): return singer.state == "raise", 200); await ticks(60); await shot("223_sings"); await until(func(): return singer.choir.size() > 0, 200); await ticks(24); await shot("224_raised"); await ticks(60); await shot("225_dead_walk")
			check(singer.choir.size() == 1 and singer.choir[0].alive(), "the dead walk again"); singer.light_wait = 0; singer.cooldown = 0; await until(func(): return tw.shots.size() > 0, 300); await ticks(24); await shot("226_light"); singer.take_hit(tw, 999.0, 1); await ticks(3); check(not singer.choir[0].alive(), "when the singer dies, they fall down again"); await ticks(24); await shot("227_silence")
			tw.enemies.clear(); tp.x = 1000.0; await ticks(50); await shot("228_glass"); tp.x = 1440.0; await ticks(50); await shot("229_throne"); tp.x = 2160.0; tw.spawn("cantor", 2290.0, 304.0, "idle", "elite", 4); await ticks(100); await shot("230_elite_cantor")
			for q: Array in [[17, 760.0], [18, 600.0], [19, 480.0]]:
				main.go(q[0]); await ticks(60); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000; main.world.player.x = q[1]; await ticks(90); await shot("23%d_floor%d" % [q[0] - 16, q[0]])
		"garden": # who lives in the Plague Gardens
			_garden_gear(s); s.deepest = 60; main.go(56); await ticks(40); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; gw.enemies.clear(); gp.safe = 1000000
			var x0: float = flat(gw.level.chest_x - 330.0, 110.0) - 40.0
			var put := func(who: String, far: float, role: String):
				gw.enemies.clear(); gw.garden.roots.clear(); gw.garden.clouds.clear(); gw.garden.pods.clear(); gp.x = x0; gp.y = 304.0; gp.vx = 0.0; gp.facing = 1; var e = gw.spawn(who, x0 + far, 304.0, "idle", role, 3); e.facing = -1; e.cooldown = 900; return e
			for q: Array in [["graft", 34.0, "bite", "bite"], ["pruner", 52.0, "snip", "wide"], ["sower", 44.0, "swing", "belly"], ["strawman", 48.0, "reap", "cross"], ["briar", 50.0, "cut", "lash"]]:
				for role: String in ["normal", "elite"]:
					var k := 1.0 if role == "normal" else 1.5
					var e = await put.call(q[0], q[1] * k, role); await ticks(30); await shot("51_%s_%s_1" % [q[0], role])
					for i in 2:
						e.set_state("chase"); e.x = x0 + q[1] * k * (2.0 if q[2 + i] == "lash" else 1.0); e.facing = -1; e.start(gw, q[2 + i]); await ticks(maxi(4, e.windup - 6)); await shot("51_%s_%s_%d" % [q[0], role, 2 + i * 2])
						await until(func(): return e.state == "strike", 60); await ticks(3); await shot("51_%s_%s_%d" % [q[0], role, 3 + i * 2]); await until(func(): return not e.state in ["strike", "windup"], 90); e.cooldown = 900
			var m = await put.call("moth", 50.0, "normal"); m.y = 214.0; m.set_state("shed"); await ticks(26); await shot("52_moth"); await ticks(50); await shot("52_shed"); check(gw.garden.clouds.size() == 1, "the moth sheds dust"); gp.x = gw.garden.clouds[0].x + 8.0; await ticks(60); await shot("52_rot"); check(gp.rot > 5.0, "it rots him (%d)" % gp.rot)
			var b = await put.call("briar", 150.0, "normal"); b.set_state("call"); await ticks(36); await shot("53_calls"); await ticks(48); await shot("53_thorns")
			var so = await put.call("sower", 190.0, "normal"); so.set_state("throw"); await ticks(34); await shot("54_throws"); await ticks(20); await shot("54_seeds"); await ticks(50); await shot("54_pods"); check(gw.garden.pods.size() > 0, "seeds become puffballs"); so.die(gw, 1, false); await ticks(60); await shot("54_burst")
			gw.garden.pods[0].swell = 0; await ticks(33); await shot("55_swells"); await ticks(20); await shot("55_puff"); gw.garden.spark(gw, gw.garden.clouds[0].x, 300.0); await ticks(4); await shot("55_burns"); check(gw.garden.clouds.size() < 3, "dust burns")
			var sm = await put.call("strawman", 170.0, "normal"); sm.set_state("hang"); gw.garden.hedge(x0 + 60.0, 40.0, 304.0, -1); var g = gw.spawn("graft", x0 - 100.0, 304.0, "buried", "normal"); g.x = x0 - 150.0; gw.garden.sow(x0 - 60.0, 304.0, "pods"); await ticks(150); await shot("56_things")
		"halls6": # three looks into every hall of the gardens
			_garden_gear(s); s.deepest = 60
			for id: int in [51, 52, 53, 54, 55, 56, 57, 58, 59, 33]:
				main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
				for i in 3:
					main.world.player.x = main.world.level.chest_x * (0.2 + i * 0.35); main.world.player.y = 304.0; await ticks(50); await shot("hall%d_%d" % [id, i])
		"gardener": # the Rotting Gardener
			_garden_gear(s); s.deepest = 60; main.go(60); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000
			gp.x = 450.0; await ticks(50); await shot("60_digs"); gp.x = 520.0; await ticks(75); await shot("60_wakes"); check(main.ui.boss == g, "his name appears"); await ticks(50)
			var quiet := func(): g.cooldown = 900; g.water_wait = 9999; g.sow_wait = 9999; g.dig_wait = 9999; g.plant_wait = 9999; g.throw_wait = 9999; g.fruit_wait = 9999; main.ui.toasts.clear(); main.ui.banner_t = 0
			for name: String in ["mow", "reap", "fell", "kick"]:
				quiet.call(); gp.x = 600.0; gp.vx = 0.0; g.x = 690.0 if name != "kick" else 650.0; g.facing = -1; g.set_state("chase"); g.start(gw, name); await ticks(g.windup - 5); await shot("61_%s_up" % name); await until(func(): return g.state == "strike", 60); await ticks(3); await shot("61_" + name); await ticks(40)
			for q: Array in [["water", 56], ["sow", 40], ["dig", 100], ["shake", 85], ["throw", 60], ["rooted", 130]]:
				quiet.call(); gp.x = 560.0; gp.y = 304.0; g.x = 740.0; g.facing = -1; g.phase = 3; g.set_state(q[0])
				if q[0] == "rooted": g.flowers = [{"x": 480.0, "t": 0, "hp": 2, "still": 0}, {"x": 900.0, "t": 0, "hp": 2, "still": 0}]
				await ticks(q[1]); await shot("62_" + q[0]); await ticks(90)
			g.open_ticks = 200; g.open(gw); await ticks(40); await shot("63_open")
		"again60": # The Garden
			_garden_gear(s); s.deepest = 60; main.go(60); await ticks(30); var w2 = main.world; var p2 = w2.player; var e2 = w2.enemies[0]; p2.safe = 1000000; p2.x = e2.x - 150.0
			await until(func(): return main.ui.boss == e2, 200); await ticks(60); main.ui.banner_t = 0; e2.set_state("chase"); e2.hp = 1.0; e2.take_hit(w2, 99999.0, 1); await ticks(50); await shot("65_a_falls"); check(e2.state == "fallen" and main.ui.boss == null, "it looks like the end")
			await until(func(): return e2.state == "rises", 200); await ticks(30); await shot("65_b_grows"); await ticks(50); await shot("65_c_stands"); check(main.ui.boss == e2 and e2.phase == 4, "the tree gets up"); await until(func(): return e2.state == "chase", 100); main.ui.banner_t = 0; main.ui.toasts.clear()
			for name: String in ["low", "high", "slam"]:
				e2.cooldown = 900; p2.x = 560.0; p2.vx = 0.0; e2.x = 690.0 if name != "slam" else 640.0; e2.facing = -1; e2.set_state("chase"); e2.start(w2, name); await ticks(e2.windup - 5); await shot("66_%s_up" % name); await until(func(): return e2.state == "strike", 70); await ticks(4); await shot("66_" + name); await ticks(50)
			for q: Array in [["dig", 84], ["shake", 90], ["feast", 44], ["feast", 54]]:
				e2.cooldown = 900; e2.dig_wait = 9999; e2.fruit_wait = 9999; e2.feast_wait = 9999; p2.x = 560.0; e2.x = 700.0; e2.facing = -1; e2.set_state(q[0]); await ticks(q[1]); await shot("67_%s_%d" % [q[0], q[1]]); await ticks(60)
			e2.walls = [500.0, 900.0]; p2.x = 530.0; e2.x = 720.0; await ticks(50); await shot("67_walls"); e2.open_ticks = 200; e2.open(w2); await ticks(30); await shot("67_open")
			e2.hp = 1.0; e2.set_state("chase"); e2.take_hit(w2, 99999.0, 1); await ticks(50); await shot("68_dead"); check(e2.state == "dead" and s.chest == "ready", "now it is dead")
		"forge_striker", "forge_thrall", "forge_clinker", "forge_bellows", "forge_hollow", "forge_rest": # who works in the Ember Forge
			_forge_gear(s); s.deepest = 70; main.go(66); await ticks(40); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; gw.enemies.clear(); gp.safe = 1000000
			var x0: float = flat(gw.level.chest_x - 330.0, 110.0) - 40.0
			var put := func(who: String, far: float, role: String):
				gw.enemies.clear(); gp.x = x0; gp.y = 304.0; gp.vx = 0.0; gp.facing = 1; var e = gw.spawn(who, x0 + far, 304.0, "idle", role, 3); e.facing = -1; e.cooldown = 900; return e
			for q: Array in [["striker", 46.0, "swing", "over"], ["thrall", 44.0, "round", "butt"], ["clinker", 26.0, "claw", "pounce"], ["bellows", 48.0, "belly", "stomp"], ["hollow", 50.0, "cut", "cleave"]]:
				if "forge_" + q[0] != part: continue
				for role: String in ["normal", "elite"]:
					var k := 1.0 if role == "normal" else 1.5
					var e = await put.call(q[0], q[1] * k, role); await ticks(30); await shot("71_%s_%s_1" % [q[0], role])
					for i in 2:
						e.set_state("chase"); e.x = x0 + q[1] * k * (2.0 if q[2 + i] == "pounce" else 1.0); e.facing = -1; if e.has_method("hot"): e.glow = 200 * i
						e.start(gw, q[2 + i]); await ticks(maxi(4, e.windup - 6)); await shot("71_%s_%s_%d" % [q[0], role, 2 + i * 2])
						await until(func(): return e.state in ["strike", "leap"], 60); await ticks(3); await shot("71_%s_%s_%d" % [q[0], role, 3 + i * 2]); await until(func(): return not e.state in ["strike", "windup", "leap"], 90); e.cooldown = 900
			if part != "forge_rest": pass
			else: await _forge_rest(gw, gp, put)
		"halls7a", "halls7b", "halls7c": # three looks into every hall of the forge
			_forge_gear(s); s.deepest = 70
			for id: int in {"a": [61, 62, 63], "b": [64, 65, 66], "c": [67, 68, 69]}[part[-1]]:
				main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
				for i in 3:
					main.world.player.x = main.world.level.chest_x * (0.2 + i * 0.35); main.world.player.y = 304.0; await ticks(50); await shot("hall%d_%d" % [id, i])
		"iron62", "iron63", "iron64", "iron65", "iron67", "iron68", "iron69", "iron70": # what the forge itself does
			_forge_gear(s); s.deepest = 70
			for id: int in [part.right(2).to_int()]:
				main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); var iw = main.world; iw.player.safe = 1000000; iw.enemies.clear()
				for q: Dictionary in iw.forge.pours.slice(0, 1):
					iw.player.x = q.x - 70.0; iw.player.y = q.y; await until(func(): return iw.forge.flow(q, iw.ticks) == 30, 900); await shot("iron%d_drips" % id); await ticks(36); await shot("iron%d_pours" % id); await ticks(50); await shot("iron%d_hot" % id)
				for q: Dictionary in iw.forge.hammers.slice(0, 1):
					iw.player.x = q.x - 90.0; iw.player.y = q.y; await ticks(40)
					if q.pull >= 0.0: q.t = 0
					await until(func(): return iw.forge.beat(q, iw.ticks) == 20, 900); await shot("iron%d_shakes" % id); await ticks(24); await shot("iron%d_falls" % id); await ticks(60); await shot("iron%d_rises" % id)
				for q: Dictionary in iw.forge.belts.slice(0, 1):
					iw.player.x = q.x + 60.0; iw.player.y = q.y - 2.0; await ticks(40); await shot("iron%d_belt" % id)
				for q: Dictionary in iw.level.get("pits", []).filter(func(o): return o.get("iron", false)).slice(0, 1):
					iw.player.x = q.x - 26.0; iw.player.y = iw.level.get("ground", 304.0); await ticks(50); await shot("iron%d_pit" % id)
				var lifts: Array = iw.terrain.movers.filter(func(o): return o.kind == "chain" or o.get("look", "") == "ladle")
				for m: Dictionary in lifts.slice(0, 1):
					iw.player.x = m.x + m.w * 0.5; iw.player.y = m.y - 2.0; await ticks(70); await shot("iron%d_lift" % id)
				for q: Dictionary in iw.forge.lavas.slice(0, 1):
					iw.player.x = q.x + 80.0; iw.player.y = q.low - 60.0; iw.player.hp = 1e6; q.t = 0; await ticks(150); iw.player.hp = 1e6; await shot("iron%d_rises" % id)
		"smith", "smith_more": # the Chained Smith
			_forge_gear(s); s.deepest = 70; main.go(70); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000
			gp.x = g.x - 330.0; await ticks(50); await shot("70_works"); gp.x = g.x - 150.0; await until(func(): return g.state != "sleep", 200); await ticks(40); await shot("70_wakes"); await until(func(): return main.ui.boss == g, 200); check(main.ui.boss == g, "his name appears"); await ticks(50)
			var quiet := func(): g.cooldown = 900; g.drag_wait = 9999; g.ring_wait = 9999; g.sweep_wait = 9999; g.whirl_wait = 9999; main.ui.toasts.clear(); main.ui.banner_t = 0; gw.enemies.assign([g])
			var mid: float = gw.level.width * 0.5
			for name: String in ["swing", "back", "over", "kick", "sweep", "high"] if part == "smith" else []:
				quiet.call(); gp.x = mid; gp.vx = 0.0; g.x = mid + (70.0 if name != "kick" else 46.0); g.facing = -1; g.set_state("chase"); g.start(gw, name); await ticks(g.windup - 5); await shot("76_%s_up" % name); await until(func(): return g.state == "strike", 60); await ticks(3); await shot("76_" + name); await ticks(40)
			for q: Array in [["drag", 30], ["drag", 48], ["anvil", 40], ["anvil", 98], ["whirl", 30], ["whirl", 40], ["whirl", 48], ["whirl", 60], ["whirl", 120], ["ring", 40]] if part != "smith" else []:
				quiet.call(); gp.x = mid; gp.y = 304.0; g.x = mid + 130.0; g.facing = -1; g.phase = 3; g.anvil.x = mid - 60.0 if q[0] == "drag" else g.x + 70.0; g.set_state(q[0]); await ticks(q[1]); await shot("77_%s_%d" % q); await ticks(90)
			g.open_ticks = 200; g.set_state("chase"); g.open(gw); await ticks(40); await shot("78_open"); g.set_state("chase"); quiet.call(); g.glow = 200; await ticks(20); await shot("78_glows")
		"again70": # The Masterpiece
			_forge_gear(s); s.deepest = 70; main.go(70); await ticks(30); var w2 = main.world; var p2 = w2.player; var e2 = w2.enemies[0]; p2.safe = 1000000; p2.x = e2.x - 150.0
			await until(func(): return main.ui.boss == e2, 300); await ticks(60); main.ui.banner_t = 0; e2.set_state("chase"); e2.hp = 1.0; e2.take_hit(w2, 99999.0, 1); await ticks(50); await shot("79_a_falls"); check(e2.state == "fallen" and main.ui.boss == null, "it looks like the end")
			await until(func(): return e2.state == "rises", 300); await ticks(30); await shot("79_b_grows"); await ticks(50); await shot("79_c_stands"); check(main.ui.boss == e2 and e2.phase == 4, "the armor gets up"); await until(func(): return e2.state == "chase", 100); main.ui.banner_t = 0; main.ui.toasts.clear()
			var mid2: float = w2.level.width * 0.5
			var calm := func(): e2.cooldown = 900; e2.spit_wait = 9999; e2.call_wait = 9999; e2.jump_wait = 9999; e2.heat = 30.0; p2.x = mid2 - 40.0; p2.y = 304.0; p2.vx = 0.0; e2.facing = -1; main.ui.toasts.clear(); w2.enemies.assign([e2])
			for name: String in ["arm", "hook", "fists"]:
				calm.call(); e2.x = mid2 + 60.0; e2.set_state("chase"); e2.start(w2, name); await ticks(e2.windup - 5); await shot("80_%s_up" % name); await until(func(): return e2.state == "strike", 70); await ticks(4); await shot("80_" + name); await ticks(50)
			for q: Array in [["burst", 30], ["burst", 66], ["burst", 80], ["spit", 38], ["spit", 56], ["call", 50], ["crouch", 20], ["crouch", 50]]:
				calm.call(); e2.x = mid2 + 110.0; e2.set_state(q[0]); await ticks(q[1]); await shot("81_%s_%d" % q); await ticks(80)
			calm.call(); e2.set_state("chase"); e2.open_ticks = 200; e2.open(w2); await ticks(30); await shot("82_open"); e2.set_state("chase"); e2.heat = 95.0; await ticks(6); await shot("82_hot")
			e2.hp = 1.0; e2.heat = 10.0; e2.set_state("chase"); e2.take_hit(w2, 99999.0, 1); await ticks(60); await shot("83_dead"); check(e2.state == "dead" and s.chest == "ready", "now it is dead")
		"book_scribe", "book_inkling", "book_folio", "book_lector", "book_binder", "book_snuffer", "book_rest": # who reads in the Black Library
			_library_gear(s); s.deepest = 80; main.go(75); await ticks(40); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; gw.enemies.clear(); gp.safe = 1000000; gw.library.cases.clear()
			var x0: float = flat(gw.level.chest_x - 330.0, 110.0) - 40.0
			var put := func(who: String, far: float, role: String):
				gw.enemies.clear(); gw.library.lines.clear(); gw.library.seals.clear(); gp.x = x0; gp.y = 304.0; gp.vx = 0.0; gp.facing = 1; var e = gw.spawn(who, x0 + far, 304.0, "idle", role, 3); e.facing = -1; e.cooldown = 900; return e
			for q: Array in [["scribe", 56.0, "stab", "stroke"], ["inkling", 28.0, "claw", "pounce"], ["folio", 60.0, "", ""], ["lector", 34.0, "slap", ""], ["binder", 46.0, "snip", "press"], ["snuffer", 66.0, "reach", "cap"]]:
				if "book_" + q[0] != part: continue
				for role: String in ["normal", "elite"]:
					var k := 1.0 if role == "normal" else 1.5
					var e = await put.call(q[0], q[1] * k, role)
					if q[0] == "folio": e.y = 250.0
					await ticks(30); await shot("91_%s_%s_1" % [q[0], role])
					for i in 2:
						if q[2 + i] == "": continue
						e.set_state("chase"); e.x = x0 + q[1] * k * (2.4 if q[2 + i] == "pounce" else 1.0); e.facing = -1
						e.start(gw, q[2 + i]); await ticks(maxi(4, e.windup - 6)); await shot("91_%s_%s_%d" % [q[0], role, 2 + i * 2])
						await until(func(): return e.state in ["strike", "leap"], 60); await ticks(3); await shot("91_%s_%s_%d" % [q[0], role, 3 + i * 2]); await until(func(): return not e.state in ["strike", "windup", "leap"], 90); e.cooldown = 900
					e.set_state("chase"); e.die(gw, 1, false); await ticks(26); await shot("91_%s_%s_9" % [q[0], role])
			if part == "book_rest": await _book_rest(gw, gp, put)
		"halls8a", "halls8b", "halls8c": # three looks into every hall of the library
			_library_gear(s); s.deepest = 80
			for id: int in {"a": [71, 72, 73], "b": [74, 75, 76], "c": [77, 78, 79]}[part[-1]]:
				main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
				for i in 3:
					main.world.player.x = flat(main.world.level.chest_x * (0.2 + i * 0.35), 40.0); main.world.player.y = 304.0; await ticks(50); await shot("hall%d_%d" % [id, i])
		"ink71", "ink72", "ink73", "ink74", "ink75", "ink76", "ink77", "ink78", "ink79", "ink80": # what the library itself does
			_library_gear(s); s.deepest = 80
			var id := part.right(2).to_int(); main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); var iw = main.world; var ip = iw.player; ip.safe = 1000000; iw.enemies.clear(); var lib = iw.library
			for q: Dictionary in lib.lamps.slice(0, 1):
				ip.x = q.x - 40.0; ip.y = q.y; q.lit = 0; await ticks(50); await shot("ink%d_lamp_out" % id); q.lit = 1200; await ticks(20); await shot("ink%d_lamp_lit" % id)
			for q: Dictionary in lib.inks.slice(0, 1):
				ip.x = q.x; ip.y = q.y; await ticks(40); await shot("ink%d_ink" % id)
			for q: Dictionary in lib.cases.slice(0, 1):
				ip.x = q.x - q.dir * 60.0; ip.y = q.y; await ticks(40); await shot("ink%d_case" % id); q.shake = 0.8; await ticks(4); await shot("ink%d_case_shakes" % id); q.t = 0; await ticks(22); await shot("ink%d_case_leans" % id); await ticks(12); await shot("ink%d_case_falls" % id); await ticks(50); await shot("ink%d_case_lies" % id)
			for q: Dictionary in lib.bells.slice(0, 1):
				ip.x = q.x - 30.0; ip.y = q.y; await ticks(40); await shot("ink%d_bell" % id)
			for kind: String in ["book", "wave"]:
				for q: Dictionary in iw.terrain.movers.filter(func(o): return o.kind == kind).slice(0, 1):
					for i in 4:
						for j in 80: # he hangs in the air and looks
							ip.x = q.x0 + q.w * 0.5; ip.y = q.y - 30.0; ip.vy = 0.0; await ticks(1)
						await shot("ink%d_%s_%d" % [id, kind, i])
			for q: Dictionary in iw.level.get("winds", []).filter(func(o): return o.has("lift")).slice(0, 1):
				ip.x = q.x + q.w * 0.5; ip.y = 60.0; ip.vy = 0.0; await ticks(6); await shot("ink%d_whirl" % id)
			for q: Dictionary in iw.level.get("ladders", []).filter(func(o): return o.has("far")).slice(0, 1):
				ip.x = q.x; ip.y = q.top + 40.0; await ticks(6); await shot("ink%d_ladder" % id)
		"archivist", "archivist_more": # the Blind Archivist
			_library_gear(s); s.deepest = 80; main.go(80); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000; var lib = gw.library
			gp.x = g.x - 330.0; await ticks(50); await shot("100_reads"); gp.x = g.x - 150.0; await until(func(): return g.state != "sleep", 200); await ticks(40); await shot("100_wakes"); await until(func(): return main.ui.boss == g, 200); check(main.ui.boss == g, "his name appears"); await ticks(50)
			var quiet := func(): g.cooldown = 900; g.write_wait = 9999; g.book_wait = 9999; g.name_wait = 9999; lib.lines.clear(); lib.seals.clear(); main.ui.toasts.clear(); main.ui.banner_t = 0; gw.enemies.assign([g])
			var mid: float = gw.level.width * 0.5
			for name: String in ["stab", "twice", "sweep", "stamp", "grope"] if part == "archivist" else []:
				quiet.call(); gp.x = mid; gp.vx = 0.0; g.x = mid + 86.0; g.facing = -1; g.set_state("chase"); g.start(gw, name); await ticks(g.windup - 5); await shot("101_%s_up" % name); await until(func(): return g.state == "strike", 60); await ticks(3); await shot("101_" + name); await ticks(40)
			for q: Array in [["listen", 30], ["write", 50], ["write", 96], ["books", 40], ["books", 62], ["name", 70], ["name", 122]] if part != "archivist" else []:
				quiet.call(); gp.x = mid; gp.y = 304.0; g.x = mid + 140.0; g.facing = -1; g.phase = 3; g.there = mid; g.knows = false; g.set_state(q[0]); await ticks(q[1]); await shot("102_%s_%d" % q); await ticks(90)
			g.open_ticks = 200; g.set_state("chase"); g.open(gw); await ticks(40); await shot("103_open"); quiet.call(); g.set_state("chase"); g.bell_x = g.x; g.set_state("maddened"); await ticks(8); await shot("103_mad"); await until(func(): return g.state == "open", 200); await ticks(10); await shot("103_stuck")
		"again80": # The Thousand Eyes
			_library_gear(s); s.deepest = 80; main.go(80); await ticks(30); var w2 = main.world; var p2 = w2.player; var e2 = w2.enemies[0]; p2.safe = 1000000; p2.x = e2.x - 150.0
			await until(func(): return main.ui.boss == e2, 300); await ticks(60); main.ui.banner_t = 0; e2.set_state("chase"); e2.hp = 1.0; e2.take_hit(w2, 99999.0, 1); await ticks(50); await shot("104_a_falls"); check(e2.state == "fallen" and main.ui.boss == null, "it looks like the end")
			await until(func(): return e2.state == "rises", 300); await ticks(30); await shot("104_b_grows"); await ticks(50); await shot("104_c_stands"); check(main.ui.boss == e2 and e2.phase == 4, "the ink gets up"); await until(func(): return e2.state == "chase", 100); main.ui.banner_t = 0; main.ui.toasts.clear()
			var mid2: float = w2.level.width * 0.5
			var calm := func(): e2.cooldown = 900; e2.gaze_wait = 9999; e2.arms_wait = 9999; e2.sink_wait = 9999; e2.dry_wait = 9999; p2.x = mid2 - 40.0; p2.y = 304.0; p2.vx = 0.0; e2.facing = -1; main.ui.toasts.clear(); w2.library.seals.clear(); w2.enemies.assign([e2])
			for name: String in ["arm", "lash", "crash"]:
				calm.call(); e2.x = mid2 + 70.0; e2.set_state("chase"); e2.start(w2, name); await ticks(e2.windup - 5); await shot("105_%s_up" % name); await until(func(): return e2.state == "strike", 70); await ticks(4); await shot("105_" + name); await ticks(50)
			for q: Array in [["gaze", 40], ["gaze", 70], ["arms", 70], ["arms", 110], ["sink", 22], ["under", 14], ["erupt", 20], ["erupt", 36], ["erupt", 60]]:
				calm.call(); e2.x = mid2 + 110.0; e2.set_state(q[0]); await ticks(q[1]); await shot("106_%s_%d" % q); await ticks(80)
			calm.call(); e2.set_state("chase"); e2.dry_wait = 0; e2.x = w2.library.lamps[0].x; p2.x = e2.x - 90.0; w2.library.lamps[0].lit = 900; await ticks(12); await shot("107_dries"); await ticks(30); await shot("107_open")
			e2.hp = 1.0; e2.set_state("chase"); e2.take_hit(w2, 99999.0, 1); await ticks(60); await shot("108_dead"); check(e2.state == "dead" and s.chest == "ready", "now it is dead")
		"holy_penitent", "holy_thurifer", "holy_seraph", "holy_votary", "holy_templar", "holy_bishop", "holy_rest": # who prays in the Blood Cathedral
			_holy_gear(s); s.deepest = 90; main.go(85); await ticks(40); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; gw.enemies.clear(); gp.safe = 1000000; gw.cathedral.censers.clear(); gw.cathedral.roses.clear()
			var x0: float = flat(gw.level.chest_x - 330.0, 110.0) - 40.0
			var put := func(who: String, far: float, role: String):
				gw.enemies.clear(); gw.cathedral.verses.clear(); gw.shots.clear(); gp.x = x0; gp.y = 304.0; gp.vx = 0.0; gp.facing = 1; var e = gw.spawn(who, x0 + far, 304.0, "idle", role, 3); e.facing = -1; e.cooldown = 900; return e
			for q: Array in [["penitent", 48.0, "lash", "back"], ["thurifer", 74.0, "round", "above"], ["seraph", 60.0, "", ""], ["votary", 60.0, "scream", ""], ["templar", 62.0, "cleave", "fall"], ["bishop", 54.0, "staff", "turn"]]:
				if "holy_" + q[0] != part: continue
				for role: String in ["normal", "elite"]:
					var k := 1.0 if role == "normal" else 1.4
					var e = await put.call(q[0], q[1] * k, role)
					if q[0] == "seraph": e.y = 230.0
					await ticks(30); await shot("111_%s_%s_1" % [q[0], role])
					for i in 2:
						if q[2 + i] == "": continue
						e.set_state("chase"); e.x = x0 + q[1] * k; e.facing = -1
						e.start(gw, q[2 + i]); await ticks(maxi(4, e.windup - 6)); await shot("111_%s_%s_%d" % [q[0], role, 2 + i * 2])
						await until(func(): return e.state in ["strike", "leap"], 60); await ticks(3); await shot("111_%s_%s_%d" % [q[0], role, 3 + i * 2]); await until(func(): return not e.state in ["strike", "windup", "leap"], 90); e.cooldown = 900
					e.set_state("chase"); e.die(gw, 1, false); await ticks(26); await shot("111_%s_%s_9" % [q[0], role])
			if part == "holy_rest": await _holy_rest(gw, gp, put)
		"halls10a", "halls10b", "halls10c": # and into every hall of the dead
			_dead_gear(s); s.deepest = 100
			for id: int in {"a": [91, 92, 93], "b": [94, 95, 96], "c": [97, 98, 99]}[part[-1]]:
				main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
				for i in 3:
					main.world.player.x = flat(main.world.level.chest_x * (0.15 + i * 0.35), 40.0); main.world.player.y = 304.0; await ticks(60); main.ui.toasts.clear(); await shot("hall%d_%d" % [id, i])
		"throne91", "throne92", "throne93", "throne94", "throne95", "throne96", "throne97", "throne98", "throne99": # the way to the ghost of a boss, and back
			_dead_gear(s); s.deepest = 100; var id := part.right(2).to_int(); main.go(id); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var hw = main.world; hw.enemies = hw.enemies.filter(func(e): return e.x < 500.0); hw.player.safe = 1000000
			hw.player.x = hw.level.door_x; hw.player.y = 304.0; await ticks(30); check(main.ui.prompt.begins_with("Locked. The throne"), "the throne keeps the door"); await tap("use", 10); check(not main.door_open, "and it does not open")
			hw.player.x = hw.level.throne_x - 90.0; await ticks(60); await shot("130_%d_throne" % id); hw.player.x = hw.level.throne_x; await ticks(6); check(main.ui.prompt == "[E] Touch the throne", "it can be touched"); hw.player.hp -= 100.0; var life: float = hw.player.hp
			await tap("use", 20); await shot("130_%d_green" % id); await ticks(60); var aw = main.world; check(aw != hw and aw.level.get("of", 0) == id and absf(aw.player.hp - life) < 40.0, "he is in the old room, with his wounds"); aw.player.safe = 1000000
			await shot("131_%d_arrives" % id); var boss = aw.enemies.filter(func(e): return e.role == "boss")[0]; check(boss.ghost, "a ghost sits there")
			aw.player.x = boss.x - 170.0 * signf(boss.x - 100.0); await until(func(): return main.ui.boss == boss, 500); main.ui.banner_t = 0; check(main.ui.boss == boss, "it wakes up"); await ticks(70); main.ui.toasts.clear(); await shot("131_%d_fights" % id); await ticks(60); await shot("131_%d_fights2" % id)
			boss.set_state("chase"); boss.hp = 1.0; boss.take_hit(aw, 999999.0, 1)
			await until(func(): return boss.state == "dead" or boss.state == "chase", 500)
			if boss.state != "dead":
				main.ui.banner_t = 0; await ticks(70); await shot("132_%d_again" % id); boss.set_state("chase"); boss.hp = 1.0; boss.take_hit(aw, 999999.0, 1)
			await until(func(): return boss.state == "dead", 200); await ticks(40); await shot("132_%d_dead" % id); check(s.throne and main.door_open and main.chest == null, "its throne is free")
			var lies: int = s.ground.size(); main.ui.banner_t = 0; aw.player.x = aw.level.door_x; aw.player.y = 304.0; await ticks(30); check(main.ui.prompt == "[E] Back to the throne", "the way back"); await tap("use", 90)
			check(main.world == hw and absf(hw.player.x - hw.level.throne_x) < 60.0 and main.door_open, "back in the hall, and its door is open"); check(main.loot.list.size() == lies, "what the ghost left lies here"); await ticks(50); await shot("133_%d_back" % id)
			hw.player.x = hw.level.door_x; await ticks(10); check(main.ui.prompt == "[E] Climb", "he can climb")
		"souls10": # what is left of a ghost
			_dead_gear(s); s.deepest = 100; main.go(94); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; gp.safe = 1000000; var count: int = s.kills_left
			var a = gw.enemies[0]; gw.enemies.assign([a]); gp.x = a.x - 90.0; await ticks(20); await shot("134_ghost"); a.take_hit(gw, 999999.0, 1); await ticks(12); await shot("134_falls"); check(s.kills_left == count and gw.souls.size() == 1, "it is not over"); await ticks(50); await shot("134_soul")
			await until(func(): return gw.souls.is_empty(), 500); await ticks(8); await shot("134_rises"); await ticks(20); await shot("134_risen"); var b = gw.enemies[-1]; check(b.alive() and b.rested and s.kills_left == count, "it stands up again"); b.take_hit(gw, 999999.0, 1); await ticks(5); check(s.kills_left == count - 1, "a second time is enough")
			var c = gw.spawn("deserter", gp.x + 80.0, 304.0, "idle"); await ticks(5); c.take_hit(gw, 999999.0, 1); await ticks(20); gp.x = gw.souls[0].x; gp.y = gw.souls[0].y + 12.0; await ticks(6); await shot("134_rest"); check(gw.souls.is_empty() and s.kills_left == count - 2, "he lays it to rest")
			for id: int in [91, 95, 97]: # the road that is only there in the light
				main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear()
				var roads: Array = main.world.terrain.movers.filter(func(m): return m.kind == "lantern")
				if roads.is_empty(): continue
				main.world.enemies.clear(); main.world.player.safe = 1000000; main.world.player.x = roads[0].x0 - 60.0; main.world.player.y = roads[0].y0 + 60.0; await ticks(100); await shot("135_%d_road" % id); await ticks(110); await shot("135_%d_road2" % id)
		"king100", "king100_more": # the Death King
			_dead_gear(s); s.deepest = 100; main.go(100); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000
			if part == "king100":
				gp.x = 300.0; await ticks(50); await shot("140_place"); gp.x = g.x - 420.0; await ticks(60); await shot("140_digs"); await ticks(40); await shot("140_digs2")
			gp.x = g.x - 260.0; await until(func(): return g.state != "digs", 200); await ticks(66); await shot("140_wakes"); await until(func(): return main.ui.boss == g, 200); check(main.ui.boss == g, "his name appears"); await ticks(20); await shot("140_name"); await ticks(50)
			var quiet := func(): g.graves.clear(); g.past.clear(); g.lights.clear(); g.cooldown = 900; g.stone_wait = 9999; g.bell_wait = 9999; g.throw_wait = 9999; gw.shots.clear(); main.ui.toasts.clear(); main.ui.banner_t = 0
			var mid := 780.0
			var set_up := func(far: float): quiet.call(); gp.x = mid; gp.y = 304.0; gp.vx = 0.0; gp.facing = 1; g.x = mid + far; g.facing = -1; g.set_state("chase"); await ticks(4)
			for name: String in ["reap", "back", "hand"] if part == "king100" else []:
				await set_up.call(130.0 if name != "hand" else 80.0); g.start(gw, name); await ticks(g.windup - 5); await shot("141_%s_up" % name); await until(func(): return g.state == "strike", 70); await ticks(3); await shot("141_" + name); await ticks(8); await shot("141_%s_after" % name); await ticks(40)
			if part == "king100":
				await set_up.call(190.0); g._fall(gw); await ticks(40); await shot("142_fall_up"); await ticks(23); await shot("142_fall"); gp.x = mid - 80.0; await ticks(26); await shot("142_grave"); check(g.graves.size() == 1, "a grave stays open")
				gp.x = g.graves[0].x; await until(func(): return gp.state == "webbed", 60); await ticks(5); await shot("142_buried"); await until(func(): return gp.state != "webbed", 400)
				await set_up.call(190.0); g.dig(gw, mid - 26.0); await ticks(24); g._fall(gw); await ticks(56); await shot("143_over_grave"); await until(func(): return g.state == "open", 40); await ticks(14); await shot("143_stuck"); check(g.stuck, "his shovel sticks"); await ticks(60)
				await set_up.call(330.0); g.set_state("scoop"); await ticks(46); await shot("144_scoop"); await ticks(30); await shot("144_clods"); await ticks(50)
			else:
				await set_up.call(230.0); g.phase = 2; g._moves(); g.hp = g.max_hp * 0.6; g.set_state("ring"); await ticks(40); await shot("145_ring"); await ticks(30)
				await set_up.call(230.0); g.set_state("stone"); await ticks(38); await shot("145_stone"); await ticks(60)
				for who: String in g.PAST:
					await set_up.call(330.0); g.past.append({"who": who, "x": mid - 90.0 if not who in ["widow", "captain"] else (mid if who == "widow" else mid - 200.0), "facing": 1, "t": 0, "struck": false}); await ticks(g.PAST[who][0] - 12); await shot("146_" + who); await ticks(15); await shot("146_%s_strikes" % who); await ticks(50)
				await set_up.call(230.0); g.phase = 3; g._moves(); g.hp = g.max_hp * 0.3; g.set_state("bell"); await ticks(34); await shot("147_bell"); await ticks(44); await shot("147_tombs"); await ticks(24); await shot("147_lands")
		"again100": # the Death King with his crown on, and the end
			_dead_gear(s); s.deepest = 100; main.go(100); await ticks(30); var w2 = main.world; var p2 = w2.player; var e2 = w2.enemies[0]; p2.safe = 1000000; p2.x = e2.x - 200.0
			await until(func(): return main.ui.boss == e2, 300); await ticks(60); main.ui.banner_t = 0; e2.set_state("chase"); e2.hp = 1.0; e2.take_hit(w2, 99999.0, 1); await ticks(60); await shot("150_a_falls"); check(e2.state == "fallen" and main.ui.boss == null, "it looks like the end")
			await until(func(): return e2.state == "rises", 300); await ticks(40); await shot("150_b_grows"); await ticks(56); await shot("150_c_stands"); check(main.ui.boss == e2 and e2.phase == 4, "it is you"); await until(func(): return e2.state == "chase", 100); main.ui.banner_t = 0; main.ui.toasts.clear()
			var mid2 := 780.0
			var calm := func(far: float): e2.graves.clear(); e2.past.clear(); e2.lights.clear(); w2.shots.clear(); e2.cooldown = 900; e2.stone_wait = 9999; e2.sink_wait = 9999; e2.lamp_wait = 9999; e2.furrow_wait = 9999; p2.x = mid2; p2.y = 304.0; p2.vx = 0.0; p2.facing = 1; e2.x = mid2 + far; e2.facing = -1; e2.set_state("chase"); main.ui.toasts.clear(); await ticks(3)
			for name: String in ["one", "two", "three"]:
				await calm.call(90.0); e2.start(w2, name); await ticks(e2.windup - 5); await shot("151_%s_up" % name); await until(func(): return e2.state == "strike", 70); await ticks(3); await shot("151_" + name); await ticks(30)
			await calm.call(180.0); e2.set_state("furrow"); await ticks(62); await shot("152_furrow"); await ticks(110)
			await calm.call(150.0); e2.set_state("sink"); await ticks(26); await shot("152_sinks"); await ticks(60); await shot("152_under"); await ticks(34); await shot("152_bursts"); await ticks(60)
			await calm.call(200.0); e2.set_state("lamps"); await ticks(70); await shot("153_light"); await ticks(28); await shot("153_hands"); await ticks(60)
			await calm.call(150.0); e2._fall(w2); await ticks(56); await shot("153_fall"); await ticks(60)
			await calm.call(60.0); e2.start(w2, "stomp"); await ticks(e2.windup - 6); await shot("153_stomp_up"); await until(func(): return e2.state == "strike", 70); await ticks(3); await shot("153_stomp"); await ticks(50)
			await calm.call(170.0); e2.blaze = false; e2.set_state("ignite"); await ticks(24); await shot("153_ignite_a"); await ticks(40); await shot("153_ignite_b"); await ticks(60)
			await calm.call(400.0); e2.set_state("chase"); await ticks(50); await shot("153_walks"); await ticks(20)
			await calm.call(100.0); e2.hp = 1.0; e2.take_hit(w2, 999999.0, 1); await ticks(70); await shot("154_dead"); check(e2.state == "dead" and s.chest == "ready" and main.door_open, "now it is quiet"); await ticks(330); main.ui.banner_t = 0; await shot("154_shovel")
			p2.x = w2.level.door_x; await ticks(10); check(main.ui.prompt == "[E] Go through", "the last door"); await tap("use", 200); await shot("155_end"); await ticks(360); await shot("155_end2"); await tap("ok", 60); check(main.world.level.id == 0, "the Village again")
		"halls9a", "halls9b", "halls9c": # three looks into every hall of the cathedral
			_holy_gear(s); s.deepest = 90
			for id: int in {"a": [81, 82, 83], "b": [84, 85, 86], "c": [87, 88, 89]}[part[-1]]:
				main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
				for i in 3:
					main.world.player.x = flat(main.world.level.chest_x * (0.2 + i * 0.35), 40.0); main.world.player.y = 304.0; await ticks(50); await shot("hall%d_%d" % [id, i])
		"hymn81", "hymn82", "hymn83", "hymn84", "hymn85", "hymn86", "hymn87", "hymn88", "hymn89", "hymn90": # what the cathedral itself does
			_holy_gear(s); s.deepest = 90
			var id := part.right(2).to_int(); main.go(id); await ticks(20); main.ui.banner_t = 0; main.ui.toasts.clear(); var hw = main.world; var hp = hw.player; hp.safe = 1000000; hw.enemies.clear(); var cat = hw.cathedral
			for q: Dictionary in cat.roses.slice(0, 1):
				if not cat.hymn: continue
				hp.x = q.x - 50.0; hp.y = q.y; await until(func(): return cat.at == 440, 700); await shot("hymn%d_a_quiet" % id); await until(func(): return cat.at == 596, 700); await shot("hymn%d_b_third" % id); await until(func(): return cat.at == cat.CHORD + 6, 700); await shot("hymn%d_c_chord" % id)
			for q: Dictionary in cat.chalices.slice(0, 1):
				hp.x = q.x - 26.0; hp.y = q.y; await ticks(40); await shot("hymn%d_cup" % id); cat.drink(hw, q); await ticks(20); await shot("hymn%d_cup_empty" % id)
			for q: Dictionary in cat.censers.slice(0, 2):
				hp.x = q.x - 70.0; hp.y = q.y + q.long + 34.0; await ticks(50); await shot("hymn%d_censer_%d" % [id, int(q.x)]); q.v = 3.0; q.hot = cat.HOT; await ticks(14); await shot("hymn%d_censer_%d_hot" % [id, int(q.x)])
			for kind: String in ["spoke", "pipe"]:
				for q: Dictionary in hw.terrain.movers.filter(func(o): return o.kind == kind or o.get("look", "") == kind).slice(0, 1):
					for i in 3:
						hp.x = q.x + q.w * 0.5; hp.y = q.y - 20.0; hp.vy = 0.0; await ticks(12); await shot("hymn%d_%s_%d" % [id, kind, i]); await ticks(60)
			for kind: String in ["heave", "cloth"]:
				for q: Dictionary in hw.level.get("ladders", []).filter(func(o): return o.has(kind)).slice(0, 1):
					hp.x = q.x; hp.y = q.top + 70.0; hp.ladder = q; hp.vx = 0.0; hp.vy = 0.0; hp.set_state("climb"); await ticks(6); await shot("hymn%d_%s" % [id, kind]); await ticks(24); await shot("hymn%d_%s_later" % [id, kind])
		"choir90", "choir90_more": # the Choir
			_holy_gear(s); s.deepest = 90; main.go(90); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000; var cat = gw.cathedral
			gp.x = g.x - 330.0; await ticks(50); await shot("120_sleeps"); gp.x = g.x - 150.0; await until(func(): return g.state != "sleep", 200); await ticks(40); await shot("120_wakes"); await until(func(): return main.ui.boss == g, 200); check(main.ui.boss == g, "their name appears"); await ticks(50)
			var quiet := func(): g.cooldown = 900; g.chord_wait = 9999; g.scream_wait = 9999; g.verse_wait = 9999; g.canon.clear(); cat.verses.clear(); cat.sung = -1; gw.shots.clear(); main.ui.toasts.clear(); main.ui.banner_t = 0
			var mid: float = gw.level.width * 0.5 + 120.0
			for name: String in ["sweep", "back", "hands", "pound"] if part == "choir90" else []:
				quiet.call(); gp.x = mid; gp.vx = 0.0; g.x = mid + 96.0; g.facing = -1; g.set_state("chase"); g.start(gw, name); await ticks(g.windup - 5); await shot("121_%s_up" % name); await until(func(): return g.state == "strike", 60); await ticks(3); await shot("121_" + name); await ticks(6); await shot("121_%s_after" % name); await ticks(40)
			if part == "choir90":
				quiet.call(); g.phase = 2; g._moves(); gp.x = mid; g.x = mid + 96.0; g.facing = -1; g.set_state("chase"); g.start(gw, "sweep"); await until(func(): return not g.canon.is_empty(), 90); g.set_state("chase"); g.cooldown = 900; await ticks(44); await shot("122_canon_comes"); await ticks(12); await shot("122_canon")
			for q: Array in [["chord", 40], ["scream", 50], ["scream", 86], ["verses", 60], ["verses", 90]] if part != "choir90" else []:
				quiet.call(); gp.x = mid - 60.0; gp.y = 304.0; g.x = mid + 100.0; g.facing = -1; g.phase = 3; g.set_state(q[0]); await ticks(q[1]); await shot("123_%s_%d" % q); await ticks(30)
			if part != "choir90":
				quiet.call(); g.set_state("chase"); cat.sung = cat.CHORD - 2; cat.at = cat.sung; await ticks(8); await shot("124_chord_burns"); quiet.call(); g.wary = 0; g.open_ticks = 135; g.censed(gw); await ticks(8); await shot("124_censed"); await ticks(40); await shot("124_open"); await ticks(110)
				quiet.call(); g.phase = 1; g.hp = g.max_hp * 0.6; g.set_state("chase"); g._next_phase(); await ticks(36); await shot("125_ring"); await ticks(20); await shot("125_roars")
		"again90": # The First Voice
			_holy_gear(s); s.deepest = 90; main.go(90); await ticks(30); var w2 = main.world; var p2 = w2.player; var e2 = w2.enemies[0]; p2.safe = 1000000; p2.x = e2.x - 150.0
			await until(func(): return main.ui.boss == e2, 300); await ticks(60); main.ui.banner_t = 0; e2.set_state("chase"); e2.hp = 1.0; e2.take_hit(w2, 99999.0, 1); await ticks(50); await shot("126_a_falls"); check(e2.state == "fallen" and main.ui.boss == null, "it looks like the end")
			await until(func(): return e2.state == "rises", 300); await ticks(30); await shot("126_b_grows"); await ticks(50); await shot("126_c_stands"); check(main.ui.boss == e2 and e2.phase == 4, "one voice is left"); await until(func(): return e2.state == "chase", 100); main.ui.banner_t = 0; main.ui.toasts.clear()
			var mid2: float = w2.level.width * 0.5
			var calm := func(): e2.cooldown = 900; e2.note_wait = 9999; e2.verse_wait = 9999; e2.glide_wait = 9999; e2.canon.clear(); w2.cathedral.verses.clear(); p2.x = mid2 - 40.0; p2.y = 304.0; p2.vx = 0.0; e2.facing = -1; main.ui.toasts.clear(); w2.enemies.assign([e2])
			for name: String in ["one", "two", "three", "glide"]:
				calm.call(); e2.x = mid2 + 40.0; e2.set_state("chase"); e2.start(w2, name); await ticks(e2.windup - 5); await shot("127_%s_up" % name); await until(func(): return e2.state == "strike", 70); await ticks(3); await shot("127_" + name); await ticks(50)
			for q: Array in [["note", 40], ["note", 84], ["note", 96], ["breath", 50], ["verses", 66]]:
				calm.call(); e2.x = mid2 + 110.0; e2.set_state(q[0]); await ticks(q[1]); await shot("128_%s_%d" % q); await ticks(60)
			calm.call(); e2.hp = 1.0; e2.set_state("chase"); e2.take_hit(w2, 99999.0, 1); await ticks(60); await shot("129_dead"); check(e2.state == "dead" and s.chest == "ready", "now it is quiet")
		"again20", "again30", "again40", "again50": # the second life of a boss
			var id := part.trim_prefix("again").to_int(); s.deepest = id
			if id == 50: _glass_gear(s)
			main.go(id); await ticks(30); var w2 = main.world; var p2 = w2.player; var e2 = w2.enemies[0]; p2.safe = 1000000; p2.x = e2.x - 150.0
			var pic := func(name: String): await shot("%s_%s" % [part, name])
			await until(func(): return main.ui.boss == e2, 200); await ticks(60); main.ui.banner_t = 0; e2.set_state("chase"); e2.hp = 1.0; e2.take_hit(w2, 99999.0, 1)
			check(e2.state == "fallen" and main.service.chest != "ready", "it falls"); await ticks(40); await pic.call("a_falls"); check(main.ui.boss == null, "it looks like the end")
			await until(func(): return e2.state == "rises", 200); await ticks(30); await pic.call("b_rises"); await ticks(55); await pic.call("c_stands"); check(main.ui.boss == e2 and e2.phase == 4, "it gets up")
			await until(func(): return e2.state == "chase", 100); main.ui.banner_t = 0; main.ui.toasts.clear(); await ticks(4)
			var place := func(state: String, far: float): p2.x = w2.level.width * 0.5; p2.y = 304.0; p2.vx = 0.0; p2.facing = 1; e2.x = p2.x + far; e2.facing = -1; e2.cooldown = 0; e2.set_state(state)
			if id == 20:
				await ticks(200); await place.call("count", 130.0); await ticks(80); await pic.call("d_one"); await ticks(55); await pic.call("e_two"); await ticks(51); await pic.call("f_three"); check(e2.state == "count", "he counts"); await ticks(20); await pic.call("g_empty"); check(e2.state == "open", "then he has nothing left")
				await place.call("walk", 180.0); await ticks(78); await pic.call("h_procession"); await ticks(40); await pic.call("i_procession")
			elif id == 30:
				await place.call("chase", 90.0); e2.start(w2, "slice"); await until(func(): return e2.state == "strike", 90); await ticks(3); await pic.call("d_slice")
				await place.call("crouch", 150.0); e2.hops = 2; await until(func(): return e2.state == "flop", 60); await ticks(16); await pic.call("e_jumps"); await until(func(): return e2.state != "flop", 90); await ticks(8); await pic.call("f_fire"); await until(func(): return e2.state == "open", 300); await ticks(20); await pic.call("g_open"); check(e2.state == "open", "three jumps, then her legs give way")
			elif id == 40:
				await place.call("chase", 80.0); e2.start(w2, "one")
				for blow: String in ["one", "two", "three", "four"]:
					await until(func(): return e2.state == "strike" and e2.act == blow, 120)
					if e2.act != blow: break
					await ticks(3); await pic.call("d_" + blow)
				await place.call("soar", 120.0); await ticks(24); await pic.call("e_up"); await ticks(70); await pic.call("f_gone"); await until(func(): return e2.state != "soar", 90); await ticks(4); await pic.call("g_lands")
				await place.call("march", 160.0); await ticks(110); await pic.call("h_march")
			else:
				await place.call("chase", 100.0); e2.start(w2, "sweep"); await until(func(): return e2.state == "strike", 90); await ticks(3); await pic.call("d_sweep")
				for who: String in ["widow", "abbot", "gristle", "captain"]:
					await place.call("recall", 170.0); e2.past.clear(); e2.cooldown = 900; e2.past.append({"who": who, "x": {"widow": p2.x, "abbot": p2.x - 92.0, "gristle": p2.x - 60.0, "captain": 30.0}[who], "facing": 1, "t": 0, "struck": false}); w2.emit("remembers", p2.x, 240.0)
					await ticks(e2.PAST[who][0] - 12); await pic.call("e_%s_1" % who); await ticks(17 if who != "captain" else 34); await pic.call("e_%s_2" % who); await ticks(60)
			e2.hp = 1.0; e2.set_state("chase"); e2.take_hit(w2, 99999.0, 1); await ticks(50); await pic.call("z_dead"); check(e2.state == "dead" and s.chest == "ready", "now it is dead")
		"abbot": # each move of the Drowned Abbot
			s.deepest = 20; s.gear.weapon = Items.make("weapon", "mace", 8); s.gear.armor = Items.make("armor", "drowned"); s.gear.shield = Items.make("shield", "round"); s.gear.cloak = Items.make("cloak", "weed")
			main.go(20); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var aw = main.world; var ap = aw.player; var a = aw.enemies[0]; ap.safe = 1000000
			ap.x = 330.0; await ticks(50); await shot("240_kneels"); check(a.state == "sleep", "he prays until you come near"); ap.x = 420.0; await ticks(75); await shot("241_wakes"); check(main.ui.boss == a, "his name appears"); await ticks(40)
			var pose := func(name: String, dist: float, at: int, pic: String):
				ap.x = 600.0; ap.vx = 0.0; ap.facing = 1; a.x = 600.0 + dist; a.facing = -1; a.set_state("chase"); a.start(name); await until(func(): return a.state == "strike", 90); await ticks(at); await shot(pic); a.cooldown = 500
			a.x = 690.0; a.facing = -1; a.start("swing"); ap.x = 600.0; await ticks(33); await shot("242_swing_back"); await pose.call("swing", 90.0, 3, "243_swing"); await pose.call("chain", 100.0, 5, "244_chain"); await pose.call("push", 40.0, 3, "245_push"); await pose.call("circle", 80.0, 30, "246_circle"); await ticks(60)
			a.hp = a.max_hp * 0.6; a._next_phase(); await ticks(60); await shot("247_bell"); check(a.phase == 2, "the second phase"); await ticks(230); check(ap.wet > 26.0, "the water rises (%d px)" % ap.wet)
			ap.x = 460.0; a.x = 640.0; a.cooldown = 500; a.set_state("hands"); await ticks(75); await shot("248_bubbles"); await ticks(25); await shot("249_hands"); check(not main.torches[1][0].visible and main.torches[0][0].visible, "half of the fires are out")
			a.set_state("chase"); a.cooldown = 900; ap.x = 490.0; ap.y = 304.0; ap.vx = 0.0; ap.facing = 1; await ticks(40); await tap("jump", 5); await tap("attack", 16); await shot("250_ring"); check(a.drained > 0, "the hero rings the great bell"); await ticks(100); check(ap.wet < 6.0, "and the water goes away (%d px)" % ap.wet)
			a.hp = a.max_hp * 0.14; a._next_phase(); await ticks(190); await shot("251_dark"); check(a.phase == 3 and not main.torches[0][0].visible, "his light is the last one"); a.x = 640.0; ap.x = 520.0; a.set_state("verse"); a.verse = true; await ticks(92); await shot("252_verse"); await until(func(): return a.state == "open", 160); await ticks(20); await shot("253_cough")
			a.lives = 0; a.take_hit(aw, 9999.0, 1); await ticks(30); await shot("254_dies"); await ticks(150); await shot("255_silent"); check(main.torches[0][0].visible, "the fires burn again")
		"souls": # what the Abbot learned later
			s.deepest = 20; s.gear.weapon = Items.make("weapon", "mace", 8); s.gear.armor = Items.make("armor", "drowned"); s.gear.shield = Items.make("shield", "round"); s.gear.cloak = Items.make("cloak", "weed")
			main.go(20); await ticks(30); var aw = main.world; var ap = aw.player; var a = aw.enemies[0]; ap.safe = 1000000; ap.x = 420.0; await ticks(130); main.ui.banner_t = 0; main.ui.toasts.clear()
			var still := func(): a.cooldown = 500; a.souls_wait = 9999; a.sink_wait = 9999; a.hands_wait = 9999
			still.call(); ap.x = 480.0; a.x = 640.0; a.set_state("souls"); await ticks(34); await shot("260_souls"); await ticks(34); await shot("261_circle"); check(aw.shots.size() == 3, "three souls circle him"); still.call(); ap.facing = 1
			await until(func(): return aw.shots.any(func(q): return q.wait == 0 and absf(q.x - ap.x) < 74.0), 200); await shot("262_soul_flies"); var had: float = a.hp; aw._send_back(aw.shots.filter(func(q): return q.wait == 0)[0]); await ticks(12); await shot("263_soul_back"); await until(func(): return a.hp < had, 90); check(a.hp < had, "a soul that is struck flies back and hurts him"); await ticks(2); await shot("264_soul_burst")
			aw.shots.clear(); a.hp = a.max_hp * 0.6; a._next_phase(); await ticks(330); still.call(); ap.x = 420.0; a.x = 600.0; a.set_state("sink"); await ticks(26); await shot("265_sinks"); await until(func(): return a.state == "under", 40); await ticks(24); await shot("266_under"); await until(func(): return a.state == "surge", 200); check(a.state == "surge", "he comes to the hero under the water"); await ticks(20); await shot("267_boils"); ap.x += 60.0; await until(func(): return a.state == "rise", 40); await ticks(5); await shot("268_rises")
			await ticks(80); still.call(); a.set_state("sink"); await until(func(): return a.state == "under", 60); aw.ring(); await until(func(): return a.state == "open", 160); await ticks(14); await shot("269_stranded"); check(a.state == "open", "the great bell leaves him on dry stones")
			a.hp = a.max_hp * 0.3; a._next_phase(); await ticks(100); still.call(); ap.x = 500.0; a.x = 590.0; a.facing = -1; a.start("swing"); await until(func(): return a.state == "strike", 60); await ticks(3); await shot("270_blow"); a.cooldown = 500; await ticks(30); await shot("271_ghost_ready"); await until(func(): return a.echoes.is_empty() or a.echoes[0].t >= a.ECHO + 3, 60); await shot("272_ghost_blow")
			a.set_state("hurt"); await ticks(6); await shot("273_hurt"); a.set_state("chase"); a.cooldown = 500; ap.x = 330.0; await ticks(60); await shot("274_walk")
		"abbot_fight": # the bot fights him to the end
			s.hero.merge(load("res://sim/hero.gd").grown("knight", 77), true)
			s.deepest = 20; s.gear.weapon = Items.make("weapon", "sword", 9); s.gear.armor = Items.make("armor", "drowned", 8); s.gear.helm = Items.make("helm", "knight", 8); s.gear.boots = Items.make("boots", "eelskin", 8); s.gear.gloves = Items.make("gloves", "iron", 8); bot.style = "roll"
			fast(true); main.autopilot = bot.input
			for attempt in 3:
				if main.world.cleared and main.world.level.id == 20: break
				main.go(20)
				for i in 60 * 150:
					await physics_frame
					if main.world.cleared or main.world.player.hp <= 0.0: break
			fast(false); main.autopilot = Callable()
			check(main.world.cleared and s.chest == "ready" and s.bosses == [20], "the Abbot can be killed (hp %d)" % main.world.player.hp)
			await ticks(200); await to(main.world.level.chest_x); await tap("use"); await shot("256_chest"); await tap("ok", 185); await tap("ok", 20); await to(main.world.level.door_x); await tap("use"); await shot("257_gate")
			main.go(19); await ticks(60); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000; await to(280.0); await shot("258_procession"); await to(360.0); await ticks(60); await shot("259_coffin_fell")
		"larder", "ovens": # two pictures of every kitchen floor
			s.deepest = 30; _cook_gear(s)
			for id: int in ([21, 22, 23, 24, 25] if part == "larder" else [26, 27, 28, 29]):
				main.go(id); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
				for k in 3:
					await to([500.0, 1120.0, 1700.0][k]); main.ui.banner_t = 0; main.ui.toasts.clear(); await shot("%d_floor%d_%s" % [300 + id, id, "abc"[k]])
		"cooks": # what each cook does
			s.deepest = 30; _cook_gear(s)
			var stand := func(id: int, kind: String, dist: float):
				main.go(id); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.enemies.clear(); main.world.player.safe = 1000000; main.world.player.x = old(1100.0); main.world.player.facing = 1
				var m = main.world.spawn(kind, old(1100.0) + dist, 304.0, "chase"); m.facing = -1; m.cooldown = 500; await ticks(40); m.x = old(1100.0) + dist; m.vx = 0.0; return m
			var m = await stand.call(22, "butcher", 150.0); m.set_state("hook"); await until(func(): return m.t > 50, 80); await shot("340_hook")
			main.world.player.safe = 0; await until(func(): return m.state == "pull", 60); check(m.state == "pull", "the hook catches the hero"); await ticks(8); await shot("341_pull"); main.world.player.safe = 1000000; main.world.player.hp = 200.0
			await until(func(): return m.state == "recover", 90); await ticks(8); await shot("342_stuck")
			m = await stand.call(21, "scullion", 130.0); m.set_state("throw"); await ticks(36); await shot("343_knife")
			m = await stand.call(24, "tallow", 60.0); main.world.add_grease(old(1150.0), 200.0, 900); m.start(main.world, "slam"); await until(func(): return m.state == "strike", 80); await ticks(3); await shot("344_slam"); m.ignite(main.world); await ticks(100); check(m.lit, "his wick burns"); await shot("345_burns"); main.world.player.x = old(1010.0); m.take_hit(main.world, 9999.0, 1); await ticks(42); await shot("346_burst")
			m = await stand.call(26, "stoker", 150.0); m.set_state("coal"); await ticks(50); await shot("347_coal"); await ticks(20); await shot("348_embers")
			m = await stand.call(25, "hound", 110.0); m.start(main.world, "lunge"); await until(func(): return m.state == "leap", 60); await ticks(12); await shot("349_lunge")
			main.go(23); main.world.enemies.clear(); main.world.player.safe = 1000000; main.world.player.x = old(1050.0); main.world.player.facing = 1; await ticks(50); main.ui.banner_t = 0; await until(func(): return main.world.heat.meat(main.world.heat.rails[1]).any(func(x): return absf(x - old(1092.0)) < 5.0), 200)
			await tap("attack", 20); check(main.world.heat.stop > 0, "a blow stops the rail"); await shot("350_rail")
		"gristle": # each move of Mother Gristle
			s.deepest = 30; _cook_gear(s); main.go(30); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000
			gp.x = 225.0; await ticks(50); await shot("360_stirs"); check(g.state == "sleep", "she stirs her pot until you come near"); gp.x = 420.0; await ticks(75); await shot("361_wakes"); check(main.ui.boss == g, "her name appears"); await ticks(40)
			var act := func(name: String, dist: float, at: int, pic: String):
				gp.x = 560.0; gp.vx = 0.0; gp.facing = 1; g.x = 560.0 + dist; g.facing = -1; g.set_state("chase"); g.start(gw, name); await until(func(): return g.state == "strike", 90); await ticks(at); await shot(pic); g.cooldown = 500
			await act.call("slice", 80.0, 3, "362_slice"); await act.call("back", 80.0, 2, "363_back"); await act.call("chop", 90.0, 4, "364_chop"); await act.call("ladle", 100.0, 4, "365_ladle"); await act.call("kick", 40.0, 3, "366_kick")
			g.hp = g.max_hp * 0.6; g._next_phase(); await ticks(62); await shot("367_pour"); check(gw.heat.slippery(600.0, 304.0), "the floor is full of grease"); await until(func(): return g.state == "call", 200); await ticks(40); await shot("368_call"); await ticks(60)
			g.hp = g.max_hp * 0.5; var had: float = g.hp; g.eat_wait = 0; g.cooldown = 0; g.set_state("hungry"); await until(func(): return g.state == "eat", 300); await ticks(30); await shot("369_eats"); await until(func(): return g.state != "eat", 120); check(g.hp > had, "she heals when she has eaten")
			g.hp = g.max_hp * 0.3; g._next_phase(); await ticks(100); g.x = 700.0; gp.x = 480.0; g.facing = -1; g.set_state("coal"); await ticks(56); await shot("370_coal"); await ticks(70); await shot("371_fire"); check(gw.heat.oven_on, "the ovens breathe")
			g.x = 700.0; gp.x = 520.0; g.set_state("hook"); await ticks(54); await shot("372_hook"); g.hp = 1.0; g.set_state("open"); await ticks(20); await shot("373_open"); g.lives = 0; g.take_hit(gw, 9999.0, 1); await ticks(30); await shot("374_dies"); await ticks(150); await shot("375_cold")
		"cleaver": # what Mother Gristle learned later
			s.deepest = 30; _cook_gear(s); main.go(30); await ticks(30); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000; gp.x = 420.0; await ticks(130); main.ui.banner_t = 0; main.ui.toasts.clear()
			var ready := func(at: float, from: float):
				g.throw_wait = 9999; g.jump_wait = 9999; g.grab_wait = 9999; g.fire_wait = 9999; g.coal_wait = 9999; g.hook_wait = 9999; g.call_wait = 9999; g.eat_wait = 9999; g.cooldown = 900; gp.x = at; gp.vx = 0.0; gp.facing = 1; g.x = from; g.y = 304.0; g.facing = -1; g.set_state("chase"); await ticks(2); g.cooldown = 900
			await ready.call(420.0, 640.0); await shot("380_stands"); g.set_state("throw"); await ticks(26); await shot("381_aims"); await ticks(22); await shot("382_cleaver_out"); await until(func(): return gw.shots.is_empty() or gw.shots[0].vx > 60.0, 200); await shot("383_cleaver_back"); await until(func(): return g.state == "chase", 200); check(g.state == "chase" and gw.shots.is_empty(), "the cleaver comes back to her hand")
			await ready.call(480.0, 660.0); g.set_state("crouch"); await ticks(24); await shot("384_crouch"); await until(func(): return g.state == "flop", 40); await ticks(18); await shot("385_jump"); await until(func(): return g.state == "flat", 120); await ticks(3); await shot("386_lands"); check(gw.shots.filter(func(q): return q.kind == "ham").size() >= 3, "the hams come loose"); await ticks(48); await shot("387_hams"); await ticks(60)
			gw.shots.clear(); gp.safe = 0; gp.hp = 500.0; await ready.call(500.0, 560.0); g.set_state("reach"); await ticks(24); await shot("388_reach"); await until(func(): return g.state == "bite", 60); check(g.state == "bite" and gp.state == "webbed", "her hand has him"); await ticks(12); await shot("389_held"); await ticks(16); await shot("390_bites")
			for i in 20: await tap("left" if i % 2 else "right", 2)
			check(gp.state != "webbed" and gp.y > 270.0, "he pulls himself free"); await ticks(8); await shot("391_free"); gp.safe = 1000000
			g.hp = g.max_hp * 0.3; g._next_phase(); g.phase = 3; g._moves(); await ticks(110); await ready.call(500.0, 620.0); gw.add_grease(520.0, 120.0, 900); g.set_state("gulp"); await ticks(36); await shot("392_drinks"); await until(func(): return g.state == "breathe", 40); await ticks(8); await shot("393_flames"); await ticks(20); await shot("394_flames_long"); check(gw.heat.fire_at(gw, 520.0, 304.0), "her breath lights the grease"); await until(func(): return g.state == "open", 60); await ticks(10); await shot("395_no_breath")
		"gristle_fight": # the bot fights her to the end
			s.deepest = 30; _cook_gear(s); s.gear.ring = Items.make("ring", "ember"); s.gear.ring.mods = {"dmg": 26, "hp": 30}; s.gear.armor.mods = {"hp": 44}; bot.style = "roll"
			fast(true); main.autopilot = bot.input
			for attempt in 5:
				if main.world.cleared and main.world.level.id == 30: break
				main.go(30)
				for i in 60 * 120:
					await physics_frame
					if main.world.cleared or main.world.player.hp <= 0.0: break
			fast(false); main.autopilot = Callable()
			check(main.world.cleared and s.chest == "ready" and s.bosses == [30], "Mother Gristle can be killed (hp %d)" % main.world.player.hp)
			await ticks(200); await to(main.world.level.chest_x); await tap("use"); await shot("376_chest"); await tap("ok", 185); await tap("ok", 20); await to(main.world.level.door_x); await tap("use"); await shot("376_gate")
		"barracks", "trenches": # two pictures of every floor of the Broken Barracks
			s.deepest = 40; _war_gear(s)
			for id: int in ([31, 32, 33, 34, 35] if part == "barracks" else [36, 37, 38, 39]):
				main.go(id); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
				for k in 3:
					await to([500.0, 1120.0, 1700.0][k]); main.ui.banner_t = 0; main.ui.toasts.clear(); await shot("%d_floor%d_%s" % [370 + id, id, "abc"[k]])
		"soldiers": # what each soldier does
			s.deepest = 40; _war_gear(s)
			var stand := func(id: int, kind: String, dist: float):
				main.go(id); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.enemies.clear(); main.world.player.safe = 1000000; var at := flat(1100.0, 120.0) - 80.0; main.world.player.x = at; main.world.player.y = 304.0; main.world.player.facing = 1
				var m = main.world.spawn(kind, at + dist, 304.0, "chase"); m.facing = -1; m.cooldown = 500; await ticks(40); m.x = at + dist; m.vx = 0.0; return m
			var m = await stand.call(31, "deserter", 70.0); m.start(main.world, "stab"); await until(func(): return m.state == "strike", 60); await ticks(3); await shot("420_stab"); m.set_state("chase"); m.x = main.world.player.x + 160.0; m.start(main.world, "run"); await until(func(): return m.state == "strike", 60); await ticks(6); await shot("421_run")
			m = await stand.call(32, "arbalest", 190.0); m.set_state("aim"); await ticks(40); await shot("422_aim"); await ticks(14); await shot("423_bolt"); m.set_state("chase"); m.loaded = false; await until(func(): return m.state == "reload", 90); await ticks(20); await shot("424_wood"); check(m.state == "reload", "he turns his wooden shield to you while he winds")
			m = await stand.call(33, "halberdier", 80.0); m.start(main.world, "reap"); await until(func(): return m.state == "strike", 60); await ticks(3); await shot("425_reap"); m.set_state("chase"); m.start(main.world, "fell"); await until(func(): return m.state == "strike", 80); await ticks(4); await shot("426_fell"); await ticks(20); await shot("427_stuck")
			m = await stand.call(35, "drummer", 170.0); var q = main.world.spawn("deserter", main.world.player.x + 110.0, 304.0, "chase"); q.facing = -1; q.cooldown = 500; m.cooldown = 0; m.set_state("drum"); await until(func(): return q.beat > 0, 80); await ticks(6); await shot("428_drum"); check(q.beat > 0, "the drum drives him"); m.take_hit(main.world, 9999.0, 1); await ticks(12); await shot("429_silence"); check(q.state == "hurt", "no drum, no courage")
			m = await stand.call(34, "sapper", 170.0); m.set_state("throw"); await ticks(26); await shot("430_keg"); await ticks(24); await shot("431_keg_flies"); await until(func(): return main.world.siege.kegs.all(func(k): return k.fuse < 0), 200); await ticks(1); await shot("432_boom")
			m.set_state("mad"); m.burning = true; m.x = 1420.0; await ticks(30); await shot("433_mad"); await until(func(): return m.state == "run", 60); await ticks(24); await shot("434_runs")
			main.go(32); main.world.enemies.clear(); main.world.player.safe = 1000000; await to(1060.0); main.ui.banner_t = 0; await until(func(): return main.world.siege.now(main.world).any(func(n): return n[2] == 60 and absf(n[0] + n[1] * 0.5 - 1060.0) < 330.0), 900); await shot("435_marks"); await ticks(26); await shot("436_volley"); await ticks(40); await shot("437_after")
		"captain": # each move of the Headless Captain
			s.deepest = 40; _war_gear(s); main.go(40); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000
			gp.x = g.x - 290.0; await ticks(50); await shot("440_kneels"); check(g.state == "sleep", "he kneels until you come near"); gp.x = g.x - 200.0; await ticks(70); await shot("441_wakes"); check(main.ui.boss == g, "his name appears"); await ticks(50)
			var still := func(): g.charge_wait = 9999; g.shout_wait = 9999; g.bowl_wait = 9999; g.call_wait = 9999; g.cooldown = 900; g.set_state("chase"); g.act = ""; g.after = ""
			var act := func(name: String, dist: float, at: int, pic: String):
				still.call(); gp.x = 560.0; gp.vx = 0.0; gp.facing = 1; g.x = 560.0 + dist; g.facing = -1; g.start(gw, name); await until(func(): return g.state == "strike", 90); await ticks(at); await shot(pic); g.cooldown = 500
			await act.call("slice", 80.0, 3, "442_slice"); await act.call("back", 80.0, 3, "443_back"); await act.call("turn", 80.0, 3, "444_turn"); await act.call("fell", 90.0, 3, "445_fell"); await act.call("kick", 46.0, 3, "446_kick")
			still.call(); g.x = 800.0; g.facing = -1; g.set_state("ready"); await ticks(30); await shot("447_ready"); await until(func(): return g.state == "charge", 40); await ticks(8); await shot("448_charge")
			still.call(); g.x = 800.0; gp.x = 540.0; g.facing = -1; g.set_state("bowl"); await ticks(26); await shot("449_bowl"); await ticks(26); await shot("450_head"); check(not g.head.is_empty(), "his head rolls over the floor"); var had: float = g.hp; g.touched(gw, Rect2(g.head.x - 5.0, g.head.y - 5.0, 10.0, 10.0), 1); await ticks(12); await shot("451_struck"); await until(func(): return g.head.is_empty(), 120); check(g.hp < had, "the head flies back and hurts him"); await ticks(8); await shot("452_open")
			still.call(); g.x = 800.0; gp.x = 560.0; g.set_state("shout"); await ticks(28); await shot("453_shout"); await ticks(70); await shot("454_order"); await ticks(26); await shot("455_volley"); await ticks(60)
			g.hp = g.max_hp * 0.6; g._next_phase(); await ticks(100); still.call(); gp.x = 560.0; g.set_state("call"); await ticks(50); await shot("456_call"); gw.enemies = gw.enemies.filter(func(e): return e == g)
			gp.x = 520.0; g.x = 640.0; g.facing = -1; g.hp = g.max_hp * 0.3; g._next_phase(); await ticks(40); await shot("457_lifts"); await ticks(14); await shot("458_planted"); check(not g.post.is_empty(), "his head stands on a pike"); await ticks(50); still.call(); gp.x = g.post.x - 130.0; g.post.way = -1; g.post.t = 0; g.x = g.post.x + 90.0; await ticks(20); await shot("459_sees")
			g.post.way = 1; g.post.t = 0; g.seen_x = gp.x; await ticks(20); await shot("460_blind"); check(g.blind(), "behind its eyes he does not find you"); g.daze_wait = 0; g.touched(gw, Rect2(g.post.x - 5.0, 230.0, 10.0, 40.0), 1); await ticks(10); await shot("461_dazed"); check(g.state == "open", "a blow at the head stops the body")
			g.hp = 1.0; g.lives = 0; g.take_hit(gw, 9999.0, 1); await ticks(40); await shot("462_dies"); await ticks(150); await shot("463_silence")
		"captain_fight": # the bot fights him to the end
			s.deepest = 40; _war_gear(s); bot.style = "roll"
			fast(true); main.autopilot = bot.input
			for attempt in 5:
				if main.world.cleared and main.world.level.id == 40: break
				main.go(40)
				for i in 60 * 120:
					await physics_frame
					if main.world.cleared or main.world.player.hp <= 0.0: break
			fast(false); main.autopilot = Callable()
			check(main.world.cleared and s.chest == "ready" and s.bosses == [40], "the Captain can be killed (hp %d)" % main.world.player.hp)
			await ticks(200); await to(main.world.level.chest_x); await tap("use"); await shot("464_chest"); await tap("ok", 185); await tap("ok", 20); await to(main.world.level.door_x); await tap("use"); await shot("465_gate")
		"gallery", "banquet": # two pictures of every floor of the Hall of Mirrors
			s.deepest = 50; _glass_gear(s)
			for id: int in ([41, 42, 43, 44, 45] if part == "gallery" else [46, 47, 48, 49]):
				main.go(id); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.player.safe = 1000000
				for k in 3:
					await to([500.0, 1120.0, 1700.0][k]); main.ui.banner_t = 0; main.ui.toasts.clear(); await shot("%d_floor%d_%s" % [460 + id, id, "abc"[k]])
		"guests": # what each guest does
			s.deepest = 50; _glass_gear(s)
			var stand := func(id: int, kind: String, dist: float):
				main.go(id); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.enemies.clear(); main.world.player.safe = 1000000; main.world.player.x = old(1130.0); main.world.player.facing = 1
				var m = main.world.spawn(kind, old(1130.0) + dist, 304.0, "chase"); m.facing = -1; m.cooldown = 500; await ticks(30); m.x = old(1130.0) + dist; m.vx = 0.0; m.set_state("chase"); return m
			var m = await stand.call(41, "porcelain", 70.0); m.start(main.world, "stab"); await until(func(): return m.state == "strike", 60); await ticks(3); await shot("520_stab"); m.set_state("chase"); m.x = old(1270.0); m.start(main.world, "lunge"); await until(func(): return m.state == "strike", 60); await ticks(6); await shot("521_lunge"); m.take_hit(main.world, 70.0, 1); await ticks(3); await shot("522_cracks")
			m = await stand.call(41, "shardling", 90.0); m.start(main.world, "spring"); await until(func(): return m.state == "leap", 60); await ticks(9); await shot("523_spring"); m.take_hit(main.world, 999.0, 1); await ticks(16); await shot("524_splinters"); check(main.world.glass.shards.size() > 0, "it leaves splinters")
			m = await stand.call(44, "silver", 46.0); var full: float = m.hp; await tap("attack", 14); await shot("525_ring_back"); check(full - m.hp < full * 0.1, "a light blow on silver does almost nothing"); await ticks(30); m.set_state("chase"); m.x = old(1190.0); m.cooldown = 500; m.start(main.world, "fell"); await until(func(): return m.state == "strike", 90); await ticks(4); await shot("526_fell")
			m = await stand.call(46, "chamberlain", 200.0); m.cooldown = 0; m.set_state("cast"); await ticks(26); await shot("527_cast"); await ticks(24); await shot("528_flares"); m.set_state("fade"); m.gate = main.world.glass.mirrors[3]; await ticks(12); await shot("529_fades"); await until(func(): return m.state == "emerge", 40); await ticks(10); await shot("530_emerges")
			main.go(42); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.enemies = main.world.enemies.slice(-1); main.world.player.safe = 1000000; main.world.player.x = old(1310.0); await ticks(6); await shot("531_mirror"); await ticks(40); await shot("532_moves"); await until(func(): return main.world.enemies.any(func(e): return e.species == "reflection"), 90); await ticks(14); await shot("533_steps_out"); await ticks(50); await shot("534_you"); check(main.world.enemies.any(func(e): return e.species == "reflection"), "you step out of the mirror")
			main.world.player.x = old(1285.0); main.world.player.facing = 1; await ticks(2); Input.action_press("heavy"); await ticks(3); Input.action_release("heavy"); await until(func(): return main.world.glass.mirrors[2].broken, 60); await ticks(3); await shot("535_breaks"); await ticks(50); await shot("536_broken"); check(main.world.glass.mirrors[2].broken, "a heavy blow breaks the mirror")
		"faceless": # each move of the Faceless
			s.deepest = 50; _glass_gear(s); main.go(50); await ticks(30); main.ui.banner_t = 0; main.ui.toasts.clear(); var gw = main.world; var gp = gw.player; var g = gw.enemies[0]; gp.safe = 1000000
			gp.x = g.x - 250.0; await ticks(50); await shot("540_waits"); check(g.state == "sleep", "it stands before the glass"); gp.x = g.x - 170.0; await ticks(70); await shot("541_turns"); check(main.ui.boss == g, "its name appears"); await ticks(50)
			var still := func(): g.fan_wait = 9999; g.enter_wait = 9999; g.mend_wait = 9999; g.cooldown = 900; g.set_state("chase"); g.act = ""; g.flask = 0
			var act := func(name: String, dist: float, at: int, pic: String):
				still.call(); gp.x = 560.0; gp.vx = 0.0; gp.facing = 1; g.x = 560.0 + dist; g.facing = -1; g.start(gw, name); await until(func(): return g.state == "strike", 90); await ticks(at); await shot(pic); g.cooldown = 500
			await act.call("slash", 60.0, 3, "542_slash"); await act.call("heavy", 64.0, 3, "543_heavy"); still.call(); g.set_state("roll"); await ticks(12); await shot("544_roll"); still.call(); g.x = 610.0; g.set_state("guard"); await ticks(14); await shot("545_guard"); g.set_state("drink"); await ticks(30); await shot("546_drink")
			still.call(); g.x = 640.0; g.hp = g.max_hp * 0.6; g._next_phase(); await ticks(46); await shot("547_face"); await ticks(26); await shot("548_rises"); await ticks(50); still.call(); await ticks(6); await shot("549_stands"); check(main.sprites[g.id].hframes == 8, "it has its true shape")
			await act.call("sweep", 100.0, 3, "550_sweep"); await act.call("back", 100.0, 3, "551_back"); await act.call("spike", 130.0, 3, "552_spike"); await act.call("rip", 60.0, 3, "553_rip")
			still.call(); gp.x = 500.0; g.x = 690.0; g.facing = -1; g.set_state("fan"); await ticks(30); await shot("554_fan"); await ticks(18); await shot("555_splinters")
			still.call(); gp.x = 540.0; g.x = 700.0; g.set_state("enter"); await ticks(16); await shot("556_enters"); await until(func(): return g.state == "inside", 30); await ticks(34); await shot("557_inside"); await until(func(): return g.state == "strike", 90); await ticks(3); await shot("558_out"); check(g.state == "strike", "it comes out of another mirror")
			still.call(); gp.x = 540.0; g.x = 700.0; g.set_state("enter"); await until(func(): return g.state == "inside", 40); await ticks(10); gw.glass.smash(gw, g.gate); await ticks(14); await shot("559_falls_out"); check(g.state == "open", "break the one that moves and it falls out")
			g.downed = false; gp.x = 560.0; g.x = 640.0; g.hp = g.max_hp * 0.3; g.set_state("chase"); g._next_phase(); await ticks(114); still.call(); g.x = 650.0; await ticks(60); await shot("560_two"); check(not g.copy.is_empty(), "there are two of it"); g.start(gw, "sweep"); await until(func(): return g.state == "strike", 90); await ticks(3); await shot("561_two_blows")
			still.call(); await ticks(20); g._hit_copy(gw, 2); await ticks(5); await shot("562_copy_breaks"); g.hp = 1.0; g.set_state("chase"); g.lives = 0; g.take_hit(gw, 9999.0, 1); await ticks(44); await shot("563_dies"); await ticks(120); await shot("564_only_glass"); check(gw.glass.standing().is_empty(), "all mirrors break")
		"faceless_fight": # the bot fights it to the end
			s.deepest = 50; _glass_gear(s); bot.style = "roll"
			fast(true); main.autopilot = bot.input
			for attempt in 5:
				if main.world.cleared and main.world.level.id == 50: break
				main.go(50)
				for i in 60 * 150:
					await physics_frame
					if main.world.cleared or main.world.player.hp <= 0.0: break
			fast(false); main.autopilot = Callable()
			check(main.world.cleared and s.chest == "ready" and s.bosses == [50], "the Faceless can be killed (hp %d)" % main.world.player.hp)
			await ticks(200); await to(main.world.level.chest_x); await tap("use"); await shot("565_chest"); await tap("ok", 185); await tap("ok", 20); await to(main.world.level.door_x); await tap("use"); await shot("566_gate")
		"moves": # every move of the hero, one picture each
			s.hero.merge(load("res://sim/hero.gd").grown("knight", 200), true); main._hold()
			s.deepest = 10
			var arm := func(id: String): s.gear.erase("weapon2"); s.gear.weapon = Items.make("weapon", id); main._hold()
			main.go(7); main.ui.banner_t = 0; main.ui.toasts.clear(); main.world.enemies.clear(); main.world.level.start = 0
			var w = main.world; var open: float = flat(420.0, 125.0) - 30.0
			var foe := func(species: String, at: float, face: int):
				w.enemies.clear(); w.player.x = open; w.player.y = 304.0; w.player.facing = 1; w.player.vx = 0.0; w.player.set_state("move"); w.player.hp = 100.0; w.player.stamina = 100.0; w.player.safe = 0; w.player.parry_wait = 0
				var e = w.spawn(species, open + at, 304.0, "idle"); e.facing = face; e.cooldown = 90
				return e
			await tap("help", 12); await shot("90_help"); check(main.ui.mode == "menu", "H explains the controls"); await tap("cancel")
			arm.call("sword")
			var e = foe.call("guard", 90.0, -1); e.cooldown = 500
			Input.action_press("heavy"); await ticks(52); await shot("91_charge")
			check(w.player.charge > 30, "holding the heavy attack charges it"); Input.action_release("heavy"); await ticks(4); await shot("92_heavy"); await ticks(40)
			e = foe.call("villager", 44.0, -1); e.stood_up = true; e.set_state("windup"); e.t = e.windup - 9
			await shot("93_warning"); Input.action_press("block"); await ticks(12); await shot("94_parry")
			check(e.state == "open", "a parry opens the enemy (%s)" % e.state); Input.action_release("block"); await ticks(10); await shot("95_open")
			await tap("attack", 16); await shot("96_riposte"); check(e.hp <= 10.0 or not e.alive(), "the riposte hits hard (hp %d)" % e.hp); await ticks(50)
			e = foe.call("guard", 46.0, 1); await ticks(2); await shot("97_behind"); await tap("attack", 17); await shot("98_backstab")
			check(w.player.state == "crit" and e.hp < e.max_hp * 0.5, "a backstab (hp %d of %d)" % [e.hp, e.max_hp]); await ticks(50)
			e = foe.call("guard", 60.0, -1); e.set_state("windup"); Input.action_press("block"); await ticks(31); await shot("99_guard")
			check(w.player.hp > 90.0 and w.player.stamina < 95.0, "the shield holds (hp %d)" % w.player.hp); Input.action_release("block"); await ticks(20)
			w.enemies.clear(); await to(open - 90.0); Input.action_press("right"); Input.action_press("sprint"); await ticks(34); await shot("100_sprint")
			check(w.player.sprinting(), "sprinting"); await tap("attack", 7); await shot("101_running"); Input.action_release("right"); Input.action_release("sprint"); await ticks(50)
			e = foe.call("villager", 66.0, -1); Input.action_press("right"); Input.action_press("jump"); await ticks(16); Input.action_release("right"); await tap("heavy", 13); await shot("102_plunge"); Input.action_release("jump"); await ticks(12); await shot("103_land")
			check(e.hp < e.max_hp, "a jump attack"); await ticks(60)
			arm.call("greatsword"); e = foe.call("villager", 62.0, -1); e.stood_up = true; await tap("attack", 20); await shot("104_greatsword"); await ticks(60)
			arm.call("spear"); e = foe.call("guard", 70.0, -1); e.cooldown = 300; Input.action_press("block"); await ticks(14); await tap("attack", 12); await shot("105_spear")
			check(w.player.act.name == "poke" and w.player.covered(), "the spear attacks behind the shield"); Input.action_release("block"); await ticks(50)
			arm.call("dagger"); e = foe.call("rat", 34.0, -1); await tap("attack", 5); await shot("106_dagger")
		"widow": # each move of the Brood Widow
			s.deepest = 10; s.gear.weapon = Items.make("weapon", "sword", 5)
			main.go(10); main.ui.banner_t = 0; await ticks(20)
			await to(330); await ticks(80)
			var w: Object = main.world; var boss = w.enemies[0]; var p = w.player
			var pose := func(state: String, wait: int, name: String, dist := 150.0, before := Callable()):
				w.shots.clear(); p.hp = 100.0; p.state = "move"; p.safe = 0; boss.y = 304.0; boss.x = 560.0; boss.facing = -1; boss.cooldown = 0; p.x = boss.x - dist; p.y = 304.0; p.vx = 0.0
				if before.is_valid(): before.call()
				await ticks(1); boss.set_state(state); await ticks(wait); await shot("90_widow_" + name)
			await pose.call("windup", 26, "windup", 96.0); await pose.call("strike", 6, "strike", 96.0)
			await pose.call("web", 31, "web_up"); await ticks(26); await shot("90_widow_web_fly"); await until(func(): return w.webs.list.size() >= 2, 120); await ticks(24); await shot("90_widow_webs")
			check(w.webs.list.size() >= 2, "her silk makes webs on the floor (%d)" % w.webs.list.size())
			await pose.call("snare", 44, "snare", 220.0); await until(func(): return p.state == "webbed", 60); check(p.state == "webbed", "her thread ties him up"); await ticks(8); await shot("90_widow_wrapped")
			boss.set_state("open")
			for i in 14: await tap("left" if i % 2 else "right", 2)
			check(p.state != "webbed", "and he pulls himself free"); w.webs.list.clear()
			await pose.call("ready", 36, "ready", 240.0); await pose.call("rush", 26, "rush", 230.0, func(): p.safe = 200; boss.struck = false)
			await pose.call("rush", 12, "rush_wall", 400.0, func(): boss.x = 200.0; p.x = 330.0; boss.struck = false); await until(func(): return boss.state == "open", 90); await ticks(6); await shot("90_widow_crash"); await ticks(40); await shot("90_widow_open")
			check(boss.state == "open", "she runs into the wall and is open")
			await pose.call("kick", 30, "kick", -84.0); check(p.hp < 100.0, "she kicks to the back")
			boss.phase = 2; w.webs.list.clear()
			await pose.call("ceiling", 50, "ceiling", 200.0, func(): boss.y = 102.0); await ticks(26); await shot("90_widow_ceiling_web"); await ticks(40); await shot("90_widow_ceiling_two")
			boss.take_hit(w, 5.0, 1, 40.0, true); check(boss.state == "drop", "a heavy blow brings her down"); await ticks(60); await shot("90_widow_fallen"); check(boss.state == "open", "and then she is open")
			await pose.call("crouch", 24, "crouch"); await pose.call("fall", 6, "fall", 130.0, func(): boss.y = 100.0); await until(func(): return boss.state == "recover", 60); await ticks(2); await shot("90_widow_land")
			await pose.call("lay", 44, "lay"); await pose.call("wake", 50, "roar"); w.enemies.filter(func(e): return e != boss).map(func(e): e.set_state("dead"))
			boss.set_state("chase"); boss.take_hit(w, 9999.0, 1); await ticks(24); await shot("90_widow_dying"); await ticks(70); await shot("90_widow_dead")
		"boss":
			s.hero.merge(load("res://sim/hero.gd").grown("knight", 45), true); main._hold()
			s.deepest = 10; s.gear.weapon = Items.make("weapon", "sword", 5)
			bot.style = "roll"
			main.go(10); main.ui.banner_t = 0; await ticks(20); await shot("80_nest")
			await to(330); await ticks(80)
			var widow = main.world.enemies[0]
			main.world.player.x = widow.x - 260.0; widow.facing = -1; widow.set_state("spit"); await ticks(48); await shot("81_boss_spit")
			check(main.world.shots.size() >= 3, "the Widow spits venom")
			fast(true); main.autopilot = bot.input
			var got := {}
			for attempt in 3: # it wins about 7 of 8 fights, floor10 in run_tests.gd measures that
				if main.world.cleared: break
				main.go(10)
				for i in 60 * 170:
					await physics_frame
					var boss = main.world.enemies.filter(func(e): return e.role == "boss")
					if boss.is_empty() or main.world.player.hp <= 0.0: break
					var at := {"wake": 50, "strike": 4, "gone": 60, "lay": 45, "recover": 6, "dead": 90}
					if at.has(boss[0].state) and not got.has(boss[0].state) and boss[0].t >= at[boss[0].state]:
						got[boss[0].state] = true; await shot("81_boss_%s" % boss[0].state)
			fast(false); main.autopilot = Callable()
			check(main.world.cleared and s.chest == "ready" and s.bosses == [10], "the Widow can be killed (hp %d)" % main.world.player.hp)
			await to(main.world.level.chest_x); await tap("use"); await shot("82_safe"); await tap("ok", 185); await tap("ok", 20)
			check(main.door_open, "her chest opens the gate")
			await to(main.world.level.door_x); await tap("use"); await shot("83_gate")
		"light":
			main.go(1); main.ui.banner_t = 0; main.world.enemies.clear()
			for side in [1, -1]: # the lit side must follow the torch at x = 300, not the way he faces
				main.world.player.facing = side
				await to(345); await shot("25_light_%s" % ("right" if side > 0 else "left"))
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
			await ticks(30)
			var worst := 0.0
			var start := Time.get_ticks_usec()
			var last := start
			var frames := 0
			main.autopilot = func(w): return 2 if w.ticks % 240 < 120 else 1
			while last - start < 4000000:
				await process_frame
				var t := Time.get_ticks_usec()
				worst = maxf(worst, (t - last) / 1000.0); last = t; frames += 1
			check(frames / 4.0 > 120.0, "%d frames per second, slowest frame %.1f ms" % [frames / 4, worst])
	var lost: Array = load("res://view/sound.gd").missing.keys()
	check(lost.is_empty(), "every sound that was asked for exists (%d different ones) %s" % [load("res://view/sound.gd").played.size(), "" if lost.is_empty() else lost])
	main.queue_free(); await create_timer(0.3, true, false, true).timeout # the sounds that still play need a moment to stop
	quit()

## The middle of a flat open stretch of this floor, as near to a place as possible. New layouts must not break the pictures.
func flat(near: float, half := 130.0) -> float:
	var l: Dictionary = main.world.level
	var best := near
	var far := INF
	var x := half + 60.0
	while x < l.width - half - 60.0:
		var room := Rect2(x - half, 304.0 - 110.0, half * 2.0, 109.0)
		var free: bool = not l.solids.any(func(q): return q.intersects(room)) and l.solids.any(func(q): return q.position.y == 304.0 and q.position.x <= x - half and q.end.x >= x + half) and not l.get("planks", []).any(func(q): return q.intersects(room))
		if free and absf(x - near) < far:
			best = x
			far = absf(x - near)
		x += 10.0
	return best
