extends Node2D
## Reads input, steps the simulation 60 times a second and draws it.

const World := preload("res://sim/world_sim.gd")
const Levels := preload("res://sim/level_data.gd")
const Player := preload("res://sim/player_sim.gd")
const Rules := preload("res://sim/rules.gd")
const Service := preload("res://service/local_service.gd")
const UI := preload("res://view/ui.gd")
const Text := preload("res://view/pixel_text.gd")
const Village := preload("res://view/village.gd")
const Items := preload("res://sim/items.gd")
const ItemsUI := preload("res://view/items_ui.gd")
const Doll := preload("res://view/doll.gd")
const Loot := preload("res://view/loot.gd")
const Sound := preload("res://view/sound.gd")
const Settings := preload("res://view/settings.gd")
const HeatView := preload("res://view/heat_view.gd")
const SiegeView := preload("res://view/siege_view.gd")
const GlassView := preload("res://view/glass_view.gd")
const GardenView := preload("res://view/garden_view.gd")
const ForgeView := preload("res://view/forge_view.gd")
const LibraryView := preload("res://view/library_view.gd")
const CathedralView := preload("res://view/cathedral_view.gd")
const CourtView := preload("res://view/court_view.gd")
const Hero := preload("res://sim/hero.gd")
const HeroUI := preload("res://view/hero_ui.gd")
const MagicView := preload("res://view/magic_view.gd")
const TerrainView := preload("res://view/terrain_view.gd")
const BossView := preload("res://view/boss_view.gd")

const TORCH := preload("res://assets/sprites/torch.png")
const FLAMES := preload("res://assets/sprites/flames.png")
const FOG := preload("res://assets/sprites/fog.png")
const STORM := preload("res://assets/sprites/storm.png")
const CLOUDS := preload("res://assets/sprites/clouds.png")
const PROPS := preload("res://assets/sprites/props.png")
const SIZE := Vector2(640, 360)
const FAR_FROM_FIRE := Color(0.5, 0.52, 0.58) # how dark the floors are where no torch reaches
const LOOK_TOP := -5490.0 # how high the camera goes. The top itself stays a secret
const TOWER_TOP := -5680.0 # ten sections, one for every ten floors: see art/scripts/level.lua
const ARRIVAL := 11.0 # seconds from the clouds down to the Village

## First drawing of each attack, in the order of "anim" in rules.gd.
const ATTACKS := [39, 51, 63, 108, 120, 132, 144, 156, 168, 180]
const WAVE := preload("res://assets/sprites/wave.png")
const HANDS := preload("res://assets/sprites/hands.png")
## Music and background air for every ten floors. The fight version plays over it when something attacks.
const TUNES := [["tower_low", "tower_high", "boss", "air_tower"], ["crypt", "crypt", "abbot", "air_crypt"], ["kitchen", "kitchen", "gristle", "air_kitchen"], ["barracks", "barracks", "captain", "air_barracks"], ["gallery", "gallery", "faceless", "air_gallery"], ["gardens", "gardens", "gardener", "air_gardens"], ["forge", "forge", "chained", "air_forge"], ["library", "library", "archivist", "air_library"], ["cathedral", "cathedral", "choir", "air_cathedral"], ["court", "court", "king", "air_court"]]
const DISC := preload("res://assets/sprites/warrior_shield.png")
## Sheet, rows, where the feet are, and how far it walks per frame.
const LOOKS := {
	"spider": ["spider", 6, 46, 56, 2.5], "spider_elite": ["spider_elite", 6, 88, 110, 5.0],
	"rat": ["rat", 6, 46, 52, 2.4], "rat_elite": ["rat_elite", 6, 84, 96, 4.6],
	"villager": ["villager", 8, 64, 86, 2.5], "villager_elite": ["villager_elite", 8, 104, 142, 4.0],
	"guard": ["guard", 7, 84, 88, 3.1], "guard_elite": ["guard_elite", 7, 120, 134, 4.6],
	"warrior": ["warrior", 8, 86, 92, 4.2], "warrior_elite": ["warrior_elite", 8, 124, 138, 6.3],
	"wretch": ["wretch", 8, 72, 72, 3.0], "wretch_elite": ["wretch_elite", 8, 108, 108, 4.5],
	"drowned": ["drowned", 8, 80, 76, 3.6], "drowned_elite": ["drowned_elite", 8, 120, 116, 5.4],
	"eel": ["eel", 7, 96, 60, 9.0], "eel_elite": ["eel_elite", 7, 144, 92, 13.0],
	"cantor": ["cantor", 8, 64, 84, 3.0], "cantor_elite": ["cantor_elite", 8, 96, 128, 4.5],
	"scullion": ["scullion", 9, 46, 70, 3.0], "scullion_elite": ["scullion_elite", 9, 68, 106, 4.4],
	"butcher": ["butcher", 9, 72, 114, 4.6], "butcher_elite": ["butcher_elite", 9, 106, 170, 6.8],
	"tallow": ["tallow", 9, 74, 118, 2.6], "tallow_elite": ["tallow_elite", 9, 110, 178, 3.8],
	"stoker": ["stoker", 9, 67, 106, 4.4], "stoker_elite": ["stoker_elite", 9, 100, 162, 6.4],
	"hound": ["hound", 8, 54, 55, 7.6], "hound_elite": ["hound_elite", 8, 84, 87, 11.6],
	"deserter": ["deserter", 9, 57, 86, 3.4], "deserter_elite": ["deserter_elite", 9, 83, 130, 5.0],
	"arbalest": ["arbalest", 9, 58, 90, 3.0], "arbalest_elite": ["arbalest_elite", 9, 85, 134, 4.4],
	"halberdier": ["halberdier", 9, 102, 150, 3.2], "halberdier_elite": ["halberdier_elite", 9, 148, 218, 4.7],
	"drummer": ["drummer", 9, 57, 86, 3.2], "drummer_elite": ["drummer_elite", 9, 83, 130, 4.7],
	"sapper": ["sapper", 9, 56, 86, 3.0], "sapper_elite": ["sapper_elite", 9, 81, 126, 4.4],
	"porcelain": ["porcelain", 9, 56, 86, 3.0], "porcelain_elite": ["porcelain_elite", 9, 84, 130, 4.6],
	"silver": ["silver", 9, 68, 114, 3.2], "silver_elite": ["silver_elite", 9, 100, 170, 4.8],
	"chamberlain": ["chamberlain", 9, 63, 94, 3.0], "chamberlain_elite": ["chamberlain_elite", 9, 93, 138, 4.6],
	"shardling": ["shardling", 9, 42, 46, 3.4], "shardling_elite": ["shardling_elite", 9, 75, 90, 6.2],
	"egg": ["egg", 1, 28, 48, 1.0],
}
const RUMORS := [
	"\"Two skulls and it wakes. Three times I paid it. Three times.\"",
	"\"The guards never look behind them. Why would they?\"",
	"\"A buckler stops little, but it turns a blade like nothing else.\"",
	"\"The hooded one sells closed boxes. I got a spoon. My cousin got a crown.\"",
	"\"Carry less. The ones who roll are the ones who come back.\"",
	"\"Somebody sits on the throne up there. It was not always him.\"",
	"\"Down there the water has a clock. Listen to the bell.\"",
	"\"I smelled dinner on the stairs. I ran. I still dream of the smell.\"",
	"\"Fire does not ask whose side you are on. Let them stand in it.\"",
	"\"She sings while she cooks. When she stops, she is hungry.\"",
	"\"The war is over. Nobody has the heart to tell them.\"",
	"\"Kill the drummer first. Then listen how quiet it gets.\"",
	"\"A captain who loses his head should not be able to give orders.\"",
	"\"Do not look into the mirrors up there. Mine looked back, and it had my hat on.\"",
	"\"A silver knight laughs at a quick blade. Put your boot on that shield.\"",
	"\"I broke every mirror in my house. It helps. Walk slowly over the pieces.\"",
	"\"Yellow dust up there. Wash it off, or carry it home in your lungs.\"",
	"\"If a scarecrow has no crows, strike it first. Trust me.\"",
	"\"Dust and fire do not like each other. Stand far away when they meet.\"",
	"\"The Gardener planted my brother. He grew well, I hear.\"",
	"\"Black iron laughs at you. Wait until it glows.\"",
	"\"Some of the armors up there are empty. Some.\"",
	"\"He made bells once. My village still has one. It rings by itself.\"",
	"\"The Smith does not see you. He hears your boots.\"",
	"\"They sleep over their books up there. Walk, do not run.\"",
	"\"Light a lamp and the ink goes away. So does the man without a face.\"",
	"\"One book has my name in it. I closed it again, quickly.\"",
	"\"Three notes, and then it burns. Do not stand in the red light and count wrong.\"",
	"\"When they pray, let them pray. I have one arm left to tell you that.\"",
	"\"The big smoking pots swing at whoever is there. Give them a push first.\"",
	"\"My sister went up to sing with them. I still hear her, in the middle.\"",
	"\"Up there you meet them all again, green as pond water. Walk through what they leave, or they get up.\"",
	"\"Nine chairs. Nobody sits in them until you put your hand there.\"",
	"\"When he digs, count your graves. An open one holds a shovel better than any hand.\"",
	"\"The King? He buried my grandfather. He was polite about it.\"",
]
const BLOOD := {"bat": Color("7a1c1a"), "raven": Color("4a1418"), "lamprey": Color("5a2028"), "spider": Color("7fa32e"), "egg": Color("b06a4a"), "widow": Color("8a2a34"), "rat": Color("8a2a2a"), "villager": Color("5f6a3a"), "guard": Color("8b8793"), "warrior": Color("a8977a"), "wretch": Color("b3a27f"),
	"drowned": Color("4f7a76"), "eel": Color("6a2430"), "cantor": Color("9ad8c0"), "abbot": Color("5f8f80"),
	"scullion": Color("6a6038"), "butcher": Color("7a1c1a"), "tallow": Color("d3ac5c"), "hound": Color("7a1c1a"), "stoker": Color("2a2222"), "gristle": Color("7a1c1a"),
	"deserter": Color("6a2024"), "arbalest": Color("6a2024"), "halberdier": Color("5a1c20"), "drummer": Color("6a2024"), "sapper": Color("3a2a26"), "captain": Color("6a1a1c"),
	"shardling": Color("a9d6e6"), "porcelain": Color("d8d2cd"), "silver": Color("8ea4b8"), "chamberlain": Color("7a1c1a"), "reflection": Color("a9d6e6"), "faceless": Color("8fb6c6"),
	"graft": Color("b3a27f"), "pruner": Color("5a2a22"), "moth": Color("c9a955"), "sower": Color("c9a955"), "strawman": Color("bfa35c"), "briar": Color("5a3a34"), "gardener": Color("6a4a2c"),
	"striker": Color("6a2420"), "thrall": Color("6a2420"), "clinker": Color("db661c"), "bellows": Color("5a2a20"), "ashwing": Color("f59a37"), "hollow": Color("f59a37"), "chained": Color("a83a10"),
	"inkling": Color("2c234b"), "scribe": Color("6a2024"), "folio": Color("d9cda9"), "lector": Color("6a2024"), "binder": Color("7a1c1a"), "snuffer": Color("2c234b"), "archivist": Color("3a2c62"),
	"penitent": Color("8a1a1e"), "thurifer": Color("7a1c1a"), "seraph": Color("8a1a1e"), "votary": Color("7a1c1a"), "templar": Color("7a1c1a"), "bishop": Color("a01822"), "choir": Color("8a1a1e"), "king": Color("6a1418")}
const BELL_AT := 114.0 # the beam that carries the great bell
static var _sheets := {}

const KEYS := {
	"left": [KEY_A, KEY_LEFT], "right": [KEY_D, KEY_RIGHT], "up": [KEY_W, KEY_UP], "down": [KEY_S, KEY_DOWN],
	"jump": [KEY_SPACE], "attack": [KEY_J], "heavy": [KEY_I], "block": [KEY_L, KEY_F], "roll": [KEY_K, KEY_CTRL], "sprint": [KEY_SHIFT], "drink": [KEY_R], "help": [KEY_H, KEY_F1], "pause": [KEY_ESCAPE],
	"skill1": [KEY_1, KEY_KP_1], "skill2": [KEY_2, KEY_KP_2], "skill3": [KEY_3, KEY_KP_3], "skill4": [KEY_4, KEY_KP_4],
	"use": [KEY_E], "switch": [KEY_Q], "bag": [KEY_TAB, KEY_B], "drop": [KEY_X], "jewel": [KEY_F], "sort": [KEY_C], "ok": [KEY_E, KEY_ENTER, KEY_SPACE], "cancel": [KEY_ESCAPE],
}
const PADS := {
	"left": JOY_BUTTON_DPAD_LEFT, "right": JOY_BUTTON_DPAD_RIGHT, "up": JOY_BUTTON_DPAD_UP, "down": JOY_BUTTON_DPAD_DOWN,
	"jump": JOY_BUTTON_A, "attack": JOY_BUTTON_X, "roll": JOY_BUTTON_B, "drink": JOY_BUTTON_LEFT_SHOULDER,
	"sprint": JOY_BUTTON_LEFT_STICK, "pause": JOY_BUTTON_START, "use": JOY_BUTTON_Y, "switch": JOY_BUTTON_RIGHT_SHOULDER, "bag": JOY_BUTTON_BACK, "drop": JOY_BUTTON_X, "jewel": JOY_BUTTON_Y, "sort": JOY_BUTTON_RIGHT_STICK, "ok": JOY_BUTTON_A, "cancel": JOY_BUTTON_B,
}

