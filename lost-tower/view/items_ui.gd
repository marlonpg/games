extends Control
## The screens where you handle items: bag, vault, blacksmith and Blackmarket.
## Left is the place you are at (or the gear you wear), in the middle your bag, on the right the chosen item.
## It only asks the service to move things and shows the result.

signal changed          # gear, bag or coins are different now
signal dropped(entry)   # an item was put on the ground
signal closed

const Text := preload("res://view/pixel_text.gd")
const Items := preload("res://sim/items.gd")
const Rules := preload("res://sim/rules.gd")
const Hero := preload("res://sim/hero.gd")
const Frames := preload("res://view/frames.gd")
const Doll := preload("res://view/doll.gd")
const Sound := preload("res://view/sound.gd")
const ANVIL := preload("res://assets/sprites/anvil.png")
const ICONS := preload("res://assets/sprites/items.png")
static var ICON: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites/items.json"))

const COLORS := [Color("d8cdaa"), Color("7fbf5a"), Color("6fa4e8"), Color("b57be6"), Color("f0953a"), Color("e8503a")]
const BONE := Color("e0d3b4")
const DIM := Color("99846f")
const FAINT := Color("60534b")
const GOLD := Color("eeb76e")
const GOOD := Color("7fbf5a")
const BAD := Color("e0533c")
const JEWEL := {"bless": Color("c4e4e6"), "soul": Color("a092f4"), "chaos": Color("f6ae3e"), "creation": Color("9ad46a"), "harmony": Color("f08aa0"), "charm": Color("e8c65a"), "nail": Color("b8c4cc")}
const SHINE := [Color.TRANSPARENT, Color("7fb8ff"), Color("ffc95a"), Color("ff6a4a")] # from +7, +10 and +13
const CELL := 20
const LEFT := Rect2(8, 32, 214, 296)
const MID := Rect2(229, 32, 214, 296)
const RIGHT := Rect2(450, 32, 182, 296)
const GRID_Y := 58
const TITLES := {"bag": "Inventory", "vault": "Vault", "smith": "Blacksmith", "market": "Blackmarket"}
## Where each worn piece is shown.
const SLOT_AT := {
	"helm": Rect2(15, 58, 44, 44), "armor": Rect2(15, 106, 44, 64), "gloves": Rect2(15, 174, 44, 44), "boots": Rect2(15, 222, 44, 44), "ring": Rect2(15, 270, 24, 24),
	"weapon": Rect2(171, 58, 44, 84), "weapon2": Rect2(171, 146, 44, 84), "shield": Rect2(171, 234, 44, 84), "cloak": Rect2(121, 254, 44, 64),
}
const SLOT_NAME := {"helm": "Helm", "armor": "Armor", "gloves": "Gloves", "boots": "Boots", "ring": "Ring", "weapon": "Weapon", "weapon2": "Second weapon", "shield": "Shield", "cloak": "Cloak"}
const NUMERAL := ["I", "II", "III", "IV", "V"]  # the tabs of the vault
const BOX_AT := Rect2(15, 246, 200, 34) # the closed box of the Blackmarket
const ANVIL_AT := Rect2(14, 58, 202, 264)
const TALISMAN_AT := {"charm": Rect2(20, 140, 26, 26), "nail": Rect2(184, 140, 26, 26)} # beside the anvil
const HITS := [1, 36, 71] # the three blows of the blacksmith, then the result
const RESULT := 104

var service
var place := "bag"
var page := "gear"        # what the left side shows: gear, a tab of the vault, smith, anvil or market
var area := "bag"         # where the cursor is: bag, gear, a tab of the vault, smith, anvil, market or box
var cell := Vector2i.ZERO # in a grid
var slot := "weapon"
var held := {}            # the item you drag: {at, i}
var by_key := false       # it hangs on the cursor, not on the mouse
var cast := {}            # a jewel at work: {from, to, id, t}
var anvil := {}           # the item on the anvil. It stays in the bag until it breaks.
var beside := []      # the talismans that lie beside the anvil
var strike := 0           # ticks since the blacksmith began
var marks := {}           # what a jewel did to the bonuses: {item, moved, t}
var pulse := {}           # what just happened to an item: {at, t, win, text, sub}
var sparks := []          # [place, speed, color, ticks left]
var jolt := 0.0
var mouse := Vector2(-99, -99)
var test_pointer := Vector2.INF # the tests put their own pointer here, so the real mouse cannot disturb them
var pressed_at := Vector2.ZERO
var was_down := [false, false]
var tab_wait := 0         # you hold an item over a tab: soon it opens
var pressed_out := false # the button went down beside the panels
var sure := {}            # a good item is sold only when you press twice
var time := 0
var flash := 0            # after a box is opened
var flash_item := {}
var note := ""            # why something did not work
var note_t := 0
var back := Control.new()
var front := Control.new()
var doll := Doll.new()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(640, 360)
	for c: Control in [back, front]:
		c.size = size
		c.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(back)
	add_child(doll)
	add_child(front)
	back.draw.connect(_draw_back)
	front.draw.connect(_draw_front)
	doll.scale = Vector2(2, 2)
	doll.position = Vector2(108, 236)
	visible = false

func open(p_place: String) -> void:
	place = p_place
	page = "gear" if place == "bag" else place
	area = "bag" if place == "bag" else page
	cell = Vector2i.ZERO
	held = {}
	cast = {}
	anvil = {}
	beside.clear()
	strike = 0
	pulse = {}
	marks = {}
	sparks.clear()
	sure = {}
	flash = 0
	flash_item = {}
	note_t = 0
	was_down = [true, true]
	pressed_out = false
	visible = true
	mouse = pointer() if is_inside_tree() else mouse
	_refresh()

func close() -> void:
	visible = false
	jolt = 0.0
	position = Vector2.ZERO
	closed.emit()

static func color_of(it: Dictionary) -> Color:
	return JEWEL.get(it.id, BONE) if it.type == "jewel" else COLORS[Items.rarity(it)]

# --- what is under the cursor ------------------------------------------------------

func _grid_at(at: String) -> Vector2:
	return Vector2(MID.position.x + 7, GRID_Y) if at == "bag" else Vector2(LEFT.position.x + 7, GRID_Y)

func _index(at: String, c: Vector2i) -> int:
	var l: Array = service.list_of(at)
	for i in l.size():
		if Rect2i(Vector2i(int(l[i].x), int(l[i].y)), Items.size(l[i])).has_point(c):
			return i
	return -1

## The chosen item as a place for the service.
func chosen() -> Dictionary:
	if area in ["box", "anvil"]:
		return {"at": area, "i": 0}
	return {"at": "gear", "i": slot} if area == "gear" else {"at": area, "i": _index(area, cell)}

func item() -> Dictionary:
	return anvil if area == "anvil" else (service.item_at(chosen()) if area != "box" else {})

## Where something is on the screen.
func _rect(from: Dictionary) -> Rect2:
	if from.at == "gear":
		return SLOT_AT[from.i]
	if from.at in ["box", "anvil"]:
		return BOX_AT if from.at == "box" else Rect2(85, 62, 60, 80)
	var it: Dictionary = service.item_at(from)
	if it.is_empty() or not it.has("x"):
		return Rect2(_grid_at(from.at) + Vector2(cell) * CELL, Vector2(CELL, CELL))
	return Rect2(_grid_at(from.at) + Vector2(int(it.x), int(it.y)) * CELL, Vector2(Items.size(it) * CELL))

## The item on the anvil as a place for the service.
func _anvil_place() -> Dictionary:
	for s: String in service.gear:
		if is_same(service.gear[s], anvil):
			return {"at": "gear", "i": s}
	for i in service.items.size():
		if is_same(service.items[i], anvil):
			return {"at": "bag", "i": i}
	return {}

## Finds the grid cell or slot at a point of the screen.
func _find(p: Vector2) -> Dictionary:
	if page == "gear":
		for s: String in SLOT_AT:
			if SLOT_AT[s].has_point(p):
				return {"area": "gear", "slot": s}
	for at: String in ["bag", page]:
		if at in ["gear", "anvil"]:
			continue
		var g: Vector2i = service.grid_of(at)
		var r := Rect2(_grid_at(at), Vector2(g * CELL))
		if r.has_point(p):
			return {"area": at, "cell": Vector2i((p - r.position) / CELL)}
	if page == "market" and BOX_AT.has_point(p):
		return {"area": "box"}
	if page == "anvil" and ANVIL_AT.has_point(p):
		return {"area": "anvil"}
	return {}

