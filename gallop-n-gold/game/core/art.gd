class_name Art
## Texture access plus palette-ramp materials for horses, tack and jockeys.
static var _tex := {}
static func tex(p: String) -> Texture2D:
	if not _tex.has(p): _tex[p] = load(p)
	return _tex[p]
static func sprite(n: String, layer := "body") -> Texture2D: return tex("res://assets/art/exports/individual/%s_%s.png" % [n, layer])
static func sheet(n: String, layer := "body") -> Texture2D: return tex("res://assets/art/exports/spritesheets/%s_%s.png" % [n, layer])
static func ui(n: String) -> Texture2D: return tex("res://assets/art/exports/ui/%s.png" % n)
static func icon(n: String) -> Texture2D: return sprite("i_" + n)
static func region(sheet_name: String, clip: String, phase: float) -> Rect2:
	var s: Dictionary = Db.sheets[sheet_name]; var c: Array = s.clips[clip]; var f := int(c[0]) + int(fposmod(phase, 1.0) * int(c[1])) % int(c[1]); var cols := int(s.cols)
	return Rect2(f % cols * int(s.w), f / cols * int(s.h), int(s.w), int(s.h))

## Six hue-shifted steps from one colour: cool, saturated shadows and warm highlights.
static func ramp(c: Color) -> Array:
	var o := []; var steps := [-.52, -.34, -.16, 0.0, .22, .45]
	for i in 6:
		var k: float = steps[i]; var q := c.lerp(Color(.10, .05, .22), -k * 1.25) if k < 0 else c.lerp(Color(1, .97, .86), k)
		if k < 0: q.s = minf(1, q.s * 1.1)
		o.append(q)
	return o
static func hexes(a: Array) -> Array: return a.map(func(x): return Color(x))
const FIX := {9: "1a1618 2a2424 423836 5e514a 7c6c5e 9c8a74", 10: "08060a 08060a 100c10 1a1418 2a2024 b0a8a8", 13: "1a0e0c 301812 4c281a 6c3c24 8e5632 b07848", 16: "50586c 707a90 98a4b4 c0ccd4 e4ecf0 ffffff", 18: "5a6078 848ca4 acb4c4 d0d6e0 ecf0f4 ffffff",
	19: "4a2020 74382c a45c40 cc8458 e8ac78 fcd0a0", 23: "5a6078 848ca4 acb4c4 d0d6e0 ecf0f4 ffffff", 24: "0a080c 14101a 201a26 322a38 4c4452 787080", 25: "0a080c 14101a 201a26 3c4c68 6c8cac c0e0f0", 26: "5a6078 7c849c a4acc0 c8d0dc e6ecf0 ffffff", 27: "6c3c44 98585c c07c7c dca09c f0c0b8 fce0d8", 28: "585c7c 8a8ea8 b8bccc dcdee4 f4f4f0 fffefa", 30: "4c4038 6c5c4c 90806a b0a088 ccc0a8 e8dcc8"}
const SKINS := ["4a2020 74382c a45c40 cc8458 e8ac78 fcd0a0", "2c1418 482420 6c3828 905030 b46c40 d08c58", "5c2c2c 8c4c40 bc7858 e0a078 f8c89c ffe4c4"]

static func material(look: Dictionary, equip := {}, silks := {}, skin := 0) -> ShaderMaterial:
	var im := Image.create(6, 32, false, Image.FORMAT_RGBA8); var rows := {}; var c: Dictionary = Db.coats[look.coat]
	for k in FIX: rows[k] = hexes(Array(FIX[k].split(" ")))
	var body := hexes(c.body); var pts := hexes(c.points)
	for k in [1, 2, 12]: rows[k] = body
	for k in [3, 4, 5, 6]: rows[k] = pts
	var mane := hexes(c.mane); rows[7] = mane; rows[8] = mane
	if look.tobiano > 0 and int(look.seed) % 2 == 0: rows[8] = rows[28]
	rows[11] = rows[27] if look.coat in ["cremello"] or look.spots == 2 else hexes(Array("0c0a12 15121c 241c26 3a2e38 564650 7a686e".split(" "))) if look.coat not in ["chestnut", "palomino", "red_dun"] else pts
	rows[19] = hexes(Array(SKINS[skin % SKINS.size()].split(" ")))
	var cloth: Dictionary = Db.item.get(equip.get("cloth", "cloth_white"), {"color": "f6f4ea"}); rows[14] = ramp(Color(cloth.get("color", "f6f4ea")))
	var br: Dictionary = Db.item.get(equip.get("bridle", ""), {"color": "6c3c24"}); rows[15] = ramp(Color(br.get("color", "6c3c24")))
	var a := Color(silks.get("a", "3c60bc")); var b := Color(silks.get("b", "f4c840")); rows[20] = ramp(a); rows[29] = ramp(b); rows[21] = ramp(b if silks.get("design", "plain") not in ["plain", "hoops"] else a); rows[22] = ramp(Color(silks.get("cap", "f4c840"))); rows[17] = rows[22]
	for r in rows: for i in 6: im.set_pixel(i, r, rows[r][i])
	var m := ShaderMaterial.new(); m.shader = load("res://game/shaders/horse.gdshader"); m.set_shader_parameter("ramps", ImageTexture.create_from_image(im))
	m.set_shader_parameter("socks", Vector4(look.socks[0], look.socks[1], look.socks[2], look.socks[3])); m.set_shader_parameter("blaze", look.blaze); m.set_shader_parameter("snip", look.snip); m.set_shader_parameter("tobiano", .47 + (int(look.seed) % 7) * .015 if look.tobiano > 0 else 0.0)
	m.set_shader_parameter("flip_pattern", int(look.seed) % 2 == 1); m.set_shader_parameter("spots", look.spots); m.set_shader_parameter("dapple", look.dapple); m.set_shader_parameter("silk", Db.silks.find(silks.get("design", "plain"))); return m
static func horse_material(h: Horse) -> ShaderMaterial: return material(h.look(Game.day), h.equip, silks_of(h), h.id)
static func silks_of(h: Horse) -> Dictionary:
	if h.stable >= 0: var s: Dictionary = Db.stables[h.stable]; return {"design": s.silk, "a": s.a, "b": s.b, "cap": s.cap}
	return Game.silks