const WATER := Color("6f8f90")
const GHOST := Color("7fe6c8") # the drowned light: only magic is green
var service := Service.new()
var world: World
var ui: UI
var shelf: ItemsUI     # bag, vault and shops
var hero_ui: HeroUI    # main menu, characters, status
var magic := MagicView.new()
var skip_menu := false # the tests start in the Village at once
var loot: Loot
var sound := Sound.new()
var leaving := 0      # ticks until the next floor
var bound := 0        # and which one
var coins := []       # coins that jump out and fly to your purse: [x, y, vx, vy, age, when]
var was_state := ""
var was_cutting := false
var was_life := 1.0
var jumped := false
var flash := 0.0      # lightning in the storm
var stage: Node2D
var village: Village # only when we are there
var camera: Camera2D
var hero: Doll
var hero_light: PointLight2D
var swing_light: PointLight2D
var chest: Sprite2D
var chest_light: PointLight2D
var door: Sprite2D
var stone: Sprite2D
var sprites := {}
var torches := []
var bulbs := []            # every light of this floor
var layers := []     # [sprite, how much it follows the floor]
var fogs := []       # [sprite, speed]
var particles := []
var motes := []
var numbers := []
var effects: Node2D
var pools := []        # [picture of the water, its basin]
var heat := HeatView.new()
var siege := SiegeView.new()
var mirrors := GlassView.new()
var garden := GardenView.new()
var forge := ForgeView.new()
var books := LibraryView.new()
var church := CathedralView.new()
var court := CourtView.new()
var bosses := BossView.new()
var heights := TerrainView.new()
var nudge := 0         # [E] at a ladder, a mirror or a font is the same as "up"
var from_above := false # he came down the stairs
var great_bell: Sprite2D
var swing := 0.0       # how far the great bell swings
var tolls := []        # ticks until the next strokes
var lamps := {}        # the green light of the Cantors and of the Abbot
var bier: Sprite2D     # the empty coffin on floor 19
var bier_fell := 0.0
var rings := []        # waves on it: [x, age, force]
var wets := {}         # how deep everybody stood one step ago
var glow := CanvasItemMaterial.new()
var jolts := {}      # guards whose shield was just hit: ticks left
var before := {}     # positions one step ago, to draw smooth motion between steps
var walked := {}     # distance per creature, so feet do not slide
var cam_x := 0.0
var cam_y := 0.0
var high_clouds := []
var lift := 0.0     # 0 on the ground, 1 at the top of the tower
var arrival := 0.0  # seconds left of the opening shot
var greet := false  # show the controls when it ends
var greeted := false
var look := 0.0
var shake := 0.0
var flare := 0.0    # a flash of light from sparks
var time := 0
var door_open := false
var repeat := 0      # ticks an arrow was held in a menu
var seen := []       # floors entered since the game started
var dead_t := 0
var autopilot := Callable() # used by the tests

## A sprite with its light map.
static func lit(name: String) -> CanvasTexture:
	var t := CanvasTexture.new()
	t.diffuse_texture = load("res://assets/sprites/%s.png" % name)
	t.normal_texture = load("res://assets/sprites/%s_n.png" % name)
	t.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return t

static func sheet(name: String) -> CanvasTexture:
	if not _sheets.has(name):
		_sheets[name] = lit(name)
	return _sheets[name]

func _ready() -> void:
	bosses.main = self
	Engine.physics_ticks_per_second = Rules.TICKS
	Settings.load_file()
	if Settings.now.full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	add_child(sound)
	glow.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	for name: String in KEYS:
		InputMap.add_action(name, 0.4)
		for k: int in KEYS[name]:
			var e := InputEventKey.new()
			e.physical_keycode = k
			InputMap.action_add_event(name, e)
		if PADS.has(name):
			var b := InputEventJoypadButton.new()
			b.button_index = PADS[name]
			InputMap.action_add_event(name, b)
	for m: Array in [["left", JOY_AXIS_LEFT_X, -1.0], ["right", JOY_AXIS_LEFT_X, 1.0], ["up", JOY_AXIS_LEFT_Y, -1.0], ["down", JOY_AXIS_LEFT_Y, 1.0],
			["skill1", JOY_AXIS_RIGHT_Y, -1.0], ["skill2", JOY_AXIS_RIGHT_X, 1.0], ["skill3", JOY_AXIS_RIGHT_Y, 1.0], ["skill4", JOY_AXIS_RIGHT_X, -1.0], ["block", JOY_AXIS_TRIGGER_LEFT, 1.0], ["heavy", JOY_AXIS_TRIGGER_RIGHT, 1.0]]:
		var e := InputEventJoypadMotion.new()
		e.axis = m[1]
		e.axis_value = m[2]
		InputMap.action_add_event(m[0], e)
	for m: Array in [["attack", MOUSE_BUTTON_LEFT], ["heavy", MOUSE_BUTTON_RIGHT]]:
		var click := InputEventMouseButton.new()
		click.button_index = m[1]
		InputMap.action_add_event(m[0], click)
	var over := CanvasLayer.new() # the colours of the world, under the menus
	add_child(over)
	var mood := ColorRect.new()
	mood.set_anchors_preset(Control.PRESET_FULL_RECT)
	mood.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mood.material = ShaderMaterial.new()
	mood.material.shader = preload("res://view/mood.gdshader")
	over.add_child(mood)
	var layer := CanvasLayer.new()
	layer.layer = 2
	add_child(layer)
	ui = UI.new()
	ui.service = service
	layer.add_child(ui)
	shelf = ItemsUI.new()
	shelf.service = service
	layer.add_child(shelf)
	ui.shelf = shelf
	hero_ui = HeroUI.new()
	hero_ui.service = service
	layer.add_child(hero_ui)
	ui.hero_ui = hero_ui
	hero_ui.closed.connect(func(): ui.mode = "")
	hero_ui.changed.connect(_hold)
	hero_ui.play.connect(_enter)
	hero_ui.settings.connect(_settings)
	hero_ui.help.connect(_help)
	hero_ui.quit.connect(func(): service.save(); get_tree().quit())
	shelf.changed.connect(_hold)
	shelf.closed.connect(func(): ui.mode = "")
	shelf.dropped.connect(func(d): Sound.play("throw"); loot.spill([d], world.player.x + world.player.facing * 14.0, world.player.y - 24.0))
	camera = Camera2D.new()
	camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(camera)
	service.load_save()
	go(0)
	if not skip_menu:
		_main_menu()

## High in the clouds, before anybody plays.
func _main_menu() -> void:
	service.save()
	ui.close()
	ui.toasts.clear()
	ui.banner_t = 0
	ui.bare = true
	ui.wipe = 1.0
	arrival = 0.0
	lift = 1.0
	_open_hero("title")

func _open_hero(screen: String) -> void:
	hero_ui.open(screen)
	ui.mode = "hero"

## A character was chosen: the camera comes down to him.
func _enter() -> void:
	hero_ui.close()
	ui.bare = false
	seen.clear()
	leaving = 0
	go(0)
	arrival = ARRIVAL
	greet = service.trips == 0 or not greeted
	greeted = true

func now() -> int:
	return int(Time.get_unix_time_from_system())

# --- building a floor ---------------------------------------------------------

## The picture goes dark, and the next floor comes out of it.
func travel(id: int, above := false) -> void:
	if leaving == 0:
		from_above = above
		leaving = 34
		bound = id
		Sound.play("gate" if id == 0 or world.level.id == 0 else "stairs")

func go(id: int) -> void:
	id = mini(id, service.deepest)
	var level := Levels.get_floor(id)
	var first_time := id == service.deepest and not id in seen
	var had_grave := not service.grave.is_empty()
	var p_seed := service.enter(id, level.spawns.filter(func(s): return not s[0] in Rules.WILD).size(), now())
	if from_above and id > 0:
		level.start = level.door_x - 34.0
	world = World.new()
	world.setup(level, p_seed, service.weapon(), service.flasks, service.stats())
	if had_grave and service.grave.is_empty():
		ui.toast("Your grave was robbed. A monster has your things.", UI.RED)
	if id > 0 and service.has_robber():
		world.command("robber", 640.0)
	ui.world = world
	ui.trail = 0.0
	ui.life_before = 0.0
	ui.boss = null
	ui.close()
	if from_above and id > 0:
		world.player.facing = -1
	door_open = id == 0 or from_above
	from_above = false
	nudge = 0
	dead_t = 0
	particles.clear()
	numbers.clear()
	coins.clear()
	was_state = ""
	was_life = 1.0
	_build(level)
	sound.room(0.0 if id == 0 else (0.95 if id == 10 else (0.4 + 0.04 * id if id < 10 else 0.85)))
	if id > 0:
		ui.big(level.name, "%s, floor %d" % [Levels.zone(id), id], 130, UI.BONE)
		if first_time and level.has("hint"):
			ui.toast(level.hint)
		seen.append(id)

func _build(level: Dictionary) -> void:
	if stage:
		effects.draw.disconnect(_draw_effects) # the old floor must not draw any more
		stage.queue_free()
	for d in [sprites, before, walked, jolts, lamps]:
		d.clear()
	great_bell = null
	bier = null
	bier_fell = 0.0
	swing = 0.0
	for a in [torches, bulbs, layers, fogs, motes, pools, rings, wets, tolls]:
		a.clear()
	var home: bool = level.id == 0
	stage = Node2D.new()
	add_child(stage)
	var dark := CanvasModulate.new()
	dark.color = Color(0.38, 0.41, 0.5) if home else level.get("tint", Color(0.60, 0.58, 0.76)) * FAR_FROM_FIRE * (1.3 if level.id > 20 else 1.0)
	stage.add_child(dark)
	# scenery, from far to near
	var dim := Color.WHITE if home else Color(0.86, 0.84, 0.92)
	_layer("bg_sky", 0.05, dim, -100.0)
	high_clouds = []
	if home:
		for c: Array in [[150.0, 3.0], [215.0, -5.0]]: # they hide the horizon when you look up
			high_clouds.append(_fog(c[0], 0.0, c[1], 1.0, CLOUDS))
	_layer("bg_far", 0.2, dim) if not level.has("graves") else court.sky()
	_fog(150, 0.25, 5.0, 0.8)
	if not level.has("graves"):
		_layer("bg_mid", 0.42, dim)
	_fog(190, 0.5, -9.0, 1.0)
	var name := "village" if home else "floor%d" % level.id
	village = null
	if home:
		_layer("village_back", 0.7, dim, 120.0)
		_layer("forest_far", 0.5, dim, 0.0, 1160.0)
		_fog(170, 0.6, 6.0, 0.7)
		_layer("forest_mid", 0.75, dim, 0.0, 1700.0)
		for c: Array in Village.CLOUDS_BEHIND:
			_fog(c[0] * c[1], c[1], c[2], c[3], CLOUDS)
		for c: Array in Village.STORM_BEHIND:
			_fog(c[0] * c[1] - 30.0, c[1], c[2], 1.0, STORM).modulate = c[3]
		village = Village.new()
		village.build(self)
		for c: Array in Village.CLOUDS_BEFORE: # these pass faster than the wall, so you feel the height
			_fog(c[0] * c[1], c[1], c[2], c[3], CLOUDS).z_index = 6
		for c: Array in Village.STORM_BEFORE:
			var s := _fog(c[0] * c[1], c[1], c[2], 1.0, STORM)
			s.modulate = c[3]
			s.z_index = 6
		village.storm_light()
	else:
		var wall := _picture(lit(name + "_wall"))
		wall.modulate = Color(0.70, 0.69, 0.76) if level.id < 51 else Color(0.98, 0.94, 1.0) # keeps the back wall behind the ledges
		heights.walls(level)
		door = _sprite(lit("door"), 2, 1, 1 if door_open else 0, level.door_x, 48, 110)
	if level.has("bell"):
		great_bell = _sprite(lit("greatbell"), 9, 1, 4, level.bell.x, 70, 6)
		great_bell.position.y = BELL_AT + level.bell.y - 226.0
	for at: Vector2 in level.torches if not home else []:
		var s := _sprite(TORCH, 8, 1, 0, at.x, 16, 34) if level.id < 21 else _sprite(FLAMES, 8, 1, 0, at.x, 16, 54)
		s.position.y = at.y if level.id < 21 else at.y + 10.0 # in the hearth
		s.material = glow
		var l := _light(Color(1.0, 0.57, 0.25), 3.5, 260.0)
		l.position = at - Vector2(0, 14)
		torches.append([s, l, at.x])
		if level.id > 30: # the kitchens have their hearths
			_sprite(lit("firebowl"), 1, 1, 0, at.x, 32, 16).position.y = at.y + 9.0
	for at: Vector2 in level.get("lamps", []): # small ones, in the wings
		var s := _sprite(TORCH, 8, 1, 0, at.x, 16, 34)
		s.position.y = at.y
		s.material = glow
		var l := _light(Color(1.0, 0.57, 0.25), 3.0, 215.0)
		l.position = at - Vector2(0, 14)
		torches.append([s, l, at.x])
	heights.build(self)
	if not home:
		_moonlight(level.get("decor", {}))
	if level.id == 19:
		bier = _picture(lit("bier"))
		bier.centered = true
		bier.modulate = Color(1.3, 1.28, 1.3)
	if level.has("chest_x") and not level.has("of"):
		chest = _sprite(lit("chest"), 4, 1, 0, level.chest_x, 40, 68)
		chest_light = _light(Color(1.0, 0.7, 0.35), 0.0, 150.0)
		chest_light.position = Vector2(level.chest_x, 280)
	else:
		chest = null
	stone = _sprite(lit("props"), 4, 1, 0, 0.0, 48, 68)
	stone.visible = false
	loot = Loot.new()
	loot.build(self)
	hero = Doll.new()
	stage.add_child(hero)
	hero.z_index = 2
	hero.dress(Items.look(service.gear, service.hero.cls))
	magic.build(self)
	hero_light = _light(Color(1.0, 0.74, 0.46), 0.5, 150.0)
	swing_light = _light(Color(0.75, 0.85, 1.0), 0.0, 130.0)
	for i in 7 if home else 1:
		var ground := _picture(lit(name + ("_ground%d" % i if home else "_ground")))
		ground.z_index = 1
		if home:
			ground.position = Vector2(490 * i, 296)
		else:
			ground.modulate = Color(1.15, 1.13, 1.12)
	if not home:
		heights.grounds(level)
	if home:
		_layer("village_tree", 1.12, Color(0.96, 0.92, 0.98))
		layers[-1][0].z_index = 6
		_layer("forest_front", 1.12, Color.WHITE, 0.0, 2780.0)
		layers[-1][0].z_index = 6
	for b: Dictionary in level.get("basins", []):
		_pool(b)
	_fog(236, 1.0, 14.0, 0.4).z_index = 3
	heights.place(level)
	heat.build(self)
	siege.build(self)
	mirrors.build(self)
	garden.build(self)
	forge.build(self)
	books.build(self)
	church.build(self)
	court.build(self)
	effects = Node2D.new()
	effects.z_index = 5
	effects.material = glow
	effects.draw.connect(_draw_effects)
	stage.add_child(effects)
	for i in 34:
		motes.append([randf_range(0, 640), randf_range(30, 300), randf_range(0.05, 0.3), randf() * TAU])
	lift = 0.0
	arrival = 0.0
	jump_camera()