func _go(to: Dictionary) -> void:
	if to.area != area or to.get("slot", slot) != slot or to.get("cell", cell) != cell:
		Sound.play("ui_move", -8.0)
	area = to.area
	slot = to.get("slot", slot)
	cell = to.get("cell", cell)

# --- input ---------------------------------------------------------------------------

func press(action: String) -> void:
	if strike > 0 or not cast.is_empty():
		return # the hammer or the jewel is still at work
	if action != "ok":
		sure = {}
	elif held.is_empty() and Input.is_action_pressed("sprint") and split():
		return
	if not held.is_empty(): # something hangs on the cursor: put it down, or let it go
		if action in ["cancel", "bag", "drop"]:
			held = {}
			Sound.play("ui_back")
			_refresh()
			return
		if action in ["ok", "jewel"]:
			release(_rect(chosen()).get_center() if by_key else mouse)
			return
		if not action in ["left", "right", "up", "down", "switch"]:
			return
	var was := [area, slot, cell]
	match action:
		"left": _move(Vector2i.LEFT)
		"right": _move(Vector2i.RIGHT)
		"up": _move(Vector2i.UP)
		"down": _move(Vector2i.DOWN)
		"ok": use()
		"drop": discard()
		"jewel": upgrade()
		"sort":
			service.sort(area if _in_vault(area) else "bag")
			Sound.play("item_cloth")
			changed.emit()
		"switch":
			if place != "bag":
				var pages := _pages()
				_turn_to(pages[(pages.find(page) + 1) % pages.size()])
		"cancel", "bag":
			Sound.play("ui_close")
			close()
	if was != [area, slot, cell] and action in ["left", "right", "up", "down"]:
		Sound.play("ui_move", -5.0)
	_refresh()

func _pages() -> Array:
	if place == "vault":
		return service.VAULTS + ["gear"]
	return ["smith", "anvil", "gear"] if place == "smith" else ([place, "gear"] if place != "bag" else ["gear"])

func _in_vault(at: String) -> bool:
	return at in service.VAULTS

## The tab of the left side number i.
func _tab(i: int) -> Rect2:
	var w := floorf(LEFT.size.x / _pages().size())
	return Rect2(LEFT.position + Vector2(i * w, 0), Vector2(w, 20))

## The page whose tab is at this point, or "".
func _tab_at(p: Vector2) -> String:
	if place != "bag":
		for i in _pages().size():
			if _tab(i).has_point(p):
				return _pages()[i]
	return ""

func _turn_to(to: String) -> void:
	if to == "" or to == page:
		return
	page = to
	Sound.play("ui_ok", -6.0)
	if area != "bag":
		area = page
		cell = Vector2i.ZERO
	_refresh()

func _move(d: Vector2i) -> void:
	if area == "anvil":
		if d == Vector2i.RIGHT:
			area = "bag"
			cell = Vector2i.ZERO
		return
	if area == "gear":
		var from: Vector2 = SLOT_AT[slot].get_center()
		var best := ""
		var score := 1e9
		for s: String in SLOT_AT:
			var to: Vector2 = SLOT_AT[s].get_center() - from
			var ahead := to.dot(Vector2(d))
			if s != slot and ahead > 8.0 and ahead + absf(to.dot(Vector2(d.y, d.x))) * 2.0 < score:
				best = s
				score = ahead + absf(to.dot(Vector2(d.y, d.x))) * 2.0
		if best != "" and not (d == Vector2i.RIGHT and slot in ["weapon", "weapon2", "shield"]):
			slot = best
		elif d == Vector2i.RIGHT:
			area = "bag"
			cell = Vector2i(0, clampi(int((from.y - GRID_Y) / CELL), 0, service.BAG.y - 1))
		return
	if area == "box":
		if d == Vector2i.UP:
			area = "market"
			cell = Vector2i(0, service.grid_of("market").y - 1)
		elif d == Vector2i.RIGHT:
			area = "bag"
			cell = Vector2i(0, service.BAG.y - 1)
		return
	var g: Vector2i = service.grid_of(area)
	var here := _index(area, cell)
	var next := cell
	while true: # an item is one step, no matter how big it is
		next += d
		if here < 0 or not Rect2i(Vector2i.ZERO, g).has_point(next) or _index(area, next) != here:
			break
	if Rect2i(Vector2i.ZERO, g).has_point(next):
		cell = next
	elif area == "bag" and d == Vector2i.LEFT:
		if page == "gear":
			area = "gear"
			slot = "weapon" if cell.y < 4 else "weapon2"
		elif page == "anvil":
			area = "anvil"
		else:
			area = page
			cell = Vector2i(service.grid_of(page).x - 1, cell.y)
	elif area != "bag" and d == Vector2i.RIGHT:
		area = "bag"
		cell = Vector2i(0, mini(cell.y, service.BAG.y - 1))
	elif area == "market" and d == Vector2i.DOWN:
		area = "box"

## Shift and E, or shift and a click: a pile of jewels becomes two.
func split() -> bool:
	var it := item()
	if it.is_empty() or it.type != "jewel" or not (area == "bag" or _in_vault(area)):
		return false
	if Items.count(it) < 2:
		_say("One jewel cannot be split.", true)
		return true
	var half: Dictionary = service.split(chosen())
	if half.is_empty():
		_say("There is no room for it.", true)
	else:
		Sound.play("item_jewel")
		sparkle(_rect(half).get_center(), color_of(it), 8, 1.2)
	changed.emit()
	_refresh()
	return true

## The main action, E or a click: wear, take off, store, take, buy or sell.
func use() -> void:
	if area == "box":
		_open_box()
		return
	if area == "anvil":
		for id: String in TALISMAN_AT:
			if not by_keys() and TALISMAN_AT[id].has_point(mouse):
				_beside(id)
				return
		_strike()
		return
	var from := chosen()
	var it := item()
	if it.is_empty():
		return
	var ok := true
	match _verb(from.at):
		"Use it on an item":
			held = from
			by_key = pressed_at == Vector2.ZERO
			Sound.play("jewel_pick")
			return
		"Put on the anvil":
			_lay_on_anvil(it)
			return
		"Wear":
			var why := Items.unfit(it, service.hero)
			if why != "":
				_say(why, true)
				return
			ok = service.equip(from)
		"Take off": ok = service.move(from, "bag")
		"Store":
			var at: String = service.store(from, page)
			ok = at != ""
			if ok and at != page:
				_say("This tab is full. It is in tab %s now." % NUMERAL[service.VAULTS.find(at)])
		"Take": ok = service.move(from, "bag")
		"Buy":
			if service.coins < service.cost(place, it):
				_say("You do not have enough coins.", true)
				return
			ok = service.buy(place, from.i)
		"Sell":
			if Items.rarity(it) >= 2 and not is_same(sure.get("item"), it):
				sure = {"item": it}
				Sound.play("ui_warn")
				return
			sure = {}
			ok = service.sell(place, from) > 0
		_: return
	if not ok:
		_say("There is no room for it.", true)
	else:
		Sound.play("coins" if _verb(from.at) in ["Buy", "Sell"] or from.at in ["smith", "market"] else sound_of(it))
		if place in ["smith", "market"] and from.at != "gear":
			sparkle(_rect(from).get_center(), GOLD, 8, 1.2)
	changed.emit()

## What an item sounds like when it is moved.
static func sound_of(it: Dictionary) -> String:
	if it.type in ["jewel", "ring"]:
		return "item_jewel"
	if it.type == "cloak" or it.id in ["rags", "leather", "hood", "cap"]:
		return "item_cloth"
	return "item_weapon" if it.type == "weapon" else "item_metal"

func _verb(at: String) -> String:
	var it := item()
	if at in ["smith", "market"]:
		return "Buy"
	if _in_vault(at):
		return "Take"
	if at == "gear":
		return "Take off"
	if _in_vault(page):
		return "Store"
	if page == "anvil" and not it.is_empty() and it.type != "jewel":
		return "Put on the anvil"
	if place in ["smith", "market"] and page == place:
		return "Sell"
	return "" if it.is_empty() else ("Use it on an item" if it.type == "jewel" else "Wear")

func by_keys() -> bool:
	return not was_down[0]

