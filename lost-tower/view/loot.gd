extends Node2D
## Items on the ground: they jump out, fall, and wait under a beam of light in the color of their rarity.
## The service decides what lies here, this only shows it.

const Text := preload("res://view/pixel_text.gd")
const Items := preload("res://sim/items.gd")
const ItemsUI := preload("res://view/items_ui.gd")
const Levels := preload("res://sim/level_data.gd")
const Terrain := preload("res://sim/terrain.gd")
const PICTURES := preload("res://assets/sprites/loot.png")
const REACH := 30.0
const BEAM := [0.0, 34.0, 62.0, 90.0, 130.0, 160.0] # height for each rarity

var main
var list := []       # {uid, item, x, y, vx, vy, floor, age}
var beams := Node2D.new()
var time := 0
static var _beam_tex: GradientTexture2D

func build(p_main) -> void:
	main = p_main
	z_index = 1
	texture_filter = TEXTURE_FILTER_NEAREST
	main.stage.add_child(self)
	beams.z_index = 2
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	beams.material = add
	beams.draw.connect(_draw_beams)
	main.stage.add_child(beams)
	if _beam_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.35, 0.5, 0.65, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.35), Color.WHITE, Color(1, 1, 1, 0.35), Color(1, 1, 1, 0)])
		_beam_tex = GradientTexture2D.new()
		_beam_tex.gradient = g
		_beam_tex.width = 24
		_beam_tex.height = 1

## drops: entries of the service. They jump out of (x, y).
func spill(drops: Array, x: float, y: float) -> void:
	for i in drops.size():
		var side := (i - (drops.size() - 1) * 0.5) * minf(1.0, 0.6 + drops.size() * 0.06)
		list.append({"uid": drops[i].uid, "item": drops[i].item, "x": x, "y": (y if main.heights.inside(x) else minf(y, Levels.GROUND)) - 6.0, "vx": side + randf_range(-0.25, 0.25), "vy": randf_range(-4.2, -3.2), "floor": 0.0, "age": -i * 5})

func step() -> void:
	time += 1
	for q: Dictionary in list:
		q.age += 1
		if q.age <= 0 or (q.vy == 0.0 and q.age > 1):
			continue
		var level: Dictionary = Terrain.near(main.world.level, q.x)
		q.vy += 0.2
		var to: float = q.x + q.vx
		if to < 14.0 or to > main.world.level.width - 14.0 or level.solids.any(func(s): return s.has_point(Vector2(to + signf(q.vx) * 6.0, q.y - 4.0))):
			q.vx = -q.vx * 0.5
		else:
			q.x = to
		var under := floor_under(level, q.x, q.y)
		q.y += q.vy
		if main.world.terrain.in_pit(q.x, q.y): # nothing is lost down there
			var back: Vector2 = main.world.player.firm
			q.x = back.x
			q.y = back.y - 30.0
			q.vx = 0.0
			q.vy = 0.0001
		if q.vy > 0.0 and q.y >= under:
			q.y = under
			if q.vy > 2.0:
				q.vy *= -0.34
				q.vx *= 0.5
			else:
				q.vy = 0.0
				q.vx = 0.0
	queue_redraw()
	beams.queue_redraw()
	if time % 14 == 0:
		for q: Dictionary in list:
			var r := Items.rarity(q.item)
			if r >= 2 and q.vy == 0.0:
				main.particles.append([q.x + randf_range(-9, 9), q.y - 3, 0.0, randf_range(-0.6, -0.25), ItemsUI.COLORS[r], randi_range(30, 60), 0.0])

func floor_under(level: Dictionary, x: float, y: float) -> float:
	level = Terrain.near(level, x)
	var best: float = INF if main.heights.inside(x) else Levels.GROUND
	for s: Rect2 in level.solids + level.planks:
		if x > s.position.x and x < s.end.x and s.position.y >= y - 1.0 and s.position.y < best:
			best = s.position.y
	return best

## The nearest one the hero can reach, or {}.
func near(x: float, y: float) -> Dictionary:
	var best := {}
	for q: Dictionary in list:
		if q.vy == 0.0 and q.age > 10 and absf(q.x - x) < REACH and absf(q.y - y) < 30.0 and (best.is_empty() or absf(q.x - x) < absf(best.x - x)):
			best = q
	return best

func take(uid: int) -> void:
	list = list.filter(func(q): return q.uid != uid)

## How many things of some value lie here.
func left() -> int:
	return list.filter(func(q): return Items.rarity(q.item) > 0).size()

func _draw() -> void:
	for q: Dictionary in list:
		if q.age <= 0:
			continue
		var i: int = ItemsUI.ICON[Items.icon(q.item)][0]
		if q.vy != 0.0: # turning in the air
			draw_set_transform(Vector2(q.x, q.y - 10.0).floor(), q.age * 0.3 * (1.0 if q.vx >= 0.0 else -1.0))
			draw_texture_rect_region(PICTURES, Rect2(-30, -26, 60, 40), Rect2(i % 8 * 60, i / 8 * 40, 60, 40))
		else:
			draw_set_transform(Vector2(q.x, q.y).floor())
			draw_texture_rect_region(PICTURES, Rect2(-30, -35, 60, 40), Rect2(i % 8 * 60, i / 8 * 40, 60, 40))
	draw_set_transform(Vector2.ZERO)

func _draw_beams() -> void:
	for q: Dictionary in list:
		var r := Items.rarity(q.item)
		if r == 0 or q.vy != 0.0 or q.age <= 0:
			continue
		var c := ItemsUI.color_of(q.item)
		var k := minf(1.0, q.age / 40.0) * (0.75 + 0.12 * sin(time * 0.07 + q.uid))
		var h: float = BEAM[r]
		for part in 5: # fading upwards
			beams.draw_texture_rect(_beam_tex, Rect2(q.x - 9 - r, q.y - h * (part + 1) / 5.0, 18 + r * 2, h / 5.0), false, Color(c, k * (1.25 - part * 0.25)))
		beams.draw_set_transform(Vector2(q.x, q.y), 0.0, Vector2(1.0, 0.22))
		beams.draw_circle(Vector2.ZERO, 20.0 + r * 3.0, Color(c, 0.32 * k))
		beams.draw_circle(Vector2.ZERO, 12.0 + r * 2.0, Color(c, 0.45 * k))
		beams.draw_set_transform(Vector2.ZERO)

## Names over the items near the hero. They move up so that all can be read.
func draw_names(ci: CanvasItem, x: float, y: float) -> void:
	var used := []
	var chosen := near(x, y)
	var order := list.filter(func(q): return q.vy == 0.0 and q.age > 10 and absf(q.x - x) < 190.0)
	order.sort_custom(func(a, b): return absf(a.x - x) < absf(b.x - x))
	for q: Dictionary in order.slice(0, 9):
		var name := Items.title(q.item) + (" x%d" % Items.count(q.item) if Items.count(q.item) > 1 else "")
		var w := Text.width(name) + 9
		var r := Rect2(floorf(q.x - w * 0.5), q.y - 74.0, w, 13)
		var tries := 0
		while used.any(func(u): return u.grow(1).intersects(r)) and tries < 12:
			r.position.y -= 14.0
			tries += 1
		used.append(r)
		var on: bool = not chosen.is_empty() and chosen.uid == q.uid
		var c: Color = ItemsUI.color_of(q.item)
		ci.draw_rect(r, Color(0.04, 0.03, 0.05, 0.95 if on else 0.72))
		ci.draw_rect(r, Color(c, 1.0 if on else 0.4), false, 1.0)
		Text.draw(ci, r.position.x + 5, r.position.y + 1, name, c)