## No gliding: he is somewhere else now.
func jump_camera() -> void:
	cam_x = _camera_goal()
	cam_y = heights.height(world.player) if world.level.id > 0 else cam_y

const AIR := 4.0 # see view/water.gdshader
func _pool(b: Dictionary) -> void:
	var r := ColorRect.new()
	r.material = ShaderMaterial.new()
	r.material.shader = preload("res://view/water.gdshader")
	r.material.set_shader_parameter("left", b.x)
	r.material.set_shader_parameter("pool", 1.0 if b.has("bottom") else 0.0)
	r.material.set_shader_parameter("roofed", 1.0 if b.has("roof") else 0.0)
	r.z_index = 3
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(r)
	pools.append([r, b])

## Everybody who stands in water makes waves, drops and noise.
func _wet(id: int, body, steps: bool) -> void:
	var was: float = wets.get(id, body.wet)
	wets[id] = body.wet
	if body.wet <= 0.0:
		return
	var top: float = body.y - body.wet
	if was <= 0.0 and body.vy > 90.0 or id == 0 and body.landed == 1 and body.land_speed > 150.0: # in it goes
		rings.append([body.x, 0, 3.0])
		_burst(body.x, top, 22, WATER, 130)
		Sound.at("plunge_in", body.x, body.y)
	elif steps:
		rings.append([body.x + body.facing * 5.0, 0, 1.3])
		_burst(body.x, top, 5, WATER, 62)
		Sound.at("step_water", body.x, body.y, -3.0 if id == 0 else -9.0)
	elif absf(body.vx) > 150.0 and time % 3 == 0:
		_burst(body.x, top, 3, WATER, 100)
		if time % 6 == 0:
			rings.append([body.x, 0, 1.6])

## Where the surface is over this place. Without water: the ground.
func _surface(x: float, y: float) -> float:
	var b: Dictionary = world.basin_at(x, y)
	return y if b.is_empty() or b.y > y else b.y

## Six dead soldiers carry it. When one of them sees you, it falls.
func _step_bier() -> void:
	if bier == null:
		return
	var six: Array = world.enemies.filter(func(e): return e.id <= 6)
	if bier_fell == 0.0 and six.size() == 6 and six.all(func(e): return e.state == "idle"):
		bier.position = Vector2(530.0, Levels.GROUND - 44.0)
		return
	if bier_fell == 0.0:
		Sound.at("creak_wood", 530.0, 260.0)
	if bier_fell < 38.0:
		bier_fell += 0.4 + bier_fell * 0.16
		bier.position.y = Levels.GROUND - 44.0 + minf(38.0, bier_fell)
		if bier_fell >= 38.0:
			Sound.at("plunge_in", 530.0, 300.0)
			Sound.at("slam", 530.0, 300.0)
			shake = maxf(shake, 5.0)
			for x in [430.0, 530.0, 630.0]:
				rings.append([x, 0, 3.0])
				_burst(x, 296.0, 14, WATER, 120)

## The Abbot's light hangs where his censer is.
func _censer(e, s: Sprite2D) -> void:
	if not lamps.has(e.id):
		lamps[e.id] = _light(Color(0.35, 0.95, 0.75), 0.0, 190.0)
	var way: Vector2 = s.position + (bosses.lamp(e, s.frame) if not e.state in ["under", "surge"] else Vector2(0, -10))
	lamps[e.id].position = lamps[e.id].position.lerp(way, 0.5) if lamps[e.id].energy > 0.05 else way
	var strong: float = {1: 1.5, 2: 1.9, 3: 2.8, 4: 3.4}[e.phase]
	if e.state == "sleep": strong = 0.6
	if e.state == "surge": strong = 3.4
	if e.state == "fallen": strong = 0.0
	if not e.alive(): strong = 0.0
	lamps[e.id].energy = lerpf(lamps[e.id].energy, strong + 0.12 * sin(time * 0.21), 0.1)
	if e.alive() and e.state != "sleep" and time % 3 == 0:
		particles.append([lamps[e.id].position.x + randf_range(-3, 3), lamps[e.id].position.y + randf_range(-3, 3), 0.0, randf_range(-0.5, -0.1), GHOST, randi_range(12, 30), 0.0])

## Fires that the water put out. They burn again when he is dead.
func _drown_fires() -> void:
	var boss = null
	for e in world.enemies:
		if e.species == "abbot":
			boss = e
	if world.level.get("elite", "") != "abbot":
		return
	for i in torches.size():
		var dark: bool = boss != null and (boss.phase >= 3 or boss.phase == 2 and i % 2 == 1) and (boss.alive() or boss.t < 60 + i * 30)
		if torches[i][0].visible == dark:
			torches[i][0].visible = not dark
			Sound.at("splash" if dark else "torch_on", torches[i][2], 190.0)
			_burst(torches[i][2], 188.0, 14, Color("6b6270") if dark else Color("f7a83c"), 60)
		if dark:
			torches[i][1].energy = 0.0

func _step_bell() -> void:
	_step_bier()
	_drown_fires()
	swing = maxf(0.0, swing - 0.0035)
	for i in tolls.size():
		tolls[i] -= 1
	if not tolls.is_empty() and tolls[0] <= 0:
		tolls.pop_front()
		if great_bell:
			swing = 1.0
			Sound.at("toll", great_bell.position.x, 180.0, 0.0, 1.0)
			for b: Dictionary in world.level.get("basins", []):
				for i in 3:
					rings.append([b.x + randf() * b.w, i * 4, 2.0])
		else:
			Sound.play("toll", -7.0, 0.94)
	if great_bell:
		great_bell.frame = clampi(4 + roundi(4.0 * swing * sin(time * 0.055)), 0, 8)

func _step_water() -> void:
	_step_bell()
	for b: Dictionary in world.level.get("basins", []):
		if not b.has("roof") and randf() < 0.006 * b.w / 400.0: # drops from the ceiling
			var x: float = b.x + randf() * b.w
			rings.append([x, 0, 0.9])
			Sound.at("drip", x, b.y, -6.0)
	for q: Array in rings:
		q[1] += 1
	rings = rings.filter(func(q): return q[1] < 110).slice(-40)

func _picture(tex: Texture2D) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	stage.add_child(s)
	return s

## A pale glow in front of each window and hole in the wall.
func _moonlight(decor: Dictionary) -> void:
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	add.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	var at: Array = decor.get("windows", []).map(func(x): return Vector2(x, 160))
	if decor.has("breach"):
		at.append(Vector2(decor.breach[0], decor.breach[1]))
	for p: Vector2 in at:
		var s := _picture(_light_texture())
		s.material = add
		s.centered = true
		s.position = p
		s.scale = Vector2.ONE * 1.5
		s.modulate = Color(0.32, 0.4, 0.52, 0.3)

func _layer(name: String, follow: float, dim: Color, y := 0.0, x := 0.0) -> void:
	var s := _picture(load("res://assets/sprites/%s.png" % name))
	s.material = glow
	s.modulate = dim
	layers.append([s, follow, y, x])

func _fog(y: float, follow: float, speed: float, alpha: float, tex := FOG) -> Sprite2D:
	var s := _picture(tex)
	s.material = glow
	s.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	s.region_enabled = true
	s.modulate = Color(1, 1, 1, alpha)
	fogs.append([s, speed, follow, y])
	return s

func _sprite(tex: Texture2D, cols: int, rows: int, frame: int, x: float, foot_x: int, foot_y: int) -> Sprite2D:
	var s := _picture(tex)
	s.hframes = cols
	s.vframes = rows
	s.frame = frame
	s.offset = Vector2(-foot_x, -foot_y)
	s.position = Vector2(x, Levels.GROUND)
	return s

func _light(color: Color, energy: float, size: float) -> PointLight2D:
	var l := PointLight2D.new()
	l.texture = _light_texture()
	l.color = color
	l.energy = energy
	l.height = 26.0
	l.texture_scale = size / 128.0
	stage.add_child(l)
	bulbs.append(l)
	return l

## A piece of wall can only have so many lights, and dark ones count too. So everything that cannot be seen is switched off.
func _bulbs() -> void:
	bulbs = bulbs.filter(func(l): return is_instance_valid(l))
	for l: PointLight2D in bulbs:
		l.enabled = l.energy > 0.01 and absf(l.global_position.x - cam_x - SIZE.x * 0.5) < SIZE.x * 0.5 + 128.0 * l.texture_scale

static var _light_tex: GradientTexture2D
static func _light_texture() -> GradientTexture2D:
	if _light_tex == null:
		var g := Gradient.new()
		g.offsets = PackedFloat32Array([0.0, 0.25, 0.55, 0.8, 1.0])
		g.colors = PackedColorArray([Color.WHITE, Color(0.62, 0.62, 0.62), Color(0.22, 0.22, 0.22), Color(0.06, 0.06, 0.06), Color.BLACK])
		_light_tex = GradientTexture2D.new()
		_light_tex.gradient = g
		_light_tex.fill = GradientTexture2D.FILL_RADIAL
		_light_tex.fill_from = Vector2(0.5, 0.5)
		_light_tex.fill_to = Vector2(1.0, 0.5)
		_light_tex.width = 256
		_light_tex.height = 256
	return _light_tex

# --- every tick ---------------------------------------------------------------

func _physics_process(_delta: float) -> void:
	time += 1
	if ui.bare and leaving == 0:
		ui.wipe = maxf(0.0, ui.wipe - 0.02)
	ui.step()
	_hear()
	if leaving > 0:
		leaving -= 1
		ui.wipe = 1.0 - leaving / 34.0
		_remember()
		if leaving == 0:
			go(bound)
	elif ui.busy():
		var held := false
		for a in ["up", "down", "left", "right"]: # arrows repeat while they are held
			held = held or Input.is_action_pressed(a)
			if hero_ui.typing(): # the letters belong to the name
				break
			if Input.is_action_just_pressed(a) or (Input.is_action_pressed(a) and repeat > 16 and repeat % 5 == 0):
				ui.press(a)
				break
		repeat = repeat + 1 if held else 0
		for a in ["cancel", "bag", "ok", "switch", "drop", "jewel", "sort"]:
			if Input.is_action_just_pressed(a) and not hero_ui.typing():
				ui.press(a)
				break
		world.player.prev = 0xffff # keys held in a menu do not count as new presses
		_remember()
	else:
		var bits := 0
		if autopilot.is_valid():
			bits = autopilot.call(world)
		else:
			for k: Array in [["left", Player.LEFT], ["right", Player.RIGHT], ["up", Player.UP], ["down", Player.DOWN], ["jump", Player.JUMP], ["attack", Player.ATTACK], ["roll", Player.ROLL], ["drink", Player.DRINK],
					["heavy", Player.HEAVY], ["block", Player.BLOCK], ["sprint", Player.SPRINT],
					["skill1", Player.SKILL1], ["skill2", Player.SKILL2], ["skill3", Player.SKILL3], ["skill4", Player.SKILL4]]:
				if Input.is_action_pressed(k[0]):
					bits |= k[1]
			if nudge > 0:
				nudge -= 1
				bits |= Player.UP
		_remember()
		world.tick(bits)
		_track()
		_events()
		ui.wipe = maxf(0.0, ui.wipe - 0.045)
		if world.player.state != "dead":
			_interact()
		else:
			_dying()
	_step_effects()

func _process(delta: float) -> void:
	_show(Engine.get_physics_interpolation_fraction(), delta)