## Lays a talisman beside the anvil, or takes it back. It is used up by the next blow.
func _beside(id: String) -> void:
	if id in beside:
		beside.erase(id)
		Sound.play("ui_back")
	elif service.jewels(id) == 0:
		_say("You have no %s. Bosses and the strongest Elites carry them." % Items.KINDS.jewel[id].name, true)
	else:
		beside.append(id)
		sparkle(TALISMAN_AT[id].get_center(), JEWEL[id], 14, 1.6)
		Sound.play("jewel_pick" if id == "nail" else "coins")
	sure = {}

func discard() -> void:
	if area == "anvil":
		_beside("nail")
		return
	if not area in ["bag", "gear"]:
		return
	var d: Dictionary = service.discard(chosen(), 0.0)
	if not d.is_empty():
		dropped.emit(d)
		changed.emit()

## The jewel key: finds the right jewel for the chosen item, or takes the chosen jewel in your hand.
func upgrade() -> void:
	if area == "anvil":
		_beside("charm")
		return
	var it := item()
	if not area in ["bag", "gear"] or it.is_empty():
		return
	if it.type == "jewel":
		held = chosen()
		by_key = true
		Sound.play("jewel_pick")
		return
	var need := Items.next_step(it)
	if not need in ["bless", "soul"]:
		_say(Items.jewel_block("bless", it), true)
		return
	var stone: Dictionary = service.find_jewel(need)
	if stone.is_empty():
		_say("You need a %s in your bag." % Items.KINDS.jewel[need].name, true)
		return
	_cast(stone, chosen())

## A jewel begins to work on an item. The service decides when it is done.
func _cast(stone: Dictionary, to: Dictionary) -> void:
	var id: String = service.item_at(stone).id
	var why := Items.jewel_block(id, service.item_at(to))
	if why != "":
		_say(why, true)
		return
	cast = {"from": stone, "to": to, "id": id, "t": 0}
	note_t = 0
	Sound.play("jewel_cast")

func _cast_step() -> void:
	cast.t += 1
	var at := _rect(cast.to).get_center()
	var c: Color = JEWEL[cast.id]
	for i in 2: # light gathers from all sides
		var a := randf() * TAU
		sparks.append([at + Vector2.from_angle(a) * 34.0, -Vector2.from_angle(a) * 2.4, c, 13, 0.0])
	if cast.t < (22 if cast.id == "bless" else 34):
		return
	var to: Dictionary = cast.to
	var it: Dictionary = service.item_at(to)
	var id: String = cast.id
	var r: Dictionary = service.use_jewel(cast.from, to)
	cast = {}
	if r.is_empty():
		return
	if r.has("moved"):
		var up: int = r.moved.values().filter(func(v): return v > 0).size()
		var down: int = r.moved.values().filter(func(v): return v < 0).size()
		marks = {"item": it, "moved": r.moved, "new": id == "creation", "t": 400}
		pulse = {"at": at, "t": 70, "win": r.win, "text": "New bonuses" if id == "creation" else ("Better" if up > down else ("Worse" if down > up else "Changed" if up > 0 else "No change")), "sub": "" if id == "creation" else "%d up, %d down" % [up, down]}
		sparkle(at, c, 30, 2.4)
		sparkle(at, Color.WHITE if r.win else BAD, 10, 1.6)
		jolt = 0.0 if r.win else 3.0
		Sound.play("jewel_" + id)
		changed.emit()
		_refresh()
		return
	pulse = {"at": at, "t": 70, "win": r.win, "text": "+%d" % r.plus, "sub": "" if r.win else ("Down to +%d" % r.plus if r.plus > 0 else "All levels are gone")}
	if r.win:
		sparkle(at, c, 26, 2.4)
		sparkle(at, Color.WHITE, 10, 1.6)
		Sound.play("jewel_%s" % id)
		if Items.shine(it) > 0 and r.plus in [7, 10, 13]:
			Sound.play("jewel_shine")
	else:
		sparkle(at, Color("6b5a66"), 26, 2.0)
		sparkle(at, BAD, 10, 1.4)
		jolt = 5.0 if r.plus > 0 else 8.0
		Sound.play("jewel_fail" if r.plus > 0 else "jewel_break")
	changed.emit()
	_refresh()

func _lay_on_anvil(it: Dictionary) -> void:
	anvil = it
	Sound.play("item_weapon")
	if Items.next_step(it) != "forge":
		_say(service.forge_block(it))
	else:
		area = "anvil"

## Pressing twice starts the hammer.
func _strike() -> void:
	if anvil.is_empty():
		_say("Put an item on the anvil first.", true)
		return
	var why: String = service.forge_block(anvil)
	if why != "":
		_say(why, true)
		return
	if not is_same(sure.get("item"), anvil):
		sure = {"item": anvil}
		Sound.play("ui_warn")
		return
	sure = {}
	strike = 1
	note_t = 0

func _strike_step() -> void:
	var at := Vector2(115, 127)
	if strike in HITS:
		sparkle(at, Color("ffc95a"), 22, 3.2)
		sparkle(at, Color("ff7a3a"), 14, 2.2)
		jolt = 3.0 + HITS.find(strike) * 1.5
		Sound.play("forge_hit", HITS.find(strike) * 1.5)
	strike += 1
	if strike < RESULT:
		return
	strike = 0
	var r: Dictionary = service.forge(_anvil_place(), beside)
	if r.is_empty():
		return
	pulse = {"at": Vector2(115, 104), "t": 130, "win": r.win, "text": "+%d" % r.plus if r.win or r.held else "Destroyed", "sub": "" if r.win else ("The nail held it together" if r.held else "Nothing is left of it")}
	if r.win:
		sparkle(at, SHINE[Items.shine(r.item)], 60, 3.6)
		sparkle(at, Color.WHITE, 20, 2.6)
		Sound.play("forge_win")
	elif r.held:
		sparkle(at, JEWEL.nail, 40, 3.0)
		sparkle(at, BAD, 12, 2.0)
		jolt = 7.0
		Sound.play("jewel_fail")
	else:
		anvil = {}
		sparkle(at, Color("4a4550"), 60, 3.0)
		sparkle(at, BAD, 20, 2.4)
		jolt = 10.0
		Sound.play("forge_break")
	changed.emit()
	_refresh()

func _say(text: String, bad := false) -> void:
	note = text
	note_t = 170
	if bad:
		Sound.play("ui_no")

func sparkle(at: Vector2, color: Color, n: int, force: float) -> void:
	for i in n:
		sparks.append([at, Vector2.from_angle(randf() * TAU) * randf_range(0.3, 1.0) * force, color, randi_range(18, 44), 0.05])

func _open_box() -> void:
	var it: Dictionary = service.mystery()
	if it.is_empty():
		_say("You need %d coins." % service.mystery_cost() if service.coins < service.mystery_cost() else "Make room for a big item first: 2 x 4 cells.", true)
		return
	Sound.play("box_open")
	Sound.play("drop_%d" % Items.rarity(it))
	note_t = 0
	flash = 150
	flash_item = it
	changed.emit()

func step() -> void:
	time += 1
	flash = maxi(0, flash - 1)
	note_t = maxi(0, note_t - 1)
	jolt = maxf(0.0, jolt - 0.4)
	if visible:
		if strike > 0:
			_strike_step()
		if not cast.is_empty():
			_cast_step()
		if not marks.is_empty():
			marks.t -= 1
			if marks.t <= 0:
				marks = {}
		if not pulse.is_empty():
			pulse.t -= 1
			if pulse.t <= 0:
				pulse = {}
		for q: Array in sparks:
			q[0] += q[1]
			q[1].y += q[4]
			q[3] -= 1
		sparks = sparks.filter(func(q): return q[3] > 0)
		position = Vector2(sin(time * 2.1), cos(time * 2.7)).round() * roundf(jolt * 0.4)
		_mouse()
		doll.show_pose(int(time / 9.0) % 8)
		front.queue_redraw()

func pointer() -> Vector2:
	return get_viewport().get_mouse_position() if test_pointer == Vector2.INF else test_pointer

