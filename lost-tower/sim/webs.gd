extends RefCounted
## Webs on the floor. They hold the feet, a weapon cuts them, a roll tears them, fire eats them.

const Rules := preload("res://sim/rules.gd")
const SLOW := 54.0 # nobody walks faster in it
const MOST := 7

var list := [] # x (its middle), w, y, left

func add(world, x: float, w: float, y: float, left := 900) -> void:
	x = clampf(x, w * 0.5 + 8.0, world.level.width - w * 0.5 - 8.0)
	for q: Dictionary in list: # one web on top of another is only a fresh web
		if q.y == y and absf(q.x - x) < w * 0.5:
			q.left = maxi(q.left, left)
			return
	list.append({"x": x, "w": w, "y": y, "left": left, "age": 0})
	if list.size() > MOST:
		list.pop_front()

func at(x: float, y: float) -> Dictionary:
	for q: Dictionary in list:
		if q.age > 8 and absf(x - q.x) < q.w * 0.5 and absf(y - q.y) < 4.0:
			return q
	return {}

func tear(world, q: Dictionary) -> void:
	list.erase(q)
	world.emit("web_cut", q.x, q.y - 6.0)

func strike(world, box: Rect2) -> void:
	for q: Dictionary in list.duplicate():
		if box.intersects(Rect2(q.x - q.w * 0.5, q.y - 14.0, q.w, 18.0)):
			tear(world, q)

func tick(world) -> void:
	for q: Dictionary in list.duplicate():
		q.age += 1
		q.left -= 1
		if q.left <= 0 or world.heat.fire_at(world, q.x, q.y):
			list.erase(q)

func marks() -> Array:
	return list.map(func(q): return [q.x, q.y, q.left])