func _events() -> void:
	var list := world.events
	world.events = []
	for e: Dictionary in list:
		if court.event(e) or church.event(e) or books.event(e) or forge.event(e) or garden.event(e) or mirrors.event(e) or siege.event(e) or heat.event(e) or bosses.event(e) or magic.event(e) or heights.event(e):
			continue
		match e.type:
			"hit":
				var hard: bool = world.player.act.get("heavy", false)
				Sound.at({"spider": "hit_shell", "widow": "hit_shell", "egg": "hit_shell", "guard": "hit_metal", "warrior": "hit_bone", "wretch": "hit_bone", "cantor": "hit_bone", "drowned": "hit_wet", "eel": "hit_wet", "abbot": "hit_wet", "tallow": "hit_wet", "halberdier": "hit_metal", "captain": "hit_metal", "silver": "hit_metal", "shardling": "hit_glass", "porcelain": "hit_china", "reflection": "hit_glass", "faceless": "hit_glass", "graft": "hit_bone", "strawman": "hit_straw", "briar": "hit_wood", "gardener": "hit_wood", "striker": "hit_metal", "clinker": "hit_slag", "ashwing": "hit_bone", "hollow": "hit_metal", "chained": "hit_metal", "inkling": "hit_wet", "folio": "hit_paper", "lector": "hit_paper"}.get(e.who.species, "hit_flesh"), e.x, e.y, 2.0 if hard else 0.0, 0.85 if hard else 1.0)
				rumble(0.5 if hard else 0.25, 0.1)
				numbers.append([e.x, e.y - 12, str(int(e.value)), UI.BONE, 45])
				_burst(e.x, e.y, 9, _blood(e.who), 90)
				shake = maxf(shake, 4.5 if hard else 2.5)
			"crit":
				Sound.at("crit", e.x, e.y)
				rumble(0.9, 0.25)
				numbers.append([e.x, e.y - 20, str(int(e.value)), UI.GOLD, 70, 2])
				_burst(e.x, e.y, 34, _blood(e.who), 170)
				shake = 7.0
				flare = 1.6
			"guarded":
				Sound.at("guard_metal" if service.gear.get("shield", {}).get("id", "coffin") in ["kite", "tower", "buckler", "pot"] else "guard_wood", e.x, e.y)
				rumble(0.4, 0.12)
				if e.value > 0:
					numbers.append([e.x, e.y - 18, str(int(e.value)), UI.DIM, 40])
				_burst(e.x, e.y, 10, Color("e8c65a"), 110)
				shake = maxf(shake, 3.0)
			"parry":
				Sound.at("parry", e.x, e.y)
				rumble(0.7, 0.15)
				numbers.append([e.x, e.y - 24, "Parry", UI.GOLD, 55])
				_burst(e.x, e.y, 26, Color("fff0b8"), 190)
				shake = 4.0
				flare = 2.4
			"guard_broken":
				Sound.at("guard_broken", e.x, e.y)
				rumble(1.0, 0.35)
				numbers.append([e.x, e.y - 14, "Guard broken", UI.RED, 60])
				_burst(e.x, e.y + 12, 16, Color("6d4a2d"), 130)
				shake = 6.0
			"charged":
				Sound.at("charged", e.x, e.y)
				_burst(e.x + world.player.facing * 6.0, e.y, 16, Color("fff0b8"), 80)
				flare = 1.2
			"plunge":
				Sound.at("slam", e.x, e.y, -4.0, 1.2)
				_burst(e.x, e.y, 14, Color("6b6270"), 90)
				shake = maxf(shake, 4.0)
			"tired":
				Sound.play("tired")
				ui.tired = 28
			"player_hit":
				Sound.play("hurt")
				Sound.at("hit_flesh", e.x, e.y, 1.0, 0.9)
				rumble(0.8, 0.25)
				numbers.append([e.x, e.y - 24, str(int(e.value)), UI.RED, 50])
				_burst(e.x, e.y, 14, Color("a3262a"), 110)
				shake = 5.0
			"kill":
				Sound.at("die_" + e.who.species, e.x, e.y)
				_burst(e.x, e.y + 8, 16, _blood(e.who).darkened(0.2), 120)
				var got := service.report_kill(e.who.role, e.who.species, e.x)
				_rewards(got, e.x, e.y)
				_learn(got, e.x, e.y)
				if e.who.role == "elite":
					_open("The Elite is dead")
				elif e.who.role == "boss" and e.who.ghost:
					ui.boss = null
					_unlock()
					shake = 9.0
					Sound.play("boss_dead")
					ui.big("At rest", "Its throne is empty now. The way back is open", 200, UI.GOLD)
				elif e.who.role == "boss":
					ui.boss = null
					_unlock()
					shake = 9.0
					Sound.play("boss_dead")
					ui.big(Rules.BOSSES[e.who.species].dead, Rules.BOSSES[e.who.species].after, 200, UI.GOLD)
				elif e.who.role == "robber":
					ui.toast("You took your things back.", UI.GOLD)
			"heal":
				Sound.play("heal")
				service.use_flask()
				_burst(e.x, e.y, 12, Color("cf4238"), 50)
			"land":
				Sound.at("slam" if e.who == null and ui.boss != null else "land", e.x, e.y)
				_burst(e.x, e.y, 7, Color("5e5966"), 50)
				if e.who == null and ui.boss != null:
					shake = maxf(shake, 3.0)
			"player_land":
				Sound.at("land", e.x, e.y, clampf((e.value - 260.0) / 40.0, -8.0, 4.0))
				if e.value > 200.0:
					_burst(e.x, e.y, 8, Color("6b6270"), 48)
			"splash":
				Sound.at("splash", e.x, e.y)
				_burst(e.x, e.y, 8, Color("7fa32e"), 60)
			"summon":
				Sound.at("roar", e.x, e.y, -4.0, 1.25)
				ui.toast("It calls for help.", UI.RED)
			"cleared":
				if world.level.has("of"):
					continue
				Sound.play("cleared")
				if service.chest == "ready" and not service.safe_chest():
					ui.toast("The floor is quiet. The Reliquary opens its eyes.", UI.GOLD)
			"block":
				Sound.at("guard_wood" if e.who.species == "warrior" else "guard_metal", e.x, e.y)
				jolts[e.who.id] = 9
				numbers.append([e.x, e.y - 14, "Blocked", UI.DIM, 40])
				_burst(e.x, e.y, 7, Color("e8c65a"), 100)
			"break":
				Sound.at("guard_broken", e.x, e.y, 0.0, 1.15)
				numbers.append([e.x, e.y - 14, "Broken!", UI.GOLD, 55])
				_burst(e.x, e.y, 18, Color("f4e3a0"), 150)
				shake = 5.0
			"slam":
				Sound.at("slam", e.x, e.y)
				rumble(0.6, 0.2)
				_burst(e.x, e.y, 18, Color("6b6270"), 110)
				shake = 6.0
			"throw", "catch":
				Sound.at("swing_big" if e.type == "throw" else "guard_wood", e.x, e.y)
			"bash":
				Sound.at("swing_big", e.x, e.y)
			"hiss", "squeak", "moan", "clank", "rattle", "chitter", "spit", "lay":
				Sound.at(e.type, e.x, e.y)
			"vespers": # the evening bell: the water listens to him
				tolls = [1, 70]
				Sound.play("sing")
				rumble(0.8, 0.6)
				shake = 6.0
				ui.toast("The water rises." if e.value < 3.0 else "The last lights go out.", UI.DIM)
			"chain":
				Sound.at("chain_swing", e.x, e.y)
			"grab":
				Sound.at("plunge_in", e.x, e.y, 0.0, 1.1)
				rings.append([e.x, 0, 3.0])
				_burst(e.x, _surface(e.x, e.y), 18, WATER, 150)
			"gurgle", "hiss_wet", "sing", "glow", "light", "bell_low":
				Sound.at(e.type, e.x, e.y)
				if e.type == "bell_low":
					shake = maxf(shake, 4.0)
				elif e.type == "light":
					_burst(e.x, e.y, 12, GHOST, 70)
			"flop":
				Sound.at("flop", e.x, e.y)
				_burst(e.x, e.y, 10, WATER, 70)
			"fade":
				_burst(e.x, e.y, 14, GHOST, 80)
			"bubbles":
				var top := _surface(e.x, e.y)
				Sound.at("bubbles", e.x, top, 0.0 if e.value > 0.0 else -8.0)
				for i in 16 if e.value > 0.0 else 6:
					particles.append([e.x + randf_range(-13, 13), top + randf_range(0, 14), randf_range(-0.08, 0.08), randf_range(-0.45, -0.15), Color("b9d6cc"), randi_range(18, 60 if e.value > 0.0 else 40), 0.0])
				rings.append([e.x, 0, 2.2 if e.value > 0.0 else 1.1])
			"surge", "splash_down":
				var top := _surface(e.x, e.y)
				Sound.at("plunge_in", e.x, top, 2.0, 0.85)
				rings.append([e.x, 0, 4.0])
				_burst(e.x, top, 34, WATER, 190)
				_burst(e.x, top, 14, Color("cfe2dc"), 150)
			"dive":
				var top := _surface(e.x, e.y)
				Sound.at("plunge_in", e.x, top, -4.0)
				rings.append([e.x, 0, 3.0])
				_burst(e.x, top, 16, WATER, 90)
			"tide":
				tolls = [1] if e.value < 2.0 else [1, 62]
			"ring":
				tolls = [1]
				shake = maxf(shake, 5.0)
				rumble(0.7, 0.4)
			"raised":
				Sound.at("raised", e.x, e.y)
				for i in 26:
					particles.append([e.x + randf_range(-16, 16), e.y - randf_range(0, 6), randf_range(-0.1, 0.1), randf_range(-1.0, -0.2), GHOST, randi_range(24, 60), 0.0])
			"open":
				Sound.at("open", e.x, e.y)
			"unwall":
				Sound.at("unwall", e.x, e.y)
				_burst(e.x, e.y - 24.0, 22, Color("9a8a6a"), 120)
			"dirt", "collapse":
				Sound.at("dirt", e.x, e.y)
				_burst(e.x, e.y, 14, Color("4a382a"), 80)
			"dust":
				_burst(e.x, e.y, 6, Color("6b6270"), 60)
			"hatch":
				Sound.at("hatch", e.x, e.y)
				_burst(e.x, e.y - 12, 16, Color("b06a4a"), 100)
			"roar":
				Sound.play("roar_" + world.level.elite if e.y < 230.0 and world.level.elite in ["abbot", "gristle", "captain", "faceless", "gardener", "chained", "archivist", "choir", "king"] else "roar")
				rumble(1.0, 0.8)
				shake = 8.0
				for boss in world.enemies:
					if boss.role == "boss" and ui.boss != boss:
						ui.boss = boss
						ui.big(boss.title(), Rules.BOSSES[boss.species].wakes, 120)
			"player_dead":
				Sound.play("death")
				var falls := ceili(service.coins * Rules.DEATH_COIN_LOSS)
				if falls > 0: # his purse opens. These coins stay where they fall
					Sound.play("coins")
					for i in clampi(falls / 2, 3, 24):
						coins.append([e.x, e.y - 22.0, randf_range(-2.2, 2.2), randf_range(-3.4, -1.2), 0, 9000])
				rumble(1.0, 0.6)
				ui.big("BURIED", "The tower keeps your bag" if not service.items.is_empty() else "The tower lets you go, this time", 170)

## The dead have none.
func _blood(who) -> Color:
	return CourtView.GREEN if who.ghost else BLOOD[who.species]

func _dying() -> void:
	dead_t += 1
	ui.fade = clampf((dead_t - 110) / 50.0, 0.0, 1.0)
	if dead_t >= 170:
		var at: Vector2 = Vector2(court.hall.level.throne_x, Levels.GROUND) if world.level.has("of") else world.player.firm if world.level.has("wings") and world.player.firm != Vector2.INF else Vector2(world.player.x, Levels.GROUND)
		var lost := service.die(at.x, now(), at.y)
		go(0)
		if lost.items > 0 or lost.coins > 0:
			var what: Array = (["%d coins" % lost.coins] if lost.coins > 0 else []) + (["%d item(s) of your bag" % lost.items] if lost.items > 0 else [])
			ui.toast("%s lie in your grave on floor %d. Only you can dig it for 1 hour." % [" and ".join(what), service.grave.floor], UI.RED)

func _rewards(got: Dictionary, x: float, y: float) -> void:
	_coins_jump(got.coins, x, y)
	if not got.drops.is_empty():
		Sound.play("drop_%d" % got.drops.map(func(d): return Items.rarity(d.item)).max())
	loot.spill(got.drops, x, y)
	if got.drops.any(func(d): return Items.rarity(d.item) >= 4):
		flare = 2.0
		shake = maxf(shake, 4.0)
	if got.get("flasks", 0) > 0:
		ui.toast("Found: %d flask(s)" % got.flasks, UI.GOLD)
	if world.player.flasks != service.flasks:
		world.command("flasks", service.flasks)

## Experience. With a new level all wounds close, and there are points to spend.
func _learn(got: Dictionary, x: float, y: float) -> void:
	if got.exp > 0:
		numbers.append([x + 22, y - 2, "%d exp" % got.exp, Color("b9a2d8"), 55, Text.SMALL])
	if got.ups == 0:
		return
	var level: int = service.hero.level
	world.command("level", service.stats())
	magic.grow()
	Sound.play("level_up")
	rumble(0.4, 0.4)
	flare = maxf(flare, 1.6)
	numbers.append([world.player.x, world.player.y - 74.0, "Level %d" % level, UI.GOLD, 110, 2])
	ui.toast("Level %d. You have %d points to spend: [C]" % [level, service.hero.points], UI.GOLD)
	for name: String in Hero.skills(service.hero.cls):
		var q: Dictionary = Hero.SKILLS[name]
		if q.level <= level and q.level > level - got.ups:
			ui.toast("New skill: %s, key %d" % [q.name, q.key], Color("7fa8e0"))

## The top of the steps or of the floor at x: a grave stands on solid ground.
func _solid_at(x: float) -> float:
	return world.level.solids.reduce(func(best, s): return minf(best, s.position.y) if s.position.y > 100.0 and x > s.position.x and x < s.end.x else best, Levels.GROUND)

func _coins_jump(n: int, x: float, y: float) -> void:
	if n > 0:
		numbers.append([x, y - 14, "+%d" % n, UI.GOLD, 60])
		for i in clampi(n / 2, 2, 16):
			coins.append([x, y, randf_range(-1.7, 1.7), randf_range(-3.6, -1.8), 0, randi_range(34, 58) + i])

func _open(text: String) -> void:
	chest.frame = 2
	ui.boss = null
	Sound.play("bell")
	ui.toast(text + ("." if door_open else ". The door is open."), UI.GOLD)
	_unlock()

func _unlock() -> void:
	if not door_open and service.open_way():
		door_open = true
		door.frame = 1
		Sound.play("gate")

## Nobody walks away from the Elite that he woke.
func _shut() -> void:
	if door_open:
		door_open = false
		door.frame = 0
		Sound.play("gate")
		ui.toast("The door falls shut.", UI.RED)

# --- things to use ------------------------------------------------------------