func _mouse() -> void:
	var now := pointer()
	var moved := now.distance_to(mouse) > 0.5
	mouse = now
	var down := [Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT), Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)]
	if strike > 0 or not cast.is_empty():
		was_down = down
		return
	if moved and not held.is_empty():
		by_key = false
	if moved and (held.is_empty() or service.item_at(held).get("type", "") == "jewel"): # a jewel shows what it would do
		var at := _find(mouse)
		if not at.is_empty() and (at.area != area or at.get("slot", slot) != slot or at.get("cell", cell) != cell):
			_go(at)
			sure = {} if not is_same(sure.get("item"), item()) else sure
			_refresh()
	var outside := not LEFT.has_point(mouse) and not MID.has_point(mouse) and not RIGHT.has_point(mouse)
	if down[0] and not was_down[0]:
		pressed_out = outside
	if down[0] and not was_down[0] and held.is_empty():
		_turn_to(_tab_at(mouse))
	tab_wait = tab_wait + 1 if not held.is_empty() and not by_key and _tab_at(mouse) not in ["", page] else 0
	if tab_wait == 16: # drag something onto a tab, and it opens
		_turn_to(_tab_at(mouse))
		tab_wait = 0
	if down[0] and not was_down[0] and not _find(mouse).is_empty():
		_go(_find(mouse))
		pressed_at = mouse
	if down[0] and held.is_empty() and pressed_at != Vector2.ZERO and pressed_at.distance_to(mouse) > 5.0 and not item().is_empty() and area != "anvil":
		held = chosen()
		by_key = false
		Sound.play("jewel_pick" if item().type == "jewel" else sound_of(item()), -4.0)
	if not down[0] and was_down[0]:
		if not held.is_empty():
			release(mouse)
		elif pressed_at != Vector2.ZERO:
			if not (Input.is_key_pressed(KEY_SHIFT) and split()):
				use()
			_refresh()
		elif outside and pressed_out:
			close()
		pressed_at = Vector2.ZERO
	if down[1] and not was_down[1] and held.is_empty():
		discard()
		_refresh()
	was_down = down

## Lets go of the item you drag.
func release(p: Vector2) -> void:
	var from := held
	var it: Dictionary = service.item_at(from)
	held = {}
	if it.is_empty():
		return
	if it.type == "jewel" and from.at in ["bag", "gear"]:
		var on := _find(p)
		if Rules.TALISMAN.has(it.id) and on.get("area", "") == "anvil":
			_go(on)
			if not it.id in beside:
				_beside(it.id)
			_refresh()
			return
		if on.get("area", "") in ["bag", "gear", "anvil"] or _in_vault(on.get("area", "")):
			var target: Dictionary = _anvil_place() if on.area == "anvil" else ({"at": "gear", "i": on.slot} if on.area == "gear" else {"at": on.area, "i": _index(on.area, on.cell)})
			var under: Dictionary = service.item_at(target) if not target.is_empty() else {}
			if not under.is_empty() and not is_same(under, it):
				_go(on)
				if _in_vault(on.area) and not Items.same_pile(under, it):
					_say("Take the item to your bag first.", true)
				elif Items.same_pile(under, it):
					service.move(from, on.area, int(under.x), int(under.y))
					Sound.play("item_jewel")
					changed.emit()
				elif under.type != "jewel" or from.at == "gear":
					_cast(from, target)
				_refresh()
				return
			if on.area in ["gear", "anvil"]:
				_say("Drop it on a weapon or a piece of armor.", true)
				_refresh()
				return
	if _in_vault(_tab_at(p)): # dropped on a tab: it goes in there
		if from.at == _tab_at(p) or service.move(from, _tab_at(p)):
			Sound.play(sound_of(it))
		else:
			_say("There is no room for it.", true)
		changed.emit()
		_refresh()
		return
	var to := _find(p - Vector2(Items.size(it) - Vector2i.ONE) * CELL * 0.5) # the cell under its corner
	if to.is_empty() or to.area == "gear":
		to = _find(p)
	var ok := true
	if to.is_empty():
		if from.at in ["bag", "gear"] and not (LEFT.has_point(p) or MID.has_point(p) or RIGHT.has_point(p)):
			_go({"area": from.at, "slot": from.i} if from.at == "gear" else {"area": from.at, "cell": Vector2i(int(it.x), int(it.y))})
			discard()
	elif to.area == "anvil":
		if from.at in ["bag", "gear"]:
			_go(to)
			_lay_on_anvil(it)
			_refresh()
			return
		ok = false
	elif to.area == "gear":
		if from.at != "gear" and Items.unfit(it, service.hero) != "":
			_say(Items.unfit(it, service.hero), true)
			_refresh()
			return
		ok = service.equip(from, to.slot) if from.at in ["bag", "gear"] or _in_vault(from.at) else false
	elif from.at in ["smith", "market"]:
		ok = to.area != "bag" or service.buy(from.at, from.i)
	elif to.area in ["smith", "market"]:
		if service.sell(to.area, from) > 0:
			Sound.play("coins")
	elif to.area == "bag" or _in_vault(to.area):
		ok = service.move(from, to.area, to.cell.x, to.cell.y)
	if not ok:
		_say("You do not have enough coins." if from.at in ["smith", "market"] and service.coins < service.cost(from.at, it) else "It does not fit there.", true)
	elif not to.is_empty():
		Sound.play("coins" if from.at in ["smith", "market"] and to.area == "bag" else sound_of(it))
	if not to.is_empty():
		_go(to)
	changed.emit()
	_refresh()

func _refresh() -> void:
	beside = beside.filter(func(id): return service.jewels(id) > 0)
	if not anvil.is_empty() and _anvil_place().is_empty():
		anvil = {} # it was sold or dropped
	doll.visible = page == "gear"
	doll.dress(Items.look(service.gear, service.hero.cls))
	back.queue_redraw()
	front.queue_redraw()

# --- drawing ---------------------------------------------------------------------------

func _frame(ci: CanvasItem, r: Rect2, title: String) -> void:
	Frames.draw(ci, "pane", r.grow(3))
	ci.draw_rect(Rect2(r.position + Vector2(4, 2), Vector2(r.size.x - 8, 18)), Color("241006"))
	ci.draw_rect(Rect2(r.position + Vector2(4, 20), Vector2(r.size.x - 8, 1)), Color("745234"))
	if title != "":
		Text.draw(ci, r.get_center().x, r.position.y + 4, title, GOLD, Text.BOLD, 1)

func _draw_back() -> void:
	back.draw_rect(Rect2(0, 0, 640, 360), Color(0.02, 0.01, 0.03, 0.72))
	_frame(back, LEFT, "")
	_frame(back, MID, "Bag")
	_frame(back, RIGHT, "")
	if page == "gear": # a cold light behind the hero
		for i in 7:
			back.draw_circle(Vector2(114, 172), 74.0 - i * 9.0, Color(0.42, 0.33, 0.5, 0.05))
		back.draw_rect(Rect2(64, 236, 102, 1), Color("2a1f17"))

func _grid(at: String) -> void:
	var p := _grid_at(at)
	var g: Vector2i = service.grid_of(at)
	var l: Array = service.list_of(at)
	front.draw_rect(Rect2(p - Vector2(1, 1), Vector2(g * CELL) + Vector2(2, 2)), Color("452f25"))
	for y in g.y:
		for x in g.x:
			front.draw_rect(Rect2(p + Vector2(x, y) * CELL + Vector2(1, 1), Vector2(CELL - 2, CELL - 2)), Color("16131a") if (x + y) % 2 else Color("18151c"))
	var over := _index(at, cell) if area == at else -1
	for i in l.size():
		if held.get("at", "") == at and held.i == i:
			continue
		var r := Rect2(p + Vector2(int(l[i].x), int(l[i].y)) * CELL, Vector2(Items.size(l[i]) * CELL))
		_tile(r, l[i], i == over, at)
	if area == at and over < 0:
		_cursor(Rect2(p + Vector2(cell) * CELL, Vector2(CELL, CELL)))

func _tile(r: Rect2, it: Dictionary, on: bool, at := "") -> void:
	var c := color_of(it)
	var poor: bool = at in ["smith", "market"] and service.coins < service.cost(at, it)
	front.draw_rect(r.grow(-1), c.darkened(0.82).lerp(Color("131113"), 0.25))
	front.draw_rect(Rect2(r.position + Vector2(1, r.size.y * 0.5), Vector2(r.size.x - 2, r.size.y * 0.5 - 1)), Color(c.darkened(0.55), 0.28))
	front.draw_rect(r.grow(-1), Color(c.darkened(0.3), 0.85 if on else 0.45), false, 1.0)
	var weak: bool = it.type != "jewel" and Items.unfit(it, service.hero) != "" # he cannot use it yet
	if weak:
		front.draw_rect(r.grow(-2), Color(0.55, 0.06, 0.05, 0.26))
	_icon(it, r.position, Color(0.5, 0.42, 0.42) if poor or weak else Color.WHITE)
	var plus := int(it.get("plus", 0))
	if plus > 0:
		Text.draw(front, r.end.x - 2, r.end.y - 11, "+%d" % plus, GOLD, Text.SMALL, 2)
	if Items.count(it) > 1:
		_number(r, Items.count(it))
	_glint(r, it)
	if on:
		_cursor(r)

