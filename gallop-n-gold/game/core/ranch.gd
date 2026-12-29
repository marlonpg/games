class_name Ranch
## Building placement and ranch-wide bonuses. Grid cells are 2 m tiles.
const SIZE := 44
static func default_layout() -> void:
	for b in [["farmhouse", 15, 14, 0], ["stable1", 22, 14, 0], ["paddock", 21, 22, 0], ["lamp", 20, 19, 0], ["bench", 17, 19, 0], ["well", 13, 20, 0], ["barrel", 27, 17, 0]]: Game.buildings.append({"id": Game.new_id(), "type": b[0], "x": b[1], "y": b[2], "rot": b[3], "ready": 0})
	for y in range(10, 38): Game.paths.append([19, y])
	for x in range(15, 29): Game.paths.append([x, 18])
static func size_of(type: String, rot: int) -> Vector2i: var d: Dictionary = Db.buildings[type]; return Vector2i(int(d.w), int(d.d)) if rot % 2 == 0 else Vector2i(int(d.d), int(d.w))
static func rect(b: Dictionary) -> Rect2i: return Rect2i(Vector2i(int(b.x), int(b.y)), size_of(b.type, int(b.rot)))
static func is_ready(b: Dictionary) -> bool: return int(b.ready) <= Game.day
static func has(type: String) -> bool:
	for b in Game.buildings: if b.type == type and is_ready(b): return true
	return false
static func sum(key: String) -> float:
	var s := 0.0
	for b in Game.buildings: if is_ready(b): s += float(Db.buildings[b.type].get(key, 0))
	return minf(s, .4) if key == "discount" else s
static func capacity() -> int: return int(sum("capacity"))
static func turnout_capacity() -> int: return int(sum("turnout"))
static func train_bonus() -> float: return minf(sum("train"), .7)
static func mood() -> float: return sum("mood")
static func count_cat(cat: String) -> int:
	var n := 0
	for b in Game.buildings: n += int(Db.buildings[b.type].cat == cat)
	return n
static func blocked(type: String, x: int, y: int, rot: int, ignore := 0) -> String:   ## "" when it fits
	var r := Rect2i(Vector2i(x, y), size_of(type, rot))
	if not Rect2i(5, 5, SIZE - 10, SIZE - 10).encloses(r): return "Outside your land."
	if Rect2i(8, 27, 9, 7).intersects(r): return "The pond is there."
	for b in Game.buildings: if int(b.id) != ignore and rect(b).intersects(r): return "Something is already there."
	if Db.buildings[type].cat != "decor": for p in Game.paths: if int(p[0]) == 19 and r.has_point(Vector2i(int(p[0]), int(p[1]))): return "That would block the main drive."
	return ""
static func build(type: String, x: int, y: int, rot: int) -> String:
	var d: Dictionary = Db.buildings[type]; var e := blocked(type, x, y, rot)
	if e != "": return e
	if d.get("fixed", false) or d.get("from_upgrade", false): return "Cannot build that."
	if not Game.can_pay(int(d.cost)): return "Not enough money."
	Game.buildings.append({"id": Game.new_id(), "type": type, "x": x, "y": y, "rot": rot, "ready": Game.day + (0 if d.cat == "decor" else 1)}); Game.pay(-int(d.cost), "building", "Built " + d.name); return ""
static func move(b: Dictionary, x: int, y: int, rot: int) -> String:
	var e := blocked(b.type, x, y, rot, int(b.id))
	if e != "": return e
	if not Game.can_pay(int(Db.econ.move_fee)): return "Moving costs %s." % Db.money(Db.econ.move_fee)
	b.x = x; b.y = y; b.rot = rot; Game.pay(-int(Db.econ.move_fee), "building", "Moved " + Db.buildings[b.type].name); return ""
static func upgrade(b: Dictionary) -> String:
	var up: String = Db.buildings[b.type].get("upgrade", "")
	if up == "": return "Already the largest."
	var e := blocked(up, int(b.x), int(b.y), int(b.rot), int(b.id))
	if e != "": return "Needs more room. %s Move it first." % e
	if not Game.can_pay(int(Db.buildings[up].cost)): return "Costs %s." % Db.money(Db.buildings[up].cost)
	Game.pay(-int(Db.buildings[up].cost), "building", "Upgraded to " + Db.buildings[up].name); b.type = up; return ""
static func demolish(b: Dictionary) -> String:
	var d: Dictionary = Db.buildings[b.type]
	if d.get("fixed", false): return "That is home."
	if d.has("capacity") and capacity() - int(d.capacity) < Game.horses.size(): return "Your horses need those stalls."
	Game.buildings.erase(b); Game.pay(int(d.cost) * 4 / 10, "building", "Sold " + d.name)
	var over := -turnout_capacity(); for h: Horse in Game.horses: over += int(h.turnout)
	for h: Horse in Game.horses: if h.turnout and over > 0: h.turnout = false; over -= 1
	return ""
static func morning() -> void:
	for b in Game.buildings: if int(b.ready) == Game.day and Game.day > 0: Game.note("%s is finished." % Db.buildings[b.type].name, "build", "")
static func date_text(d: int) -> String: var y: int = Db.econ.year_days; return "%s %d, Year %d" % [["Spring", "Summer", "Autumn", "Winter"][(d % y) / 7], d % 7 + 1, d / y + 1]