func _interact() -> void:
	ui.fade = maxf(0.0, ui.fade - 0.04)
	var x: float = world.player.x
	var l := world.level
	var act := Callable()
	ui.prompt = ""
	var thing := loot.near(x, world.player.y)
	if not thing.is_empty():
		ui.prompt = "[E] Pick up"; act = _pick_up.bind(thing)
	elif _grave_here() and absf(x - service.grave.x) < 38.0 and absf(world.player.y - _grave_y()) < 60.0:
		ui.prompt = "[E] Dig up your grave"; act = _dig
	elif not court.near(x).is_empty():
		ui.prompt = court.near(x)[0]; act = court.near(x)[1]
	elif chest and absf(x - l.chest_x) < 34.0 and service.chest == "ready" and world.cleared:
		ui.prompt = "[E] The Reliquary"; act = _ask_pull
	elif chest and absf(x - l.chest_x) < 34.0 and service.chest == "locked":
		ui.prompt = "Sealed while anything lives here"; act = _locked
	elif absf(x - l.door_x) < 28.0:
		if door_open:
			ui.prompt = "[E] Enter the tower" if l.id == 0 else "[E] Climb"
			act = _leave
		else:
			if service.chest in ["elite", "elite_fight"]:
				ui.prompt = "Locked while the Elite lives"; act = _locked
			elif service.safe_chest() and service.chest == "locked":
				ui.prompt = "Locked while the master of this floor lives"; act = _locked
			else:
				ui.prompt = "[E] Open the door"; act = _unlock
	elif l.id > 0 and x < TerrainView.STAIRS + 34.0:
		ui.prompt = "[E] Go down"; act = _descend
	elif l.has("wings") and world.player.grounded and world.player.state == "move" and not _reachable().is_empty():
		ui.prompt = _reachable(); act = func(): nudge = 2
	elif l.id == 0 and absf(x - l.vault_x) < 30.0:
		ui.prompt = "[E] Vault"; act = _shelf.bind("vault")
	elif l.id == 0 and absf(x - l.forge_x) < 48.0:
		ui.prompt = "[E] Blacksmith"; act = _shelf.bind("smith")
	elif l.id == 0 and absf(x - l.market_x) < 60.0:
		ui.prompt = "[E] Blackmarket"; act = _shelf.bind("market")
	elif l.id == 0 and absf(x - l.tavern_x) < 50.0:
		ui.prompt = "[E] The Last Campfire"; act = _tavern
	if autopilot.is_valid():
		return
	if Input.is_action_just_pressed("help"):
		_help()
	elif Input.is_action_just_pressed("pause"):
		_pause()
	elif Input.is_action_just_pressed("drink") and world.player.flasks == 0:
		ui.flask_empty = 30
		Sound.play("ui_no")
	elif act.is_valid() and Input.is_action_just_pressed("use"):
		act.call()
	elif Input.is_action_just_pressed("switch"):
		switch_weapon()
	elif Input.is_action_just_pressed("bag") and world.player.can_switch():
		_shelf("bag")
	elif Input.is_action_just_pressed("sort") and world.player.can_switch():
		Sound.play("bag_open")
		_open_hero("status")

## What "up" would do here.
func _reachable() -> String:
	var p = world.player
	if world.terrain.portal_at(p.x, p.y) >= 0:
		return "[W] Step into the mirror" if world.level.id <= 70 else "[W] Step into the dark"
	if not world.terrain.font_at(p.x, p.y).is_empty():
		return "[W] Drink"
	if not world.terrain.ladder_at(p.x, p.y).is_empty():
		return "[W] Climb"
	return "[S] Climb down" if not world.terrain.ladder_at(p.x, p.y, true).is_empty() else ""

## The stairs at the start of every floor.
func _descend() -> void:
	var id: int = world.level.id
	var warn: Array = ["You leave %d item(s) on the ground!" % loot.left()] if loot.left() > 0 else []
	var where: String = "the Village" if id == 1 else "floor %d, %s" % [id - 1, Levels.get_floor(id - 1).name]
	ui.menu("The stairs down", warn + (["Its monsters have come back. You arrive at its end."] if id > 1 else []), [
		{"text": "Go down to %s" % where, "call": travel.bind(id - 1, id > 1)}, _back()])

func _locked() -> void:
	Sound.play("locked")
	shake = maxf(shake, 1.5)

## In a wing the grave has its own height.
func _grave_y() -> float:
	var y: float = service.grave.get("y", Levels.GROUND)
	return y if heights.inside(service.grave.x) else _solid_at(service.grave.x)

func _grave_here() -> bool:
	return not service.grave.is_empty() and int(service.grave.floor) == court.floor_id() and not world.level.has("of")

func switch_weapon() -> void:
	if world.player.can_switch():
		service.swap_weapons()
		Sound.play("swap")
		_hold()
		ui.swapped = 90

func _hold() -> void:
	world.command("weapon", service.weapon())
	world.command("gear", service.stats())
	hero.dress(Items.look(service.gear, service.hero.cls))

func _shelf(place: String) -> void:
	ui.mode = "items"
	Sound.play({"bag": "bag_open", "vault": "vault_open"}.get(place, "ui_open"))
	shelf.open(place)

func _pick_up(thing: Dictionary) -> void:
	if service.pick_up(thing.uid):
		loot.take(thing.uid)
		Sound.play(ItemsUI.sound_of(thing.item))
		_burst(thing.x, thing.y - 6.0, 8, ItemsUI.color_of(thing.item), 50)
		ui.toast(Items.title(thing.item), ItemsUI.color_of(thing.item))
	else:
		ui.toast("Your bag is full.", UI.RED)
		Sound.play("ui_no")

func _back(call := func(): pass) -> Dictionary:
	return {"text": "Back", "call": call, "back": true}

func _dig() -> void:
	var x := world.player.x
	var got := service.dig(now())
	_burst(x, world.player.y, 16, Color("45372b"), 90)
	Sound.play("dig")
	if got.is_empty():
		ui.toast("Empty. Something else dug here first.", UI.RED)
		if service.has_robber():
			world.command("robber", clampf(x + 120.0, 60.0, world.level.width - 60.0))
		return
	loot.spill(got.drops, x, world.player.y)
	_hold()
	_coins_jump(got.coins, x, world.player.y - 8.0)
	if not got.items.is_empty():
		ui.toast("You put your old gear on again. %d item(s) are back." % got.items.size(), UI.GOLD)
	if got.coins > 0:
		ui.toast("Your %d coins are back." % got.coins, UI.GOLD)

func _ask_pull() -> void:
	ui.menu("The Reliquary", ["Three bone reels. Each symbol you see is yours.", Rules.BOSSES[world.level.elite].chest if service.safe_chest() else "Two or more skulls wake the Elite: 40%"], [
		{"text": "Pull", "call": _pull}, _back()])

func _pull() -> void:
	chest.frame = 1
	Sound.play("lever")
	var r := service.pull(world.level.chest_x)
	if r.is_empty():
		return
	ui.reels(r, func():
		if r.win:
			_rewards(r.got, world.level.chest_x, 262.0)
			_open("The Reliquary pays")
		else:
			chest.frame = 3
			_shut()
			_ask_elite())

func _ask_elite() -> void:
	var cost := service.reroll_cost()
	var loot: String = {2: "normal", 3: "good", 4: "great", 5: "the best"}[service.elite_power]
	ui.menu("Elite %s  %dx" % [Rules.SPECIES[world.level.elite], service.elite_power], ["Its loot will be %s." % loot, "Paying rolls again:  2x 35%   3x 40%   4x 25%", "You have %d coins." % service.coins], [
		{"text": "Fight it at %dx" % service.elite_power, "call": _fight},
		{"text": "Pay %d coins to roll again" % cost, "call": _reroll, "off": service.coins < cost}])

func _reroll() -> void:
	ui.wheel(service.reroll(), _ask_elite)

func _fight() -> void:
	world.command("elite", service.start_elite())
	ui.boss = world.enemies[-1]
	shake = 6.0
	Sound.play("elite_wakes")
	rumble(0.8, 0.5)

func _leave() -> void:
	var id: int = world.level.id
	var warn: Array = ["You leave %d item(s) on the ground!" % loot.left()] if loot.left() > 0 else []
	if id > 0 and service.chest == "locked" and service.kills_left > 0:
		warn.append("The Reliquary stays sealed: %d still alive here." % service.kills_left)
	elif id > 0 and service.chest == "ready":
		warn.append("You have not opened the Reliquary yet.")
	if id == 0:
		if service.deepest == 1 and warn.is_empty():
			travel(1)
			return
		var list := []
		for i in range(service.deepest, 0, -1):
			var grave: String = "   (your grave)" if not service.grave.is_empty() and int(service.grave.floor) == i else ""
			list.append({"text": "Floor %d   %s%s" % [i, Levels.get_floor(i).name, grave], "call": travel.bind(i)})
		list.append(_back())
		ui.menu("The tower", warn + ["You may start on any floor you have reached."], list)
	else:
		ui.menu("The stairs", warn + ["Flasks left: %d. The Village refills them." % service.flasks], [
			{"text": "Climb to floor %d" % (id + 1), "call": travel.bind(id + 1)}, {"text": "Return to the Village", "call": travel.bind(0)}, _back()])

func _pause() -> void:
	ui.menu("Paused", ["%s" % ("Village" if world.level.id == 0 else "Floor %d, %s" % [court.floor_id(), world.level.name])], [
		{"text": "Continue", "call": func(): pass}, {"text": "Sound and picture", "call": _settings}, {"text": "How to fight", "call": _help},
		{"text": "Main menu", "call": _to_menu}, {"text": "Save and quit", "call": func(): service.save(); get_tree().quit()}, _back()])
	ui.options[-1].text = "Back to the game"
	ui.options.remove_at(0)

## Leaving the tower like this is not free: what lies on the ground stays there.
func _to_menu() -> void:
	seen.clear()
	go(0)
	_main_menu()

## Where "Back" of the settings and the help leads.
func _return() -> void:
	if ui.bare:
		var was: int = hero_ui.sel # the pointer stays where it was
		_open_hero("title")
		hero_ui.sel = was
	else:
		_pause()

func _settings(at := 0) -> void:
	hero_ui.visible = false # the main menu must not shine through
	var line := func(text: String, key: String) -> Dictionary:
		return {"text": text, "value": func(): return Settings.now[key], "change": func(d): _adjust(key, d)}
	ui.menu("Sound and picture", [], [line.call("Everything", "all"), line.call("Music", "music"), line.call("Effects", "effects"), line.call("Shaking", "shake"),
		{"text": "Full screen: %s" % ("yes" if Settings.now.full else "no"), "call": func(): _full(); _settings(4)}, _back(_return)], [], at)

func _adjust(key: String, d: int) -> void:
	Settings.change(key, d)
	if key == "shake":
		shake = 5.0
	sound.volumes()

func _full() -> void:
	Settings.now.full = not Settings.now.full
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if Settings.now.full else DisplayServer.WINDOW_MODE_WINDOWED)
	Settings.save()

func _help() -> void:
	hero_ui.visible = false
	ui.menu("How to fight", [
		"[J] Light attack      [I] Heavy attack, hold it to charge",
		"[L] Block      [K] Roll      [Shift] Sprint, or keep [K] pressed",
		"Attack while sprinting, or heavy in the air, for other blows",
		"Climb and swim: [W] and [S]. In water [Space] rises. Watch your air",
		"Kick: hold [L], press [J]. It breaks a shield, like heavy attacks do",
		"",
		"Everything costs stamina. Out of stamina, your guard breaks.",
		"White flash: raise the shield right then to parry",
		"Red flash: it cannot be parried. Roll or jump away",
		"Red mark over an enemy: press [J] for a critical attack",
		"It shows after a parry, a broken guard, or behind its back",
		"A deep fall hurts, a very deep one kills. Stairs lead down again",
		"Skills: [1] [2] [3] [4], they cost mana. Points: [C]. Bag: [Tab]",
		"Mouse: left light, right heavy, F block, Ctrl roll",
		"Gamepad: X light, RT heavy, LT block, B roll, right stick skills"], [_back(_return if ui.bare else func(): pass)])

func _tavern(at := 0) -> void:
	ui.menu("The Last Campfire", [RUMORS[(service.trips + service.deepest) % RUMORS.size()], "Coins: %d   Flasks: %d of %d" % [service.coins, service.flasks, Rules.FLASK_MAX]], [
		{"text": "Fill one more flask, 15 coins", "call": func(): service.buy_flask(); Sound.play("coins"); Sound.play("pour"); world.command("flasks", service.flasks); _tavern(0), "off": service.coins < 15 or service.flasks >= Rules.FLASK_MAX},
		{"text": "Sit by the fire (full health)", "call": func(): world.command("rest"); Sound.play("heal"); _burst(world.player.x, world.player.y - 30.0, 14, Color("f7a83c"), 60)},
		_back()], [], at)

# --- drawing the state --------------------------------------------------------

func _remember() -> void:
	before[0] = Vector2(world.player.x, world.player.y + world.player.stair) # on a stair the picture follows softly
	for e in world.enemies:
		before[e.id] = Vector2(e.x, e.y + e.stair)

func _track() -> void:
	var p = world.player
	_moves(p)
	var last: float = walked.get(0, 0.0)
	walked[0] = last + (p.x - before[0].x) * p.facing if p.state in ["move", "guard"] and p.grounded else last
	if p.state == "move" and p.grounded and absf(p.vx) > 90.0 and floorf(last / 28.6) != floorf(walked[0] / 28.6):
		if p.wet <= 0.0: _burst(p.x - p.facing * 6.0, p.y, 3, Color("6b6270"), 32)
	var foot: bool = p.state in ["move", "guard"] and p.grounded and absf(p.vx) > 6.0 and floorf(last / 28.6) != floorf(walked[0] / 28.6)
	_wet(0, p, foot)
	if foot:
		var soft: float = -5.0 if p.state == "guard" else (3.0 if p.sprinting() else 0.0)
		Sound.at("step_dirt" if village else "step_stone", p.x, p.y, soft)
		if service.gear.get("armor", {}).get("id", "") in ["iron", "tower", "habit", "drowned", "cinder", "brigand", "mirror", "plate", "reliquary"]: # felt, vellum, bark and the Sower's coat make no noise
			Sound.at("step_metal", p.x, p.y, soft)
	for e in world.enemies:
		if before.has(e.id):
			var from: float = walked.get(e.id, 0.0)
			walked[e.id] = from + (e.x - before[e.id].x) * e.facing
			if e.species == "drowned" and e.hidden():
				wets[e.id] = e.wet
				if e.awake and absf(e.vx) > 5.0 and time % 9 == 0: # you see where it swims
					rings.append([e.x, 0, 1.5])
				continue
			_wet(e.id, e, e.grounded and absf(e.x - p.x) < 420.0 and floorf(from / 22.0) != floorf(walked[e.id] / 22.0))