## How many jewels lie on a pile, readable on any colour.
func _number(r: Rect2, n: int) -> void:
	for d: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 1), Vector2(1, 1)]:
		Text.draw(front, r.end.x - 1 + d.x, r.end.y - 11 + d.y, str(n), Color("0b080d"), Text.SMALL, 2)
	Text.draw(front, r.end.x - 1, r.end.y - 11, str(n), Color("fdd67a") if n >= Rules.STACK else BONE, Text.SMALL, 2)

## Items from +7 on shine: a light runs over them, and the border burns.
func _glint(r: Rect2, it: Dictionary) -> void:
	var s := Items.shine(it)
	if s == 0:
		return
	var c: Color = SHINE[s]
	for i in s + 1:
		front.draw_rect(r.grow(-1 - i), Color(c, (0.5 + 0.3 * sin(time * 0.09 + i)) / (1.0 + i * 1.4)), false, 1.0)
	var k := fposmod(time * 0.9 + r.position.x, 130.0) - 20.0 # from the lower left to the upper right
	for y in int(r.size.y - 4):
		var x := k + y * 0.6 - r.size.y * 0.3
		var from := clampf(x, 0.0, r.size.x - 4)
		var to := clampf(x + 5.0 + s, 0.0, r.size.x - 4)
		if to > from:
			front.draw_rect(Rect2(r.position + Vector2(2 + from, r.size.y - 3 - y), Vector2(to - from, 1)), Color(c.lightened(0.4), 0.22))

func _icon(it: Dictionary, at: Vector2, tint := Color.WHITE) -> void:
	var q: Array = ICON[Items.icon(it)]
	var s := Vector2(q[1], q[2]) * CELL
	front.draw_texture_rect_region(ICONS, Rect2(at.floor(), s), Rect2(Vector2(int(q[0]) % 12 * 40, int(q[0]) / 12 * 80), s), tint)

func _cursor(r: Rect2) -> void:
	var k := 1.0 + 0.5 * sin(time * 0.12)
	r = r.grow(k)
	for c: Array in [[r.position, 1, 1], [Vector2(r.end.x, r.position.y), -1, 1], [Vector2(r.position.x, r.end.y), 1, -1], [r.end, -1, -1]]:
		var p: Vector2 = c[0].floor()
		front.draw_rect(Rect2(p, Vector2(6 * c[1], 2 * c[2])).abs(), Color("fdd67a"))
		front.draw_rect(Rect2(p, Vector2(2 * c[1], 6 * c[2])).abs(), Color("fdd67a"))

func _draw_front() -> void:
	if service == null:
		return
	Text.draw(front, 320, 7, TITLES[place], BONE, Text.HEAD, 1)
	# tabs of the left side
	if place == "bag":
		Text.draw(front, LEFT.get_center().x, LEFT.position.y + 4, "Worn", GOLD, Text.BOLD, 1)
	else:
		var pages := _pages()
		for i in pages.size():
			var on: bool = page == pages[i]
			var r := _tab(i)
			if on: front.draw_rect(r, Color("3d1f0e"))
			elif r.has_point(mouse): front.draw_rect(r, Color("2c160b"))
			if i > 0: front.draw_rect(Rect2(r.position + Vector2(0, 4), Vector2(1, 12)), Color("745234", 0.6))
			var text: String = NUMERAL[service.VAULTS.find(pages[i])] if _in_vault(pages[i]) else {"gear": "Worn", "anvil": "Anvil"}.get(pages[i], "For sale")
			Text.draw(front, r.get_center().x, r.position.y + 4, text, GOLD if on else (DIM if r.has_point(mouse) else FAINT), Text.BOLD, 1)
			if _in_vault(pages[i]): # how full it is
				var used := 0
				for it: Dictionary in service.list_of(pages[i]):
					used += Items.size(it).x * Items.size(it).y
				var long := r.size.x - 14.0
				front.draw_rect(Rect2(r.position + Vector2(7, 16), Vector2(long, 2)), Color("1a0d06"))
				front.draw_rect(Rect2(r.position + Vector2(7, 16), Vector2(ceilf(long * used / float(service.VAULT.x * service.VAULT.y)), 2)), GOLD if on else Color("8a6a3c"))
	if page == "gear":
		_draw_gear()
	elif page == "anvil":
		_draw_anvil()
	else:
		_grid(page)
	if page == "market":
		_draw_box()
	_grid("bag")
	_draw_numbers()
	_draw_details()
	_draw_keys()
	if not held.is_empty():
		var it: Dictionary = service.item_at(held)
		if not it.is_empty():
			_draw_held(it)
	if not cast.is_empty():
		var r := _rect(cast.to)
		var k: float = minf(1.0, cast.t / 22.0)
		front.draw_rect(r, Color(JEWEL[cast.id], 0.5 * k * k))
		_icon({"type": "jewel", "id": cast.id}, r.get_center() - Vector2(10, 10 + 6.0 * sin(k * PI)), Color(1, 1, 1, 1.0 - k * 0.7))
	_draw_pulse()
	for q: Array in sparks:
		front.draw_rect(Rect2(q[0].floor(), Vector2(2, 2) if q[3] > 12 else Vector2.ONE), Color(q[2], minf(1.0, q[3] / 10.0)))
	if flash > 0 and not flash_item.is_empty() and flash > 40:
		_draw_found()

## What hangs on the cursor, and where it would go: green when it fits, red when it does not.
func _draw_held(it: Dictionary) -> void:
	var size := Vector2(Items.size(it) * CELL)
	var at := _rect(chosen()).get_center() + Vector2(9, -9) if by_key else mouse
	if it.type != "jewel" and not by_key:
		var to := _find(at - (size - Vector2(CELL, CELL)) * 0.5)
		if to.get("area", "") == "bag" or _in_vault(to.get("area", "")):
			var good: bool = Items.fits(service.list_of(to.area), service.grid_of(to.area), it, to.cell.x, to.cell.y)
			front.draw_rect(Rect2(_grid_at(to.area) + Vector2(to.cell) * CELL, size), Color(GOOD if good else BAD, 0.3))
		elif not _find(at).is_empty() and _find(at).area == "gear":
			var s: String = _find(at).slot
			front.draw_rect(SLOT_AT[s], Color(GOOD if Items.fits_slot(it, s) else BAD, 0.3))
	elif it.type == "jewel": # everything this jewel works on lights up
		for from: Dictionary in _all_places():
			if Items.jewel_block(it.id, service.item_at(from)) == "":
				front.draw_rect(_rect(from).grow(-1), Color(JEWEL[it.id], 0.55 + 0.3 * sin(time * 0.13)), false, 1.0)
	_icon(it, at - size * 0.5 + Vector2(2, 3), Color(0, 0, 0, 0.5))
	_icon(it, at - size * 0.5)
	if Items.count(it) > 1:
		_number(Rect2(at - size * 0.5, size), Items.count(it))

func _all_places() -> Array:
	var l: Array = range(service.items.size()).map(func(i): return {"at": "bag", "i": i})
	if page == "gear":
		l.append_array(service.gear.keys().map(func(s): return {"at": "gear", "i": s}))
	return l

func _draw_pulse() -> void:
	if pulse.is_empty():
		return
	var whole := 130.0 if pulse.t > 70 or pulse.text == "Destroyed" else 70.0
	var age: float = whole - pulse.t
	var c: Color = GOLD if pulse.win else BAD
	var a := minf(1.0, pulse.t / 20.0)
	if age < 18.0:
		front.draw_arc(pulse.at, 6.0 + age * 4.0, 0.0, TAU, 40, Color(c, 1.0 - age / 18.0), 3.0)
		front.draw_circle(pulse.at, 26.0, Color(1, 1, 1, 0.5 - age / 36.0) if pulse.win else Color(0.6, 0.05, 0.05, 0.5 - age / 36.0))
	var y: float = pulse.at.y - 14.0 - minf(age, 30.0) * 0.8
	for d: Vector2 in [Vector2(-1, 0), Vector2(1, 0), Vector2(0, -1), Vector2(0, 2)]:
		Text.draw(front, pulse.at.x + d.x, y + d.y, pulse.text, Color(0.03, 0.02, 0.04, a), Text.HEAD, 1)
	Text.draw(front, pulse.at.x, y, pulse.text, Color(c, a), Text.HEAD, 1)
	if pulse.sub != "":
		Frames.band(front, Rect2(pulse.at.x - 100, y + 14, 200, 17), Color(0.03, 0.01, 0.03, 0.9 * a))
		Text.draw(front, pulse.at.x, y + 17, pulse.sub, Color(BONE, a), Text.BOLD, 1)

