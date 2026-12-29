extends Sprite2D
## The hero, put together from what he wears. Every piece of gear is its own picture (art/scripts/hero.lua),
## cut in layers, so a new helm changes only the helm.

const SIZE := Vector2i(190, 122)
const FOOT := Vector2(84, 112)
## From back to front.
const ORDER := ["cloak_back", "shield_back", "sleeve_far", "glove_far", "weapon_back", "thigh_far", "boot_far", "thigh", "boot", "torso", "cowl", "helm", "weapon", "sleeve", "glove", "shield", "pauldron"]
## On a ladder he turns his back to us: art/scripts/hero.lua with weapon=back.
const BEHIND := ["glove_far", "sleeve_far", "boot", "thigh", "torso", "cloak_back", "cowl", "helm", "pauldron", "shield_back", "weapon_back", "weapon", "sleeve", "glove"]
const PARTS := ["helm", "armor", "gloves", "boots", "cloak", "shield"]

static var _pieces := {} # "sword/helm_iron" -> {image, half, layer: {frame: [Rect2i, Vector2i]}}
static var _tables := {} # weapon -> places of everything

var look := {}
var pose := -1
var worn := []           # [layer, piece] from back to front
var climbs := []         # the same, for the ladder
var color := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
var bumps := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8)
var color_tex: ImageTexture
var bumps_tex: ImageTexture
var shine := Image.create_empty(SIZE.x, SIZE.y, false, Image.FORMAT_RGBA8) # only the pieces that glow, from +7 on
var shine_tex: ImageTexture
var aura := Sprite2D.new()
static var _blank := {}  # size -> an empty picture, to cut out what stands in front

func _init() -> void:
	color_tex = ImageTexture.create_from_image(color)
	bumps_tex = ImageTexture.create_from_image(bumps)
	var t := CanvasTexture.new()
	t.diffuse_texture = color_tex
	t.normal_texture = bumps_tex
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	texture = t
	centered = false
	offset = -FOOT
	var m := ShaderMaterial.new()
	m.shader = preload("res://view/doll.gdshader")
	material = m
	shine_tex = ImageTexture.create_from_image(shine)
	aura.texture = shine_tex
	aura.centered = false
	aura.offset = -FOOT
	aura.visible = false
	var glow := ShaderMaterial.new()
	glow.shader = preload("res://view/aura.gdshader")
	aura.material = glow
	add_child(aura)

## p_look: the picture of each part, from Items.look().
func dress(p_look: Dictionary) -> void:
	if p_look == look:
		return
	look = p_look.duplicate()
	var lit: Dictionary = look.get("shine", {})
	worn = _wear(look.weapon, "weapon", ORDER, lit)
	climbs = _wear("back", "weapon_" + look.weapon, BEHIND, lit)
	aura.visible = not lit.is_empty()
	if aura.visible:
		var best: int = lit.values().max()
		aura.material.set_shader_parameter("tint", [Color.BLACK, Color("4d8fe8"), Color("f0a53a"), Color("f04a34")][best])
		aura.material.set_shader_parameter("power", 0.55 + 0.2 * best)
	pose = -1

## The layers of everything he wears, in this order: [layer, piece, does it glow].
func _wear(from: String, weapon: String, order: Array, lit: Dictionary) -> Array:
	var pieces := [[_piece(from, weapon), lit.has("weapon")]]
	for part: String in PARTS:
		if look[part] != "":
			pieces.append([_piece(from, "%s_%s" % [part, look[part]]), lit.has(part)])
	var got := []
	for layer: String in order:
		if layer == "shield_back" and look.get("lid_away", false):
			continue
		for p: Array in pieces:
			if p[0].has(layer):
				got.append([layer, p[0], p[1]])
	return got

## Draws one of the 240 poses.
func show_pose(i: int) -> void:
	if i == pose:
		return
	pose = i
	color.fill(Color.TRANSPARENT)
	bumps.fill(Color.TRANSPARENT)
	if aura.visible:
		shine.fill(Color.TRANSPARENT)
	for w: Array in climbs if i >= 220 and i < 228 or i >= 236 else worn:
		var at = w[1][w[0]].get(i)
		if at != null:
			color.blend_rect(w[1].image, at[0], at[1])
			bumps.blend_rect(w[1].image, Rect2i(at[0].position + Vector2i(0, w[1].half), at[0].size), at[1])
			if aura.visible:
				var image: Image = w[1].image
				if not _blank.has(image.get_size()):
					_blank[image.get_size()] = Image.create_empty(image.get_width(), image.get_height(), false, Image.FORMAT_RGBA8)
				shine.blit_rect_mask(image if w[2] else _blank[image.get_size()], image, at[0], at[1])
	if aura.visible:
		shine_tex.update(shine)
	color_tex.update(color)
	bumps_tex.update(bumps)

static func _piece(weapon: String, name: String) -> Dictionary:
	var key := weapon + "/" + name
	if _pieces.has(key):
		return _pieces[key]
	if not _tables.has(weapon):
		_tables[weapon] = JSON.parse_string(FileAccess.get_file_as_string("res://assets/hero/%s.json" % weapon))
	var image: Image = load("res://assets/hero/%s.png" % key)
	if image.get_format() != Image.FORMAT_RGBA8:
		image = image.duplicate()
		image.convert(Image.FORMAT_RGBA8)
	var from: Dictionary = _tables[weapon][name]
	var p := {"image": image, "half": int(from.half)}
	for layer: String in from:
		if layer == "half":
			continue
		var l: Array = from[layer]
		var frames := {}
		for i in range(0, l.size(), 7):
			frames[int(l[i])] = [Rect2i(int(l[i + 1]), int(l[i + 2]), int(l[i + 3]), int(l[i + 4])), Vector2i(int(l[i + 5]), int(l[i + 6]))]
		p[layer] = frames
	_pieces[key] = p
	return p