## Sounds of what the hero does. The simulation only tells about blows.
func _moves(p) -> void:
	if p.state != was_state:
		match p.state:
			"roll": Sound.at("roll", p.x, p.y)
			"drink": Sound.at("drink", p.x, p.y)
			"guard": Sound.at("shield_up", p.x, p.y, -6.0)
		was_state = p.state
	if p.vy < -300.0 and before[0].y - p.y - p.stair < 6.0 and p.landed > 1 and p.coyote == 0 and not jumped:
		Sound.at("jump", p.x, p.y)
		jumped = true
	elif p.grounded:
		jumped = false
	var cutting: bool = p.state == "attack" and p.t >= p.windup_ticks() and p.recovery() < 0.15
	if cutting and not was_cutting and p.act.get("spell", "") == "":
		var heavy: bool = p.act.heavy or p.weapon.id in ["greatsword", "halberd", "mace", "hammer", "shard", "scythe", "maul", "splitter"]
		if p.act.name == "kick":
			Sound.at("swing_small", p.x, p.y, 0.0, 0.7)
		else:
			Sound.at("swing_big" if heavy else ("swing_small" if p.weapon.id in ["dagger", "spear", "spit", "rapier", "stake", "lance"] else "swing"), p.x, p.y)
	was_cutting = cutting
	var life: float = p.hp / p.gear.hp
	if life < 0.3 and life > 0.0 and time % (46 if life > 0.15 else 34) == 0:
		Sound.play("heart")
	was_life = life

## Which music plays, and how loud the fight in it is.
func _hear() -> void:
	var tune := "village"
	var danger := 0.0
	var id: int = world.level.id
	if id > 0:
		var zone: Array = TUNES[mini((id - 1) / 10, TUNES.size() - 1)]
		tune = zone[0] if id % 10 < 6 and id % 10 > 0 else zone[1]
		for e in world.enemies:
			if e.alive() and not e.state in ["hang", "buried", "sleep", "idle"] and not (e.species == "drowned" and not e.awake) and absf(e.x - world.player.x) < 330.0:
				danger = 1.0
		if world.enemies.any(func(e): return e.state == "fallen"): # it is over. Is it?
			tune = ""
		elif ui.boss != null and ui.boss.alive():
			tune = zone[2] if ui.boss.role == "boss" else "elite"
		elif id % 10 == 0 and not world.cleared:
			tune = ""
		if world.player.state == "dead":
			tune = ""
	var high := smoothstep(0.1, 0.9, lift) if id == 0 else 0.0
	sound.tune(tune)
	sound.air("air_village" if id == 0 else TUNES[mini((id - 1) / 10, TUNES.size() - 1)][3])
	sound.step(danger, ui.busy() or world.player.state == "dead" or (world.player.hp / world.player.gear.hp < 0.22 and world.player.hp > 0.0), high * 9.0)
	if time % 12 == 0:
		var fires := torches.filter(func(t): return t[0] != null).map(func(t): return Vector2(t[2], t[0].position.y))
		if village:
			for x in [225, 850, 1180, 1907, 2103]:
				fires.append(Vector2(x, 270))
		sound.burn(fires, world.player.x)
	if village:
		if village.struck:
			Sound.at("smith", 280.0, 280.0)
		if lift > 0.75 and randf() < 0.004:
			Sound.play("thunder", randf_range(-6.0, 0.0), randf_range(0.8, 1.1))
			flash = 1.0
		if randf() < 0.0012:
			Sound.at("crow", world.player.x + randf_range(-400, 400), 100.0)

func rumble(force: float, seconds: float) -> void:
	if Settings.now.shake > 0:
		Input.start_joy_vibration(0, force * 0.5, force * Settings.now.shake / 10.0, seconds)

func _at(id: int, x: float, y: float, k: float) -> Vector2:
	var now_at := Vector2(x, y)
	var old: Vector2 = before.get(id, now_at)
	return now_at if old.distance_squared_to(now_at) > 900.0 else old.lerp(now_at, k)

func _camera_goal() -> float:
	return clampf(world.player.x - SIZE.x * 0.5 + look, 0.0, world.level.width - SIZE.x)

func _step_effects() -> void:
	shake = maxf(0.0, shake - 0.35)
	flare = maxf(0.0, flare - 0.12)
	flash = maxf(0.0, flash - 0.03)
	_step_coins()
	for t: Array in torches:
		if t[0]:
			t[0].frame = int(time / 5.0 + t[2]) % 8
			if absf(t[2] - cam_x - 320.0) < 400.0 and randf() < 0.05:
				particles.append([t[2] + randf_range(-3, 3), t[1].position.y - 8, randf_range(-0.15, 0.15), randf_range(-0.7, -0.3), Color("f7a83c"), randi_range(30, 70), -0.002])
		t[1].energy = (3.5 if t[0] else 1.1) + 0.2 * sin(time * 0.13 + t[2]) + 0.09 * sin(time * 0.37 + t[2] * 2.0)
	loot.step()
	_step_water()
	heat.step()
	siege.step()
	mirrors.step()
	garden.step()
	forge.step()
	books.step()
	church.step()
	court.step()
	_bulbs()
	magic.step()
	if village:
		village.step()
	heights.step()
	var deep: bool = world.level.has("wings")
	for q: Array in particles:
		q[3] += q[6]
		q[0] += q[2]
		q[1] = minf(q[1] + q[3], Levels.GROUND) if not deep or not heights.inside(q[0]) else q[1] + q[3]
		q[5] -= 1
		if q[3] > 0.0 and not pools.is_empty():
			for w: Array in pools:
				if q[0] > w[1].x and q[0] < w[1].x + w[1].w and q[1] > w[1].y and q[1] < w[1].get("bottom", INF):
					q[5] = 0
	particles = particles.filter(func(q): return q[5] > 0)
	for n: Array in numbers:
		n[1] -= 0.5 * n[4] / 45.0
		n[4] -= 1
	numbers = numbers.filter(func(n): return n[4] > 0)
	for id in jolts:
		jolts[id] = maxi(0, jolts[id] - 1)

## They jump, wait a moment, and fly to the purse in the corner.
func _step_coins() -> void:
	for c: Array in coins:
		c[4] += 1
		if c[4] < c[5]:
			c[3] += 0.2
			c[0] += c[2]
			c[1] += c[3]
			var under := loot.floor_under(world.level, c[0], c[1] - 4.0) - 1.0
			if c[1] > under and c[3] > 0.0:
				c[1] = under
				if c[3] > 1.5 and c[4] < 40:
					Sound.at("coin", c[0], c[1], -4.0)
				c[3] *= -0.42
				c[2] *= 0.6
		else:
			var goal: Vector2 = camera.position + UI.COINS_AT
			var way := goal - Vector2(c[0], c[1])
			var fast := minf(way.length(), 5.0 + (c[4] - c[5]) * 0.9)
			var move := way.normalized() * fast
			c[0] += move.x
			c[1] += move.y
			if way.length() < 12.0:
				c[4] = 9999
				ui.coins_pop = 10
				Sound.play("coin", 0.0, 1.0 + randf() * 0.25)
	coins = coins.filter(func(c): return c[4] < 9999)

func _show(k: float, delta: float) -> void:
	var p = world.player
	var at := _at(0, p.x, p.y + p.stair, k)
	hero.show_pose(_hero_frame(p))
	hero.position = at
	hero.scale.x = p.facing
	if p.state == "skill" and p.skill == "whirl" and p.t >= 9 and p.t < 24: # a full turn, seen from the side
		hero.scale.x = p.facing * (1 if (p.t - 9) / 4 % 2 == 0 else -1)
	hero.visible = not p.gone
	hero.rotation = lerp_angle(hero.rotation, clampf(p.vy * 0.004, -0.6, 0.6) * p.facing if _swims(p) else 0.0, minf(1.0, delta * 9.0))
	hero.modulate.a = 0.72 if p.safe > 0 and p.state != "dead" and time % 8 < 4 else 1.0
	if p.state == "skill" and p.skill == "blink":
		hero.modulate.a = 0.12 if p.t > 2 and p.t < 8 else 0.6
	hero_light.position = at + Vector2(-6 * p.facing, -24)
	hero_light.energy = (0.65 if village else 1.15) + 0.04 * sin(time * 0.2)
	var cutting: bool = p.state == "attack" and p.t >= p.windup_ticks() and p.recovery() < 0.15 and p.act.get("spell", "") == ""
	swing_light.position = at + Vector2(26 * p.facing, -30)
	swing_light.energy = move_toward(swing_light.energy, 0.9 if cutting else 0.0, delta * (30.0 if cutting else 7.0))
	if flare > swing_light.energy:
		swing_light.energy = flare
	if p.state == "attack" and p.charge > 0 and p.t < p.act.windup + 1: # trembling with a heavy attack
		hero.position.x += sin(time * 1.9) * minf(1.0, p.charge / 30.0)
	stone.visible = _grave_here()
	if stone.visible:
		stone.position = Vector2(service.grave.x, _grave_y())
		stone.frame = 1 if service.grave_coins() > 0 else 0 # the coins shine in the earth
	if chest:
		if service.chest == "ready" and world.cleared and not ui.busy():
			chest.frame = 1
		chest_light.color = Color(1.0, 0.2, 0.12) if chest.frame == 3 else Color(1.0, 0.7, 0.35)
		chest_light.energy = 0.0 if chest.frame == 0 else 1.1 + 0.2 * sin(time * 0.08)
	var live := {}
	for e in world.enemies:
		live[e.id] = true
		var like_you: bool = mirrors.mimic(e)
		if sprites.has(e.id) and (sprites[e.id] is Doll) != like_you: # it takes the face off
			sprites[e.id].queue_free()
			sprites.erase(e.id)
		if not sprites.has(e.id):
			if like_you:
				sprites[e.id] = mirrors.doll()
				stage.add_child(sprites[e.id])
			else:
				var art: Array = _look(e)
				sprites[e.id] = _sprite(sheet(art[0]), 8, art[1], 0, e.x, art[2], art[3])
			sprites[e.id].z_index = 1
		var s: Sprite2D = sprites[e.id]
		s.position = _at(e.id, e.x, e.y + e.stair, k)
		s.scale.x = e.facing
		if e.species == "warrior": # with or without its shield
			s.texture = sheet(_look(e)[0] + ("" if e.covered() or not e.alive() and not e.bare else "_bare"))
		if e.role == "boss" and e.species != "widow" and not like_you: # without a head, or in its second life
			var art: Array = _look(e)
			s.texture = sheet(art[0])
			s.vframes = art[1]
			s.offset = Vector2(-art[2], -art[3])
		if not like_you:
			s.frame = _enemy_frame(e)
		elif absf(e.x - cam_x - 320.0) < 400.0:
			s.show_pose(mirrors.pose(e, walked.get(e.id, 0.0)))
		s.visible = not e.state in ["gone", "surge"] and not (e.species == "abbot" and e.state == "under")
		s.modulate = Color(2.6, 2.4, 2.4) if e.flash > 3 else (Color(2.0, 1.7, 1.0) if e.role == "robber" else ({"drowned": Color(2.35, 2.4, 2.4), "eel": Color(2.2, 2.25, 2.2), "abbot": Color(1.12, 1.12, 1.14), "stoker": Color(2.3, 2.15, 2.1), "butcher": Color(1.9, 1.85, 1.85), "scullion": Color(1.9, 1.85, 1.8), "gristle": Color(1.3, 1.26, 1.26), "tallow": Color(1.5, 1.42, 1.3), "captain": Color(1.22, 1.2, 1.22), "faceless": Color(1.35, 1.32, 1.36), "shardling": Color(1.35, 1.35, 1.4), "silver": Color(1.35, 1.34, 1.38), "porcelain": Color(1.45, 1.42, 1.46), "chamberlain": Color(1.75, 1.68, 1.7), "graft": Color(1.6, 1.55, 1.5), "pruner": Color(1.6, 1.54, 1.54), "sower": Color(1.5, 1.44, 1.38), "strawman": Color(1.45, 1.4, 1.34), "briar": Color(1.6, 1.55, 1.58), "moth": Color(1.5, 1.44, 1.36), "gardener": Color(1.28, 1.24, 1.24), "striker": Color(1.6, 1.52, 1.5), "thrall": Color(1.6, 1.52, 1.5), "clinker": Color(1.6, 1.45, 1.4), "bellows": Color(1.55, 1.48, 1.44), "ashwing": Color(1.5, 1.42, 1.4), "hollow": Color(1.6, 1.56, 1.62), "chained": Color(1.75, 1.66, 1.64), "inkling": Color(1.9, 1.8, 2.1), "scribe": Color(1.7, 1.6, 1.62), "folio": Color(1.55, 1.48, 1.42), "lector": Color(1.65, 1.56, 1.56), "binder": Color(1.6, 1.52, 1.5), "snuffer": Color(1.8, 1.74, 1.9), "archivist": Color(1.5, 1.44, 1.5), "penitent": Color(1.65, 1.55, 1.52), "thurifer": Color(1.6, 1.52, 1.5), "seraph": Color(1.5, 1.42, 1.4), "votary": Color(1.55, 1.48, 1.46), "templar": Color(1.55, 1.5, 1.5), "bishop": Color(1.55, 1.46, 1.46), "choir": Color(1.4, 1.34, 1.34)}.get(e.species, Color(1.7, 1.68, 1.74)))) # seen in the dark
		mirrors.tone(e, s)
		forge.tone(e, s)
		books.tone(e, s)
		church.tone(e, s)
		if e.frozen > 0:
			s.modulate = Color(0.9, 1.6, 2.2)
		if e.raised and e.alive(): # sung awake
			s.modulate = Color(1.15, 2.1, 1.75) if e.flash <= 3 else s.modulate
			if randf() < 0.2:
				particles.append([e.x + randf_range(-7, 7), e.y - randf_range(4, e.h), 0.0, randf_range(-0.5, -0.1), GHOST, randi_range(14, 34), 0.0])
		if e.species == "abbot":
			_censer(e, s)
		if e.species == "cantor":
			if not lamps.has(e.id):
				lamps[e.id] = _light(Color(0.35, 0.95, 0.75), 0.0, 120.0)
			var strong: float = {"raise": 2.2, "light": 2.0, "note": 2.4}.get(e.state, 0.8) if e.alive() else 0.0
			lamps[e.id].energy = lerpf(lamps[e.id].energy, strong, 0.08)
			lamps[e.id].position = s.position + Vector2(e.facing * 12.0, -e.h * (1.1 if e.state in ["raise", "note"] else 0.45))
		if not e.alive():
			s.modulate.a = clampf((255 - e.t) / 60.0, 0.0, 1.0) if e.species != "reflection" else clampf((26 - e.t) / 20.0, 0.0, 0.86)
		court.tone(e, s)
	for id in sprites.keys():
		if not live.has(id):
			sprites[id].queue_free()
			if lamps.has(id):
				lamps[id].queue_free()
				lamps.erase(id)
			sprites.erase(id)
	# the camera leads a little in the direction you face
	look = lerpf(look, p.facing * 40.0, 1.0 - exp(-delta * 2.2))
	cam_x = lerpf(cam_x, clampf(at.x - SIZE.x * 0.5 + look, 0.0, world.level.width - SIZE.x), 1.0 - exp(-delta * 7.0))
	if absf(cam_x - _camera_goal()) > 400.0:
		cam_x = _camera_goal()
	_look_up(delta)
	var view := Vector2(lerpf(cam_x, world.level.door_x - SIZE.x * 0.5, smoothstep(0.0, 0.2, lift)), cam_y)
	camera.position = view
	ui.view_x = view.x
	camera.offset = Vector2(sin(time * 2.1), cos(time * 2.7)) * shake * 0.06 * Settings.now.shake
	for l: Array in layers:
		l[0].position = Vector2(l[3] + view.x * (1.0 - l[1]), l[2] + view.y * (1.0 - l[1]))
	if world.level.id == 0:
		layers[0][0].position.y = view.y - 100.0 + 96.0 * lift # the sky is so far away that it hardly moves
		for c: Sprite2D in high_clouds:
			c.modulate.a = smoothstep(0.06, 0.2, lift)
	for f: Array in fogs:
		f[0].position = Vector2(view.x - 8.0, f[3] + view.y * (1.0 - f[2]))
		f[0].region_rect = Rect2(view.x * f[2] + time * f[1] / 60.0, 0, 660, f[0].texture.get_height())
	for w: Array in pools:
		var b: Dictionary = w[1]
		w[0].position = Vector2(b.x, b.y - AIR)
		w[0].size = Vector2(b.w, b.get("bottom", Levels.GROUND) - b.y + AIR)
		if b.has("roof"):
			w[0].position.y = b.roof - AIR
			w[0].size.y = b.bottom - b.roof + AIR
		var near := rings.filter(func(q): return q[0] > b.x - 60.0 and q[0] < b.x + b.w + 60.0).slice(-8).map(func(q): return Vector4(q[0], q[1], q[2], 0.0))
		while near.size() < 8:
			near.append(Vector4.ZERO)
		w[0].material.set_shader_parameter("rings", PackedVector4Array(near))
		w[0].material.set_shader_parameter("size", w[0].size)
		w[0].material.set_shader_parameter("now", time)
	effects.queue_redraw()