## The blacksmith's anvil: what he needs, how likely it is, and what is at stake.
func _draw_anvil() -> void:
	var r := ANVIL_AT
	front.draw_rect(Rect2(r.position, Vector2(r.size.x, 114)), Color("131014"))
	for i in 6: # the light of the forge
		front.draw_circle(Vector2(115, 120), 58.0 - i * 8.0, Color(0.95, 0.4, 0.12, 0.028 + 0.008 * sin(time * 0.11 + i)))
	front.draw_texture(ANVIL, Vector2(67, 118))
	var need := {}
	if not anvil.is_empty():
		var size := Vector2(Items.size(anvil) * CELL)
		var hit := HITS.any(func(h): return strike > h and strike < h + 6)
		var at := Vector2(115, 126) - Vector2(size.x * 0.5, size.y) + (Vector2(randf_range(-1, 1), 1) if hit else Vector2.ZERO)
		_icon(anvil, at, Color(1.8, 1.4, 1.0) if hit else Color.WHITE)
		_glint(Rect2(at, size), anvil)
		if Items.next_step(anvil) == "forge":
			need = Rules.FORGE[int(anvil.plus) + 1]
	else:
		Text.draw(front, 115, 88, "Put an item here", FAINT.lightened(0.2), Text.SMALL, 1)
	if area == "anvil":
		_cursor(Rect2(r.position, Vector2(r.size.x, 114)))
	for id: String in TALISMAN_AT:
		var t: Rect2 = TALISMAN_AT[id]
		var n: int = service.jewels(id)
		var on := id in beside
		if on:
			front.draw_circle(t.get_center(), 19.0 + sin(time * 0.1), Color(JEWEL[id], 0.14))
		Frames.draw(front, "small", t)
		_icon({"type": "jewel", "id": id}, t.position + Vector2(3, 3), Color.WHITE if on else (Color(0.55, 0.52, 0.55) if n > 0 else Color(0.25, 0.23, 0.26)))
		if on:
			front.draw_rect(t.grow(-1), JEWEL[id], false, 1.0)
		if n > 0:
			Text.draw(front, t.end.x - 1, t.end.y - 8, str(n), GOLD if on else DIM, Text.SMALL, 2)
		Frames.key(front, t.get_center().x - 6, t.position.y - 15, "F" if id == "charm" else "X")
	var x := r.position.x + 4
	var y := r.position.y + 122
	if need.is_empty():
		for l: String in Text.wrap("Here the blacksmith tries to go beyond +9, up to +15. He needs a Jewel of Chaos, and more Jewels of Bless and Soul for each level.", r.size.x - 8) + [""] + Text.wrap("Up to +6 use Jewels of Bless, up to +9 Jewels of Soul. Drop them on the item, you can do that anywhere.", r.size.x - 8):
			Text.draw(front, x, y, l, DIM)
			y += 12
		return
	var chance := Items.chance(anvil, "charm" in beside)
	Text.draw(front, x, y, "+%d  to  +%d" % [int(anvil.plus), int(anvil.plus) + 1], GOLD, Text.BOLD)
	Text.draw(front, r.end.x - 4, y, "%d%% chance" % chance, GOOD if chance >= 70 else GOLD, Text.BOLD, 2)
	y += 17
	front.draw_rect(Rect2(x, y, r.size.x - 8, 4), Color("4a1a14"))
	front.draw_rect(Rect2(x, y, (r.size.x - 8) * chance / 100.0, 4), GOOD if chance >= 70 else GOLD)
	y += 8
	for id: String in ["chaos", "bless", "soul"]:
		var have: int = service.jewels(id)
		_icon({"type": "jewel", "id": id}, Vector2(x, y - 1))
		Text.draw(front, x + 24, y + 4, Items.KINDS.jewel[id].name, BONE if have >= need[id] else DIM)
		Text.draw(front, r.end.x - 4, y + 4, "%d / %d" % [have, need[id]], GOOD if have >= need[id] else BAD, Text.BOLD, 2)
		y += 20
	front.draw_circle(Vector2(x + 10, y + 7), 5.5, Color("8f6230"))
	front.draw_circle(Vector2(x + 10, y + 7), 4.0, Color("e3b669"))
	Text.draw(front, x + 24, y + 2, "Coins", BONE if service.coins >= need.coins else DIM)
	Text.draw(front, r.end.x - 4, y + 2, "%d / %d" % [service.coins, need.coins], GOOD if service.coins >= need.coins else BAD, Text.BOLD, 2)
	y += 19
	if "nail" in beside:
		Text.draw(front, 115, y, "The nail holds it: +%d if it fails." % maxi(Rules.SOUL_MAX, int(anvil.plus) - 1), JEWEL.nail, Text.SMALL, 1)
	else: Text.draw(front, 115, y, "If it fails, the item is destroyed.", BAD.lerp(Color("ff9a7a"), 0.5 + 0.5 * sin(time * 0.12)) if is_same(sure.get("item"), anvil) else BAD, Text.SMALL, 1)
	y += 14
	if strike == 0:
		var again: bool = is_same(sure.get("item"), anvil)
		Frames.rich(front, 115, y, "[E] Press again to risk it" if again else "[E] Forge it", GOLD if again else BONE, 1)

func _draw_gear() -> void:
	for s: String in SLOT_AT:
		var r: Rect2 = SLOT_AT[s]
		front.draw_rect(r.grow(1), Color("5c4033"))
		front.draw_rect(r, Color("131014"))
		var it: Dictionary = service.gear.get(s, {})
		if it.is_empty() or (held.get("at", "") == "gear" and held.i == s):
			var ghost: Dictionary = {"weapon": Items.bare(service.hero.cls), "shield": Items.LID}.get(s, {})
			if not ghost.is_empty(): # you always own these two
				_icon(ghost, r.get_center() - Vector2(Items.size(ghost) * CELL) * 0.5, Color(0.62, 0.58, 0.6))
			else:
				var words: Array = {"weapon2": ["Second", "(Q)"], "ring": ["Ring"]}.get(s, [SLOT_NAME[s]])
				for i in words.size():
					Text.draw(front, r.get_center().x, r.get_center().y - 5 + (i - (words.size() - 1) * 0.5) * 11, words[i], FAINT, Text.SMALL, 1)
		else:
			var size := Vector2(Items.size(it) * CELL)
			var c: Color = COLORS[Items.rarity(it)]
			front.draw_rect(r, Color(c.darkened(0.55), 0.3))
			front.draw_rect(r, Color(c.darkened(0.25), 0.8), false, 1.0)
			_icon(it, r.get_center() - size * 0.5)
			if int(it.get("plus", 0)) > 0:
				Text.draw(front, r.end.x - 2, r.end.y - 11, "+%d" % int(it.plus), GOLD, Text.SMALL, 2)
			_glint(r, it)
		if area == "gear" and slot == s:
			_cursor(r)

func _draw_box() -> void:
	var on := area == "box"
	front.draw_rect(BOX_AT.grow(1), Color("5c4033"))
	front.draw_rect(BOX_AT, Color("2b1236") if on else Color("1a0f20"))
	var p := BOX_AT.position + Vector2(8, 6) # a small black box with a violet eye
	front.draw_rect(Rect2(p, Vector2(24, 22)), Color("0b080d"))
	front.draw_rect(Rect2(p + Vector2(1, 1), Vector2(22, 20)), Color("3a263a"))
	front.draw_rect(Rect2(p + Vector2(1, 7), Vector2(22, 2)), Color("8f6230"))
	front.draw_rect(Rect2(p + Vector2(9, 5), Vector2(6, 7)), Color("c98af0").lerp(Color("6b2f9c"), 0.5 + 0.5 * sin(time * 0.1)))
	Text.draw(front, p.x + 32, p.y - 1, "Closed box", BONE, Text.BOLD)
	Text.draw(front, p.x + 32, p.y + 13, "%d coins. What is inside?" % service.mystery_cost(), GOLD if service.coins >= service.mystery_cost() else BAD)
	if on:
		_cursor(BOX_AT)