## In the Village the camera can climb the tower: once when the game starts, then while "up" is held.
func _look_up(delta: float) -> void:
	if world.level.id != 0:
		lift = 0.0
	elif ui.bare:
		lift = 1.0
	elif arrival > 0.0:
		arrival -= delta
		lift = clampf(arrival / (ARRIVAL - 0.6), 0.0, 1.0)
		if arrival < ARRIVAL - 0.5 and Input.is_anything_pressed():
			arrival = 0.0
	else:
		var up := Input.is_action_pressed("up") and not ui.busy() and world.player.state != "dead"
		lift = move_toward(lift, 1.0 if up else 0.0, delta * (0.1 if up else 0.8))
	ui.opening = 0.0 if arrival > 0.0 else -1.0
	if greet and arrival <= 0.0:
		greet = false
		ui.toast("[A] [D] Move    [Space] Jump    [Shift] Sprint    [K] Roll")
		ui.toast("[J] Light blow    [I] Heavy blow    [L] Block    [H] How to fight")
		ui.toast("[E] Use    [R] Drink    [Q] Other weapon    [Tab] Inventory    [C] You")
		ui.toast("[W] Hold it to look up at the tower")
	if world.level.id == 0:
		cam_y = lerpf(Village.BASE, LOOK_TOP, smoothstep(0.0, 1.0, lift))
	else: # it follows him up the shafts and down into the water
		var goal: float = heights.height(world.player) + heights.look
		cam_y = lerpf(cam_y, goal, 1.0 - exp(-delta * (5.0 if absf(goal - cam_y) < 90.0 else 9.0)))
		if absf(goal - cam_y) < 0.5:
			cam_y = goal
	ui.story = smoothstep(0.96, 1.0, lift) if arrival <= 0.0 and not ui.bare else 0.0
	ui.modulate.a = 1.0 if arrival > 0.0 or ui.bare or lift < 0.02 or ui.story > 0.0 else maxf(0.0, 1.0 - lift * 20.0)

## The skills use poses of the blows.
func _skill_frame(p) -> int:
	var at: int = Hero.SKILLS[p.skill].at
	var heavy := ATTACKS[5]
	match p.skill:
		"whirl": return ATTACKS[0] + mini(3, p.t * 4 / at) if p.t < at else (ATTACKS[0] + 6 if p.t < 24 else ATTACKS[0] + 8 + mini(3, (p.t - 24) / 2))
		"iron", "barrier": return heavy + mini(4, p.t * 5 / at) if p.t < at + 6 else heavy + 9 + mini(2, (p.t - at - 6) / 3)
		"blink": return 29 + mini(9, p.t)
		"burial":
			if p.t < 5: return 26
			if not p.slammed: return ATTACKS[7] + (mini(3, (p.t - 5) / 4) if p.vy < 100.0 else (4 if p.vy < 370.0 else 5))
			return ATTACKS[7] + 6 + mini(5, (p.t - at) / 4)
	if p.t < at: return heavy + mini(4, p.t * 5 / at)
	return heavy + 5 + mini(6, (p.t - at) / 3)

func _swims(p) -> bool:
	return p.sunk and p.state == "move" and not p.grounded

func _hero_frame(p) -> int:
	if _swims(p):
		return 228 + int(time / (7.0 if absf(p.vx) + absf(p.vy) > 40.0 else 12.0)) % 8
	match p.state:
		"climb": return 236 + clampi((Player.SWAT - p.swat) / 4, 0, 3) if p.swat > 0 else 220 + posmod(int(p.climbed / 4.0), 8)
		"passage": return 8 + p.t / 4 % 12
		"skill": return _skill_frame(p)
		"roll": return 29 + mini(9, p.t * 10 / p.roll_ticks())
		"attack":
			var wind: int = p.windup_ticks()
			var first: int = ATTACKS[p.act.anim]
			if p.act.name == "kick":
				return first + (mini(2, p.t * 3 / wind) if p.t < wind else (3 + p.t % 2 if p.recovery() < 0.0 else 5 + mini(2, int(p.recovery() * 3.0))))
			if p.act.name == "jump":
				if p.t < wind: return first + mini(3, p.t * 4 / wind)
				if not p.grounded: return first + (4 if p.vy < 370.0 else 5)
				return first + (6 + mini(1, (p.t - wind) / 3) if p.recovery() < 0.0 else 8 + mini(3, int(p.recovery() * 4.0)))
			if p.t < wind:
				return first + mini(4, p.t * 5 / wind)
			var r: float = p.recovery()
			return first + (5 if p.t < wind + 2 else 6) if r < 0.0 else first + 7 + mini(4, int(r * 5.0))
		"guard":
			if p.jolt > 0: return 210 if p.jolt > 4 else 211
			if p.t < 5: return 200 + p.t / 3
			return 202 + (posmod(int(walked.get(0, 0.0) / 3.6), 8) if absf(p.vx) > 6.0 else 0)
		"parry": return 212 + mini(4, p.t / 3)
		"broken": return 217 + mini(2, p.t * 3 / Player.BROKEN_TICKS)
		"crit": return 188 + (p.t * 4 / Player.CRIT_HIT if p.t < Player.CRIT_HIT else 4 + mini(7, (p.t - Player.CRIT_HIT) * 8 / (Player.CRIT_TICKS - Player.CRIT_HIT)))
		"hurt": return 75 + mini(2, p.t * 3 / Player.HURT_TICKS)
		"webbed": return 75 + time / 6 % 2
		"dead": return 78 + mini(9, p.t / 5)
		"drink": return 88 + mini(7, p.t * 8 / Player.DRINK_TICKS)
	if not p.grounded:
		if p.vy < 0.0:
			return 20 if p.vy < -190.0 else (21 if p.vy < -80.0 else 22)
		return 23 if p.vy < 90.0 else (24 if p.vy < 200.0 else 25)
	if p.sprinting():
		return 96 + posmod(int(walked.get(0, 0.0) / 5.7), 12)
	if absf(p.vx) > 24.0:
		return 8 + posmod(int(walked.get(0, 0.0) / 4.77), 12)
	if p.landed < 10:
		return 26 + mini(2, p.landed * 3 / 10)
	return int(time / 9.0) % 8

func _look(e) -> Array:
	if bosses.knows(e.species):
		return bosses.look(e)
	return LOOKS[e.species + ("_elite" if e.role == "elite" else "")]

func _enemy_frame(e) -> int:
	if bosses.knows(e.species):
		return bosses.frame(e, time, walked.get(e.id, 0.0))
	if e.state in ["open", "held"] and e.species != "eel":
		return 40 + e.t / 10 % 2 if e.species in ["guard", "warrior"] else 28 + e.t / 10 % 2
	match e.species:
		"villager":
			match e.state:
				"buried": return 48
				"rise": return 37 - mini(6, e.t * 7 / 44) if e.stood_up and e.role != "minion" else 48 + mini(7, e.t * 8 / 44)
				"down": return 31 + e.t / 2 if e.t < 14 else 38 + e.t / 11 % 4
				"raise": return 56 + mini(5, e.t * 6 / (34 if e.power >= 4 else 44))
				"recover":
					if e.slam_wait > 200 - e.t and e.t < 18: return 62 if e.t < 3 else 63
		"guard":
			if jolts.get(e.id, 0) > 0 and e.state in ["idle", "chase", "turn"]: return 38 if jolts[e.id] > 4 else 39
			match e.state:
				"aim": return 48 + mini(3, e.t / 8)
				"dash": return 52 + e.t / 3 % 4
				"turn": return 42
		"warrior":
			if jolts.get(e.id, 0) > 0 and e.state in ["idle", "chase", "turn"]: return 38 if jolts[e.id] > 4 else 39
			match e.state:
				"rise": return 37 - mini(6, e.t * 7 / 44)
				"windup":
					if e.act == "thrust": return 48 + mini(3, e.t * 4 / e.windup)
					if e.act == "back": return 26 - mini(4, e.t / 2) if e.t < 8 else 13 + mini(4, (e.t - 8) / 2)
				"strike":
					if e.act == "thrust": return 52 if e.t < 6 else 53
				"recover":
					if e.act == "thrust" and e.t < 8: return 53
				"turn": return 54 if e.t < 14 else 42
				"bash": return 54 + mini(2, e.t / 5) if e.t < 24 else (57 if e.t < 29 else 58)
				"throw": return 59 + mini(3, e.t / 9)
				"chase":
					if absf(e.vx) <= 5.0: return 42 + int((time + e.id * 7) / 9.0) % 6
		"wretch":
			match e.state:
				"buried": return 48
				"rise": return 49 + mini(6, e.t * 7 / 40)
				"windup":
					if e.act == "again": return 56 if e.t < 5 else 57
					if e.act == "jump": return 10 + mini(1, e.t / 6) if e.t < 12 else 38
				"strike":
					if not e.second: return 58 if e.t < 5 else 59
				"leap": return 39 + mini(2, e.t / 7)
				"frenzy":
					if e.t < 34: return 12 + mini(5, e.t / 4) if e.t < 24 else 16 + e.t / 3 % 2
					var beat: int = (e.t - 34) % 12
					if (e.t - 34) / 12 % 2 == 0: return 18 + beat / 3
					return 58 + mini(1, beat / 4) if beat < 8 else 57
				"recover":
					if e.act == "jump":
						return 60 + e.t / 10 % 2 if e.t < e.rest - 16 else (62 if e.t < e.rest - 8 else 63)
		"drowned":
			match e.state:
				"under", "idle": return 48 + (time / 9 + e.id) % 4 if e.wet > 10.0 else 42 + int((time + e.id * 7) / 9.0) % 6
				"rise": return 48 if e.t < 8 else (62 if e.t < 16 else 63)
				"windup":
					if e.act == "up": return 48 + time / 5 % 4
					if e.act == "topple": return 56 + mini(3, e.t * 5 / e.windup)
					if e.act == "pull": return 38 + mini(3, e.t / 6)
				"strike":
					if e.act == "up": return 52 + mini(3, e.t / 3)
					if e.act == "topple": return 60 + mini(1, e.t / 4)
				"pull": return 40 + e.t / 6 % 2
				"dive": return 63 if e.t < 8 else (61 if e.t < 16 else 48)
				"recover":
					if e.act == "up": return 55 if e.t < 22 else 42
					if e.act == "topple": return 61 if e.t < e.rest - 26 else (62 if e.t < e.rest - 16 else 63)
		"eel":
			match e.state:
				"open", "held": return 48 + e.t / 7 % 6
				"windup":
					if e.act == "tail": return 10 + mini(4, e.t / 5)
				"strike": return 18 + mini(1, e.t / 4)
				"leap": return 38 if e.vy < -120.0 else (39 if e.vy < 20.0 else (40 if e.vy < 130.0 else 41))
		"cantor":
			match e.state:
				"raise": return 48 + e.t / 8 if e.t < 24 else 51 + (e.t - 24) / 7 % 5
				"note": return (48 + e.t / 8 if e.t < 24 else 51) if e.t < 44 else 22 + mini(5, (e.t - 44) / 6)
				"light": return 38 + mini(3, e.t / 9) if e.t < 40 else 56 + mini(3, (e.t - 40) / 10)
		"scullion", "butcher", "tallow", "stoker":
			match e.state:
				"flee": return posmod(int(walked.get(e.id, 0.0) / _look(e)[4]), 10)
				"throw": return 60 + mini(3, e.t / 7) if e.t < 27 else 38 + mini(3, (e.t - 27) / 4)
				"hook": return 60 + mini(3, e.t / 9) if e.t < 37 else 38 + mini(3, (e.t - 37) / 4)
				"pull": return 40 + e.t / 5 % 2
				"spit": return 60 + mini(3, e.t / 8) if e.t < 33 else 38 + mini(3, (e.t - 33) / 6)
				"coal": return 60 + mini(3, e.t / 9) if e.t < 35 else 38 + mini(3, (e.t - 35) / 5)
				"windup":
					var k: float = float(e.t) / e.windup
					if e.act in ["back", "turn", "again"] or e.act == "swipe" and e.t < e.windup and e.id % 2 == 0: return 64 + mini(1, int(k * 2.4))
					if e.act in ["chop", "slam"]: return 48 + mini(7, int(k * 9.0))
					if e.act == "rush": return 60 + mini(1, int(k * 4.0))
				"strike":
					if e.act in ["back", "turn", "again"] or e.act == "swipe" and e.id % 2 == 0: return 66 + mini(1, e.t / 3)
					if e.act in ["chop", "slam"]: return 56 + mini(3, e.t / 3)
					if e.act == "rush": return 58 + e.t / 4 % 2
				"recover":
					if e.act in ["chop", "slam"]: return 68 + e.t / 9 % 2 if e.t < e.rest - 14 else 70 + mini(1, (e.t - e.rest + 14) / 7)
					if e.act == "rush": return 68 if e.t < e.rest - 14 else 70
					if e.act in ["back", "turn", "again"] and e.t < 8: return 67
		"porcelain", "silver", "chamberlain", "shardling":
			var k: float = float(e.t) / maxi(1, e.windup)
			match e.state:
				"cast": return 48 + mini(7, e.t / 4) if e.t < e.FLARE else 56 + (e.t - e.FLARE) % 11 / 3
				"beckon": return 60 + mini(3, e.t / 8) if e.t < 30 else 38 + mini(3, (e.t - 30) / 6)
				"step": return 60 + mini(3, e.t / 4)
				"leap": return 39 + mini(2, e.t / 8)
				"windup":
					match e.act:
						"again", "back": return 64 + mini(1, int(k * 2.4))
						"third", "fell": return 48 + mini(7, int(k * 9.0))
						"lunge", "bash", "spring": return 60 + mini(3, int(k * 4.5))
				"strike":
					match e.act:
						"again", "back": return 66 + mini(1, e.t / 3)
						"third", "fell": return 56 + mini(3, e.t / 3)
						"lunge", "bash", "spring": return 38 + mini(3, e.t / 2)
				"recover":
					match e.act:
						"fell", "third": return 68 + e.t / 9 % 2 if e.t < e.rest - 14 else 70 + mini(1, (e.t - e.rest + 14) / 7)
						"lunge", "bash", "spring":
							if e.t < 10: return 41
						"again", "back":
							if e.t < 8: return 67
		"deserter", "arbalest", "halberdier", "drummer", "sapper":
			var k: float = float(e.t) / maxi(1, e.windup)
			match e.state:
				"aim": return 60 + mini(3, e.t / 11) if e.t < 46 else 38 + mini(3, (e.t - 46) / 4)
				"reload", "drum": return 48 + (e.t / 5 if e.state == "reload" else (e.t + 22) % 34 * 8 / 34) % 8
				"throw": return 60 + mini(3, e.t / 8) if e.t < 32 else 38 + mini(3, (e.t - 32) / 4)
				"mad": return 48 + e.t / 4 % 8
				"run": return 56 + e.t / 4 % 4
				"windup":
					match e.act:
						"again", "reap": return 64 + mini(1, int(k * 2.4))
						"fell": return 48 + mini(7, int(k * 9.0))
						"kick", "run": return 60 + mini(3, int(k * 4.5))
				"strike":
					match e.act:
						"again", "reap": return 66 + mini(1, e.t / 3)
						"fell": return 56 + mini(3, e.t / 3)
						"kick": return 38 + mini(3, e.t / 2)
						"run": return 38 + e.t / 4 % 4
				"recover":
					match e.act:
						"fell": return 68 + e.t / 9 % 2 if e.t < e.rest - 14 else 70 + mini(1, (e.t - e.rest + 14) / 7)
						"again", "reap":
							if e.t < 8: return 67
						"kick":
							if e.t < 8: return 41
		"hound":
			match e.state:
				"windup":
					if e.act == "lunge": return 48 + mini(7, e.t * 8 / e.windup)
				"strike":
					if e.act == "tear": return 56 + mini(3, e.t / 3)
				"leap": return 38 + (0 if e.vy < -90.0 else (1 if e.vy < 0.0 else (2 if e.vy < 110.0 else 3)))
				"recover":
					if e.act == "lunge": return 60 + mini(3, e.t / 5)
		"rat":
			match e.state:
				"rev": return 10 + mini(7, e.t / 3) if e.t < 24 else 16 + e.t / 3 % 2
				"rush": return e.t * 2 / 3 % 10
		"egg": return (6 if e.t < 8 else 7) if e.state == "dead" else e.t / 9 % 6
	match e.state:
		"windup": return 10 + clampi(e.t * 8 / e.windup, 0, 7)
		"strike": return 18 + mini(3, e.t / 3)
		"spit": return 10 + mini(7, e.t * 8 / 26) if e.t < 30 else 22 + mini(5, (e.t - 30) / 3)
		"leap": return 18 + mini(3, e.t / 6)
		"recover": return 22 + mini(5, e.t / 4)
		"hurt": return 28 + mini(2, e.t / 6)
		"dead": return 31 + mini(6, e.t / 4)
		"hang", "drop": return 38 + int(time / 11.0) % 4
	if absf(e.vx) > 5.0:
		return posmod(int(walked.get(e.id, 0.0) / _look(e)[4]), 10)
	return 42 + int((time + e.id * 7) / 9.0) % 6

func _burst(x: float, y: float, n: int, color: Color, force: float) -> void:
	for i in n:
		particles.append([x, y, randf_range(-1, 1) * force / 60.0, randf_range(-1.6, 0.2) * force / 60.0, color, randi_range(18, 42), 0.12])

func _draw_effects() -> void:
	for m: Array in motes: # dust in the air
		var x := fposmod(m[0] - camera.position.x * 0.9 + time * m[2] + 14.0 * sin(time * 0.008 + m[3]), 660.0) - 10.0 + camera.position.x
		effects.draw_rect(Rect2(x, cam_y + m[1] + 9.0 * sin(time * 0.011 + m[3] * 2.0), 1, 1), Color(0.95, 0.8, 0.62, 0.22 + 0.2 * sin(time * 0.03 + m[3])))
	for e in world.enemies:
		if e.state == "hang" and e.species == "spider":
			effects.draw_line(Vector2(e.x - 6, 26), Vector2(e.x - 6, e.y - 30), Color(0.72, 0.7, 0.78, 0.5), 1.0)
		elif e.species != "king" and e.state in ["up", "gone", "fall"]: # her shadow: get out of it
			var k: float = {"up": 0.3 + e.t / 100.0, "gone": 0.6 + e.t / 180.0, "fall": 1.0}[e.state]
			effects.draw_set_transform(Vector2(e.x, Levels.GROUND + 1.0), 0.0, Vector2(1.0, 0.11))
			effects.draw_circle(Vector2.ZERO, 66.0 * k, Color(0.02, 0.0, 0.02, 0.75))
			if e.state == "fall" or e.t > 52:
				effects.draw_arc(Vector2.ZERO, 68.0, 0.0, TAU, 40, Color(0.88, 0.25, 0.18, 0.9), 5.0)
			effects.draw_set_transform(Vector2.ZERO)
	heat.draw(effects)
	siege.draw(effects)
	mirrors.draw(effects)
	garden.draw(effects)
	forge.draw(effects)
	books.draw(effects)
	church.draw(effects)
	court.draw(effects)
	bosses.draw(effects, time)
	heights.draw(effects)
	for s: Dictionary in world.shots:
		if court.shot(effects, s) or church.shot(effects, s) or books.shot(effects, s) or garden.shot(effects, s) or mirrors.shot(effects, s) or siege.shot(effects, s) or heat.thrown(effects, s) or bosses.shot(effects, s, time):
			continue
		if s.kind == "wave":
			effects.draw_set_transform(Vector2(s.x, _surface(s.x, Levels.GROUND) + 1.0), 0.0, Vector2(signf(s.vx), 1.0))
			effects.draw_texture_rect_region(WAVE, Rect2(-24, -36, 48, 40), Rect2(time / 3 % 6 * 48, 0, 48, 40), Color(2.2, 1.0, 0.4) if s.get("fire", false) else Color(0.72, 0.68, 0.78))
			if s.get("fire", false):
				particles.append([s.x + randf_range(-10, 10), s.y - randf_range(0, 14), 0.0, randf_range(-1.4, -0.5), Color("f7a83c"), randi_range(10, 24), 0.0])
			continue
		if s.kind == "shield":
			effects.draw_set_transform(Vector2(s.x, s.y), 0.0, Vector2(1.0 if s.vx > 0.0 else -1.0, 1.0))
			effects.draw_texture_rect_region(DISC, Rect2(-24, -24, 48, 48), Rect2(time / 2 % 8 * 48, 0, 48, 48), Color(0.95, 0.93, 0.95))
			continue
		if s.kind == "hands":
			if s.life > 38:
				if s.life % 3 == 0:
					particles.append([s.x + randf_range(-20, 20), _surface(s.x, s.y) + randf_range(0, 10), 0.0, randf_range(-0.5, -0.2), Color("b9d6cc"), randi_range(10, 26), 0.0])
				if s.life % 12 == 0:
					rings.append([s.x + randf_range(-12, 12), 0, 1.6])
				if s.life < 52 and world.player.wet > 14.0:
					effects.draw_rect(Rect2(s.x - 20.0, _surface(s.x, s.y) - 1.0, 40.0, 1.0), Color(1.0, 0.32, 0.2, 0.8))
				continue
			var f := clampi((38 - s.life) / 5, 0, 7)
			effects.draw_set_transform(Vector2(s.x, _surface(s.x, s.y) + 5.0))
			effects.draw_texture_rect_region(HANDS, Rect2(-36, -60, 72, 64), Rect2(f * 72, 0, 72, 64), Color(0.85, 0.92, 0.88))
			continue
		if s.kind == "light":
			effects.draw_set_transform(Vector2.ZERO)
			var beat := 0.5 + 0.5 * sin(time * 0.3)
			for c: Array in [[11.0 + beat * 2.0, 0.10], [7.0 + beat, 0.22], [4.0, 0.6], [2.2, 1.0]]:
				effects.draw_circle(Vector2(s.x, s.y), c[0], Color(GHOST, c[1]) if c[0] > 3.0 else Color("eafff7"))
			if time % 2 == 0:
				particles.append([s.x + randf_range(-3, 3), s.y + randf_range(-3, 3), 0.0, randf_range(-0.2, 0.2), GHOST, randi_range(12, 34), 0.0])
			continue
		effects.draw_set_transform(Vector2(s.x, s.y), atan2(s.vy, s.vx))
		effects.draw_texture_rect_region(PROPS, Rect2(-49, -34, 96, 72), Rect2(288, 0, 96, 72))
	effects.draw_set_transform(Vector2.ZERO)
	for q: Array in particles:
		effects.draw_rect(Rect2(q[0], q[1] - 2, 2, 2) if q[5] > 14 else Rect2(q[0], q[1] - 1, 1, 1), q[4])
	for c: Array in coins:
		var turn := absf(sin((c[4] + c[5]) * 0.3))
		effects.draw_rect(Rect2(floorf(c[0] - 1.5 * turn), floorf(c[1]) - 3.0, maxf(1.0, 3.0 * turn), 3.0), Color("f4d376") if turn > 0.5 else Color("b57f2c"))
	for n: Array in numbers:
		Text.draw(effects, n[0], n[1], n[2], Color(n[3], minf(1.0, n[4] / 15.0)), n[5] if n.size() > 5 else Text.BOLD, 1)
	magic.draw(effects, time)
	bosses.over(effects, hero.position, time)
	loot.draw_names(effects, world.player.x, world.player.y)
	for e in world.enemies:
		if e.alive() and not e.state in ["hang", "buried", "gone", "up", "sleep"]:
			_draw_signs(e)

## Health of a wounded enemy, the flash before its attack, and the mark that says it is open.
func _draw_signs(e) -> void:
	var at := _at(e.id, e.x, e.y + e.stair, Engine.get_physics_interpolation_fraction())
	var top: float = at.y - e.h - 12.0
	var under: bool = e.species == "drowned" and e.hidden()
	if e.hp < e.max_hp and not under and not e.role in ["elite", "boss"] and e.species != "egg":
		effects.draw_rect(Rect2(at.x - 13, top, 26, 4), Color("0b090d"))
		effects.draw_rect(Rect2(at.x - 12, top + 1, ceilf(24.0 * e.hp / e.max_hp), 2), Color("b8352c"))
	if world.player.can_critical(e):
		var s := 4.0 + sin(time * 0.25)
		effects.draw_colored_polygon([Vector2(at.x, top - 9 - s), Vector2(at.x + s, top - 9), Vector2(at.x, top - 9 + s), Vector2(at.x - s, top - 9)], Color("ff5a3c"))
	var left: int = e.contact_in(world.player)
	var red := false
	if left < 0:
		left = e.danger_in(world.player)
		red = left >= 0
	if left >= 0 and left <= 13:
		var k: float = 1.0 - absf(left - 6.0) / 7.0
		var c := Vector2(at.x + e.facing * (e.w * 0.5 + 2.0), at.y - e.h * 0.85)
		var color := Color(1.0, 0.32, 0.2, 0.95) if red else Color(1.0, 0.98, 0.86, 0.95)
		for d: Vector2 in [Vector2(9, 1.5), Vector2(1.5, 9)]:
			effects.draw_colored_polygon([c + Vector2(-d.x, 0) * k, c + Vector2(0, -d.y) * k, c + Vector2(d.x, 0) * k, c + Vector2(0, d.y) * k], color)