func _draw_found() -> void:
	var c: Color = COLORS[Items.rarity(flash_item)]
	var k := minf(1.0, (150 - flash) / 30.0) * minf(1.0, (flash - 40) / 15.0)
	var at := MID.get_center()
	for i in 12: # rays
		var a := i * TAU / 12.0 + time * 0.01
		front.draw_colored_polygon([at, at + Vector2.from_angle(a - 0.09) * 130.0 * k, at + Vector2.from_angle(a + 0.09) * 130.0 * k], Color(c, 0.16 * k))
	front.draw_rect(Rect2(at - Vector2(150, 34), Vector2(300, 68)), Color(0.02, 0.01, 0.03, 0.93 * k))
	var size := Vector2(Items.size(flash_item) * CELL)
	front.draw_rect(Rect2(at - Vector2(size.x * 0.5 + 6, size.y + 46), size + Vector2(12, 12)), Color(0.02, 0.01, 0.03, 0.93 * k))
	_icon(flash_item, at - Vector2(size.x * 0.5, size.y + 40), Color(1, 1, 1, k))
	Text.draw(front, at.x, at.y - 26, Items.RARITY[Items.rarity(flash_item)], Color(c, k), Text.HEAD, 1)
	Text.draw(front, at.x, at.y + 4, Items.title(flash_item), Color(BONE, k), Text.BOLD, 1)

## Your own numbers, under the bag.
func _draw_numbers() -> void:
	var x := MID.position.x + 8
	var y: float = GRID_Y + service.BAG.y * CELL + 8.0
	var s: Dictionary = service.stats()
	front.draw_circle(Vector2(x + 5, y + 5), 4.5, Color("8f6230"))
	front.draw_circle(Vector2(x + 5, y + 5), 3.0, Color("e3b669"))
	Text.draw(front, x + 14, y, str(service.coins), GOLD)
	var right := MID.end.x - 8
	for id: String in ["harmony", "creation", "chaos", "soul", "bless"]:
		var n: int = service.jewels(id)
		Text.draw(front, right, y, str(n), JEWEL[id] if n > 0 else FAINT, Text.SMALL, 2)
		right -= Text.width(str(n), Text.SMALL) + 17 # close together: a rich man has six digits
		_icon({"type": "jewel", "id": id}, Vector2(right, y - 5), Color.WHITE if n > 0 else Color(0.4, 0.4, 0.45))
		right -= 1
	y += 15
	front.draw_rect(Rect2(x, y, MID.size.x - 16, 1), Color("452f25"))
	y += 5
	var preview: Dictionary = _worn_with(item()) # what the chosen item would change
	var rows := [
		["Damage", roundi(Rules.damage_of(service.weapon()) * (1.0 + s.dmg / 100.0)), roundi(Rules.damage_of(preview.weapon) * (1.0 + preview.stats.dmg / 100.0)), "%d"],
		["Health", s.hp, preview.stats.hp, "%d"], ["Stamina", s.stamina, preview.stats.stamina, "%d"], ["Armor", s.armor, preview.stats.armor, "%d"],
		["Critical damage", s.crit, preview.stats.crit, "+%d%%"], ["Poise break", s.force, preview.stats.force, "+%d%%"], ["Mana", s.mana, preview.stats.mana, "%d"], ["Coins found", s.coins, preview.stats.coins, "+%d%%"],
	]
	for i in rows.size():
		var q: Array = rows[i]
		var diff: float = q[2] - q[1]
		Text.draw(front, x, y, q[0], DIM)
		Text.draw(front, x + 150, y, q[3] % q[1], BONE, Text.SMALL, 2)
		if absf(diff) >= 1.0:
			Text.draw(front, x + 156, y, "%s%d" % ["+" if diff > 0.0 else "", diff], GOOD if diff > 0.0 else BAD)
		y += 11
	# weight
	y += 3
	var load: float = s.load
	var next: float = preview.stats.load
	var heavy := next > Items.HEAVY
	Text.draw(front, x, y, "Weight", DIM)
	Text.draw(front, MID.end.x - 8, y, "Too heavy to sprint" if next > 1.0 else ("Heavy: slow rolls" if heavy else "Light: quick rolls"), BAD if heavy else GOOD, Text.SMALL, 2)
	y += 12
	var w := MID.size.x - 16
	front.draw_rect(Rect2(x, y, w, 7), Color("452f25"))
	front.draw_rect(Rect2(x + 1, y + 1, w - 2, 5), Color("131113"))
	front.draw_rect(Rect2(x + 1, y + 1, (w - 2) * minf(1.0, next / 1.2), 5), Color("a83a2c") if heavy else Color("6f7550"))
	front.draw_rect(Rect2(x + 1, y + 1, (w - 2) * minf(1.0, minf(load, next) / 1.2), 5), Color("c2563a") if load > Items.HEAVY else Color("86a45a"))
	front.draw_rect(Rect2(x + 1 + (w - 2) * Items.HEAVY / 1.2, y - 1, 1, 9), BONE)

## The slot an item goes to, and your numbers with it on.
func _worn_with(it: Dictionary) -> Dictionary:
	var gear: Dictionary = service.gear.duplicate()
	if not it.is_empty() and it.type != "jewel" and area != "gear":
		gear[it.type] = it
	return {"stats": Items.stats(gear, service.hero), "weapon": gear.get("weapon", Items.bare(service.hero.cls))}

func _draw_details() -> void:
	var it := item()
	var x := RIGHT.position.x + 9
	var w := RIGHT.size.x - 18
	var y: float = RIGHT.position.y + 4
	if area == "gear" and it.is_empty() and slot in ["weapon", "shield"]:
		it = Items.bare(service.hero.cls) if slot == "weapon" else Items.LID
	if it.is_empty():
		Text.draw(front, RIGHT.get_center().x, y, SLOT_NAME[slot] if area == "gear" else ("Closed box" if area == "box" else "Nothing here"), GOLD, Text.BOLD, 1)
		if area == "box":
			var lines := ["The merchant does not say", "what is inside. He smiles.", ""]
			for r in 6:
				lines.append("%s  %d%%" % [Items.RARITY[r], Items.QUALITY.mystery[r]])
			for i in lines.size():
				Text.draw(front, x, y + 26 + i * 13, lines[i], DIM if i < 3 else COLORS[i - 3])
		return
	var c := color_of(it)
	front.draw_rect(Rect2(RIGHT.position, Vector2(RIGHT.size.x, 20)), c.darkened(0.78))
	Text.draw(front, RIGHT.get_center().x, y, Items.RARITY[Items.rarity(it)] if it.type != "jewel" else "Jewel", c, Text.BOLD, 1)
	y += 23
	for l: String in Text.wrap(Items.title(it), w, Text.BOLD):
		Text.draw(front, x, y, l, c, Text.BOLD)
		y += 14
	Text.draw(front, x, y, SLOT_NAME.get(it.type, "%d of %d on this pile" % [Items.count(it), Rules.STACK]), FAINT)
	if it.type != "jewel":
		Text.draw(front, x + w, y, "weight %s" % str(snappedf(Items.weight(it), 0.1)), FAINT, Text.SMALL, 2)
	y += 15
	var other: Dictionary = service.gear.get(it.type, {"weapon": Items.bare(service.hero.cls), "shield": Items.LID}.get(it.type, {})) if area != "gear" else {}
	var better: Dictionary = it
	var stone: Dictionary = service.item_at(held) if not held.is_empty() else {}
	if (stone.get("type", "") == "jewel" and stone.id in ["bless", "soul"] and Items.jewel_block(stone.id, it) == "") or area == "anvil": # show what a jewel would do
		if Items.next_step(it) != "":
			better = it.duplicate()
			better.plus = int(it.get("plus", 0)) + 1
	for q: Array in _bars(it):
		var diff := 0.0
		var against: Array = _bars(better if better != it else other)
		for r: Array in against:
			if r[0] == q[0]:
				diff = (r[1] - q[1]) if better != it else (q[1] - r[1])
		Text.draw(front, x, y, q[0], DIM)
		Text.draw(front, x + 122, y, q[4] % q[1], BONE, Text.SMALL, 2)
		if absf(diff) >= 0.5 and (better != it or not other.is_empty()):
			var good: bool = (diff > 0.0) == q[3]
			Text.draw(front, x + w, y, "%s%d" % ["+" if diff > 0.0 else "", roundi(diff)], GOOD if good else BAD, Text.SMALL, 2)
		y += 11
		front.draw_rect(Rect2(x, y, w, 3), Color("241a16"))
		front.draw_rect(Rect2(x, y, w * clampf(q[1] / q[2], 0.02, 1.0), 3), Color("b1804d"))
		if better != it:
			var k := clampf(q[1] / q[2], 0.02, 1.0)
			front.draw_rect(Rect2(x + w * k, y, w * clampf(diff / q[2], 0.0, 1.0 - k), 3), GOOD)
		y += 6
	y += 2
	y = _draw_needs(it, x, y)
	for m: String in it.get("mods", {}):
		var blue := Color("8fb4e8") if Items.rarity(it) < 5 else c
		var moved := 0
		if is_same(marks.get("item"), it): # a jewel just changed it
			moved = 1 if marks.new else marks.moved.get(m, 0)
			if moved != 0:
				blue = blue.lerp(GOOD if moved > 0 else BAD, minf(1.0, marks.t / 60.0))
		Text.draw(front, x, y, Items.MODS[m].text % int(it.mods[m]), blue)
		if Items.rarity(it) < 5: # how good this bonus is: one mark for each step it can have here
			var top := maxi(Items.tier_top(int(it.get("level", 1))), Items.tier(it, m))
			for i in top:
				front.draw_rect(Rect2(x + w - (top - i) * 3, y + 4, 2, 4), blue if i < Items.tier(it, m) else Color("33291f"))
		y += 12
	if it.get("luck", false):
		Text.draw(front, x, y, "Lucky: +%d%% for jewels" % Rules.LUCK, Color("8fb4e8"))
		y += 12
	y += 3
	var step := Items.next_step(it)
	if better != it and step == "soul": # the risk, before you let go
		Text.draw(front, x, y, "%d%% chance of +%d" % [Items.chance(it), int(it.plus) + 1], GOOD)
		Text.draw(front, x, y + 12, "or down to +%d" % Items.after_fail(it) if Items.after_fail(it) > 0 else "or back to +0", BAD)
		y += 27
	elif better != it and step == "bless":
		Text.draw(front, x, y, "+%d, it cannot fail" % (int(it.get("plus", 0)) + 1), GOOD)
		y += 15
	var about_y := y
	# what E, X and F do, at the bottom
	var acts := []
	var verb := _verb(area)
	if service.item_at(chosen()).is_empty():
		verb = ""
	if verb == "Buy":
		acts.append(["E", "Buy for %d coins" % service.cost(place, it), BONE if service.coins >= service.cost(place, it) else BAD])
	elif verb == "Sell":
		acts.append(["E", "Press again to sell it" if is_same(sure.get("item"), it) else "Sell for %d coins" % service.value(place, it), GOLD if is_same(sure.get("item"), it) else BONE])
	elif verb != "":
		acts.append(["E", verb, BONE])
	if it.type == "jewel" and Items.count(it) > 1 and verb != "" and verb != "Buy":
		acts.append(["", "Shift + click: split the pile", DIM])
	if verb != "" and area in ["bag", "gear"]:
		acts.append(["X", "Drop on the ground", DIM])
		if step in ["bless", "soul"]:
			acts.append(["F", "%s: %s+%d" % [Items.KINDS.jewel[step].name, "" if step == "bless" else "%d%%  " % Items.chance(it), int(it.get("plus", 0)) + 1], JEWEL[step] if service.jewels(step) > 0 else FAINT])
		elif step == "forge" and place != "smith":
			acts.append(["", "Next: the blacksmith's anvil", FAINT.lightened(0.15)])
	y = RIGHT.end.y - 6 - acts.size() * 14
	if acts.size() > 0:
		front.draw_rect(Rect2(x, y - 5, w, 1), Color("452f25"))
	for l: String in Text.wrap(Items.about(it), w): # only as much as there is room for
		if about_y + 11 > y - 5:
			break
		Text.draw(front, x, about_y, l, FAINT.lightened(0.12))
		about_y += 11
	for a: Array in acts:
		if a[0] != "":
			_key(x, y, a[0])
		Text.draw(front, x + (20 if a[0] != "" else 0), y + 1, a[1], a[2])
		y += 14

## What the hero must be to use it: red is what he is not.
func _draw_needs(it: Dictionary, x: float, y: float) -> float:
	var n := Items.needs(it)
	var h: Dictionary = service.hero
	if n.is_empty():
		return y
	var words := []
	if n.has("cls"):
		words.append(["Only for a %s" % Hero.CALLINGS[n.cls].name, h.cls == n.cls])
	if n.has("level"):
		words.append(["Level %d" % n.level, h.level >= n.level])
	for k: String in Hero.STATS:
		if n.has(k):
			words.append(["%s %d" % [Hero.STAT[k].name, n[k]], h[k] >= n[k]])
	var at := x
	for i in words.size():
		var text: String = words[i][0] + ("," if i < words.size() - 1 else "")
		if at > x and at + Text.width(text) > x + RIGHT.size.x - 18:
			at = x
			y += 11
		Text.draw(front, at, y, text, GOLD.darkened(0.2) if words[i][1] else BAD)
		at += Text.width(text) + 5
	return y + 14

## Name, value, the top of the bar, is more better, how it is written.
func _bars(it: Dictionary) -> Array:
	if it.is_empty():
		return []
	if it.type == "weapon":
		var d: Dictionary = Rules.WEAPONS[it.id]
		var m := Rules.move(it.id, d.light[0])
		var mods: Dictionary = it.get("mods", {})
		return [["Damage", roundf(Rules.damage_of(it) * (1.0 + float(mods.get("dmg", 0)) / 100.0)), 100.0, true, "%d"],
			["Speed", roundf(2400.0 / (m.windup + m.active + m.recover * m.next)), 200.0, true, "%d"],
			["Reach", float(d.reach), 70.0, true, "%d"],
			["Poise break", roundf(d.force * (1.0 + float(mods.get("force", 0)) / 100.0)), 36.0, true, "%d"],
			["Critical", roundf(Rules.damage_of(it) * d.crit * (1.0 + float(mods.get("dmg", 0)) / 100.0) * (1.0 + float(mods.get("crit", 0)) / 100.0)), 300.0, true, "%d"],
			["Stamina cost", float(d.cost), 40.0, false, "%d"]]
	if it.type == "shield":
		var d: Dictionary = Items.info(it)
		return [["Stops", roundf(d.block * 100.0), 100.0, true, "%d%%"], ["Stamina per block", roundf(d.guard * 100.0), 130.0, false, "%d%%"], ["Time to parry", float(d.parry), 18.0, true, "%d"], ["Armor", Items.armor(it), 40.0, true, "%d"]]
	if it.type in ["ring", "jewel"]:
		return []
	return [["Armor", Items.armor(it), {"armor": 84.0, "helm": 40.0}.get(it.type, 30.0), true, "%d"]]

func _key(x: float, y: float, k: String) -> void:
	Frames.key(front, x, y - 1, k)

func _draw_keys() -> void:
	if note_t > 0:
		var push := sin(note_t * 1.3) * maxf(0.0, note_t - 156.0) * 0.4 # it shakes its head
		Text.draw(front, 320 + roundf(push), 341, note, Color(BAD, minf(1.0, note_t / 30.0)), Text.BOLD, 1)
		return
	if not held.is_empty():
		Frames.rich(front, 320, 342, "[E] Drop it on an item     [Esc] Put it back" if service.item_at(held).get("type", "") == "jewel" else "[Esc] Put it back", GOLD, 1)
		return
	var keys := [["C", "Sort"], ["Esc", "Close"]]
	if place != "bag":
		keys.push_front(["Q", {"anvil": "The anvil", "gear": "Show what I wear", "vault": "Tab I", "vault2": "Tab II", "vault3": "Tab III"}.get(_pages()[(_pages().find(page) + 1) % _pages().size()], "Back to the shop")])
	keys.push_front(["Mouse", "Drag to move, right click to drop"])
	var text := ""
	for k: Array in keys:
		text += "[%s] %s     " % k
	Frames.rich(front, 320, 342, text.strip_edges(), DIM, 1)
