extends RefCounted
## The layout of every floor. "decor" is only for the painter (art/scripts/level.lua).
## Ten floors belong to one boss: its signs come closer from floor to floor, but every floor has its own idea.
## The blocks, stairs and ledges are in halls.gd, the high and deep parts in wings.gd.

const Wings := preload("res://sim/wings.gd")
const Halls := preload("res://sim/halls.gd")
const Court := preload("res://sim/court.gd")
const GROUND := 304.0
const LAST := 100 # floors that exist
const ZONES := ["Burial Cellars", "Flooded Crypts", "Bone Kitchens", "Broken Barracks", "Hall of Mirrors", "Plague Gardens", "Ember Forge", "Black Library", "Blood Cathedral", "Throne of the Dead"] # one for every ten floors

## A floor with its wings: the parts that go up, down and through water (wings.gd).
static func get_floor(id: int) -> Dictionary:
	return Wings.build(plain_floor(id))

static func plain_floor(id: int) -> Dictionary:
	var l := _made(id)
	Halls.shape(l)
	return l

## The old room of the boss whose throne stands on this floor (91 to 99).
static func arena(id: int) -> Dictionary:
	return Court.arena(get_floor((id - 90) * 10), id)

static func _made(id: int) -> Dictionary:
	if id == 100:
		return Court.last(_floor(100, "The First Grave", "king", 1560.0))
	if id > 90:
		return Court.dress(_floor(id, Court.FLOORS[id].name, "any", Court.FLOORS[id].wide))
	match id:
		0: return village()
		1: return floor_1()
		2: return floor_2()
		3: return floor_3()
		4: return floor_4()
		5: return floor_5()
		6: return floor_6()
		7: return floor_7()
		8: return floor_8()
		9: return floor_9()
		10: return floor_10()
		12: return floor_12()
		13: return floor_13()
		14: return floor_14()
		15: return floor_15()
		16: return floor_16()
		17: return floor_17()
		18: return floor_18()
		19: return floor_19()
		20: return floor_20()
		21: return floor_21()
		22: return floor_22()
		23: return floor_23()
		24: return floor_24()
		25: return floor_25()
		26: return floor_26()
		27: return floor_27()
		28: return floor_28()
		29: return floor_29()
		30: return floor_30()
		31: return floor_31()
		32: return floor_32()
		33: return floor_33()
		34: return floor_34()
		35: return floor_35()
		36: return floor_36()
		37: return floor_37()
		38: return floor_38()
		39: return floor_39()
		40: return floor_40()
		41: return floor_41()
		42: return floor_42()
		43: return floor_43()
		44: return floor_44()
		45: return floor_45()
		46: return floor_46()
		47: return floor_47()
		48: return floor_48()
		49: return floor_49()
		50: return floor_50()
		51: return floor_51()
		52: return floor_52()
		53: return floor_53()
		54: return floor_54()
		55: return floor_55()
		56: return floor_56()
		57: return floor_57()
		58: return floor_58()
		59: return floor_59()
		60: return floor_60()
		61: return floor_61()
		62: return floor_62()
		63: return floor_63()
		64: return floor_64()
		65: return floor_65()
		66: return floor_66()
		67: return floor_67()
		68: return floor_68()
		69: return floor_69()
		70: return floor_70()
		71: return floor_71()
		72: return floor_72()
		73: return floor_73()
		74: return floor_74()
		75: return floor_75()
		76: return floor_76()
		77: return floor_77()
		78: return floor_78()
		79: return floor_79()
		80: return floor_80()
		81: return floor_81()
		82: return floor_82()
		83: return floor_83()
		84: return floor_84()
		85: return floor_85()
		86: return floor_86()
		87: return floor_87()
		88: return floor_88()
		89: return floor_89()
		90: return floor_90()
	return floor_11()

static func zone(id: int) -> String:
	return ZONES[clampi((id - 1) / 10, 0, ZONES.size() - 1)]

static func _base(width: float) -> Dictionary:
	return {
		"width": width, "solids": [Rect2(0, GROUND, width, 80), Rect2(-40, -200, 40, 700), Rect2(width, -200, 40, 700), Rect2(0, -40, width, 72)],
		"planks": [], "spawns": [], "torches": [], "start": 60.0, "decor": {},
	}

static func _floor(id: int, name: String, elite: String, width: float) -> Dictionary:
	var l := _base(width)
	l.id = id
	l.name = name
	l.elite = elite
	l.chest_x = width - 200.0
	l.door_x = width - 64.0
	return l

## Torches as [x, y, x, y, ...].
static func _torches(l: Dictionary, at: Array) -> void:
	for i in range(0, at.size(), 2):
		l.torches.append(Vector2(at[i], at[i + 1]))

static func _ledges(l: Dictionary, at: Array) -> void: # x, y, width
	for r: Array in at:
		l.planks.append(Rect2(r[0], r[1], r[2], 8))

static func _steps(l: Dictionary, at: Array) -> void: # x, width, height
	for r: Array in at:
		l.solids.append(Rect2(r[0], GROUND - r[2], r[1], r[2]))

## Water between two walls: x, width, depth. Steps and ledges in it stay dry when they are higher.
static func _water(l: Dictionary, at: Array) -> void:
	l.basins = at.map(func(r): return {"x": r[0], "w": r[1], "y": GROUND - r[2]})

## The water of all basins rises and falls together. A bell rings before it turns.
static func _tide(l: Dictionary, low_ticks := 900, high_ticks := 600) -> void:
	l.tide = {"low": 8.0, "high": 30.0, "low_ticks": low_ticks, "high_ticks": high_ticks, "move": 220}
	for b: Dictionary in l.basins:
		b.tide = true
		b.y = GROUND - 8.0

## A room that fills with water when the Elite wakes.
static func _flood(l: Dictionary, x: float) -> void:
	l.basins.append({"x": x, "w": l.width - x, "y": GROUND, "flood": true})

static func village() -> Dictionary:
	var l := _base(3400.0)
	l.id = 0
	l.solids[3] = Rect2(0, -240, 3400, 40)
	l.solids.append(Rect2(3312, -200, 88, 600)) # thorns close the forest
	l.start = 1120.0
	l.forge_x = 258.0
	l.tavern_x = 784.0
	l.vault_x = 1050.0
	l.market_x = 1292.0
	l.door_x = 2005.0
	l.forest_x = 2440.0 # from here to the thorns: the dark forest
	l.torches = [Vector2(1938, 277), Vector2(2072, 277)]
	return l

static func floor_1() -> Dictionary:
	var l := _floor(1, "The First Step", "spider", 1600.0)
	_steps(l, [[544, 96, 24], [1056, 64, 24]])
	_ledges(l, [[256, 250, 96], [384, 200, 96], [704, 246, 128], [864, 198, 96], [1152, 246, 96]])
	l.spawns = [
		["spider", 340.0, GROUND, "idle"], ["spider", 432.0, 200.0, "idle"], ["spider", 592.0, 60.0, "hang"],
		["spider", 770.0, 246.0, "idle"], ["spider", 830.0, GROUND, "idle"], ["spider", 960.0, 60.0, "hang"],
		["spider", 1090.0, 280.0, "idle"], ["spider", 1200.0, 60.0, "hang"],
	]
	_torches(l, [120, 216, 300, 190, 500, 216, 700, 190, 900, 150, 1110, 200, 1330, 200, 1470, 200])
	l.decor = {
		"windows": [210, 400, 606, 1010, 1222], "breach": [800, 150], "niches": [60, 262, 452, 660, 852, 958, 1166, 1276, 1420],
		"banners": [[560, 96, 11, 60, 4], [1160, 92, 11, 66, 6]], "chains": [[340, 110], [352, 82], [930, 120], [1290, 140], [1302, 104]],
		"webs": [[640, 32, 60, 0], [1180, 32, 70, 1]], "cocoons": [[1350, 84]],
	}
	l.hint = "White flash: raise the shield with [L] right then, and strike back with [J]"
	return l

static func floor_2() -> Dictionary:
	var l := _floor(2, "The Webbed Crypt", "spider", 1560.0)
	l.tint = Color(0.58, 0.58, 0.78)
	l.spawns = [
		["spider", 270.0, 60.0, "hang"], ["spider", 330.0, 60.0, "hang"], ["spider", 465.0, 272.0, "idle"],
		["spider", 610.0, 226.0, "idle"], ["spider", 660.0, 60.0, "hang"], ["spider", 735.0, 178.0, "idle"], ["spider", 830.0, 60.0, "hang"],
		["spider", 1005.0, 264.0, "idle"], ["spider", 1100.0, 60.0, "hang"], ["spider", 1160.0, 246.0, "idle"],
		["spider", 920.0, 60.0, "hang"], ["spider", 1245.0, 60.0, "hang"], ["spider", 1300.0, 60.0, "hang"],
	]
	_torches(l, [110, 210, 370, 196, 850, 200, 1070, 196, 1296, 200, 1430, 200])
	l.decor = {
		"windows": [980], "niches": [60, 170, 300, 520, 640, 760, 1150, 1230, 1380],
		"webs": [[0, 32, 90, 0], [200, 32, 70, 1], [480, 32, 100, 0], [740, 32, 90, 1], [900, 32, 60, 0], [1180, 32, 100, 1], [1500, 32, 80, 1]],
		"cocoons": [[250, 120], [450, 150], [560, 92], [800, 128], [1130, 100], [1200, 150]], "chains": [[620, 90]],
	}
	return l

static func floor_3() -> Dictionary:
	var l := _floor(3, "The Drains", "rat", 1580.0)
	l.hint = "Rats bite and run away. Catch them after the bite."
	l.tint = Color(0.52, 0.64, 0.66)
	l.spawns = [
		["rat", 330.0, GROUND, "idle"], ["rat", 365.0, GROUND, "idle"], ["rat", 590.0, 264.0, "idle"], ["rat", 620.0, 264.0, "idle"],
		["rat", 770.0, 240.0, "idle"], ["rat", 800.0, GROUND, "idle"], ["rat", 835.0, GROUND, "idle"],
		["rat", 1010.0, 264.0, "idle"], ["rat", 1170.0, 246.0, "idle"], ["rat", 1210.0, GROUND, "idle"],
		["rat", 690.0, GROUND, "idle"], ["rat", 1035.0, 264.0, "idle"], ["rat", 1330.0, GROUND, "idle"],
	]
	_torches(l, [110, 210, 440, 190, 690, 190, 880, 190, 1100, 190, 1310, 200, 1450, 200])
	l.decor = {
		"slime": true, "windows": [], "pipes": [[60, 90], [560, 110], [1010, 84]], "drains": [[190, 200], [340, 186], [600, 190], [790, 176], [1200, 180]],
		"grates": [[250, 96], [480, 92], [930, 100], [1250, 96]], "niches": [40, 860], "chains": [[430, 80], [1060, 96]],
		"webs": [[229, 126, 34, 0], [459, 122, 38, 0], [915, 130, 36, 1], [1229, 126, 38, 0], [820, 32, 80, 1]], "eggs": [[720, 304], [1376, 304], [840, 46]],
	}
	return l

static func floor_4() -> Dictionary:
	var l := _floor(4, "The Rotten Larder", "rat", 1640.0)
	l.tint = Color(0.66, 0.58, 0.66)
	l.spawns = [
		["rat", 300.0, GROUND, "idle"], ["rat", 330.0, GROUND, "idle"], ["rat", 395.0, 272.0, "idle"],
		["rat", 520.0, 244.0, "idle"], ["rat", 560.0, GROUND, "idle"], ["spider", 655.0, 60.0, "hang"], ["rat", 745.0, 276.0, "idle"],
		["rat", 890.0, 246.0, "idle"], ["rat", 940.0, GROUND, "idle"], ["spider", 1050.0, 60.0, "hang"],
		["rat", 1170.0, 268.0, "idle"],
		["spider", 830.0, 60.0, "hang"], ["rat", 1000.0, 200.0, "idle"], ["rat", 1290.0, 250.0, "idle"], ["rat", 1360.0, GROUND, "idle"],
	]
	_torches(l, [110, 206, 440, 196, 830, 196, 1070, 190, 1370, 200, 1510, 200])
	l.decor = {
		"windows": [300, 1230], "shelves": [[170, 226], [560, 170], [730, 190], [940, 150]], "barrels": [48, 250, 482, 660, 860, 1036, 1290], "hams": [[380, 80], [520, 96], [700, 74], [900, 90], [1130, 84], [1160, 100]],
		"niches": [1000, 1420], "cocoons": [[450, 90], [610, 70], [815, 110], [1015, 84], [1210, 120], [1330, 78]], "webs": [[560, 32, 90, 0], [960, 32, 90, 1], [1270, 32, 80, 0]],
	}
	return l

static func floor_5() -> Dictionary:
	var l := _floor(5, "The Open Graves", "villager", 1600.0)
	l.hint = "The dead stand up again. Hit them while they lie on the ground."
	l.tint = Color(0.56, 0.58, 0.80)
	l.spawns = [
		["villager", 330.0, GROUND, "buried"], ["villager", 430.0, GROUND, "buried"], ["villager", 550.0, 274.0, "buried"],
		["villager", 760.0, GROUND, "buried"], ["villager", 860.0, 194.0, "idle"], ["villager", 930.0, GROUND, "buried"], ["villager", 1190.0, GROUND, "buried"],
		["villager", 1055.0, 268.0, "buried"], ["villager", 1290.0, GROUND, "buried"],
	]
	_torches(l, [120, 210, 450, 190, 640, 186, 960, 196, 1140, 190, 1330, 200, 1470, 200])
	l.decor = {
		"windows": [220, 720, 1050], "breach": [380, 140], "coffins": [[66, 0], [180, 1], [560, 1], [880, 0], [1090, 1], [1250, 0]], "graves": [150, 300, 390, 700, 850, 990, 1220, 1290],
		"niches": [600, 1420], "chains": [[930, 100]],
		"eggs": [[128, 304], [520, 274], [905, 304], [1062, 268], [1284, 304]], "webs": [[560, 32, 80, 0], [860, 32, 90, 1], [1240, 32, 90, 0], [1069, 226, 34, 0]], "cocoons": [[820, 96], [1340, 110]],
	}
	return l

static func floor_6() -> Dictionary:
	var l := _floor(6, "The Chapel of Ash", "villager", 1680.0)
	l.tint = Color(0.70, 0.60, 0.72)
	l.spawns = [
		["villager", 300.0, GROUND, "idle"], ["rat", 440.0, 280.0, "idle"], ["villager", 570.0, GROUND, "buried"], ["villager", 700.0, 198.0, "idle"],
		["villager", 780.0, GROUND, "idle"], ["villager", 940.0, 264.0, "idle"], ["rat", 1080.0, GROUND, "idle"], ["rat", 1110.0, GROUND, "idle"],
		["villager", 1180.0, GROUND, "buried"], ["villager", 1260.0, 200.0, "idle"], ["spider", 850.0, 60.0, "hang"], ["spider", 1330.0, 60.0, "hang"],
		["rat", 420.0, 280.0, "idle"], ["villager", 1000.0, 264.0, "idle"], ["villager", 1360.0, GROUND, "buried"],
	]
	_torches(l, [100, 206, 350, 196, 640, 160, 1050, 190, 1410, 200, 1550, 200])
	l.decor = {
		"glass": [230, 490, 780, 940, 1180, 1330], "pews": [140, 300, 560, 760, 1120, 1290], "candles": [60, 420, 690, 850, 1060, 1230, 1380, 1450],
		"banners": [[590, 88, 11, 70, 2], [1080, 88, 11, 74, 5]],
		"idols": [490, 940, 1330], "webs": [[690, 32, 90, 0], [1010, 32, 80, 1], [1390, 32, 90, 0]], "cocoons": [[720, 90], [860, 120]],
	}
	return l

static func floor_7() -> Dictionary:
	var l := _floor(7, "The Guard Hall", "guard", 1620.0)
	l.hint = "A shield stops light hits. Break it with a heavy attack I, or a kick: hold L, press J."
	l.tint = Color(0.64, 0.56, 0.68)
	l.spawns = [
		["guard", 380.0, GROUND, "idle"], ["guard", 640.0, 268.0, "idle"], ["guard", 850.0, 244.0, "idle"], ["guard", 940.0, GROUND, "idle"], ["guard", 1230.0, GROUND, "idle"],
		["spider", 740.0, 60.0, "hang"], ["spider", 1040.0, 60.0, "hang"], ["spider", 1130.0, 60.0, "hang"],
		["guard", 1100.0, 276.0, "idle"], ["spider", 500.0, 60.0, "hang"],
	]
	_torches(l, [120, 200, 370, 150, 540, 196, 760, 190, 1020, 196, 1180, 196, 1340, 200, 1490, 200])
	l.decor = {
		"windows": [240, 860], "banners": [[450, 80, 14, 84, 3], [650, 76, 17, 100, 5], [1100, 80, 14, 84, 7], [1260, 84, 14, 76, 9]],
		"racks": [60, 300, 480, 790, 960, 1300], "shields": [[600, 210], [700, 210], [1060, 200], [1140, 200], [320, 150]], "chains": [[1210, 80]],
		"signs": [[450, 104], [650, 104], [1100, 104], [1260, 106]], "webs": [[34, 236, 40, 0], [454, 238, 42, 0], [946, 236, 40, 1], [940, 32, 110, 0], [1340, 32, 90, 1]], "cocoons": [[720, 100], [990, 78], [1390, 96]],
	}
	return l

static func floor_8() -> Dictionary:
	var l := _floor(8, "The Gaol", "guard", 1700.0)
	l.tint = Color(0.52, 0.56, 0.74)
	l.spawns = [
		["guard", 330.0, GROUND, "idle"], ["villager", 520.0, 274.0, "idle"], ["guard", 650.0, 244.0, "idle"], ["guard", 890.0, GROUND, "idle"],
		["guard", 1010.0, 264.0, "idle"], ["villager", 1130.0, GROUND, "buried"], ["guard", 1290.0, GROUND, "idle"], ["spider", 780.0, 60.0, "hang"],
		["villager", 760.0, 194.0, "idle"], ["guard", 1170.0, 246.0, "idle"], ["villager", 1400.0, GROUND, "buried"],
	]
	_torches(l, [110, 196, 420, 190, 590, 190, 920, 190, 1100, 190, 1420, 200, 1570, 200])
	l.decor = {
		"cells": [[180, 0], [300, 1], [510, 0], [690, 1], [830, 0], [1010, 1], [1190, 0], [1330, 1]], "cages": [[250, 104], [640, 90], [1060, 110], [1370, 96]],
		"chains": [[380, 110], [560, 80], [900, 120], [1240, 90]], "windows": [],
		"cocoons": [[330, 90], [500, 110], [745, 80], [960, 96], [1150, 120], [1290, 84]], "webs": [[262, 206, 44, 0], [682, 206, 46, 1], [972, 206, 46, 0], [1322, 206, 46, 1], [540, 32, 110, 0], [1130, 32, 100, 1]], "eggs": [[690, 304], [1330, 304]],
	}
	return l

static func floor_9() -> Dictionary:
	var l := _floor(9, "The Last Watch", "any", 1720.0)
	l.tint = Color(0.56, 0.54, 0.74)
	l.spawns = [
		["rat", 300.0, GROUND, "idle"], ["rat", 330.0, GROUND, "idle"], ["guard", 480.0, 272.0, "idle"], ["spider", 600.0, 60.0, "hang"], ["villager", 690.0, GROUND, "buried"],
		["spider", 750.0, 196.0, "idle"], ["guard", 960.0, 264.0, "idle"], ["villager", 1080.0, GROUND, "idle"], ["rat", 1120.0, 246.0, "idle"], ["rat", 1160.0, GROUND, "idle"], ["spider", 1300.0, 60.0, "hang"], ["guard", 1370.0, GROUND, "idle"], ["spider", 1020.0, 60.0, "hang"], ["villager", 1420.0, GROUND, "buried"],
		["rat", 360.0, GROUND, "idle"], ["spider", 860.0, 60.0, "hang"], ["villager", 1240.0, GROUND, "buried"], ["guard", 1150.0, GROUND, "idle"], ["guard", 1410.0, GROUND, "idle"],
		["guard", 1440.0, GROUND, "idle"], ["guard", 640.0, GROUND, "idle"], ["villager", 930.0, GROUND, "idle"], ["guard", 1200.0, GROUND, "idle"],
	]
	_torches(l, [110, 200, 400, 190, 700, 160, 1050, 190, 1310, 190, 1450, 200, 1590, 200])
	l.decor = {
		"windows": [250, 560, 1180], "breach": [840, 140], "niches": [60, 340, 470, 960, 1110, 1260, 1520], "banners": [[330, 84, 11, 60, 2], [1000, 80, 12, 76, 8]],
		"coffins": [[160, 0], [640, 1], [1380, 0]], "eggs": [[210, 304], [620, 304], [800, 48], [1190, 304], [1430, 304], [1250, 44]], "webs": [[0, 32, 110, 0], [330, 32, 120, 1], [470, 32, 100, 0], [660, 32, 110, 1], [930, 32, 120, 0], [1100, 32, 120, 0], [1360, 32, 110, 1], [1600, 32, 110, 1]], "cocoons": [[160, 90], [420, 120], [620, 110], [890, 80], [1030, 130], [1290, 96], [1480, 110]], "racks": [500, 1210], "chains": [[770, 90], [1400, 110]],
	}
	return l

static func floor_10() -> Dictionary:
	var l := _floor(10, "The Brood Nest", "widow", 1120.0)
	l.hint = "Something huge is asleep. Its eggs hatch if you leave them."
	l.tint = Color(0.68, 0.52, 0.66)
	_ledges(l, [[230, 248, 90], [720, 248, 90]])
	l.spawns = [["widow", 540.0, GROUND, "sleep"]]
	_torches(l, [80, 200, 340, 180, 690, 180, 850, 190, 990, 190])
	l.decor = {
		"breach": [520, 150], "niches": [150, 900], "eggs": [[40, 304], [190, 304], [396, 304], [640, 304], [770, 304], [860, 304], [260, 60], [470, 44], [800, 56]],
		"webs": [[0, 32, 120, 0], [160, 32, 110, 1], [330, 32, 130, 0], [660, 32, 140, 1], [820, 32, 90, 0], [1000, 32, 110, 1]],
		"cocoons": [[120, 130], [210, 170], [300, 100], [380, 150], [650, 160], [740, 110], [840, 150], [930, 100]],
	}
	return l

# --- The Flooded Crypts -------------------------------------------------------

static func floor_11() -> Dictionary:
	var l := _floor(11, "The Drowned Stair", "warrior", 2060.0)
	l.hint = "Their shield hangs on their back. Fight them from the front, or break it with a heavy attack I. Deep water slows you: walk around it, or fight from the stones."
	l.tint = Color(0.64, 0.86, 0.92)
	l.start_y = GROUND - 72.0
	_water(l, [[276, 424, 8], [850, 330, 8], [1360, 260, 30]]) # the stair goes down into it, and only the last basin is deep
	l.spawns = [
		["warrior", 440.0, GROUND, "idle", 1], # the first one is alone and shows you its back
		["warrior", 800.0, 272.0, "idle", -1], ["warrior", 980.0, GROUND, "idle", -1], ["warrior", 1024.0, GROUND, "idle", -1],
		["warrior", 1310.0, 264.0, "idle", -1], ["warrior", 1470.0, GROUND, "idle", 1], ["warrior", 1514.0, GROUND, "idle", 1],
	]
	_torches(l, [90, 156, 400, 196, 860, 190, 1160, 190, 1390, 186, 1600, 186, 1930, 200])
	l.decor = {
		"windows": [], "breach": [630, 150], "niches": [300, 340, 480, 940, 980, 1020, 1700, 1740, 1780],
		"locked": [1106], "sandals": [[1010, 5], [1160, 1]], "coffins": [[560, 0], [1720, 0]], "banners": [[250, 70, 13, 130, 3], [780, 60, 14, 146, 6], [1270, 60, 14, 140, 9]],
		"chains": [[430, 120], [905, 90], [1350, 130], [1362, 104]], "candles": [330, 1040, 1690], "drains": [[1220, 150]], "graves": [420, 1800],
	}
	return l

static func floor_12() -> Dictionary:
	var l := _floor(12, "The Ossuary", "wretch", 2280.0)
	l.hint = "Some skulls in the wall still look at you. Your old shovel breaks bones better than a blade."
	l.tint = Color(0.78, 0.82, 0.80)
	l.spawns = [
		["wretch", 370.0, GROUND, "idle"], # the first one comes alone
		["wretch", 548.0, GROUND, "buried", -1], ["wretch", 592.0, GROUND, "buried", -1], ["wretch", 540.0, 204.0, "idle"], ["warrior", 730.0, 264.0, "idle", 1],
		["wretch", 960.0, GROUND, "buried", -1], ["wretch", 1004.0, GROUND, "buried", -1], ["wretch", 1048.0, GROUND, "buried", -1], # three pairs of eyes
		["wretch", 1100.0, 204.0, "idle"], ["warrior", 1170.0, GROUND, "idle", -1], ["warrior", 1370.0, 264.0, "idle", -1],
		["warrior", 1240.0, GROUND, "idle", -1], ["wretch", 1610.0, 204.0, "idle"], ["wretch", 1730.0, 204.0, "idle"],
		["wretch", 1650.0, GROUND, "buried", -1], ["wretch", 1694.0, GROUND, "buried", -1], ["warrior", 1800.0, GROUND, "idle", 1], ["warrior", 1844.0, GROUND, "idle", 1],
	]
	_torches(l, [130, 200, 480, 190, 830, 200, 1270, 200, 1540, 190, 1900, 200, 2190, 200])
	l.decor = {
		"windows": [], "dry": true, "skulls": [[170, 150, 280, 152, 0], [512, 150, 290, 152, 0], [862, 126, 376, 176, 1], [1302, 150, 206, 152, 0], [1572, 150, 296, 152, 0]],
		"coffins": [[2010, 1]], "chains": [[300, 90], [980, 80], [1110, 100], [1700, 90]], "candles": [205, 2130], "banners": [[2060, 66, 14, 140, 4]], "graves": [2240],
	}
	return l

static func floor_13() -> Dictionary:
	var l := _floor(13, "The Black Cistern", "drowned", 2460.0)
	l.hint = "Something sleeps down there, and it hears you. Walk behind your shield, or strike from above."
	l.tint = Color(0.54, 0.76, 0.84)
	_water(l, [[282, 368, 30], [730, 460, 30], [1280, 450, 30]])
	_flood(l, 1930.0)
	l.spawns = [
		["drowned", 440.0, GROUND, "idle"], # one alone: follow the bubbles
		["wretch", 700.0, 264.0, "idle"], ["drowned", 850.0, GROUND, "idle"], ["wretch", 930.0, 206.0, "idle"], ["drowned", 1010.0, GROUND, "idle"], ["wretch", 1090.0, 250.0, "idle"],
		["warrior", 1235.0, 264.0, "idle", -1], ["drowned", 1370.0, GROUND, "idle"], ["wretch", 1505.0, 206.0, "idle"],
		["drowned", 1500.0, GROUND, "idle"], ["drowned", 1650.0, GROUND, "idle"], ["wretch", 1645.0, 250.0, "idle"],
		["warrior", 1755.0, 264.0, "idle", -1], ["warrior", 1820.0, GROUND, "idle", -1], ["warrior", 1864.0, GROUND, "idle", -1],
	]
	_torches(l, [130, 200, 690, 180, 1235, 180, 1760, 180, 2370, 200])
	l.decor = {
		"windows": [], "sunken": [960], "drains": [[330, 150], [1140, 150], [1590, 146]], "niches": [60, 180, 1840], "chains": [[610, 170], [880, 100], [1420, 150], [1432, 110]],
		"banners": [[2080, 66, 14, 140, 4]], "pipes": [[1290, 90]], "sluice": [1905],
	}
	return l

static func floor_14() -> Dictionary:
	var l := _floor(14, "The Bell Well", "warrior", 2420.0)
	l.hint = "One stroke: the water comes. Two: it leaves. A jump attack reaches the great bell, and the tide turns at once."
	l.tint = Color(0.66, 0.86, 0.92)
	_water(l, [[284, 276, 8], [640, 370, 8], [1270, 340, 8], [1690, 300, 8]])
	_tide(l)
	l.bell = {"x": 1140.0, "y": 226.0}
	l.spawns = [
		["warrior", 400.0, GROUND, "idle", -1], ["warrior", 444.0, GROUND, "idle", -1], ["drowned", 520.0, GROUND, "idle"], ["warrior", 600.0, 264.0, "idle", 1],
		["drowned", 760.0, GROUND, "idle"], ["warrior", 870.0, 206.0, "idle", -1], ["drowned", 900.0, GROUND, "idle"], ["warrior", 960.0, GROUND, "idle", -1],
		["warrior", 1100.0, 264.0, "idle", -1], ["warrior", 1144.0, 264.0, "idle", -1], ["warrior", 1188.0, 264.0, "idle", -1],
		["drowned", 1350.0, GROUND, "idle"], ["drowned", 1500.0, GROUND, "idle"], ["warrior", 1510.0, 206.0, "idle", 1], ["warrior", 1650.0, 264.0, "idle", -1],
		["drowned", 1770.0, GROUND, "idle"], ["drowned", 1910.0, GROUND, "idle"], ["warrior", 1820.0, GROUND, "idle", 1], ["warrior", 1864.0, GROUND, "idle", 1],
	]
	_torches(l, [130, 200, 600, 180, 1040, 186, 1240, 186, 1650, 180, 2015, 180, 2330, 200])
	l.decor = {
		"windows": [330, 1420], "breach": [820, 130], "beams": [1140], "banners": [[470, 60, 14, 150, 3], [1560, 60, 14, 150, 6], [2160, 66, 14, 140, 4]], "chains": [[700, 120], [1330, 110], [1810, 140]],
		"niches": [60, 180, 2080, 2120], "candles": [1070, 1212],
	}
	return l

static func floor_15() -> Dictionary:
	var l := _floor(15, "The Eel Locks", "eel", 2600.0)
	l.hint = "When the water goes, they lie on the stone. That is your moment."
	l.tint = Color(0.58, 0.84, 0.84)
	_water(l, [[278, 452, 8], [820, 450, 8], [1370, 460, 8]])
	_tide(l)
	_flood(l, 2100.0)
	l.spawns = [
		["eel", 420.0, GROUND, "idle"], ["eel", 640.0, GROUND, "idle"], ["wretch", 540.0, 206.0, "idle"], ["wretch", 620.0, 206.0, "idle"], ["warrior", 775.0, 264.0, "idle", -1],
		["eel", 930.0, GROUND, "idle"], ["eel", 1130.0, GROUND, "idle"], ["wretch", 1010.0, 206.0, "idle"], ["wretch", 1060.0, 206.0, "idle"], ["wretch", 1170.0, 206.0, "idle"], ["warrior", 1300.0, 264.0, "idle", -1], ["warrior", 1340.0, 264.0, "idle", -1],
		["eel", 1450.0, GROUND, "idle"], ["eel", 1600.0, GROUND, "idle"], ["eel", 1760.0, GROUND, "idle"], ["wretch", 1560.0, 206.0, "idle"], ["wretch", 1640.0, 206.0, "idle"], ["warrior", 1600.0, 206.0, "idle", -1], ["warrior", 1110.0, 206.0, "idle", -1], ["wretch", 1730.0, 206.0, "idle"],
		["warrior", 1860.0, 264.0, "idle", -1], ["warrior", 1940.0, GROUND, "idle", -1], ["warrior", 1984.0, GROUND, "idle", -1],
	]
	_torches(l, [130, 200, 775, 180, 1320, 180, 1860, 180, 2500, 200])
	l.decor = {
		"windows": [], "breach": [1090, 122], "sluice": [258, 775, 1320, 1860, 2075], "drains": [[370, 150], [680, 140], [1460, 140], [1700, 150]], "pipes": [[400, 80], [1000, 72], [1550, 76]],
		"grates": [[180, 130], [1960, 130]], "chains": [[600, 90], [1220, 110]], "banners": [[2230, 66, 14, 140, 4]], "niches": [1930, 1975], "slime": true,
	}
	return l

static func floor_16() -> Dictionary:
	var l := _floor(16, "The Silent Choir", "cantor", 2440.0)
	l.hint = "They sing the dead awake. Silence the singer first."
	l.tint = Color(0.72, 0.80, 0.92)
	_water(l, [[254, 386, 8], [760, 440, 8], [1330, 550, 8]])
	l.spawns = [
		["warrior", 380.0, GROUND, "idle", 1], ["warrior", 424.0, GROUND, "idle", 1], ["wretch", 520.0, GROUND, "idle"], ["cantor", 560.0, 206.0, "idle"],
		["warrior", 725.0, 264.0, "idle", -1], ["wretch", 850.0, GROUND, "idle"], ["wretch", 890.0, GROUND, "idle"], ["warrior", 1044.0, GROUND, "idle", -1],
		["cantor", 1060.0, 206.0, "idle"], ["wretch", 1130.0, GROUND, "idle"], ["warrior", 1245.0, 264.0, "idle", -1],
		["warrior", 1474.0, GROUND, "idle", -1], ["wretch", 1540.0, 206.0, "idle"], ["wretch", 1640.0, GROUND, "idle"], ["cantor", 1720.0, 164.0, "idle"],
		["warrior", 1804.0, GROUND, "idle", -1], ["wretch", 1960.0, GROUND, "idle"],
	]
	_torches(l, [130, 200, 725, 180, 1245, 180, 1910, 190, 2350, 200])
	l.decor = {
		"windows": [], "glass": [430, 1000, 1590], "bells": [430, 1000, 1590], "throne": [1460], "pews": [300, 520, 860, 1120, 1390, 1700, 1820], "candles": [600, 1160, 1860, 2060],
		"banners": [[560, 60, 13, 120, 3], [1140, 60, 13, 120, 6], [1740, 60, 13, 90, 2], [2110, 66, 14, 140, 4]], "niches": [60, 180, 1990, 2030],
	}
	return l

static func floor_17() -> Dictionary:
	var l := _floor(17, "The Long Dormitory", "drowned", 2560.0)
	l.hint = "Twelve beds. Look for bubbles before you wade."
	l.tint = Color(0.52, 0.72, 0.84)
	_water(l, [[278, 622, 30], [980, 660, 30], [1720, 280, 30]])
	_flood(l, 2050.0)
	l.spawns = [
		["drowned", 370.0, GROUND, "idle"], ["drowned", 450.0, GROUND, "idle"], ["drowned", 560.0, GROUND, "idle"], ["wretch", 600.0, 250.0, "idle"], ["drowned", 680.0, GROUND, "idle"], ["wretch", 770.0, 250.0, "idle"], ["drowned", 830.0, GROUND, "idle"],
		["wretch", 930.0, 264.0, "idle"], ["cantor", 960.0, 264.0, "idle"], ["wretch", 1110.0, 250.0, "idle"], ["drowned", 1060.0, GROUND, "idle"], ["drowned", 1210.0, GROUND, "idle"], ["wretch", 1300.0, 206.0, "idle"], ["wretch", 1350.0, 206.0, "idle"],
		["drowned", 1330.0, GROUND, "idle"], ["drowned", 1510.0, GROUND, "idle"], ["wretch", 1500.0, 250.0, "idle"], ["cantor", 1680.0, 264.0, "idle"], ["wretch", 1660.0, 264.0, "idle"],
		["drowned", 1770.0, GROUND, "idle"], ["drowned", 1860.0, GROUND, "idle"], ["drowned", 1950.0, GROUND, "idle"], ["wretch", 1840.0, 250.0, "idle"],
	]
	_torches(l, [130, 200, 940, 180, 1680, 180, 2025, 180, 2470, 200])
	l.decor = {
		"windows": [630, 1300], "beds": [350, 470, 590, 710, 830, 1050, 1170, 1290, 1410, 1530, 1790, 1910], "banners": [[2200, 66, 14, 140, 4]], "candles": [180], "chains": [[500, 80], [1130, 90], [1560, 110]], "sluice": [2025], "niches": [60],
	}
	return l

static func floor_18() -> Dictionary:
	var l := _floor(18, "The Lost Garrison", "guard", 2560.0)
	l.hint = "A guard hides behind his shield, a dead soldier wears it on his back."
	l.tint = Color(0.68, 0.82, 0.92)
	_water(l, [[278, 382, 8], [750, 450, 8], [1320, 440, 8], [1830, 230, 8]])
	_tide(l)
	l.spawns = [
		["guard", 370.0, GROUND, "idle"], ["warrior", 440.0, GROUND, "idle", -1], ["warrior", 484.0, GROUND, "idle", -1], ["guard", 530.0, 206.0, "idle"], ["eel", 590.0, GROUND, "idle"],
		["guard", 690.0, 264.0, "idle"], ["warrior", 725.0, 264.0, "idle", -1], ["warrior", 870.0, GROUND, "idle", 1], ["guard", 1000.0, GROUND, "idle"], ["cantor", 1040.0, 206.0, "idle"], ["eel", 1100.0, GROUND, "idle"],
		["guard", 1260.0, 264.0, "idle"], ["warrior", 1400.0, GROUND, "idle", -1], ["warrior", 1444.0, GROUND, "idle", -1], ["cantor", 1610.0, 206.0, "idle"], ["eel", 1640.0, GROUND, "idle"],
		["guard", 1795.0, 264.0, "idle"], ["warrior", 1900.0, GROUND, "idle", 1], ["warrior", 1944.0, GROUND, "idle", 1], ["guard", 2010.0, GROUND, "idle"], ["guard", 2085.0, 264.0, "idle"],
	]
	_torches(l, [130, 200, 705, 180, 1260, 180, 1795, 180, 2085, 180, 2470, 200])
	l.decor = {
		"windows": [900, 1500], "racks": [180, 780, 1360, 2180], "shields": [[420, 170], [560, 150], [1140, 170], [1660, 160]], "banners": [[330, 80, 12, 100, 3], [1050, 76, 12, 90, 6], [1950, 80, 12, 110, 2]], "order": [610], "chains": [[1200, 90], [1720, 100]], "coffins": [[2150, 0]],
	}
	return l

static func floor_19() -> Dictionary:
	var l := _floor(19, "The Procession", "any", 2860.0)
	l.elites = ["warrior", "wretch", "drowned", "eel", "cantor"]
	l.hint = "They carry an empty coffin. It is very long."
	l.tint = Color(0.62, 0.78, 0.88)
	_water(l, [[278, 542, 8], [920, 580, 8], [1620, 540, 8]])
	_tide(l, 600, 600)
	_flood(l, 2300.0)
	l.bell = {"x": 1560.0, "y": 226.0}
	l.spawns = [
		["warrior", 420.0, GROUND, "idle", 1], ["warrior", 464.0, GROUND, "idle", 1], ["warrior", 508.0, GROUND, "idle", 1], ["warrior", 552.0, GROUND, "idle", 1], ["warrior", 596.0, GROUND, "idle", 1], ["warrior", 640.0, GROUND, "idle", 1], # they carry the coffin
		["cantor", 640.0, 206.0, "idle"], ["drowned", 760.0, GROUND, "idle"], ["wretch", 850.0, 264.0, "idle"], ["wretch", 890.0, 264.0, "idle"],
		["warrior", 1000.0, GROUND, "idle", -1], ["warrior", 1044.0, GROUND, "idle", -1], ["warrior", 1088.0, GROUND, "idle", -1], ["cantor", 1220.0, 206.0, "idle"], ["drowned", 1230.0, GROUND, "idle"], ["eel", 1330.0, GROUND, "idle"], ["drowned", 1430.0, GROUND, "idle"],
		["wretch", 1530.0, 264.0, "idle"], ["wretch", 1600.0, 264.0, "idle"], ["warrior", 1720.0, GROUND, "idle", 1], ["warrior", 1764.0, GROUND, "idle", 1], ["warrior", 1808.0, GROUND, "idle", 1],
		["cantor", 1920.0, 206.0, "idle"], ["eel", 1950.0, GROUND, "idle"], ["drowned", 2060.0, GROUND, "idle"], ["wretch", 2180.0, 264.0, "idle"], ["wretch", 2215.0, 264.0, "idle"],
	]
	_torches(l, [130, 200, 870, 180, 1500, 176, 1620, 176, 2200, 180, 2780, 200])
	l.decor = {
		"windows": [700, 1390, 2080], "beams": [1560], "banners": [[360, 60, 14, 150, 3], [480, 60, 14, 150, 5], [1000, 60, 14, 150, 2], [1280, 60, 14, 100, 6], [1750, 60, 14, 150, 4], [2420, 66, 14, 140, 4]], "niches": [60, 180], "candles": [840, 900, 2180], "sluice": [2280], "chains": [[1100, 90], [1980, 90]],
	}
	return l

static func floor_20() -> Dictionary:
	var l := _floor(20, "The Sunken Chapel", "abbot", 1120.0)
	l.hint = "An old man still waits for the last verse. When his light swings back, the blow comes. The great bell sends the water away."
	l.tint = Color(0.52, 0.72, 0.80)
	_steps(l, [[230, 100, 24], [700, 100, 24]])
	_water(l, [[0, 1120, 8]])
	l.bell = {"x": 515.0, "y": 250.0}
	l.spawns = [["abbot", 600.0, GROUND, "sleep", 1]]
	_torches(l, [70, 196, 370, 190, 660, 190, 1000, 196])
	l.decor = {
		"windows": [], "glass": [180, 780], "bells": [180, 780], "beams": [[515, 24]], "altar": [600], "candles": [250, 310, 720, 780], "sandals": [[80, 6], [860, 5]], "pews": [410, 480],
		"banners": [[290, 60, 14, 150, 3], [860, 60, 14, 150, 5]], "chains": [[330, 90], [700, 120]],
	}
	return l

# --- The Bone Kitchens ----------------------------------------------------------
# The torches here are the mouths of hearths: x, y of the fire.

static func floor_21() -> Dictionary:
	var l := _floor(21, "The Cold Larder", "scullion", 2300.0)
	l.hint = "They run away when you hit back. Raise the shield against the knives and push them into a corner."
	l.tint = Color(0.92, 0.80, 0.66)
	l.spawns = [
		["scullion", 340.0, 280.0, "idle"], ["scullion", 560.0, GROUND, "idle"], ["scullion", 600.0, GROUND, "idle"], ["scullion", 660.0, 204.0, "idle"],
		["scullion", 900.0, 272.0, "idle"], ["scullion", 940.0, 272.0, "idle"], ["scullion", 1050.0, GROUND, "idle"], ["scullion", 1100.0, GROUND, "idle"], ["scullion", 1190.0, 200.0, "idle"], ["scullion", 1230.0, 200.0, "idle"], ["scullion", 1200.0, GROUND, "idle"], ["scullion", 1290.0, GROUND, "idle"],
		["scullion", 1430.0, 264.0, "idle"], ["scullion", 1560.0, GROUND, "idle"], ["scullion", 1600.0, GROUND, "idle"], ["scullion", 1690.0, 204.0, "idle"], ["scullion", 1730.0, 204.0, "idle"], ["scullion", 1760.0, GROUND, "idle"], ["scullion", 1800.0, GROUND, "idle"], ["scullion", 1890.0, 280.0, "idle"],
	]
	_torches(l, [150, 290, 760, 290, 1290, 290, 2030, 290])
	l.decor = {
		"windows": [], "hams": [[230, 90, 0], [440, 70, 1], [530, 110, 2], [700, 80, 0], [820, 120, 1], [960, 84, 2], [1080, 110, 0], [1300, 90, 1], [1450, 120, 2], [1580, 80, 0], [1800, 104, 1], [1930, 80, 2]],
		"shelves": [[180, 190, 70], [640, 236, 60], [1010, 170, 80], [1700, 160, 80]], "barrels": [240, 800, 1260, 1950, 2230], "bones": [[450, 60], [1130, 80], [1800, 60]], "plates": [[1960, 3]], "chains": [[350, 100], [1500, 90]],
	}
	return l

static func floor_22() -> Dictionary:
	var l := _floor(22, "The Boning Hall", "butcher", 2360.0)
	l.hint = "He pulls you with a hook. Roll through it. When the cleaver sticks in the floor, it is your turn."
	l.tint = Color(0.94, 0.72, 0.62)
	l.spawns = [
		["butcher", 430.0, 278.0, "idle", -1], ["scullion", 620.0, GROUND, "idle"], ["scullion", 720.0, 204.0, "idle"],
		["butcher", 940.0, 278.0, "idle", -1], ["scullion", 870.0, 278.0, "idle"], ["scullion", 1130.0, GROUND, "idle"], ["butcher", 1230.0, GROUND, "idle", -1],
		["scullion", 1230.0, 206.0, "idle"], ["butcher", 1420.0, 278.0, "idle", -1], ["scullion", 1480.0, 278.0, "idle"], ["scullion", 1650.0, 250.0, "idle"],
		["butcher", 1740.0, GROUND, "idle", -1], ["butcher", 1900.0, 278.0, "idle", -1], ["scullion", 1880.0, 278.0, "idle"],
	]
	_torches(l, [140, 290, 760, 290, 1290, 290, 2070, 290])
	l.decor = {
		"tiles": 196,
		"windows": [1160], "tables": [330, 820, 1330, 1820], "hooks": [[260, 90], [380, 120], [430, 100], [560, 80], [880, 120], [930, 100], [980, 120], [1390, 110], [1440, 120], [1700, 80], [1880, 110], [1930, 120]], "names": [[400, 150], [900, 150], [1410, 150], [1890, 150]],
		"hams": [[610, 60, 1], [1060, 100, 0], [1600, 90, 2]], "bones": [[540, 70], [1040, 60], [1540, 70], [2000, 60]], "barrels": [220, 700, 1770], "racks": [180, 1200],
	}
	return l

static func floor_23() -> Dictionary:
	var l := _floor(23, "The Meat Rail", "butcher", 2480.0)
	l.hint = "The meat does not stop for you. Hit it, and the rail stands still for a moment."
	l.tint = Color(0.90, 0.70, 0.64)
	l.rails = [[330, 760, 215, 56], [870, 1300, 215, 66], [1410, 1880, 157, 60]]
	l.spawns = [
		["scullion", 460.0, GROUND, "idle"], ["scullion", 600.0, 206.0, "idle"], ["butcher", 660.0, GROUND, "idle", -1], ["scullion", 800.0, 264.0, "idle"],
		["butcher", 1000.0, GROUND, "idle", -1], ["scullion", 960.0, 250.0, "idle"], ["scullion", 1130.0, 206.0, "idle"], ["scullion", 1170.0, 206.0, "idle"], ["butcher", 1230.0, GROUND, "idle", -1], ["scullion", 1350.0, 264.0, "idle"],
		["butcher", 1540.0, GROUND, "idle", -1], ["scullion", 1690.0, 206.0, "idle"], ["scullion", 1730.0, 206.0, "idle"], ["butcher", 1820.0, GROUND, "idle", -1], ["scullion", 1920.0, 264.0, "idle"],
	]
	_torches(l, [130, 290, 1000, 290, 1560, 290, 2150, 290])
	l.decor = {
		"tiles": 176,
		"windows": [], "hooks": [[280, 100], [800, 90], [1340, 90], [1910, 100]], "names": [[560, 130], [1100, 130], [1660, 130]], "barrels": [200, 1970, 2370], "bones": [[480, 60], [900, 60], [1440, 60], [2030, 70]], "grates": [[180, 140], [2060, 140]], "shelves": [[200, 200, 50]],
	}
	return l

static func floor_24() -> Dictionary:
	var l := _floor(24, "The Tallow Works", "tallow", 2440.0)
	l.hint = "You slide on grease, and grease burns. When his wick is alight, finish him and step back."
	l.tint = Color(0.98, 0.84, 0.56)
	l.grease = [[470, 200], [960, 230], [1480, 200]]
	l.spawns = [
		["tallow", 560.0, GROUND, "idle", -1], ["scullion", 690.0, 206.0, "idle"], ["scullion", 740.0, GROUND, "idle"], ["butcher", 880.0, 272.0, "idle", -1],
		["tallow", 1050.0, GROUND, "idle", -1], ["scullion", 1060.0, 250.0, "idle"], ["scullion", 1190.0, 206.0, "idle"], ["tallow", 1490.0, GROUND, "idle", -1], ["butcher", 1400.0, 264.0, "idle", -1],
		["tallow", 1570.0, GROUND, "idle", -1], ["scullion", 1590.0, 250.0, "idle"], ["scullion", 1710.0, 206.0, "idle"], ["tallow", 1760.0, GROUND, "idle", -1], ["butcher", 1880.0, 272.0, "idle", -1],
	]
	_torches(l, [150, 290, 780, 290, 1310, 290, 2110, 290])
	l.decor = {
		"windows": [], "vats": [240, 700, 1290, 1960], "candles": [380, 420, 850, 910, 1360, 1430, 1850, 1900, 2060], "racks_wax": [[520, 90], [1000, 100], [1500, 90]], "apron": [2010], "drips": [[600, 60], [1100, 80], [1620, 70], [1760, 50]], "barrels": [200, 1270], "chains": [[460, 100], [940, 90], [1480, 110]],
	}
	return l

static func floor_25() -> Dictionary:
	var l := _floor(25, "The Kennels", "hound", 2520.0)
	l.hint = "They tear the shield out of your hands. Keep a wall behind you, and roll towards them."
	l.tint = Color(0.82, 0.70, 0.62)
	l.spawns = [
		["hound", 520.0, GROUND, "idle"], ["hound", 580.0, GROUND, "idle"], ["hound", 625.0, GROUND, "idle"], ["scullion", 640.0, 206.0, "idle"], ["hound", 830.0, 264.0, "idle"],
		["hound", 1000.0, GROUND, "idle"], ["hound", 1060.0, GROUND, "idle"], ["hound", 1110.0, GROUND, "idle"], ["hound", 1240.0, GROUND, "idle", -1], ["scullion", 1150.0, 206.0, "idle"], ["butcher", 1380.0, 264.0, "idle", -1],
		["hound", 1540.0, GROUND, "idle"], ["hound", 1600.0, GROUND, "idle"], ["hound", 1660.0, GROUND, "idle"], ["scullion", 1700.0, 206.0, "idle"], ["scullion", 1750.0, 206.0, "idle"], ["butcher", 1820.0, GROUND, "idle", -1], ["hound", 1920.0, 272.0, "idle"], ["hound", 2010.0, GROUND, "idle", -1],
	]
	_torches(l, [140, 290, 740, 290, 1290, 290, 2170, 290])
	l.decor = {
		"windows": [900, 1490], "cells": [[420, 0], [540, 1], [940, 0], [1130, 1], [1480, 1], [1600, 0], [1730, 1]], "bones": [[440, 90], [900, 80], [1180, 70], [1500, 90], [1700, 90], [1990, 80]], "bowls": [460, 700, 1000, 1200, 1620, 1780, 2050], "chains": [[620, 110], [860, 90], [1420, 100], [1840, 110]], "hams": [[1050, 90, 2]], "barrels": [220],
	}
	return l

static func floor_26() -> Dictionary:
	var l := _floor(26, "The Great Ovens", "stoker", 2560.0)
	l.hint = "An oven glows red before it breathes. Count, then walk."
	l.tint = Color(1.0, 0.70, 0.52)
	l.ovens = [[400, 60, 260, 0], [650, 60, 260, 130], [930, 60, 240, 0], [1060, 60, 240, 80], [1190, 60, 240, 160], [1460, 60, 220, 0], [1590, 60, 220, 74], [1720, 60, 220, 148]]
	l.grease = [[480, 160], [1000, 50], [1530, 50], [1660, 50]]
	l.spawns = [
		["stoker", 580.0, GROUND, "idle", -1], ["scullion", 610.0, 206.0, "idle"], ["stoker", 820.0, 272.0, "idle", -1], ["scullion", 730.0, GROUND, "idle"],
		["stoker", 1020.0, GROUND, "idle", -1], ["scullion", 990.0, 250.0, "idle"], ["butcher", 1160.0, GROUND, "idle", -1], ["scullion", 1140.0, 206.0, "idle"], ["stoker", 1340.0, 272.0, "idle", -1], ["hound", 1430.0, GROUND, "idle"],
		["stoker", 1560.0, GROUND, "idle", -1], ["scullion", 1530.0, 250.0, "idle"], ["scullion", 1670.0, 206.0, "idle"], ["butcher", 1690.0, GROUND, "idle", -1], ["stoker", 1820.0, GROUND, "idle", -1], ["hound", 1900.0, 272.0, "idle"], ["hound", 1990.0, GROUND, "idle"],
	]
	_torches(l, [140, 290, 2200, 290])
	l.decor = {
		"windows": [], "pipes": [[380, 90], [900, 84], [1430, 90]], "coal": [[230, 40], [720, 40], [1240, 44], [1800, 50], [2010, 50]], "spoon": [2060], "chains": [[340, 100], [860, 110], [1400, 90], [1960, 100]], "barrels": [200], "hoods": [430, 680, 960, 1090, 1220, 1490, 1620, 1750],
	}
	return l

static func floor_27() -> Dictionary:
	var l := _floor(27, "The Salt Cellar", "hound", 2560.0)
	l.hint = "Meat keeps in salt. So do soldiers."
	l.tint = Color(0.86, 0.84, 0.86)
	l.spawns = [
		["wretch", 520.0, GROUND, "buried", -1], ["wretch", 564.0, GROUND, "buried", -1], ["wretch", 608.0, GROUND, "buried", -1], ["warrior", 700.0, GROUND, "idle", -1], ["hound", 780.0, GROUND, "idle"], ["hound", 820.0, GROUND, "idle"], ["hound", 860.0, GROUND, "idle"], ["stoker", 960.0, GROUND, "idle", -1], ["scullion", 730.0, 206.0, "idle"], ["butcher", 930.0, 264.0, "idle", -1],
		["wretch", 1060.0, GROUND, "buried", -1], ["wretch", 1104.0, GROUND, "buried", -1], ["wretch", 1148.0, GROUND, "buried", -1], ["warrior", 1220.0, GROUND, "idle", -1], ["stoker", 1180.0, GROUND, "idle", -1], ["butcher", 1300.0, GROUND, "idle", -1], ["hound", 1350.0, GROUND, "idle"], ["hound", 1395.0, GROUND, "idle"], ["hound", 1440.0, GROUND, "idle"], ["scullion", 1270.0, 206.0, "idle"], ["butcher", 1480.0, 264.0, "idle", -1],
		["hound", 1560.0, GROUND, "idle"], ["hound", 1600.0, GROUND, "idle"], ["butcher", 1660.0, GROUND, "idle", -1], ["wretch", 1630.0, GROUND, "buried", -1], ["wretch", 1674.0, GROUND, "buried", -1], ["wretch", 1718.0, GROUND, "buried", -1], ["wretch", 1762.0, GROUND, "buried", -1], ["stoker", 1740.0, GROUND, "idle", -1], ["warrior", 1820.0, GROUND, "idle", -1], ["warrior", 1864.0, GROUND, "idle", -1], ["butcher", 1910.0, GROUND, "idle", -1], ["hound", 2000.0, 280.0, "idle"], ["scullion", 1810.0, 206.0, "idle"],
	]
	_torches(l, [150, 290, 820, 290, 1370, 290, 2220, 290])
	l.decor = {
		"windows": [], "salt": [[490, 160, 56], [1030, 160, 62], [1600, 200, 66], [2060, 90, 40]], "hams": [[440, 80, 0], [780, 100, 2], [1180, 80, 1], [1560, 110, 0], [1900, 90, 2]], "barrels": [240, 830, 1390, 2110], "sacks": [200, 860, 1980, 2150], "chains": [[620, 90], [1100, 90], [1700, 90]], "coffins": [[2100, 0]],
	}
	return l

static func floor_28() -> Dictionary:
	var l := _floor(28, "The Boiling Floor", "tallow", 2600.0)
	l.hint = "The floor itself burns. Stand on stone when the ovens glow."
	l.tint = Color(1.0, 0.68, 0.46)
	l.grease = [[400, 180], [714, 170], [1030, 200], [1364, 180], [1690, 180]]
	l.ovens = [[540, 56, 600, 0], [840, 56, 600, 200], [1190, 56, 600, 400], [1500, 56, 600, 100], [1830, 56, 600, 300]]
	l.spawns = [
		["tallow", 470.0, GROUND, "idle", -1], ["stoker", 640.0, 272.0, "idle", -1], ["tallow", 770.0, GROUND, "idle", -1], ["scullion", 780.0, 246.0, "idle"], ["butcher", 945.0, 264.0, "idle", -1],
		["hound", 1020.0, GROUND, "idle"], ["tallow", 1110.0, GROUND, "idle", -1], ["scullion", 1100.0, 250.0, "idle"], ["stoker", 1290.0, 272.0, "idle", -1], ["tallow", 1420.0, GROUND, "idle", -1], ["scullion", 1430.0, 246.0, "idle"], ["butcher", 1600.0, 264.0, "idle", -1],
		["hound", 1680.0, GROUND, "idle"], ["tallow", 1760.0, GROUND, "idle", -1], ["scullion", 1750.0, 250.0, "idle"], ["stoker", 1930.0, 272.0, "idle", -1], ["hound", 2040.0, GROUND, "idle"], ["hound", 2090.0, GROUND, "idle"],
	]
	_torches(l, [140, 290, 2240, 290])
	l.decor = {
		"windows": [], "vats": [210, 2020], "pipes": [[400, 80], [1000, 76], [1600, 80]], "drips": [[440, 60], [800, 80], [1130, 60], [1450, 70], [1770, 80]], "hoods": [568, 868, 1218, 1528, 1858], "chains": [[660, 90], [1310, 100], [1940, 90]], "coal": [[2090, 50]],
	}
	return l

static func floor_29() -> Dictionary:
	var l := _floor(29, "The Long Table", "any", 2900.0)
	l.elites = ["scullion", "butcher", "tallow", "hound", "stoker"]
	l.hint = "The table is laid for forty. They waited for you."
	l.tint = Color(0.92, 0.72, 0.58)
	l.ovens = [[760, 56, 300, 0], [1400, 56, 300, 100], [2010, 56, 300, 200]]
	l.grease = [[830, 60], [1330, 60], [1470, 60], [1970, 36]]
	l.spawns = [
		["scullion", 380.0, 278.0, "idle", -1], ["scullion", 450.0, 278.0, "idle", -1], ["butcher", 560.0, 278.0, "idle", -1], ["scullion", 620.0, 278.0, "idle", -1], ["hound", 730.0, GROUND, "idle"], ["stoker", 850.0, GROUND, "idle", -1],
		["scullion", 960.0, 278.0, "idle", -1], ["butcher", 1040.0, 278.0, "idle", -1], ["scullion", 1120.0, 226.0, "idle", -1], ["tallow", 1200.0, 278.0, "idle", -1], ["scullion", 1270.0, 278.0, "idle", -1], ["hound", 1350.0, GROUND, "idle"], ["hound", 1400.0, GROUND, "idle"], ["stoker", 1490.0, GROUND, "idle", -1],
		["scullion", 1600.0, 278.0, "idle", -1], ["butcher", 1680.0, 278.0, "idle", -1], ["scullion", 1760.0, 226.0, "idle", -1], ["tallow", 1820.0, 278.0, "idle", -1], ["butcher", 1910.0, 278.0, "idle", -1], ["stoker", 2030.0, GROUND, "idle", -1], ["hound", 2110.0, GROUND, "idle"], ["hound", 2190.0, 278.0, "idle"],
	]
	_torches(l, [150, 290, 2380, 290])
	l.decor = {
		"windows": [600, 1220, 1860], "tables": [300, 900, 1540, 2140], "chairs": [320, 400, 480, 570, 650, 930, 1010, 1090, 1180, 1260, 1570, 1650, 1740, 1830, 1920], "plates": [[340, 5], [560, 4], [940, 6], [1180, 4], [1580, 6], [1830, 4]], "banners": [[360, 60, 14, 120, 3], [640, 60, 14, 120, 5], [980, 60, 14, 120, 2], [1260, 60, 14, 120, 6], [1620, 60, 14, 120, 4], [1900, 60, 14, 120, 3]],
		"chandeliers": [500, 1110, 1750], "hoods": [788, 1428, 2038], "bones": [[720, 40], [2260, 80]], "candles": [2440],
	}
	return l

static func floor_30() -> Dictionary:
	var l := _floor(30, "Her Kitchen", "gristle", 1160.0)
	l.hint = "She has cooked for the tower since the first King. Do not let her eat."
	l.tint = Color(1.0, 0.72, 0.54)
	_steps(l, [[240, 110, 24], [760, 110, 24]])
	l.ovens = [[420, 56, 300, 0], [660, 56, 300, 150]]
	l.oven_on = false
	l.spill = [[60, 176], [354, 402], [874, 226]]
	l.spawns = [["gristle", 580.0, GROUND, "sleep", 1]]
	_torches(l, [90, 290, 1030, 290])
	l.decor = {
		"tiles": 190,
		"windows": [], "tables": [240, 760], "bigpot": [560], "hoods": [448, 688], "hams": [[180, 90, 0], [320, 120, 1], [850, 110, 2], [960, 80, 0]], "shelves": [[130, 170, 80], [800, 170, 80], [330, 150, 70]], "hooks": [[260, 90], [760, 90], [900, 110]], "names": [[230, 130], [880, 130]], "plates": [[790, 2]], "bones": [[1060, 70]], "barrels": [1100],
	}
	return l

# --- The Broken Barracks --------------------------------------------------------
# Volleys: x, width, period, offset. Kegs: x, and the height if one stands on a step.
# Under a ledge no bolt finds you.

static func floor_31() -> Dictionary:
	var l := _floor(31, "The Open Gate", "deserter", 2420.0)
	l.hint = "A pike is long. Stand close to the man, not to the point."
	l.tint = Color(0.74, 0.80, 0.96)
	l.spawns = [
		["deserter", 345.0, 280.0, "idle", -1], ["deserter", 560.0, GROUND, "idle", -1], ["deserter", 640.0, GROUND, "idle", -1], ["deserter", 690.0, 204.0, "idle", -1],
		["deserter", 910.0, 272.0, "idle", -1], ["deserter", 1080.0, GROUND, "idle", -1], ["deserter", 1130.0, GROUND, "idle", -1], ["deserter", 1230.0, 204.0, "idle", -1], ["arbalest", 1290.0, GROUND, "idle", -1],
		["deserter", 1490.0, 264.0, "idle", -1], ["deserter", 1640.0, GROUND, "idle", -1], ["arbalest", 1780.0, 204.0, "idle", -1], ["deserter", 1800.0, GROUND, "idle", -1], ["arbalest", 1960.0, 280.0, "idle", -1], ["deserter", 2010.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 780, 190, 1330, 190, 2060, 200])
	l.decor = {
		"windows": [480, 1590], "breach": [1010, 130], "gate": [230], "racks": [700, 1880], "shields": [[600, 160], [1240, 150], [1760, 150]], "banners": [[380, 70, 13, 110, 3], [1450, 70, 13, 120, 5]], "orders": [[820, 200], [2110, 200]], "barrels": [1340], "chains": [[930, 100], [1880, 90]], "bones": [[560, 60], [1660, 70]],
	}
	return l

static func floor_32() -> Dictionary:
	var l := _floor(32, "The Shooting Yard", "arbalest", 2480.0)
	l.hint = "A horn, then bolts from above. Go under a ledge, or hold the shield up. He turns his back to load: strike hard, or walk round him."
	l.tint = Color(0.70, 0.78, 0.98)
	l.volleys = [[440, 380, 620, 0], [990, 390, 620, 200], [1530, 380, 620, 400]]
	l.spawns = [
		["deserter", 480.0, GROUND, "idle", -1], ["arbalest", 660.0, GROUND, "idle", -1], ["arbalest", 745.0, 200.0, "idle", -1], ["deserter", 790.0, GROUND, "idle", -1],
		["arbalest", 915.0, 264.0, "idle", -1], ["deserter", 1040.0, GROUND, "idle", -1], ["deserter", 1100.0, GROUND, "idle", -1], ["arbalest", 1290.0, 200.0, "idle", -1], ["arbalest", 1330.0, GROUND, "idle", -1],
		["arbalest", 1455.0, 272.0, "idle", -1], ["deserter", 1600.0, GROUND, "idle", -1], ["deserter", 1660.0, GROUND, "idle", -1], ["arbalest", 1820.0, 200.0, "idle", -1], ["arbalest", 1970.0, 272.0, "idle", -1], ["deserter", 2060.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 915, 180, 1455, 186, 2100, 200])
	l.decor = {
		"windows": [1180], "targets": [470, 830, 1010, 1360, 1560, 1880], "breach": [640, 120], "racks": [230, 2030], "shafts": [[440, 380], [990, 390], [1530, 380]], "banners": [[1740, 66, 13, 110, 4]], "chains": [[1420, 100]], "orders": [[1960, 190]],
	}
	return l

static func floor_33() -> Dictionary:
	var l := _floor(33, "The Long Dormitory", "halberdier", 2480.0)
	l.hint = "His blade cuts far away from him. Close to his chest you are safe, until he kicks."
	l.tint = Color(0.78, 0.80, 0.92)
	l.spawns = [
		["halberdier", 560.0, GROUND, "idle", -1], ["deserter", 700.0, 206.0, "idle", -1], ["deserter", 740.0, GROUND, "idle", -1], ["halberdier", 935.0, 272.0, "idle", -1],
		["deserter", 1060.0, GROUND, "idle", -1], ["arbalest", 1270.0, 206.0, "idle", -1], ["deserter", 1540.0, GROUND, "idle", -1], ["halberdier", 1460.0, 264.0, "idle", -1],
		["halberdier", 1650.0, GROUND, "idle", -1], ["arbalest", 1800.0, 206.0, "idle", -1], ["deserter", 1760.0, GROUND, "idle", -1], ["halberdier", 1880.0, GROUND, "idle", -1], ["arbalest", 1970.0, 272.0, "idle", -1],
	]
	_torches(l, [150, 200, 830, 180, 1350, 180, 2090, 200])
	l.decor = {
		"windows": [], "beds": [500, 620, 760, 1040, 1160, 1280, 1580, 1700, 1820, 2050, 2170], "tally": [[560, 180], [1100, 176], [1660, 180]], "racks": [220, 1550], "shields": [[700, 140], [1500, 140]], "banners": [[1220, 60, 13, 120, 2]], "chains": [[450, 90], [1880, 100]], "orders": [[1390, 200]],
	}
	return l

static func floor_34() -> Dictionary:
	var l := _floor(34, "The Powder Store", "halberdier", 2520.0)
	l.hint = "A blow lights a keg. Hit it again, and it flies. Let them stand next to it."
	l.tint = Color(0.86, 0.78, 0.80)
	l.kegs = [[470], [600], [790], [955, 264], [1060], [1190], [1330], [1480, 272], [1600], [1730], [1860], [1995, 272]]
	l.spawns = [
		["deserter", 540.0, GROUND, "idle", -1], ["deserter", 580.0, GROUND, "idle", -1], ["halberdier", 680.0, GROUND, "idle", -1], ["arbalest", 690.0, 206.0, "idle", -1], ["deserter", 760.0, GROUND, "idle", -1],
		["halberdier", 985.0, 264.0, "idle", -1], ["deserter", 1100.0, GROUND, "idle", -1], ["deserter", 1140.0, GROUND, "idle", -1], ["halberdier", 1240.0, GROUND, "idle", -1], ["arbalest", 1270.0, 206.0, "idle", -1], ["arbalest", 1500.0, 272.0, "idle", -1],
		["deserter", 1650.0, GROUND, "idle", -1], ["deserter", 1690.0, GROUND, "idle", -1], ["halberdier", 1780.0, GROUND, "idle", -1], ["arbalest", 1810.0, 206.0, "idle", -1], ["halberdier", 1910.0, GROUND, "idle", -1], ["deserter", 2090.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2130, 200])
	l.decor = {
		"windows": [780, 1560], "kegs": [[230, 3], [860, 2], [1380, 4], [2060, 3]], "racks": [420], "breach": [1300, 130], "banners": [[620, 60, 13, 100, 6]], "chains": [[540, 90], [1140, 100], [1880, 90]], "orders": [[450, 190], [1700, 190]], "bones": [[680, 60], [1240, 60]],
	}
	return l

static func floor_35() -> Dictionary:
	var l := _floor(35, "The Drum Hall", "drummer", 2540.0)
	l.hint = "While the drum beats, nothing stops them. When the drummer falls, they all stand still."
	l.tint = Color(0.72, 0.76, 0.94)
	l.spawns = [
		["deserter", 540.0, GROUND, "idle", -1], ["deserter", 590.0, GROUND, "idle", -1], ["halberdier", 680.0, GROUND, "idle", -1], ["drummer", 740.0, 206.0, "idle", -1], ["deserter", 800.0, GROUND, "idle", -1],
		["arbalest", 950.0, 264.0, "idle", -1], ["deserter", 1100.0, GROUND, "idle", -1], ["deserter", 1150.0, GROUND, "idle", -1], ["halberdier", 1230.0, GROUND, "idle", -1], ["drummer", 1310.0, 206.0, "idle", -1], ["deserter", 1370.0, GROUND, "idle", -1], ["arbalest", 1500.0, 264.0, "idle", -1],
		["halberdier", 1650.0, GROUND, "idle", -1], ["deserter", 1710.0, GROUND, "idle", -1], ["deserter", 1760.0, GROUND, "idle", -1], ["drummer", 1860.0, 206.0, "idle", -1], ["halberdier", 1900.0, GROUND, "idle", -1], ["arbalest", 2010.0, 272.0, "idle", -1],
	]
	_torches(l, [150, 200, 850, 180, 1390, 180, 2150, 200])
	l.decor = {
		"windows": [560, 1660], "drums": [[230, 1], [1020, 0], [1590, 1], [2100, 0]], "banners": [[430, 60, 14, 150, 3], [760, 60, 14, 150, 5], [1020, 60, 14, 150, 2], [1330, 60, 14, 150, 6], [1580, 60, 14, 150, 4], [1920, 60, 14, 150, 3]], "racks": [480, 1840], "shields": [[1160, 150], [1220, 170]], "chains": [[1100, 80]],
	}
	return l

static func floor_36() -> Dictionary:
	var l := _floor(36, "The Mine under the Wall", "sapper", 2560.0)
	l.hint = "Strike his keg, and it flies back to him. When he lights the one on his back, run."
	l.tint = Color(0.90, 0.80, 0.74)
	l.kegs = [[440], [1040], [1340], [1620], [1900]]
	l.spawns = [
		["sapper", 560.0, GROUND, "idle", -1], ["deserter", 660.0, 202.0, "idle", -1], ["deserter", 720.0, GROUND, "idle", -1], ["sapper", 925.0, 264.0, "idle", -1],
		["halberdier", 1090.0, GROUND, "idle", -1], ["arbalest", 1270.0, 202.0, "idle", -1], ["sapper", 1240.0, GROUND, "idle", -1], ["deserter", 1300.0, GROUND, "idle", -1], ["sapper", 1460.0, 272.0, "idle", -1],
		["deserter", 1600.0, GROUND, "idle", -1], ["halberdier", 1690.0, GROUND, "idle", -1], ["sapper", 1840.0, 202.0, "idle", -1], ["deserter", 1780.0, GROUND, "idle", -1], ["sapper", 2005.0, 264.0, "idle", -1], ["drummer", 2110.0, GROUND, "idle", -1], ["halberdier", 640.0, GROUND, "idle", -1], ["halberdier", 1360.0, GROUND, "idle", -1], ["deserter", 2060.0, GROUND, "idle", -1], ["halberdier", 1900.0, GROUND, "idle", -1], ["arbalest", 1500.0, 272.0, "idle", -1],
	]
	_torches(l, [150, 200, 1180, 170, 2180, 200])
	l.decor = {
		"windows": [], "props": [340, 560, 780, 1000, 1200, 1390, 1600, 1760, 1950, 2130], "earth": [[430, 150], [960, 120], [1540, 160]], "kegs": [[240, 2], [1400, 3], [2080, 2]], "picks": [[700, 0], [1330, 0], [1880, 0]], "chains": [[900, 80]], "bones": [[600, 80], [1700, 80]],
	}
	return l

static func floor_37() -> Dictionary:
	var l := _floor(37, "The Breach", "sapper", 2600.0)
	l.hint = "They still shoot at the hole in the wall. Nobody told them that it is over."
	l.tint = Color(0.66, 0.74, 1.0)
	l.volleys = [[480, 400, 560, 0], [1070, 390, 560, 180], [1620, 390, 560, 360]]
	l.kegs = [[540], [860], [1130], [1430], [1680], [1980]]
	l.spawns = [
		["deserter", 520.0, GROUND, "idle", -1], ["deserter", 600.0, GROUND, "idle", -1], ["halberdier", 700.0, GROUND, "idle", -1], ["arbalest", 800.0, 202.0, "idle", -1], ["sapper", 850.0, GROUND, "idle", -1],
		["arbalest", 1005.0, 264.0, "idle", -1], ["deserter", 1110.0, GROUND, "idle", -1], ["halberdier", 1230.0, GROUND, "idle", -1], ["deserter", 1290.0, GROUND, "idle", -1], ["arbalest", 1380.0, 202.0, "idle", -1], ["sapper", 1540.0, 264.0, "idle", -1],
		["halberdier", 1740.0, GROUND, "idle", -1], ["deserter", 1800.0, GROUND, "idle", -1], ["deserter", 1850.0, GROUND, "idle", -1], ["arbalest", 1930.0, 202.0, "idle", -1], ["sapper", 2075.0, 272.0, "idle", -1], ["halberdier", 780.0, GROUND, "idle", -1], ["drummer", 820.0, GROUND, "idle", -1], ["halberdier", 1400.0, GROUND, "idle", -1], ["drummer", 1380.0, GROUND, "idle", -1], ["halberdier", 1920.0, GROUND, "idle", -1], ["drummer", 1980.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 1005, 180, 1540, 180, 2200, 200])
	l.decor = {
		"windows": [], "breach": [1240, 150], "holes": [[640, 130, 70], [1840, 140, 74]], "shafts": [[480, 400], [1070, 390], [1620, 390]], "earth": [[1090, 300]], "racks": [230], "bones": [[540, 80], [1150, 90], [1700, 90]], "banners": [[2130, 70, 13, 110, 5]], "ladders": [[760, 0], [1420, 0]],
	}
	return l

static func floor_38() -> Dictionary:
	var l := _floor(38, "The Field Hospital", "deserter", 2600.0)
	l.hint = "He let nobody go home. Not these either."
	l.tint = Color(0.84, 0.84, 0.90)
	l.kegs = [[840], [1410], [1960]]
	l.spawns = [
		["wretch", 500.0, GROUND, "buried", -1], ["wretch", 544.0, GROUND, "buried", -1], ["wretch", 588.0, GROUND, "buried", -1], ["halberdier", 680.0, GROUND, "idle", -1], ["drummer", 730.0, 206.0, "idle", -1], ["deserter", 790.0, GROUND, "idle", -1], ["arbalest", 960.0, 264.0, "idle", -1],
		["wretch", 1090.0, GROUND, "buried", -1], ["wretch", 1134.0, GROUND, "buried", -1], ["wretch", 1178.0, GROUND, "buried", -1], ["halberdier", 1250.0, GROUND, "idle", -1], ["deserter", 1310.0, GROUND, "idle", -1], ["sapper", 1370.0, GROUND, "idle", -1], ["arbalest", 1510.0, 264.0, "idle", -1],
		["wretch", 1640.0, GROUND, "buried", -1], ["wretch", 1684.0, GROUND, "buried", -1], ["wretch", 1728.0, GROUND, "buried", -1], ["deserter", 1790.0, GROUND, "idle", -1], ["drummer", 1870.0, 206.0, "idle", -1], ["halberdier", 1930.0, GROUND, "idle", -1], ["halberdier", 2050.0, 272.0, "idle", -1], ["halberdier", 820.0, GROUND, "idle", -1], ["sapper", 860.0, GROUND, "idle", -1], ["halberdier", 1400.0, GROUND, "idle", -1], ["deserter", 1350.0, GROUND, "idle", -1], ["arbalest", 1560.0, 264.0, "idle", -1], ["deserter", 1830.0, GROUND, "idle", -1], ["sapper", 2120.0, GROUND, "idle", -1], ["wretch", 1222.0, GROUND, "buried", -1], ["wretch", 1772.0, GROUND, "buried", -1],
	]
	_torches(l, [150, 200, 860, 180, 1400, 180, 2200, 200])
	l.decor = {
		"windows": [1000, 1560], "beds": [460, 580, 700, 1070, 1190, 1310, 1620, 1740, 1860, 2140], "curtains": [[640, 90], [1250, 90], [1800, 90]], "buckets": [520, 760, 1130, 1680, 1910], "tally": [[790, 180]], "bones": [[480, 80], [1660, 80]], "orders": [[1430, 190]], "chains": [[1350, 90]],
	}
	return l

static func floor_39() -> Dictionary:
	var l := _floor(39, "The Last Muster", "any", 2860.0)
	l.elites = ["deserter", "arbalest", "halberdier", "drummer", "sapper"]
	l.hint = "They stand in rows, as he ordered. He counts them every night."
	l.tint = Color(0.70, 0.74, 0.92)
	l.volleys = [[500, 420, 640, 0], [1110, 410, 640, 210], [1720, 410, 640, 420]]
	l.kegs = [[900], [1500], [2100]]
	l.spawns = [
		["deserter", 540.0, GROUND, "idle", -1], ["deserter", 628.0, GROUND, "idle", -1], ["halberdier", 700.0, GROUND, "idle", -1], ["drummer", 790.0, 202.0, "idle", -1], ["arbalest", 850.0, GROUND, "idle", -1], ["arbalest", 1000.0, 264.0, "idle", -1],
		["deserter", 1140.0, GROUND, "idle", -1], ["deserter", 1184.0, GROUND, "idle", -1], ["deserter", 1228.0, GROUND, "idle", -1], ["arbalest", 1410.0, 202.0, "idle", -1], ["sapper", 1470.0, GROUND, "idle", -1], ["drummer", 1610.0, 264.0, "idle", -1],
		["deserter", 1750.0, GROUND, "idle", -1], ["deserter", 1400.0, GROUND, "idle", -1], ["halberdier", 1860.0, GROUND, "idle", -1], ["halberdier", 1990.0, GROUND, "idle", -1], ["arbalest", 2030.0, 202.0, "idle", -1], ["sapper", 2090.0, GROUND, "idle", -1], ["arbalest", 2190.0, 272.0, "idle", -1], ["deserter", 2300.0, GROUND, "idle", -1], ["deserter", 2344.0, GROUND, "idle", -1], ["halberdier", 910.0, GROUND, "idle", -1], ["halberdier", 1510.0, GROUND, "idle", -1], ["halberdier", 2250.0, GROUND, "idle", -1], ["drummer", 2380.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 1000, 180, 1610, 180, 2440, 200])
	l.decor = {
		"windows": [680, 1300, 1900], "banners": [[480, 60, 14, 160, 3], [860, 60, 14, 160, 5], [1120, 60, 14, 160, 2], [1480, 60, 14, 160, 6], [1740, 60, 14, 160, 4], [2090, 60, 14, 160, 3], [2290, 60, 14, 160, 5]], "shafts": [[500, 420], [1110, 410], [1720, 410]], "portrait": [2360], "racks": [220], "drums": [[1060, 0], [1690, 1]], "chains": [[1040, 90]],
	}
	return l

static func floor_40() -> Dictionary:
	var l := _floor(40, "The Captain's Hall", "captain", 1180.0)
	l.hint = "The head sees, the body strikes. When he runs, stand in front of the wall."
	l.tint = Color(0.72, 0.76, 0.96)
	_ledges(l, [[210, 248, 110], [860, 248, 110]])
	l.kegs = [[265, 304, 1500], [915, 304, 1500]]
	l.spawns = [["captain", 600.0, GROUND, "sleep", -1]]
	_torches(l, [80, 196, 420, 180, 760, 180, 1100, 196])
	l.decor = {
		"windows": [590], "portrait": [340, 840], "banners": [[500, 56, 14, 150, 3], [680, 56, 14, 150, 5], [170, 60, 14, 130, 2], [1010, 60, 14, 130, 6]], "drums": [[560, 1]], "racks": [140, 1040], "shields": [[250, 150], [930, 150]], "chains": [[380, 90], [800, 90]], "orders": [[720, 200]],
	}
	return l

static func floor_41() -> Dictionary:
	var l := _floor(41, "The Cloakroom", "shardling", 2460.0)
	l.hint = "She steps back when you swing, and answers. Let her begin."
	l.tint = Color(0.84, 0.76, 0.96)
	l.spawns = [
		["shardling", 520.0, GROUND, "idle", -1], ["shardling", 590.0, GROUND, "idle", -1], ["porcelain", 660.0, GROUND, "idle", -1], ["porcelain", 730.0, GROUND, "idle", -1], ["shardling", 690.0, 206.0, "idle", -1],
		["porcelain", 935.0, 272.0, "idle", -1], ["shardling", 1080.0, GROUND, "idle", -1], ["shardling", 1130.0, GROUND, "idle", -1], ["porcelain", 1190.0, GROUND, "idle", -1], ["porcelain", 1250.0, 206.0, "idle", -1], ["shardling", 1320.0, GROUND, "idle", -1],
		["porcelain", 1510.0, 264.0, "idle", -1], ["shardling", 1640.0, GROUND, "idle", -1], ["shardling", 1700.0, GROUND, "idle", -1], ["porcelain", 1810.0, 206.0, "idle", -1], ["porcelain", 1880.0, GROUND, "idle", -1], ["shardling", 1970.0, 280.0, "idle", -1],
	]
	_torches(l, [150, 200, 830, 190, 1350, 190, 2080, 200])
	l.decor = {
		"windows": [570, 1690], "coats": [240, 760, 1160, 2010], "drapes": [[420, 60], [1290, 60], [1850, 60]], "masks": [[980, 160], [1560, 160]], "chandeliers": [[700, 90], [1250, 90], [1980, 90]], "portraits": [[1062, 150], [2160, 160]], "chairs": [470, 1830], "candles": [290, 1390],
	}
	return l

static func floor_42() -> Dictionary:
	var l := _floor(42, "The Long Gallery", "porcelain", 2520.0)
	l.hint = "What walks past a mirror comes out of it. Strike hard and break the glass, but do not run over the splinters."
	l.tint = Color(0.80, 0.78, 1.0)
	l.mirrors = [[450], [800], [1310], [1590], [1910]]
	l.spawns = [
		["porcelain", 560.0, GROUND, "idle", -1], ["shardling", 640.0, GROUND, "idle", -1], ["shardling", 700.0, GROUND, "idle", -1], ["porcelain", 760.0, GROUND, "idle", -1],
		["reflection", 945.0, 272.0, "idle", -1], ["shardling", 1090.0, GROUND, "idle", -1], ["porcelain", 1160.0, GROUND, "idle", -1], ["porcelain", 1200.0, GROUND, "idle", 1], ["porcelain", 1270.0, 206.0, "idle", -1], ["reflection", 1370.0, GROUND, "idle", -1],
		["porcelain", 1490.0, 272.0, "idle", -1], ["shardling", 1660.0, GROUND, "idle", -1], ["shardling", 1720.0, GROUND, "idle", -1], ["reflection", 1790.0, GROUND, "idle", -1], ["porcelain", 1830.0, 206.0, "idle", -1], ["shardling", 1990.0, 280.0, "idle", -1],
	]
	_torches(l, [150, 200, 860, 184, 1400, 184, 2110, 200])
	l.decor = {
		"windows": [1130], "portraits": [[360, 160], [600, 150], [700, 158], [1500, 150], [1700, 156], [2050, 160], [2200, 160]], "drapes": [[1000, 60], [1860, 60]], "chandeliers": [[560, 90], [1180, 90], [1760, 90]], "chairs": [240, 1030, 2020], "masks": [[960, 150]], "candles": [720, 1880],
	}
	return l

static func floor_43() -> Dictionary:
	var l := _floor(43, "The Ballroom", "porcelain", 2500.0)
	l.hint = "The music stopped years ago. They did not."
	l.tint = Color(0.94, 0.78, 0.84)
	l.mirrors = [[840], [1560]]
	l.spawns = [
		["porcelain", 520.0, GROUND, "idle", -1], ["porcelain", 590.0, GROUND, "idle", 1], ["porcelain", 640.0, GROUND, "idle", -1], ["porcelain", 700.0, 200.0, "idle", -1], ["porcelain", 760.0, GROUND, "idle", -1], ["reflection", 900.0, GROUND, "idle", -1],
		["porcelain", 990.0, 246.0, "idle", -1], ["porcelain", 1060.0, GROUND, "idle", -1], ["porcelain", 1110.0, GROUND, "idle", 1], ["porcelain", 1210.0, 280.0, "idle", -1], ["porcelain", 1245.0, 280.0, "idle", -1], ["porcelain", 1280.0, 280.0, "idle", 1], ["shardling", 1400.0, GROUND, "idle", -1],
		["porcelain", 1500.0, GROUND, "idle", -1], ["porcelain", 1550.0, GROUND, "idle", 1], ["shardling", 1590.0, GROUND, "idle", -1], ["porcelain", 1680.0, 200.0, "idle", -1], ["porcelain", 1730.0, GROUND, "idle", -1], ["reflection", 1800.0, GROUND, "idle", -1], ["porcelain", 1880.0, 246.0, "idle", -1],
	]
	_torches(l, [150, 200, 2140, 200])
	l.decor = {
		"windows": [560, 1000, 1400, 1770], "chandeliers": [[430, 110], [780, 130], [1250, 150], [1660, 130], [2050, 110]], "drapes": [[660, 70], [1110, 70], [1880, 70]], "harp": [1250], "chairs": [410, 460, 1960, 2100], "candles": [390, 1130, 1380, 1950], "masks": [[240, 160], [2230, 160]],
	}
	return l

static func floor_44() -> Dictionary:
	var l := _floor(44, "The Silver Stair", "silver", 2520.0)
	l.hint = "Your own blow runs back into your arms. Kick him, strike heavy, or walk around him."
	l.tint = Color(0.78, 0.82, 0.98)
	l.mirrors = [[800], [1430]]
	l.spawns = [
		["porcelain", 540.0, GROUND, "idle", -1], ["silver", 580.0, GROUND, "idle", -1], ["porcelain", 710.0, 204.0, "idle", -1], ["porcelain", 760.0, GROUND, "idle", -1], ["silver", 985.0, 256.0, "idle", -1], ["porcelain", 1020.0, 256.0, "idle", -1],
		["shardling", 1160.0, GROUND, "idle", -1], ["silver", 1230.0, GROUND, "idle", -1], ["silver", 1280.0, GROUND, "idle", -1], ["porcelain", 1380.0, 204.0, "idle", -1], ["reflection", 1360.0, GROUND, "idle", -1], ["shardling", 1410.0, GROUND, "idle", -1],
		["silver", 1600.0, 256.0, "idle", -1], ["silver", 1635.0, 256.0, "idle", -1], ["porcelain", 1700.0, GROUND, "idle", -1], ["porcelain", 1760.0, GROUND, "idle", -1], ["silver", 1840.0, GROUND, "idle", -1], ["porcelain", 1920.0, 204.0, "idle", -1], ["silver", 1930.0, GROUND, "idle", -1], ["silver", 1970.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 860, 184, 1470, 184, 2160, 200])
	l.decor = {
		"windows": [620, 1290], "statues": [[250, 0], [1130, 1], [1690, 0], [2210, 1]], "banners": [[1000, 60, 14, 130, 3], [1615, 60, 14, 130, 5]], "portraits": [[470, 150], [1800, 156]], "chandeliers": [[720, 90], [1940, 90]], "drapes": [[1420, 60]], "candles": [880, 1490, 2110],
	}
	return l

static func floor_45() -> Dictionary:
	var l := _floor(45, "The Glass Garden", "shardling", 2540.0)
	l.hint = "Roses of glass. Walk behind your shield where they lie, or roll over them."
	l.tint = Color(0.74, 0.86, 0.96)
	l.mirrors = [[850], [1890]]
	l.shards = [[470, 90], [700, 100], [1050, 90], [1290, 100], [1590, 90], [1830, 80]]
	l.spawns = [
		["shardling", 500.0, GROUND, "idle", -1], ["shardling", 560.0, GROUND, "idle", -1], ["porcelain", 640.0, GROUND, "idle", -1], ["shardling", 730.0, 206.0, "idle", -1], ["shardling", 780.0, GROUND, "idle", -1],
		["silver", 955.0, 272.0, "idle", -1], ["shardling", 1090.0, GROUND, "idle", -1], ["shardling", 1140.0, GROUND, "idle", -1], ["porcelain", 1230.0, GROUND, "idle", -1], ["shardling", 1300.0, 206.0, "idle", -1], ["shardling", 1360.0, GROUND, "idle", -1],
		["silver", 1495.0, 272.0, "idle", -1], ["shardling", 1640.0, GROUND, "idle", -1], ["shardling", 1690.0, GROUND, "idle", -1], ["reflection", 1760.0, GROUND, "idle", -1], ["porcelain", 1840.0, 206.0, "idle", -1], ["shardling", 1920.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 860, 184, 1400, 184, 2130, 200])
	l.decor = {
		"windows": [600, 1180, 1740], "breach": [1380, 120], "roses": [[470, 90], [700, 100], [1050, 90], [1290, 100], [1590, 90], [1830, 80]], "statues": [[260, 1], [830, 0], [2060, 1]], "vines": [[420, 60], [1000, 70], [1560, 60], [1950, 70]], "chandeliers": [[960, 70]],
	}
	return l

static func floor_46() -> Dictionary:
	var l := _floor(46, "The Candle Corridor", "chamberlain", 2540.0)
	l.hint = "He goes in by one mirror and out by another. Without mirrors he is an old man with a candle."
	l.tint = Color(0.98, 0.80, 0.74)
	l.mirrors = [[440], [790], [1050], [1390], [1620], [1930]]
	l.spawns = [
		["porcelain", 540.0, GROUND, "idle", -1], ["chamberlain", 700.0, 204.0, "idle", -1], ["porcelain", 720.0, GROUND, "idle", -1], ["shardling", 760.0, GROUND, "idle", -1],
		["silver", 950.0, 264.0, "idle", -1], ["chamberlain", 1120.0, GROUND, "idle", -1], ["porcelain", 1200.0, GROUND, "idle", -1], ["porcelain", 1300.0, 204.0, "idle", -1],
		["silver", 1505.0, 272.0, "idle", -1], ["porcelain", 1670.0, GROUND, "idle", -1], ["chamberlain", 1840.0, 204.0, "idle", -1], ["porcelain", 1810.0, GROUND, "idle", -1], ["shardling", 1880.0, GROUND, "idle", -1], ["silver", 1960.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2130, 200])
	l.decor = {
		"windows": [], "candles": [240, 390, 560, 680, 860, 1170, 1290, 1560, 1720, 1870, 2060, 2220], "portraits": [[580, 150], [880, 150], [1180, 154], [1520, 150], [1740, 156], [2050, 160]], "chandeliers": [[700, 90], [1240, 90], [1800, 90]], "drapes": [[350, 60], [990, 60], [1470, 60], [2000, 60]], "chairs": [620, 1340, 2090],
	}
	return l

static func floor_47() -> Dictionary:
	var l := _floor(47, "The Hall of Copies", "chamberlain", 2560.0)
	l.hint = "It does what you did. Do something you can answer."
	l.tint = Color(0.76, 0.76, 1.0)
	l.mirrors = [[450], [610], [780], [890], [1080], [1220], [1420], [1640], [1790], [1960]]
	l.spawns = [
		["reflection", 540.0, GROUND, "idle", -1], ["porcelain", 660.0, GROUND, "idle", -1], ["reflection", 710.0, 206.0, "idle", -1], ["shardling", 760.0, GROUND, "idle", -1], ["shardling", 830.0, GROUND, "idle", -1],
		["silver", 980.0, 272.0, "idle", -1], ["reflection", 1140.0, GROUND, "idle", -1], ["chamberlain", 1310.0, 206.0, "idle", -1], ["porcelain", 1300.0, GROUND, "idle", -1], ["reflection", 1370.0, GROUND, "idle", -1],
		["silver", 1540.0, 272.0, "idle", -1], ["porcelain", 1700.0, GROUND, "idle", -1], ["reflection", 1750.0, GROUND, "idle", -1], ["chamberlain", 1860.0, 206.0, "idle", -1], ["shardling", 1880.0, GROUND, "idle", -1], ["shardling", 1930.0, GROUND, "idle", -1], ["silver", 2120.0, GROUND, "idle", -1], ["porcelain", 2170.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 870, 184, 1430, 184, 2150, 200])
	l.decor = {
		"windows": [], "masks": [[380, 160], [700, 130], [1000, 140], [1340, 150], [1560, 140], [1880, 130], [2080, 160]], "chandeliers": [[620, 90], [1180, 90], [1740, 90]], "drapes": [[840, 60], [1390, 60]], "chairs": [240, 2220], "candles": [500, 1050, 1610],
	}
	return l

static func floor_48() -> Dictionary:
	var l := _floor(48, "The Banquet of Nobody", "silver", 2560.0)
	l.hint = "The table is laid. Every plate shows a guest, and no chair is taken."
	l.tint = Color(0.96, 0.82, 0.80)
	l.mirrors = [[700], [1240], [1780]]
	l.spawns = [
		["porcelain", 530.0, GROUND, "idle", -1], ["silver", 600.0, GROUND, "idle", -1], ["porcelain", 660.0, 206.0, "idle", -1], ["silver", 800.0, 272.0, "idle", -1], ["porcelain", 880.0, 272.0, "idle", -1], ["chamberlain", 930.0, 272.0, "idle", -1],
		["silver", 1070.0, GROUND, "idle", -1], ["shardling", 1130.0, GROUND, "idle", -1], ["porcelain", 1200.0, 206.0, "idle", -1], ["silver", 1360.0, 272.0, "idle", -1], ["porcelain", 1430.0, 272.0, "idle", -1], ["chamberlain", 1470.0, 272.0, "idle", -1],
		["porcelain", 1610.0, GROUND, "idle", -1], ["silver", 1690.0, GROUND, "idle", -1], ["silver", 1880.0, 272.0, "idle", -1], ["chamberlain", 1970.0, 272.0, "idle", -1],
	]
	_torches(l, [150, 200, 1130, 190, 1660, 190, 2180, 200])
	l.decor = {
		"windows": [590, 1200], "tables": [[430, 190], [980, 180], [1530, 180], [2060, 140]], "chandeliers": [[540, 110], [860, 90], [1400, 90], [1920, 90]], "drapes": [[720, 60], [1260, 60], [1790, 60]], "candles": [270, 2240], "portraits": [[860, 150], [1400, 150], [1920, 150]], "chairs": [],
	}
	return l

static func floor_49() -> Dictionary:
	var l := _floor(49, "The Last Dressing Room", "any", 2600.0)
	l.elites = ["shardling", "porcelain", "silver", "chamberlain"]
	l.hint = "Somebody tries on faces behind the next door."
	l.tint = Color(0.86, 0.78, 0.92)
	l.mirrors = [[470], [830], [1080], [1420], [1690], [1990]]
	l.shards = [[1180, 80], [1760, 80]]
	l.spawns = [
		["silver", 560.0, GROUND, "idle", -1], ["porcelain", 640.0, GROUND, "idle", -1], ["chamberlain", 720.0, 202.0, "idle", -1], ["shardling", 740.0, GROUND, "idle", -1], ["shardling", 790.0, GROUND, "idle", -1],
		["silver", 975.0, 264.0, "idle", -1], ["reflection", 1100.0, GROUND, "idle", -1], ["porcelain", 1150.0, GROUND, "idle", -1], ["chamberlain", 1310.0, 202.0, "idle", -1], ["porcelain", 1380.0, GROUND, "idle", -1],
		["silver", 1580.0, 256.0, "idle", -1], ["shardling", 1720.0, GROUND, "idle", -1], ["porcelain", 1780.0, GROUND, "idle", -1], ["chamberlain", 1900.0, 202.0, "idle", -1], ["reflection", 1880.0, GROUND, "idle", -1], ["silver", 1960.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 880, 184, 1650, 184, 2190, 200])
	l.decor = {
		"windows": [1200], "coats": [260, 1040, 1660, 2260], "masks": [[600, 150], [760, 140], [1360, 150], [1820, 146], [2110, 160]], "chandeliers": [[700, 90], [1320, 90], [1930, 90]], "drapes": [[440, 60], [1440, 60]], "chairs": [500, 1220, 2150], "candles": [860, 1630, 2030], "statues": [[1500, 1]],
	}
	return l

static func floor_50() -> Dictionary:
	var l := _floor(50, "The Room without a Face", "faceless", 1240.0)
	l.hint = "It has watched you all the way up. Do not fight like yourself."
	l.tint = Color(0.78, 0.76, 1.0)
	l.mirrors = [[190], [470], [770], [1050]]
	l.alive = false # here only one thing walks through them
	l.spawns = [["faceless", 620.0, GROUND, "sleep", 1]]
	_torches(l, [70, 196, 1170, 196])
	l.decor = {
		"windows": [620], "drapes": [[330, 80], [910, 80]], "chandeliers": [[470, 100], [770, 100]], "candles": [130, 400, 840, 1110], "masks": [[110, 150], [260, 130], [400, 146], [540, 120], [700, 120], [840, 146], [980, 130], [1130, 150]],
	}
	return l

# --- zone 6: The Plague Gardens ----------------------------------------------------

static func floor_51() -> Dictionary:
	var l := _floor(51, "The Dead Orchard", "graft", 2480.0)
	l.hint = "What sleeps in the earth sticks out a little. Strike it before it stands up."
	l.tint = Color(0.92, 0.84, 0.74)
	l.spawns = [
		["graft", 470.0, GROUND, "buried", -1], ["graft", 530.0, GROUND, "buried", -1], ["pruner", 640.0, GROUND, "idle", -1], ["graft", 720.0, GROUND, "buried", -1], ["graft", 770.0, GROUND, "buried", 1], ["graft", 820.0, GROUND, "buried", -1],
		["pruner", 930.0, 272.0, "idle", -1], ["pruner", 990.0, 272.0, "idle", -1], ["graft", 1080.0, GROUND, "buried", -1], ["graft", 1130.0, GROUND, "buried", -1], ["graft", 1190.0, GROUND, "buried", 1], ["pruner", 1300.0, GROUND, "idle", -1], ["pruner", 1350.0, GROUND, "idle", -1], ["graft", 1380.0, GROUND, "buried", -1], ["graft", 1420.0, GROUND, "buried", -1],
		["graft", 1600.0, GROUND, "buried", -1], ["graft", 1650.0, GROUND, "buried", -1], ["pruner", 1740.0, GROUND, "idle", -1], ["pruner", 1790.0, GROUND, "idle", -1], ["graft", 1820.0, GROUND, "buried", -1], ["graft", 1870.0, GROUND, "buried", 1],
	]
	_torches(l, [150, 200, 870, 184, 1430, 190, 2110, 200])
	l.decor = {
		"windows": [620, 1190], "trees": [250, 590, 860, 1030, 1370, 1570, 1900, 2150], "labels": [430, 740, 1160, 1690], "barrows": [380, 1790], "baskets": [560, 1240, 2060], "roots": [[700, 80], [1300, 100], [1840, 70]],
	}
	return l

static func floor_52() -> Dictionary:
	var l := _floor(52, "The Seed Rows", "pruner", 2520.0)
	l.hint = "Yellow dust fills your lungs. A flask washes it out. Walk slowly past the round ones."
	l.tint = Color(0.96, 0.88, 0.68)
	l.pods = [[470], [700], [1090], [1330], [1640], [1850]]
	l.spawns = [
		["graft", 520.0, GROUND, "buried", -1], ["graft", 560.0, GROUND, "buried", -1], ["moth", 620.0, 150.0, "idle", -1], ["pruner", 660.0, GROUND, "idle", -1], ["graft", 780.0, GROUND, "buried", -1],
		["pruner", 940.0, 272.0, "idle", -1], ["moth", 1060.0, 140.0, "idle", -1], ["graft", 1140.0, GROUND, "buried", -1], ["graft", 1180.0, GROUND, "buried", 1], ["pruner", 1270.0, GROUND, "idle", -1], ["moth", 1320.0, 150.0, "idle", -1], ["graft", 1390.0, GROUND, "buried", -1],
		["pruner", 1500.0, 272.0, "idle", -1], ["graft", 1680.0, GROUND, "buried", -1], ["graft", 1720.0, GROUND, "buried", -1], ["moth", 1780.0, 140.0, "idle", -1], ["pruner", 1800.0, GROUND, "idle", -1], ["graft", 1910.0, GROUND, "buried", 1],
	]
	_torches(l, [150, 200, 850, 184, 1410, 184, 2130, 200])
	l.decor = {
		"windows": [580, 1160, 1720], "labels": [240, 440, 510, 600, 730, 1050, 1120, 1210, 1300, 1590, 1660, 1750, 1880], "beds": [[440, 150], [620, 130], [1060, 150], [1240, 140], [1600, 150], [1780, 130]], "cans": [830, 2080], "baskets": [280, 1400], "trees": [2180],
	}
	return l

static func floor_53() -> Dictionary:
	var l := _floor(53, "The Mushroom Cellar", "sower", 2500.0)
	l.hint = "The fat one is full of dust. Kill him last, or far away from you. Dust burns."
	l.tint = Color(0.80, 0.74, 0.92)
	l.pods = [[440], [620], [750], [1080], [1210], [1380], [1610], [1740], [1900]]
	l.spawns = [
		["graft", 500.0, GROUND, "buried", -1], ["graft", 550.0, GROUND, "buried", -1], ["sower", 690.0, GROUND, "idle", -1], ["graft", 800.0, GROUND, "buried", -1], ["graft", 830.0, GROUND, "buried", -1],
		["pruner", 950.0, 264.0, "idle", -1], ["moth", 1040.0, 140.0, "idle", -1], ["graft", 1140.0, GROUND, "buried", -1], ["graft", 1170.0, GROUND, "buried", 1], ["sower", 1300.0, GROUND, "idle", -1], ["pruner", 1390.0, GROUND, "idle", -1], ["moth", 1360.0, 150.0, "idle", -1],
		["pruner", 1510.0, 272.0, "idle", -1], ["graft", 1660.0, GROUND, "buried", -1], ["graft", 1700.0, GROUND, "buried", -1], ["sower", 1830.0, GROUND, "idle", -1], ["moth", 1880.0, 150.0, "idle", -1], ["graft", 1930.0, GROUND, "buried", -1], ["pruner", 2010.0, GROUND, "idle", -1], ["sower", 2130.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 860, 180, 1420, 184, 2120, 200])
	l.decor = {
		"windows": [], "fungi": [[230, 1], [400, 0], [590, 2], [780, 1], [1020, 0], [1200, 2], [1410, 1], [1580, 0], [1800, 2], [2060, 1], [2200, 0]], "roots": [[350, 120], [560, 90], [960, 110], [1240, 130], [1530, 90], [1860, 120]], "baskets": [470, 1330], "logs": [660, 1120, 1690],
	}
	return l

static func floor_54() -> Dictionary:
	var l := _floor(54, "The Scarecrow Field", "strawman", 2760.0)
	l.hint = "Some of them are only straw. Look for the one that breathes."
	l.tint = Color(1.0, 0.86, 0.62)
	l.pods = [[820], [1450], [2060]]
	l.spawns = [
		["strawman", 520.0, GROUND, "hang", -1], ["graft", 600.0, GROUND, "buried", -1], ["graft", 650.0, GROUND, "buried", -1], ["pruner", 760.0, GROUND, "idle", -1], ["strawman", 900.0, GROUND, "hang", -1],
		["moth", 1060.0, 140.0, "idle", -1], ["pruner", 1050.0, 280.0, "idle", -1], ["strawman", 1190.0, GROUND, "hang", -1], ["graft", 1280.0, GROUND, "buried", -1], ["graft", 1320.0, GROUND, "buried", 1], ["sower", 1400.0, GROUND, "idle", -1], ["strawman", 1550.0, GROUND, "hang", -1],
		["graft", 1810.0, GROUND, "buried", -1], ["graft", 1850.0, GROUND, "buried", -1], ["moth", 1900.0, 140.0, "idle", -1], ["strawman", 1960.0, GROUND, "hang", -1], ["pruner", 2020.0, GROUND, "idle", -1], ["strawman", 2150.0, GROUND, "hang", -1],
	]
	_torches(l, [150, 200, 970, 190, 1610, 190, 2390, 200])
	l.decor = {
		"windows": [], "breach": [1300, 240], "poles": [430, 710, 850, 1130, 1360, 1500, 1780, 1910, 2100, 2330], "straw": [[460, 160], [700, 180], [1160, 200], [1400, 160], [1780, 200], [2040, 130]], "barrows": [270, 1730], "labels": [580, 1250, 1990], "trees": [2430],
	}
	return l

static func floor_55() -> Dictionary:
	var l := _floor(55, "The Glasshouse", "sower", 2480.0)
	l.hint = "Fire and dust in one room. Let them stand in it, not you."
	l.tint = Color(1.0, 0.82, 0.66)
	l.pods = [[460], [600], [1080], [1330], [1610], [1840]]
	l.ovens = [[740.0, 50.0, 280, 0], [1180.0, 50.0, 280, 140], [1720.0, 50.0, 280, 0]]
	l.spawns = [
		["pruner", 530.0, GROUND, "idle", -1], ["sower", 670.0, GROUND, "idle", -1], ["moth", 700.0, 140.0, "idle", -1], ["graft", 830.0, GROUND, "buried", -1], ["graft", 860.0, GROUND, "buried", -1],
		["strawman", 960.0, 272.0, "hang", -1], ["moth", 1100.0, 140.0, "idle", -1], ["sower", 1280.0, GROUND, "idle", -1], ["graft", 1360.0, GROUND, "buried", -1], ["graft", 1400.0, GROUND, "buried", -1],
		["pruner", 1510.0, 272.0, "idle", -1], ["graft", 1650.0, GROUND, "buried", -1], ["graft", 1680.0, GROUND, "buried", -1], ["sower", 1810.0, GROUND, "idle", -1], ["moth", 1850.0, 140.0, "idle", -1], ["strawman", 1900.0, GROUND, "hang", -1],
	]
	_torches(l, [150, 200, 2120, 200])
	l.decor = {
		"glass": [[440, 380], [1050, 360], [1590, 330]], "windows": [], "pots": [250, 400, 560, 800, 1050, 1230, 1430, 1580, 1780, 2060], "beds": [[480, 200], [1090, 80], [1240, 150], [1600, 90]], "pipes": [[430, 400], [1040, 390], [1580, 350]], "cans": [880, 1960],
	}
	return l

static func floor_56() -> Dictionary:
	var l := _floor(56, "The Rose Walk", "briar", 2560.0)
	l.hint = "The knight pulls you with his lash. Stay close to him. A hedge falls after three blows."
	l.tint = Color(0.98, 0.76, 0.78)
	l.hedges = [[450, 36], [800, 40], [1130, 36], [1400, 40], [1700, 40]]
	l.pods = [[700], [1290], [1840]]
	l.spawns = [
		["pruner", 560.0, GROUND, "idle", -1], ["graft", 640.0, GROUND, "buried", -1], ["graft", 670.0, GROUND, "buried", -1], ["briar", 760.0, GROUND, "idle", -1], ["moth", 820.0, 140.0, "idle", -1],
		["strawman", 975.0, 272.0, "hang", -1], ["pruner", 1190.0, GROUND, "idle", -1], ["moth", 1220.0, 140.0, "idle", -1], ["sower", 1340.0, GROUND, "idle", -1], ["briar", 1440.0, GROUND, "idle", -1],
		["graft", 1640.0, GROUND, "buried", -1], ["graft", 1670.0, GROUND, "buried", -1], ["briar", 1780.0, GROUND, "idle", -1], ["moth", 1830.0, 140.0, "idle", -1],
	]
	_torches(l, [150, 200, 890, 184, 1460, 184, 2180, 200])
	l.decor = {
		"windows": [590, 1220, 1760], "trellis": [[360, 140], [700, 160], [1060, 150], [1300, 140], [1620, 150], [1860, 140]], "statues": [[260, 0], [870, 1], [1580, 0], [2130, 1]], "petals": [[480, 120], [1160, 130], [1740, 120]], "cans": [630], "benches": [1260, 2060],
	}
	return l

static func floor_57() -> Dictionary:
	var l := _floor(57, "The Burial Beds", "strawman", 2560.0)
	l.hint = "He planted them in rows, with their names. They are nearly ripe."
	l.tint = Color(0.82, 0.82, 0.84)
	l.pods = [[860], [1410], [1940]]
	l.spawns = [
		["graft", 450.0, GROUND, "buried", -1], ["graft", 500.0, GROUND, "buried", -1], ["graft", 550.0, GROUND, "buried", -1], ["strawman", 640.0, GROUND, "hang", -1], ["graft", 700.0, GROUND, "buried", 1], ["graft", 740.0, GROUND, "buried", 1], ["briar", 800.0, GROUND, "idle", -1],
		["pruner", 965.0, 264.0, "idle", -1], ["graft", 1080.0, GROUND, "buried", -1], ["graft", 1130.0, GROUND, "buried", -1], ["sower", 1200.0, GROUND, "idle", -1], ["graft", 1280.0, GROUND, "buried", 1], ["graft", 1320.0, GROUND, "buried", 1], ["strawman", 1370.0, GROUND, "hang", -1], ["briar", 1430.0, GROUND, "idle", -1],
		["pruner", 1510.0, 264.0, "idle", -1], ["briar", 1560.0, 264.0, "idle", -1], ["graft", 1650.0, GROUND, "buried", -1], ["graft", 1690.0, GROUND, "buried", -1], ["moth", 1760.0, 140.0, "idle", -1], ["briar", 1800.0, GROUND, "idle", -1], ["pruner", 1850.0, GROUND, "idle", -1], ["graft", 1890.0, GROUND, "buried", 1], ["graft", 1930.0, GROUND, "buried", 1],
	]
	_torches(l, [150, 200, 860, 176, 1440, 176, 2180, 200])
	l.decor = {
		"windows": [600, 1190, 1740], "mounds": [430, 500, 570, 710, 780, 1070, 1140, 1280, 1350, 1640, 1710, 1880], "labels": [465, 535, 745, 1105, 1315, 1675], "trees": [250, 2220], "barrows": [670, 1230], "baskets": [1790],
	}
	return l

static func floor_58() -> Dictionary:
	var l := _floor(58, "The Rain Cistern", "briar", 2560.0)
	l.hint = "All the rain of the roof comes here. He fills his can with it."
	l.tint = Color(0.70, 0.86, 0.92)
	_water(l, [[470, 340, 14], [1090, 330, 22], [1660, 290, 14]])
	l.hedges = [[860, 40], [1440, 40]]
	l.spawns = [
		["pruner", 530.0, GROUND, "idle", -1], ["moth", 600.0, 140.0, "idle", -1], ["briar", 680.0, GROUND, "idle", -1], ["sower", 780.0, GROUND, "idle", -1], ["moth", 800.0, 150.0, "idle", -1],
		["strawman", 970.0, 264.0, "hang", -1], ["pruner", 1130.0, GROUND, "idle", -1], ["briar", 1210.0, GROUND, "idle", -1], ["briar", 1270.0, GROUND, "idle", -1], ["moth", 1300.0, 140.0, "idle", -1], ["sower", 1360.0, GROUND, "idle", -1],
		["strawman", 1540.0, 264.0, "hang", -1], ["briar", 1720.0, GROUND, "idle", -1], ["pruner", 1760.0, GROUND, "idle", -1], ["moth", 1800.0, 140.0, "idle", -1], ["pruner", 1850.0, GROUND, "idle", -1], ["strawman", 1910.0, GROUND, "hang", -1],
	]
	_torches(l, [150, 200, 880, 176, 1450, 176, 2190, 200])
	l.decor = {
		"windows": [620, 1220], "pipes": [[440, 400], [1060, 390], [1630, 350]], "spouts": [560, 760, 1180, 1370, 1760, 1900], "cans": [260, 1010, 2120], "roots": [[400, 90], [980, 120], [1560, 100], [1990, 110]], "fungi": [[840, 0], [1460, 0], [2240, 1]],
	}
	return l

static func floor_59() -> Dictionary:
	var l := _floor(59, "The Gardener's Way", "any", 2640.0)
	l.elites = ["graft", "pruner", "sower", "strawman", "briar"]
	l.hint = "Somebody hums behind the door, and digs."
	l.tint = Color(0.90, 0.78, 0.82)
	l.pods = [[620], [1180], [1430], [1960]]
	l.hedges = [[850, 38], [1400, 38]]
	l.ovens = [[1290.0, 50.0, 300, 0]]
	l.spawns = [
		["pruner", 560.0, GROUND, "idle", -1], ["graft", 660.0, GROUND, "buried", -1], ["graft", 700.0, GROUND, "buried", -1], ["sower", 760.0, GROUND, "idle", -1], ["briar", 810.0, GROUND, "idle", -1],
		["strawman", 995.0, 264.0, "hang", -1], ["briar", 1130.0, GROUND, "idle", -1], ["graft", 1230.0, GROUND, "buried", -1], ["graft", 1260.0, GROUND, "buried", -1], ["sower", 1370.0, GROUND, "idle", -1], ["moth", 1330.0, 140.0, "idle", -1],
		["strawman", 1620.0, 256.0, "hang", -1], ["briar", 1760.0, GROUND, "idle", -1], ["pruner", 1830.0, GROUND, "idle", -1], ["graft", 1890.0, GROUND, "buried", -1], ["graft", 1920.0, GROUND, "buried", -1],
	]
	_torches(l, [150, 200, 900, 176, 1690, 184, 2240, 200])
	l.decor = {
		"windows": [600, 1220, 1800], "trees": [250, 870, 1670, 2300], "mounds": [470, 1060, 1720, 2040], "trellis": [[680, 140], [1320, 150], [1860, 130]], "poles": [500, 1100, 2160], "fungi": [[740, 1], [1450, 0], [1980, 2]], "cans": [430, 1560], "labels": [640, 1160, 1840],
	}
	return l

static func floor_60() -> Dictionary:
	var l := _floor(60, "The First Bed", "gardener", 1300.0)
	l.hint = "He was told to keep everything alive."
	l.tint = Color(0.94, 0.80, 0.80)
	l.spawns = [["gardener", 720.0, GROUND, "sleep", -1]]
	_torches(l, [70, 196, 1230, 196])
	l.decor = {
		"glass": [[330, 640]], "windows": [], "trees": [150, 1160], "mounds": [240, 420, 540, 900, 1040], "labels": [270, 450, 930], "trellis": [[180, 130], [990, 130]], "cans": [620], "barrows": [1090], "roots": [[300, 90], [980, 100]],
	}
	return l

static func floor_61() -> Dictionary:
	var l := _floor(61, "The Coal Stair", "clinker", 2500.0)
	l.hint = "Black iron is hard, glowing iron is soft. Wait until he has struck the ground."
	l.tint = Color(0.90, 0.80, 0.74)
	l.forge = true
	_water(l, [[1190, 80, 8]])
	l.spawns = [
		["clinker", 480.0, GROUND, "idle", -1], ["clinker", 520.0, GROUND, "idle", -1], ["striker", 620.0, GROUND, "idle", -1], ["clinker", 730.0, GROUND, "idle", -1], ["clinker", 770.0, GROUND, "idle", 1],
		["striker", 930.0, 272.0, "idle", -1], ["clinker", 1080.0, GROUND, "idle", -1], ["clinker", 1120.0, GROUND, "idle", -1], ["clinker", 1160.0, GROUND, "idle", 1], ["striker", 1290.0, GROUND, "idle", -1], ["striker", 1340.0, GROUND, "idle", -1], ["clinker", 1400.0, GROUND, "idle", -1], ["clinker", 1430.0, GROUND, "idle", -1],
		["clinker", 1610.0, GROUND, "idle", -1], ["clinker", 1650.0, GROUND, "idle", -1], ["clinker", 1690.0, GROUND, "idle", -1], ["striker", 1760.0, GROUND, "idle", -1], ["clinker", 1840.0, GROUND, "idle", -1], ["clinker", 1870.0, GROUND, "idle", -1], ["striker", 1900.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 850, 184, 1440, 190, 2130, 200])
	l.decor = {
		"windows": [600, 1200], "hearths": [[250, 60], [1010, 70], [2060, 60]], "coal": [280, 800, 1380, 2000, 2150], "racks": [560, 1240, 1730], "wallchains": [[700, 1], [1330, 0], [1880, 1]], "pipes": [[430, 260], [1560, 260]], "anvils": [1180],
	}
	return l

static func floor_62() -> Dictionary:
	var l := _floor(62, "The Long Bellows", "striker", 2540.0)
	l.hint = "What burns above you comes down. Strike it when it does."
	l.tint = Color(0.94, 0.80, 0.70)
	l.forge = true
	l.spawns = [
		["clinker", 480.0, GROUND, "idle", -1], ["clinker", 515.0, GROUND, "idle", -1], ["ashwing", 600.0, 145.0, "idle", -1], ["striker", 660.0, GROUND, "idle", -1], ["striker", 710.0, GROUND, "idle", -1], ["clinker", 800.0, GROUND, "idle", -1], ["clinker", 840.0, GROUND, "idle", -1],
		["striker", 950.0, 272.0, "idle", -1], ["ashwing", 1070.0, 145.0, "idle", -1], ["clinker", 1110.0, GROUND, "idle", -1], ["clinker", 1150.0, GROUND, "idle", -1], ["striker", 1290.0, GROUND, "idle", -1], ["ashwing", 1330.0, 145.0, "idle", -1], ["striker", 1390.0, GROUND, "idle", -1],
		["striker", 1500.0, 272.0, "idle", -1], ["clinker", 1650.0, GROUND, "idle", -1], ["clinker", 1690.0, GROUND, "idle", -1], ["clinker", 1730.0, GROUND, "idle", -1], ["ashwing", 1780.0, 145.0, "idle", -1], ["striker", 1830.0, GROUND, "idle", -1], ["clinker", 1930.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 850, 184, 1420, 184, 2150, 200])
	l.decor = {
		"windows": [580, 1720], "bellowsbig": [440, 1170, 1660], "coal": [270, 780, 1400, 2090], "pipes": [[430, 330], [1050, 360], [1600, 330]], "hearths": [[700, 60], [1340, 60], [1900, 60]], "racks": [1040], "wallchains": [[640, 0], [1260, 1]],
	}
	return l

static func floor_63() -> Dictionary:
	var l := _floor(63, "The Hammer Row", "striker", 2560.0)
	l.hint = "The great hammers keep time. Go when they lie still. So does everybody else, if you lead them."
	l.tint = Color(0.86, 0.80, 0.80)
	l.forge = true
	l.hammers = [[640.0, 66.0, 230, 0], [780.0, 66.0, 230, 115], [1280.0, 66.0, 230, 0], [1330.0, 66.0, 230, 115], [1720.0, 66.0, 200, 0], [1880.0, 66.0, 200, 100]]
	l.spawns = [
		["striker", 500.0, GROUND, "idle", -1], ["clinker", 540.0, GROUND, "idle", -1], ["clinker", 570.0, GROUND, "idle", -1], ["thrall", 720.0, GROUND, "idle", -1], ["clinker", 850.0, GROUND, "idle", -1], ["clinker", 870.0, GROUND, "idle", -1],
		["thrall", 960.0, 272.0, "idle", -1], ["clinker", 1090.0, GROUND, "idle", -1], ["clinker", 1130.0, GROUND, "idle", -1], ["striker", 1220.0, GROUND, "idle", -1], ["thrall", 1380.0, GROUND, "idle", -1], ["clinker", 1430.0, GROUND, "idle", -1], ["clinker", 1450.0, GROUND, "idle", -1],
		["striker", 1540.0, 280.0, "idle", -1], ["clinker", 1650.0, GROUND, "idle", -1], ["clinker", 1680.0, GROUND, "idle", -1], ["thrall", 1790.0, GROUND, "idle", -1], ["striker", 1840.0, GROUND, "idle", -1], ["clinker", 1920.0, GROUND, "idle", -1], ["clinker", 1940.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 860, 184, 1450, 190, 2140, 200])
	l.decor = {
		"windows": [520, 1120], "racks": [430, 1060, 1600, 2060], "armors": [560, 1190, 1760], "coal": [260, 820, 2100], "wallchains": [[480, 1], [1090, 1], [1660, 0]], "gears": [[640, 0], [1290, 1], [1700, 0]], "anvils": [2170],
	}
	return l

static func floor_64() -> Dictionary:
	var l := _floor(64, "The Casting Floor", "thrall", 2560.0)
	l.hint = "Three drops, and then the rest. Look up."
	l.tint = Color(1.0, 0.82, 0.68)
	l.forge = true
	l.pours = [[666.0, 48.0, 320, 0], [1136.0, 48.0, 320, 100], [1266.0, 48.0, 320, 220], [1736.0, 48.0, 300, 0], [1826.0, 48.0, 300, 150]]
	l.spawns = [
		["striker", 530.0, GROUND, "idle", -1], ["clinker", 600.0, GROUND, "idle", -1], ["clinker", 630.0, GROUND, "idle", -1], ["bellows", 760.0, GROUND, "idle", -1], ["clinker", 840.0, GROUND, "idle", -1], ["clinker", 865.0, GROUND, "idle", -1],
		["striker", 950.0, 272.0, "idle", -1], ["thrall", 1100.0, GROUND, "idle", -1], ["clinker", 1190.0, GROUND, "idle", -1], ["clinker", 1220.0, GROUND, "idle", -1], ["bellows", 1330.0, GROUND, "idle", -1],
		["striker", 1520.0, 272.0, "idle", -1], ["clinker", 1650.0, GROUND, "idle", -1], ["clinker", 1680.0, GROUND, "idle", -1], ["bellows", 1790.0, GROUND, "idle", -1], ["ashwing", 1800.0, 145.0, "idle", -1], ["thrall", 1880.0, GROUND, "idle", -1], ["clinker", 1930.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2140, 200])
	l.decor = {
		"windows": [], "ladles": [690, 1160, 1290, 1760, 1850], "molds": [[560, 120], [1130, 130], [1690, 140]], "coal": [260, 1060, 2090], "pipes": [[430, 400], [1040, 390], [1590, 360]], "hearths": [[440, 60], [1400, 50]], "racks": [2010],
	}
	return l

static func floor_65() -> Dictionary:
	var l := _floor(65, "The Belt", "thrall", 2600.0)
	l.hint = "The floor walks. Let it bring them to you."
	l.tint = Color(0.88, 0.80, 0.74)
	l.forge = true
	l.belts = [[460.0, 380.0, -46.0], [1080.0, 380.0, 50.0], [1650.0, 330.0, -54.0]]
	l.hammers = [[1250.0, 66.0, 240, 0]]
	l.spawns = [
		["clinker", 500.0, GROUND, "idle", -1], ["clinker", 540.0, GROUND, "idle", -1], ["striker", 620.0, GROUND, "idle", -1], ["clinker", 700.0, GROUND, "idle", -1], ["clinker", 740.0, GROUND, "idle", -1], ["thrall", 780.0, GROUND, "idle", -1], ["striker", 850.0, GROUND, "idle", -1], ["bellows", 910.0, GROUND, "idle", -1],
		["thrall", 990.0, 272.0, "idle", -1], ["clinker", 1130.0, GROUND, "idle", -1], ["clinker", 1170.0, GROUND, "idle", -1], ["bellows", 1210.0, GROUND, "idle", -1], ["ashwing", 1240.0, 145.0, "idle", -1], ["striker", 1300.0, GROUND, "idle", -1], ["clinker", 1360.0, GROUND, "idle", -1], ["striker", 1400.0, GROUND, "idle", -1], ["thrall", 1450.0, GROUND, "idle", -1], ["striker", 1490.0, GROUND, "idle", -1],
		["bellows", 1560.0, 272.0, "idle", -1], ["clinker", 1690.0, GROUND, "idle", -1], ["clinker", 1730.0, GROUND, "idle", -1], ["bellows", 1770.0, GROUND, "idle", -1], ["striker", 1850.0, GROUND, "idle", -1], ["ashwing", 1880.0, 145.0, "idle", -1], ["clinker", 1900.0, GROUND, "idle", -1], ["clinker", 1940.0, GROUND, "idle", -1], ["striker", 1970.0, GROUND, "idle", -1], ["thrall", 2010.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 890, 184, 1470, 184, 2190, 200])
	l.decor = {
		"windows": [560, 1760], "gears": [[440, 0], [880, 1], [1080, 0], [1480, 1], [1650, 0]], "coal": [270, 1070, 2130, 2170], "carts": [420, 2080], "wallchains": [[660, 1], [1250, 1], [1820, 1]], "handprint": [[1210, 206]], "racks": [940], "pipes": [[430, 260], [1660, 300]],
	}
	return l

static func floor_66() -> Dictionary:
	var l := _floor(66, "The Armory", "bellows", 2560.0)
	l.hint = "They made it a hundred times, and it was never right. One in five is not empty."
	l.tint = Color(0.80, 0.82, 0.92)
	l.forge = true
	l.spawns = [
		["striker", 500.0, GROUND, "idle", -1], ["hollow", 640.0, GROUND, "stand", -1], ["clinker", 720.0, GROUND, "idle", -1], ["clinker", 750.0, GROUND, "idle", -1], ["thrall", 830.0, GROUND, "idle", -1],
		["hollow", 985.0, 272.0, "stand", -1], ["clinker", 1090.0, GROUND, "idle", -1], ["clinker", 1120.0, GROUND, "idle", -1], ["bellows", 1200.0, GROUND, "idle", -1], ["striker", 1290.0, GROUND, "idle", -1], ["hollow", 1370.0, GROUND, "stand", -1], ["clinker", 1420.0, GROUND, "idle", -1],
		["striker", 1520.0, 272.0, "idle", -1], ["clinker", 1650.0, GROUND, "idle", -1], ["clinker", 1690.0, GROUND, "idle", -1], ["hollow", 1760.0, GROUND, "stand", -1], ["bellows", 1840.0, GROUND, "idle", -1], ["clinker", 1900.0, GROUND, "idle", -1], ["clinker", 1930.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 860, 184, 1430, 184, 2160, 200])
	l.decor = {
		"windows": [430, 1180, 1880], "armors": [400, 455, 560, 690, 780, 930, 1060, 1150, 1250, 1320, 1420, 1560, 1620, 1700, 1810, 1880, 2030, 2090], "racks": [600, 1100, 1660], "banners": [[520, 0], [1130, 0], [1720, 0]], "anvils": [2150],
	}
	return l

static func floor_67() -> Dictionary:
	var l := _floor(67, "The Rising Iron", "bellows", 2560.0)
	l.hint = "In the great shaft the iron follows you. Do not look down."
	l.tint = Color(1.0, 0.78, 0.64)
	l.forge = true
	l.pours = [[626.0, 48.0, 320, 0], [1156.0, 48.0, 300, 80], [1730.0, 48.0, 300, 190]]
	l.spawns = [
		["thrall", 500.0, GROUND, "idle", -1], ["clinker", 580.0, GROUND, "idle", -1], ["clinker", 610.0, GROUND, "idle", -1], ["bellows", 700.0, GROUND, "idle", -1], ["striker", 800.0, GROUND, "idle", -1], ["clinker", 850.0, GROUND, "idle", -1],
		["hollow", 960.0, 272.0, "stand", -1], ["clinker", 1080.0, GROUND, "idle", -1], ["clinker", 1110.0, GROUND, "idle", -1], ["clinker", 1140.0, GROUND, "idle", -1], ["thrall", 1240.0, GROUND, "idle", -1], ["striker", 1300.0, GROUND, "idle", -1], ["bellows", 1390.0, GROUND, "idle", -1],
		["striker", 1520.0, 272.0, "idle", -1], ["ashwing", 1640.0, 145.0, "idle", -1], ["clinker", 1670.0, GROUND, "idle", -1], ["clinker", 1700.0, GROUND, "idle", -1], ["hollow", 1790.0, GROUND, "stand", -1], ["thrall", 1850.0, GROUND, "idle", -1], ["clinker", 1910.0, GROUND, "idle", -1], ["clinker", 1930.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2140, 200])
	l.decor = {
		"windows": [], "armors": [430, 900, 1050, 1420, 1720, 2060], "ladles": [650, 1180, 1580], "molds": [[540, 120], [1060, 120], [1670, 100]], "pipes": [[430, 360], [1050, 380], [1590, 360]], "hearths": [[750, 60], [1330, 60]], "coal": [270, 2110],
	}
	return l

static func floor_68() -> Dictionary:
	var l := _floor(68, "The Quenching Hall", "hollow", 2640.0)
	l.hint = "Hot iron and cold water. Bring them together."
	l.tint = Color(0.78, 0.86, 0.94)
	l.forge = true
	_water(l, [[570, 100, 8], [1230, 90, 8], [1780, 60, 8]])
	l.pours = [[700.0, 48.0, 330, 0], [1360.0, 48.0, 330, 160]]
	l.spawns = [
		["striker", 480.0, GROUND, "idle", -1], ["clinker", 520.0, GROUND, "idle", -1], ["clinker", 690.0, GROUND, "idle", -1], ["clinker", 720.0, GROUND, "idle", -1], ["hollow", 780.0, GROUND, "stand", -1], ["thrall", 850.0, GROUND, "idle", -1], ["striker", 890.0, GROUND, "idle", -1],
		["hollow", 995.0, 264.0, "stand", -1], ["striker", 1130.0, GROUND, "idle", -1], ["striker", 1180.0, GROUND, "idle", -1], ["clinker", 1220.0, GROUND, "idle", -1], ["bellows", 1340.0, GROUND, "idle", -1], ["ashwing", 1400.0, 145.0, "idle", -1], ["clinker", 1410.0, GROUND, "idle", -1], ["clinker", 1440.0, GROUND, "idle", -1],
		["thrall", 1575.0, 264.0, "idle", -1], ["hollow", 1690.0, GROUND, "stand", -1], ["clinker", 1740.0, GROUND, "idle", -1], ["clinker", 1770.0, GROUND, "idle", -1], ["striker", 1850.0, GROUND, "idle", -1], ["striker", 1900.0, GROUND, "idle", -1], ["bellows", 1940.0, GROUND, "idle", -1], ["hollow", 1980.0, GROUND, "stand", -1],
	]
	_torches(l, [150, 200, 900, 176, 1480, 176, 2230, 200])
	l.decor = {
		"windows": [620, 1760], "troughs": [[580, 90], [1240, 80], [1790, 40]], "armors": [430, 1080, 1470, 2160], "racks": [740, 1390, 1930], "wallchains": [[520, 1], [1180, 1], [1660, 1], [2010, 1]], "bighammer": [1300], "coal": [260, 2200], "anvils": [870],
	}
	return l

static func floor_69() -> Dictionary:
	var l := _floor(69, "The Smith's Way", "any", 2680.0)
	l.hint = "The beat has stopped. He is listening."
	l.tint = Color(0.92, 0.76, 0.70)
	l.forge = true
	l.elites = ["clinker", "striker", "thrall", "bellows", "hollow"]
	_water(l, [[1180, 60, 8]])
	l.hammers = [[690.0, 66.0, 230, 0], [1290.0, 66.0, 230, 60]]
	l.pours = [[1346.0, 48.0, 320, 0], [1890.0, 48.0, 300, 90]]
	l.belts = [[1700.0, 170.0, -46.0]]
	l.spawns = [
		["striker", 570.0, GROUND, "idle", -1], ["clinker", 630.0, GROUND, "idle", -1], ["clinker", 660.0, GROUND, "idle", -1], ["thrall", 740.0, GROUND, "idle", -1], ["hollow", 830.0, GROUND, "stand", -1],
		["bellows", 1005.0, 264.0, "idle", -1], ["hollow", 1140.0, GROUND, "stand", -1], ["clinker", 1230.0, GROUND, "idle", -1], ["clinker", 1260.0, GROUND, "idle", -1], ["striker", 1330.0, GROUND, "idle", -1], ["ashwing", 1330.0, 145.0, "idle", -1], ["thrall", 1420.0, GROUND, "idle", -1],
		["hollow", 1630.0, 256.0, "stand", -1], ["bellows", 1760.0, GROUND, "idle", -1], ["clinker", 1840.0, GROUND, "idle", -1], ["clinker", 1870.0, GROUND, "idle", -1], ["striker", 1930.0, GROUND, "idle", -1], ["thrall", 1990.0, GROUND, "idle", -1], ["clinker", 2040.0, GROUND, "idle", -1], ["clinker", 2060.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 910, 176, 1700, 184, 2260, 200])
	l.decor = {
		"windows": [600, 1240], "armors": [500, 1100, 1480, 1730, 2080, 2220], "hugechain": [[200, 2300]], "gears": [[640, 0], [1290, 1], [1880, 0]], "ladles": [1370], "racks": [770, 1660], "coal": [260, 2290], "anvils": [2180],
	}
	return l

static func floor_70() -> Dictionary:
	var l := _floor(70, "The Last Anvil", "chained", 1400.0)
	l.hint = "Nobody told him that it is finished."
	l.tint = Color(0.94, 0.78, 0.70)
	l.forge = true
	l.traps = [[330.0, 236.0], [930.0, 1024.0]]
	_water(l, [[70, 110, 10], [1060, 110, 10]])
	l.spawns = [["chained", 760.0, GROUND, "sleep", -1]]
	_torches(l, [40, 190, 1322, 190])
	l.decor = {
		"windows": [], "hearths": [[620, 110]], "troughs": [[70, 110], [1060, 110]], "masterpiece": [760], "racks": [440, 900], "pipes": [[200, 300], [830, 280]], "coal": [560, 720], "gears": [[420, 1], [880, 0]],
	}
	return l

static func floor_71() -> Dictionary:
	var l := _floor(71, "The Reading Room", "inkling", 2540.0)
	l.hint = "Strike a lamp, and it burns for a while. Ink is afraid of it."
	l.tint = Color(0.86, 0.84, 0.90)
	l.library = true
	l.lanterns = [[300.0, GROUND, 1], [700.0, GROUND], [1225.0, GROUND, 1], [1700.0, GROUND], [2060.0, GROUND]]
	l.inks = [[760.0, 90.0, GROUND], [1104.0, 50.0, GROUND], [1960.0, 80.0, GROUND]]
	l.spawns = [
		["scribe", 460.0, GROUND, "idle", -1], ["inkling", 540.0, GROUND, "idle", -1], ["inkling", 600.0, GROUND, "idle", -1], ["scribe", 700.0, GROUND, "idle", -1], ["inkling", 770.0, GROUND, "idle", -1], ["inkling", 800.0, GROUND, "idle", -1], ["inkling", 830.0, GROUND, "idle", -1],
		["scribe", 1000.0, GROUND, "idle", -1], ["inkling", 1115.0, GROUND, "idle", -1], ["inkling", 1145.0, GROUND, "idle", -1], ["scribe", 1330.0, GROUND, "idle", -1], ["scribe", 1390.0, GROUND, "idle", -1], ["inkling", 1470.0, GROUND, "idle", -1], ["inkling", 1500.0, GROUND, "idle", -1],
		["inkling", 1540.0, GROUND, "idle", -1], ["scribe", 1620.0, GROUND, "idle", -1], ["inkling", 1720.0, GROUND, "idle", -1], ["scribe", 1790.0, GROUND, "idle", -1], ["inkling", 1880.0, GROUND, "idle", -1], ["inkling", 1910.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2150, 200])
	l.decor = {
		"windows": [650], "shelves": [[420, 160], [1120, 110], [1480, 200], [1960, 120]], "desks": [250, 1290], "globes": [820], "quills": [560, 1760], "piles": [610, 1200, 2110], "portraits": [980],
	}
	return l

static func floor_72() -> Dictionary:
	var l := _floor(72, "The Loose Leaves", "folio", 2560.0)
	l.hint = "Somebody has torn them out. They have learned to fly, and to bite."
	l.tint = Color(0.90, 0.86, 0.84)
	l.library = true
	l.lanterns = [[310.0, GROUND], [1000.0, GROUND, 1], [1600.0, GROUND], [2020.0, GROUND]]
	l.inks = [[1100.0, 80.0, GROUND], [1480.0, 100.0, GROUND]]
	l.spawns = [
		["scribe", 460.0, GROUND, "idle", -1], ["inkling", 520.0, GROUND, "idle", -1], ["inkling", 550.0, GROUND, "idle", -1], ["folio", 600.0, 145.0, "idle", -1], ["scribe", 680.0, GROUND, "idle", -1], ["inkling", 760.0, 280.0, "idle", -1], ["inkling", 800.0, 280.0, "idle", -1],
		["scribe", 980.0, GROUND, "idle", -1], ["folio", 1050.0, 145.0, "idle", -1], ["inkling", 1110.0, GROUND, "idle", -1], ["inkling", 1140.0, GROUND, "idle", -1], ["inkling", 1170.0, GROUND, "idle", -1], ["folio", 1300.0, 145.0, "idle", -1], ["scribe", 1360.0, GROUND, "idle", -1],
		["inkling", 1460.0, GROUND, "idle", -1], ["inkling", 1500.0, GROUND, "idle", -1], ["inkling", 1540.0, GROUND, "idle", -1], ["scribe", 1680.0, GROUND, "idle", -1], ["folio", 1740.0, 145.0, "idle", -1], ["scribe", 1790.0, GROUND, "idle", -1], ["inkling", 1910.0, GROUND, "idle", -1],
		["inkling", 1940.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 940, 190, 2150, 200])
	l.decor = {
		"windows": [600, 1240], "shelves": [[300, 180], [1000, 140], [1560, 90], [1920, 160]], "leaves": [[440, 220], [1170, 300]], "desks": [1130], "quills": [720], "piles": [260, 960, 1420, 2130], "faces": [1770],
	}
	return l

static func floor_73() -> Dictionary:
	var l := _floor(73, "The Hall of Silence", "lector", 2600.0)
	l.hint = "They read. Do not run, do not roll, and they will never know that you were here."
	l.tint = Color(0.80, 0.84, 0.92)
	l.library = true
	l.lanterns = [[260.0, GROUND, 1], [740.0, GROUND], [1150.0, GROUND], [1640.0, GROUND, 1]]
	l.inks = [[1260.0, 90.0, GROUND], [1830.0, 90.0, GROUND]]
	l.cases = [[560.0, -1, GROUND], [1110.0, 1, GROUND], [1640.0, 1, GROUND]]
	l.spawns = [
		["lector", 420.0, GROUND, "reads", -1], ["scribe", 570.0, GROUND, "idle", -1], ["lector", 600.0, GROUND, "reads", -1], ["inkling", 700.0, GROUND, "idle", -1], ["inkling", 730.0, GROUND, "idle", -1], ["folio", 800.0, 145.0, "idle", -1], ["lector", 880.0, GROUND, "reads", -1],
		["scribe", 960.0, 216.0, "idle", -1], ["inkling", 1010.0, GROUND, "idle", -1], ["inkling", 1040.0, GROUND, "idle", -1], ["scribe", 1140.0, GROUND, "idle", -1], ["lector", 1310.0, GROUND, "reads", -1], ["inkling", 1300.0, GROUND, "idle", -1], ["folio", 1400.0, 145.0, "idle", -1],
		["lector", 1480.0, GROUND, "reads", -1], ["scribe", 1600.0, GROUND, "idle", -1], ["lector", 1690.0, GROUND, "reads", -1], ["inkling", 1760.0, GROUND, "idle", -1], ["inkling", 1790.0, GROUND, "idle", -1], ["scribe", 1880.0, GROUND, "idle", -1], ["inkling", 1900.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2190, 200])
	l.decor = {
		"windows": [], "shelves": [[320, 130], [500, 130], [1220, 130], [1400, 130], [1900, 140]], "sewnchair": [2110], "desks": [], "portraits": [780, 1130], "piles": [280, 1590, 2060], "hands": [960],
	}
	return l

static func floor_74() -> Dictionary:
	var l := _floor(74, "The Bindery", "binder", 2600.0)
	l.hint = "She sews what falls apart. Roll through the needle, and she stands there with nothing in her hands."
	l.tint = Color(0.92, 0.82, 0.78)
	l.library = true
	l.lanterns = [[280.0, GROUND, 1], [1060.0, GROUND], [1760.0, GROUND], [2050.0, GROUND, 1]]
	l.inks = [[1010.0, 80.0, GROUND], [1390.0, 90.0, GROUND]]
	l.cases = [[1130.0, 1, GROUND]]
	l.spawns = [
		["binder", 560.0, GROUND, "idle", -1], ["inkling", 640.0, GROUND, "idle", -1], ["inkling", 670.0, GROUND, "idle", -1], ["scribe", 850.0, 272.0, "idle", -1], ["folio", 900.0, 145.0, "idle", -1], ["inkling", 1030.0, GROUND, "idle", -1], ["inkling", 1060.0, GROUND, "idle", -1],
		["lector", 1130.0, GROUND, "reads", -1], ["binder", 1200.0, GROUND, "idle", -1], ["inkling", 1290.0, GROUND, "idle", -1], ["inkling", 1320.0, GROUND, "idle", -1], ["inkling", 1350.0, GROUND, "idle", -1], ["scribe", 1440.0, GROUND, "idle", -1], ["binder", 1580.0, 264.0, "idle", -1],
		["folio", 1640.0, 145.0, "idle", -1], ["scribe", 1800.0, GROUND, "idle", -1], ["inkling", 1850.0, GROUND, "idle", -1], ["inkling", 1880.0, GROUND, "idle", -1], ["binder", 1950.0, GROUND, "idle", -1], ["scribe", 2010.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 1050, 190, 2170, 200])
	l.decor = {
		"windows": [], "presses": [620, 1440, 1780], "shelves": [[320, 100], [1140, 180], [1900, 120]], "skins": [[700, 150], [1500, 180]], "threads": [[500, 200], [1240, 200], [1800, 180]], "piles": [260, 1080, 2130],
	}
	return l

static func floor_75() -> Dictionary:
	var l := _floor(75, "The Black Cellar", "binder", 2620.0)
	l.hint = "There is no light but the one that you make. Look at what is in it before you jump."
	l.tint = Color(0.62, 0.62, 0.78)
	l.library = true
	l.lanterns = [[300.0, GROUND], [640.0, GROUND], [960.0, GROUND], [1360.0, GROUND], [1700.0, GROUND], [2080.0, GROUND]]
	l.inks = [[400.0, 110.0, GROUND], [790.0, 120.0, GROUND], [1130.0, 140.0, GROUND], [1650.0, 130.0, GROUND], [1900.0, 80.0, GROUND]]
	l.spawns = [
		["inkling", 440.0, GROUND, "idle", -1], ["inkling", 470.0, GROUND, "idle", -1], ["inkling", 500.0, GROUND, "idle", -1], ["scribe", 570.0, 264.0, "idle", -1], ["binder", 730.0, GROUND, "idle", -1], ["inkling", 810.0, GROUND, "idle", -1], ["inkling", 840.0, GROUND, "idle", -1],
		["inkling", 870.0, GROUND, "idle", -1], ["inkling", 900.0, GROUND, "idle", -1], ["folio", 960.0, 145.0, "idle", -1], ["scribe", 1170.0, GROUND, "idle", -1], ["inkling", 1210.0, GROUND, "idle", -1], ["inkling", 1240.0, GROUND, "idle", -1], ["binder", 1330.0, GROUND, "idle", -1],
		["inkling", 1400.0, GROUND, "idle", -1], ["scribe", 1470.0, GROUND, "idle", -1], ["inkling", 1560.0, GROUND, "idle", -1], ["binder", 1640.0, GROUND, "idle", -1], ["inkling", 1690.0, GROUND, "idle", -1], ["inkling", 1720.0, GROUND, "idle", -1], ["inkling", 1750.0, GROUND, "idle", -1],
		["scribe", 1830.0, GROUND, "idle", -1], ["folio", 1960.0, 145.0, "idle", -1], ["binder", 1960.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2190, 200])
	l.decor = {
		"windows": [], "shelves": [[520, 100], [980, 110], [1420, 200], [2010, 110]], "eyes": [[440, 270], [1180, 260], [1690, 270]], "barrels": [740, 1390], "drips": [420, 860, 1220, 1720], "piles": [280, 1070, 2150],
	}
	return l

static func floor_76() -> Dictionary:
	var l := _floor(76, "The Hall of Snuffed Lamps", "snuffer", 2620.0)
	l.hint = "Somebody walks from lamp to lamp. In the dark he is everywhere."
	l.tint = Color(0.70, 0.74, 0.90)
	l.library = true
	l.lanterns = [[250.0, GROUND, 1], [590.0, GROUND, 1], [900.0, GROUND, 1], [1080.0, GROUND, 1], [1460.0, GROUND, 1], [1840.0, GROUND, 1], [2080.0, GROUND, 1]]
	l.inks = [[700.0, 80.0, GROUND], [1180.0, 60.0, GROUND], [1700.0, 100.0, GROUND]]
	l.spawns = [
		["scribe", 470.0, GROUND, "idle", -1], ["snuffer", 640.0, GROUND, "idle", -1], ["inkling", 720.0, GROUND, "idle", -1], ["inkling", 750.0, GROUND, "idle", -1], ["folio", 830.0, 145.0, "idle", -1], ["scribe", 900.0, GROUND, "idle", -1], ["binder", 960.0, GROUND, "idle", -1],
		["inkling", 1080.0, GROUND, "idle", -1], ["inkling", 1100.0, GROUND, "idle", -1], ["snuffer", 1200.0, GROUND, "idle", -1], ["scribe", 1320.0, GROUND, "idle", -1], ["inkling", 1440.0, GROUND, "idle", -1], ["inkling", 1470.0, GROUND, "idle", -1], ["binder", 1550.0, GROUND, "idle", -1],
		["folio", 1650.0, 145.0, "idle", -1], ["inkling", 1720.0, GROUND, "idle", -1], ["inkling", 1750.0, GROUND, "idle", -1], ["inkling", 1780.0, GROUND, "idle", -1], ["snuffer", 1870.0, GROUND, "idle", -1], ["scribe", 1960.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2190, 200])
	l.decor = {
		"windows": [880], "shelves": [[560, 180], [1440, 220], [2050, 120]], "candles": [330, 1000, 1240, 1930], "portraits": [420, 1120], "globes": [1650], "desks": [800], "piles": [260, 1410, 2140],
	}
	return l

static func floor_77() -> Dictionary:
	var l := _floor(77, "The Leaning Shelves", "binder", 2640.0)
	l.hint = "They have stood like this for a hundred years. One loud step is enough."
	l.tint = Color(0.84, 0.78, 0.84)
	l.library = true
	l.lanterns = [[290.0, GROUND, 1], [1080.0, GROUND], [1720.0, GROUND, 1]]
	l.inks = [[1310.0, 90.0, GROUND]]
	l.cases = [[350.0, 1, GROUND], [500.0, 1, GROUND], [650.0, 1, GROUND], [980.0, -1, GROUND], [1360.0, 1, GROUND], [1510.0, 1, GROUND], [1660.0, 1, GROUND], [1930.0, -1, GROUND]]
	l.spawns = [
		["scribe", 430.0, GROUND, "idle", -1], ["lector", 480.0, GROUND, "reads", -1], ["inkling", 560.0, GROUND, "idle", -1], ["inkling", 590.0, GROUND, "idle", -1], ["binder", 700.0, GROUND, "idle", -1], ["folio", 740.0, 145.0, "idle", -1], ["scribe", 820.0, GROUND, "idle", -1],
		["inkling", 880.0, GROUND, "idle", -1], ["inkling", 910.0, GROUND, "idle", -1], ["lector", 960.0, GROUND, "reads", -1], ["snuffer", 1030.0, GROUND, "idle", -1], ["scribe", 1130.0, GROUND, "idle", -1], ["inkling", 1330.0, GROUND, "idle", -1], ["inkling", 1370.0, GROUND, "idle", -1],
		["binder", 1440.0, GROUND, "idle", -1], ["scribe", 1540.0, GROUND, "idle", -1], ["lector", 1590.0, GROUND, "reads", -1], ["folio", 1640.0, 145.0, "idle", -1], ["inkling", 1700.0, GROUND, "idle", -1], ["inkling", 1730.0, GROUND, "idle", -1], ["snuffer", 1800.0, GROUND, "idle", -1],
		["binder", 1880.0, GROUND, "idle", -1], ["inkling", 1920.0, GROUND, "idle", -1], ["inkling", 1950.0, GROUND, "idle", -1], ["scribe", 760.0, GROUND, "idle", -1], ["binder", 1400.0, GROUND, "idle", -1], ["scribe", 1840.0, GROUND, "idle", -1], ["snuffer", 1560.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2210, 200])
	l.decor = {
		"windows": [], "shelves": [[1190, 70]], "dust": [[340, 420], [1340, 420]], "piles": [280, 440, 620, 1050, 1480, 1700, 2100], "portraits": [860, 1290], "ladders": [560, 1580],
	}
	return l

static func floor_78() -> Dictionary:
	var l := _floor(78, "The Index", "snuffer", 2640.0)
	l.hint = "Every drawer has a name on it. Yours is on all of them."
	l.tint = Color(0.82, 0.84, 0.86)
	l.library = true
	l.lanterns = [[270.0, GROUND, 1], [720.0, GROUND], [1080.0, GROUND], [1440.0, GROUND, 1], [2110.0, GROUND]]
	l.inks = [[960.0, 90.0, GROUND], [1390.0, 60.0, GROUND], [1820.0, 90.0, GROUND]]
	l.cases = [[780.0, -1, GROUND], [1702.0, 1, GROUND]]
	l.spawns = [
		["scribe", 450.0, 240.0, "idle", -1], ["inkling", 630.0, GROUND, "idle", -1], ["inkling", 660.0, GROUND, "idle", -1], ["binder", 720.0, GROUND, "idle", -1], ["lector", 800.0, GROUND, "reads", -1], ["snuffer", 900.0, GROUND, "idle", -1], ["folio", 960.0, 145.0, "idle", -1],
		["inkling", 1070.0, GROUND, "idle", -1], ["inkling", 1100.0, GROUND, "idle", -1], ["scribe", 1160.0, GROUND, "idle", -1], ["binder", 1250.0, GROUND, "idle", -1], ["lector", 1330.0, GROUND, "reads", -1], ["scribe", 1440.0, GROUND, "idle", -1], ["inkling", 1450.0, GROUND, "idle", -1],
		["snuffer", 1560.0, GROUND, "idle", -1], ["inkling", 1680.0, GROUND, "idle", -1], ["inkling", 1710.0, GROUND, "idle", -1], ["binder", 1780.0, GROUND, "idle", -1], ["folio", 1830.0, 145.0, "idle", -1], ["scribe", 1890.0, GROUND, "idle", -1], ["snuffer", 1960.0, GROUND, "idle", -1],
		["inkling", 1970.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 1420, 190, 2220, 200])
	l.decor = {
		"windows": [], "drawers": [[320, 200], [640, 160], [1120, 240], [1500, 180], [1880, 200]], "names": [520, 1040, 1640], "desks": [2150], "piles": [250, 1090, 2100], "eyes": [[880, 200]],
	}
	return l

static func floor_79() -> Dictionary:
	var l := _floor(79, "The Last Chapter", "any", 2720.0)
	l.hint = "The last page is still white. There is a pen beside it."
	l.tint = Color(0.80, 0.76, 0.84)
	l.library = true
	l.elites = ["inkling", "scribe", "folio", "lector", "binder", "snuffer"]
	l.lanterns = [[250.0, GROUND, 1], [800.0, GROUND], [1160.0, GROUND, 1], [1500.0, GROUND], [1800.0, GROUND, 1], [2160.0, GROUND]]
	l.inks = [[920.0, 90.0, GROUND], [1230.0, 90.0, GROUND], [1960.0, 60.0, GROUND]]
	l.cases = [[800.0, -1, GROUND], [1425.0, -1, GROUND], [1760.0, 1, GROUND]]
	l.spawns = [
		["scribe", 390.0, 272.0, "idle", -1], ["binder", 560.0, 232.0, "idle", -1], ["snuffer", 650.0, GROUND, "idle", -1], ["inkling", 780.0, GROUND, "idle", -1], ["inkling", 810.0, GROUND, "idle", -1], ["folio", 860.0, 145.0, "idle", -1], ["lector", 900.0, GROUND, "reads", -1],
		["scribe", 960.0, GROUND, "idle", -1], ["binder", 1070.0, GROUND, "idle", -1], ["inkling", 1180.0, GROUND, "idle", -1], ["inkling", 1210.0, GROUND, "idle", -1], ["inkling", 1240.0, GROUND, "idle", -1], ["snuffer", 1300.0, GROUND, "idle", -1], ["scribe", 1380.0, GROUND, "idle", -1],
		["lector", 1440.0, GROUND, "reads", -1], ["folio", 1480.0, 145.0, "idle", -1], ["binder", 1570.0, GROUND, "idle", -1], ["scribe", 1650.0, GROUND, "idle", -1], ["inkling", 1790.0, GROUND, "idle", -1], ["inkling", 1820.0, GROUND, "idle", -1], ["inkling", 1850.0, GROUND, "idle", -1],
		["snuffer", 1900.0, GROUND, "idle", -1], ["binder", 1970.0, GROUND, "idle", -1], ["lector", 2010.0, GROUND, "reads", -1], ["scribe", 750.0, GROUND, "idle", -1], ["binder", 1150.0, GROUND, "idle", -1], ["snuffer", 1700.0, GROUND, "idle", -1], ["scribe", 1760.0, GROUND, "idle", -1], ["binder", 1420.0, GROUND, "idle", -1], ["inkling", 1500.0, GROUND, "idle", -1], ["snuffer", 1330.0, GROUND, "idle", -1], ["binder", 1870.0, GROUND, "idle", -1], ["scribe", 1935.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2280, 200])
	l.decor = {
		"windows": [1420], "shelves": [[300, 100], [760, 200], [1180, 240], [1840, 180]], "openbook": [2170], "eyes": [[640, 180], [1330, 200], [1900, 180]], "names": [980, 1700], "skins": [[1080, 90]], "candles": [1160, 2120], "piles": [270, 1000, 1510],
	}
	return l

static func floor_80() -> Dictionary:
	var l := _floor(80, "The Closed Book", "archivist", 1420.0)
	l.hint = "He cannot see you. So be quiet."
	l.tint = Color(0.80, 0.80, 0.92)
	l.library = true
	l.handbells = [[450.0, 236.0], [710.0, 236.0], [970.0, 236.0]]
	l.lanterns = [[330.0, GROUND, 1], [1090.0, GROUND, 1]]
	l.inks = [[70.0, 90.0, GROUND], [1240.0, 90.0, GROUND]]
	l.spawns = [
		["archivist", 770.0, GROUND, "sleep", -1],
	]
	_torches(l, [40, 190, 1342, 190])
	l.decor = {
		"windows": [], "greatshelves": [[190, 460], [800, 420]], "lectern": [770], "eyes": [[420, 170], [1010, 180]], "piles": [240, 600, 960, 1190], "names": [560, 900], "candles": [690, 860],
	}
	return l

static func floor_81() -> Dictionary:
	var l := _floor(81, "The Long Nave", "thurifer", 2560.0)
	l.hint = "Three notes. Then leave the light. Whoever stays in it burns, and that is also true for them."
	l.tint = Color(0.92, 0.76, 0.74)
	l.cathedral = true
	l.roses = [[500.0, 120.0, GROUND], [890.0, 110.0, GROUND], [1160.0, 90.0, GROUND], [1540.0, 120.0, GROUND], [1930.0, 90.0, GROUND]]
	l.spawns = [
		["thurifer", 470.0, GROUND, "idle", -1], ["penitent", 560.0, GROUND, "idle", -1], ["penitent", 600.0, GROUND, "idle", -1], ["penitent", 720.0, GROUND, "idle", -1], ["penitent", 760.0, GROUND, "idle", -1], ["thurifer", 820.0, GROUND, "idle", -1], ["penitent", 880.0, GROUND, "idle", -1],
		["penitent", 920.0, GROUND, "idle", -1], ["penitent", 960.0, GROUND, "idle", -1], ["thurifer", 1040.0, GROUND, "idle", -1], ["penitent", 1170.0, GROUND, "idle", -1], ["penitent", 1210.0, GROUND, "idle", -1], ["penitent", 1360.0, GROUND, "idle", -1], ["thurifer", 1400.0, GROUND, "idle", -1],
		["penitent", 1560.0, GROUND, "idle", -1], ["penitent", 1600.0, GROUND, "idle", -1], ["penitent", 1640.0, GROUND, "idle", -1], ["thurifer", 1740.0, GROUND, "idle", -1], ["penitent", 1820.0, GROUND, "idle", -1], ["penitent", 1860.0, GROUND, "idle", -1], ["thurifer", 1920.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2170, 200])
	l.decor = {
		"organ": [], "columns": [270, 1000, 1650, 2090], "pews": [[930, 60], [1540, 90]], "robes": [[620, 90]], "candelabra": [340, 1060, 1990], "saints": [760, 1420], "mouths": [1230],
	}
	return l

static func floor_82() -> Dictionary:
	var l := _floor(82, "The Hall of Censers", "thurifer", 2560.0)
	l.hint = "The iron comes back. Strike it, and it goes further. Look who stands there."
	l.tint = Color(0.98, 0.76, 0.66)
	l.cathedral = true
	l.roses = [[700.0, 110.0, GROUND], [1450.0, 100.0, GROUND], [1930.0, 90.0, GROUND]]
	l.censers = [[540.0, GROUND, 0.0, 0.62, 0.0], [850.0, GROUND, 0.0, 0.66, 1.6], [1160.0, GROUND, 0.0, 0.62, 3.1], [1740.0, GROUND, 0.0, 0.66, 0.8]]
	l.spawns = [
		["penitent", 450.0, GROUND, "idle", -1], ["thurifer", 500.0, GROUND, "idle", -1], ["penitent", 560.0, GROUND, "idle", -1], ["penitent", 590.0, GROUND, "idle", -1], ["seraph", 640.0, 145.0, "idle", -1], ["penitent", 720.0, GROUND, "idle", -1], ["penitent", 760.0, GROUND, "idle", -1],
		["thurifer", 800.0, GROUND, "idle", -1], ["penitent", 900.0, GROUND, "idle", -1], ["penitent", 930.0, GROUND, "idle", -1], ["thurifer", 1080.0, GROUND, "idle", -1], ["seraph", 1150.0, 145.0, "idle", -1], ["penitent", 1200.0, GROUND, "idle", -1], ["penitent", 1320.0, GROUND, "idle", -1],
		["penitent", 1350.0, GROUND, "idle", -1], ["thurifer", 1420.0, GROUND, "idle", -1], ["penitent", 1490.0, GROUND, "idle", -1], ["penitent", 1520.0, GROUND, "idle", -1], ["seraph", 1600.0, 145.0, "idle", -1], ["penitent", 1660.0, GROUND, "idle", -1], ["thurifer", 1720.0, GROUND, "idle", -1],
		["penitent", 1790.0, GROUND, "idle", -1], ["penitent", 1820.0, GROUND, "idle", -1], ["thurifer", 1930.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2170, 200])
	l.decor = {
		"columns": [300, 1010, 1520, 2090], "robes": [[380, 110], [1280, 120]], "smoke": [[480, 200], [1080, 220], [1640, 220]], "candelabra": [940, 2030], "coals": [660, 1290, 1880], "saints": [1840],
	}
	return l

static func floor_83() -> Dictionary:
	var l := _floor(83, "The Stalls", "votary", 2600.0)
	l.hint = "While she sings, the others feel nothing. Find the one with the open mouth."
	l.tint = Color(0.88, 0.74, 0.80)
	l.cathedral = true
	l.roses = [[660.0, 110.0, GROUND], [1080.0, 90.0, GROUND], [1600.0, 110.0, GROUND], [1880.0, 80.0, GROUND]]
	l.censers = [[980.0, GROUND, 0.0, 0.50, 0.0]]
	l.spawns = [
		["penitent", 470.0, GROUND, "idle", -1], ["penitent", 500.0, GROUND, "idle", -1], ["votary", 590.0, GROUND, "idle", -1], ["penitent", 680.0, GROUND, "idle", -1], ["penitent", 720.0, GROUND, "idle", -1], ["thurifer", 760.0, GROUND, "idle", -1], ["penitent", 880.0, 204.0, "idle", -1],
		["penitent", 1010.0, GROUND, "idle", -1], ["penitent", 1040.0, GROUND, "idle", -1], ["votary", 1080.0, GROUND, "idle", -1], ["thurifer", 1150.0, GROUND, "idle", -1], ["penitent", 1250.0, GROUND, "idle", -1], ["penitent", 1280.0, GROUND, "idle", -1], ["seraph", 1330.0, 145.0, "idle", -1],
		["thurifer", 1480.0, GROUND, "idle", -1], ["penitent", 1510.0, GROUND, "idle", -1], ["penitent", 1540.0, GROUND, "idle", -1], ["votary", 1620.0, GROUND, "idle", -1], ["penitent", 1700.0, GROUND, "idle", -1], ["penitent", 1730.0, GROUND, "idle", -1], ["thurifer", 1800.0, GROUND, "idle", -1],
		["penitent", 1870.0, GROUND, "idle", -1], ["penitent", 1900.0, GROUND, "idle", -1], ["thurifer", 1950.0, GROUND, "idle", -1], ["votary", 1990.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2210, 200])
	l.decor = {
		"stalls": [[360, 290], [1100, 270], [1640, 210]], "columns": [270, 960, 1400, 2130], "grown": [860, 1540], "candelabra": [660, 2060], "robes": [[1420, 90]], "mouths": [700],
	}
	return l

static func floor_84() -> Dictionary:
	var l := _floor(84, "The Hall of Oaths", "templar", 2600.0)
	l.hint = "When the knight stands still with the sword before his face, stand still too."
	l.tint = Color(0.86, 0.76, 0.78)
	l.cathedral = true
	l.roses = [[560.0, 110.0, GROUND], [1180.0, 110.0, GROUND], [1640.0, 100.0, GROUND]]
	l.censers = [[780.0, GROUND, 0.0, 0.55, 0.0], [1960.0, GROUND, 0.0, 0.50, 2.0]]
	l.chalices = [[1250.0, GROUND]]
	l.spawns = [
		["templar", 470.0, GROUND, "idle", -1], ["penitent", 560.0, GROUND, "idle", -1], ["penitent", 600.0, GROUND, "idle", -1], ["votary", 690.0, GROUND, "idle", -1], ["templar", 820.0, GROUND, "idle", -1], ["penitent", 880.0, GROUND, "idle", -1], ["penitent", 960.0, GROUND, "idle", -1],
		["penitent", 1000.0, GROUND, "idle", -1], ["templar", 1060.0, GROUND, "idle", -1], ["seraph", 1120.0, 145.0, "idle", -1], ["penitent", 1250.0, GROUND, "idle", -1], ["penitent", 1290.0, GROUND, "idle", -1], ["thurifer", 1400.0, GROUND, "idle", -1], ["templar", 1440.0, GROUND, "idle", -1],
		["votary", 1560.0, GROUND, "idle", -1], ["penitent", 1650.0, GROUND, "idle", -1], ["penitent", 1690.0, GROUND, "idle", -1], ["penitent", 1720.0, GROUND, "idle", -1], ["templar", 1780.0, GROUND, "idle", -1], ["thurifer", 1880.0, GROUND, "idle", -1], ["penitent", 1970.0, GROUND, "idle", -1],
		["penitent", 2000.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2210, 200])
	l.decor = {
		"oaths": [[420, 1], [1010, 2], [1420, 1], [1850, 2]], "columns": [290, 700, 1290, 2130], "shields": [600, 1180, 1700], "candelabra": [880, 1980], "saints": [780, 1560],
	}
	return l

static func floor_85() -> Dictionary:
	var l := _floor(85, "The Rose", "thurifer", 2620.0)
	l.hint = "The window turns. Somebody up there turns it."
	l.tint = Color(1.0, 0.70, 0.70)
	l.cathedral = true
	l.roses = [[360.0, 60.0, GROUND], [720.0, 130.0, GROUND], [900.0, 130.0, GROUND], [1540.0, 150.0, GROUND], [1880.0, 100.0, GROUND]]
	l.chalices = [[1100.0, GROUND]]
	l.spawns = [
		["seraph", 480.0, 145.0, "idle", -1], ["penitent", 560.0, GROUND, "idle", -1], ["penitent", 600.0, GROUND, "idle", -1], ["templar", 690.0, GROUND, "idle", -1], ["penitent", 780.0, GROUND, "idle", -1], ["penitent", 810.0, GROUND, "idle", -1], ["votary", 870.0, GROUND, "idle", -1],
		["penitent", 940.0, GROUND, "idle", -1], ["penitent", 970.0, GROUND, "idle", -1], ["thurifer", 1040.0, GROUND, "idle", -1], ["templar", 1160.0, GROUND, "idle", -1], ["penitent", 1220.0, GROUND, "idle", -1], ["seraph", 1260.0, 145.0, "idle", -1], ["penitent", 1310.0, GROUND, "idle", -1],
		["votary", 1420.0, GROUND, "idle", -1], ["penitent", 1480.0, GROUND, "idle", -1], ["penitent", 1510.0, GROUND, "idle", -1], ["seraph", 1580.0, 145.0, "idle", -1], ["templar", 1650.0, GROUND, "idle", -1], ["penitent", 1740.0, GROUND, "idle", -1], ["penitent", 1770.0, GROUND, "idle", -1],
		["thurifer", 1820.0, GROUND, "idle", -1], ["votary", 1910.0, GROUND, "idle", -1], ["penitent", 1960.0, GROUND, "idle", -1], ["templar", 2010.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2230, 200])
	l.decor = {
		"greatrose": [1000, 1620], "columns": [280, 660, 1200, 2120], "glassfaces": [470, 1880], "candelabra": [760, 2060], "shards": [[840, 120], [1560, 160]],
	}
	return l

static func floor_86() -> Dictionary:
	var l := _floor(86, "The Sacristy", "bishop", 2640.0)
	l.hint = "Drink, and your arm gets strong. Do not ask who filled it."
	l.tint = Color(0.94, 0.70, 0.70)
	l.cathedral = true
	l.roses = [[720.0, 110.0, GROUND], [1240.0, 110.0, GROUND], [1980.0, 80.0, GROUND]]
	l.censers = [[1050.0, GROUND, 0.0, 0.50, 0.0]]
	l.chalices = [[660.0, GROUND], [1420.0, GROUND]]
	l.spawns = [
		["penitent", 480.0, GROUND, "idle", -1], ["penitent", 520.0, GROUND, "idle", -1], ["bishop", 640.0, GROUND, "idle", -1], ["penitent", 700.0, GROUND, "idle", -1], ["penitent", 740.0, GROUND, "idle", -1], ["templar", 830.0, GROUND, "idle", -1], ["penitent", 910.0, GROUND, "idle", -1],
		["votary", 960.0, GROUND, "idle", -1], ["penitent", 1020.0, GROUND, "idle", -1], ["penitent", 1060.0, GROUND, "idle", -1], ["thurifer", 1130.0, GROUND, "idle", -1], ["bishop", 1230.0, GROUND, "idle", -1], ["penitent", 1300.0, GROUND, "idle", -1], ["penitent", 1330.0, GROUND, "idle", -1],
		["templar", 1410.0, GROUND, "idle", -1], ["seraph", 1440.0, 145.0, "idle", -1], ["penitent", 1560.0, GROUND, "idle", -1], ["penitent", 1600.0, GROUND, "idle", -1], ["bishop", 1680.0, GROUND, "idle", -1], ["thurifer", 1760.0, GROUND, "idle", -1], ["penitent", 1830.0, GROUND, "idle", -1],
		["penitent", 1860.0, GROUND, "idle", -1], ["votary", 1910.0, GROUND, "idle", -1], ["templar", 1990.0, GROUND, "idle", -1], ["bishop", 2050.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2250, 200])
	l.decor = {
		"basins": [460, 1080, 1720], "cupboards": [[520, 100], [1180, 130], [1560, 100]], "columns": [280, 860, 2140], "robes": [[880, 100], [1880, 90]], "drips": [470, 1090, 1730], "candelabra": [780, 1500],
	}
	return l

static func floor_87() -> Dictionary:
	var l := _floor(87, "The Spires", "templar", 2620.0)
	l.hint = "The roof is gone. The pipes go through it, and the wind plays on them."
	l.tint = Color(0.78, 0.76, 0.90)
	l.cathedral = true
	l.roses = [[610.0, 100.0, GROUND], [1560.0, 110.0, GROUND]]
	l.censers = [[900.0, GROUND, 0.0, 0.60, 0.0], [1860.0, GROUND, 0.0, 0.60, 1.5]]
	l.chalices = [[1080.0, GROUND]]
	l.spawns = [
		["penitent", 480.0, GROUND, "idle", -1], ["penitent", 520.0, GROUND, "idle", -1], ["seraph", 580.0, 145.0, "idle", -1], ["templar", 660.0, GROUND, "idle", -1], ["votary", 740.0, GROUND, "idle", -1], ["penitent", 820.0, GROUND, "idle", -1], ["penitent", 850.0, GROUND, "idle", -1],
		["penitent", 920.0, GROUND, "idle", -1], ["thurifer", 1010.0, GROUND, "idle", -1], ["bishop", 1100.0, GROUND, "idle", -1], ["seraph", 1170.0, 145.0, "idle", -1], ["templar", 1250.0, GROUND, "idle", -1], ["penitent", 1320.0, GROUND, "idle", -1], ["penitent", 1350.0, GROUND, "idle", -1],
		["votary", 1430.0, GROUND, "idle", -1], ["penitent", 1500.0, GROUND, "idle", -1], ["penitent", 1540.0, GROUND, "idle", -1], ["bishop", 1640.0, GROUND, "idle", -1], ["seraph", 1700.0, 145.0, "idle", -1], ["templar", 1760.0, GROUND, "idle", -1], ["thurifer", 1850.0, GROUND, "idle", -1],
		["penitent", 1910.0, GROUND, "idle", -1], ["penitent", 1940.0, GROUND, "idle", -1], ["templar", 2010.0, GROUND, "idle", -1], ["bishop", 1960.0, GROUND, "idle", -1], ["penitent", 560.0, GROUND, "idle", -1], ["thurifer", 1390.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2230, 200])
	l.decor = {
		"organ": [[920, 180], [1480, 150]], "columns": [270, 780, 1880, 2130], "openroof": [[640, 160], [1300, 160]], "candelabra": [700, 1800], "mouths": [1600],
	}
	return l

static func floor_88() -> Dictionary:
	var l := _floor(88, "Under the Altar", "bishop", 2660.0)
	l.hint = "Everything that is spilled up there comes here. It is very deep."
	l.tint = Color(0.92, 0.64, 0.66)
	l.cathedral = true
	l.roses = [[660.0, 90.0, GROUND], [1130.0, 70.0, GROUND], [1780.0, 110.0, GROUND]]
	l.censers = [[1390.0, GROUND, 0.0, 0.55, 0.0]]
	l.chalices = [[780.0, GROUND], [1850.0, GROUND]]
	l.spawns = [
		["templar", 480.0, GROUND, "idle", -1], ["penitent", 560.0, GROUND, "idle", -1], ["bishop", 680.0, GROUND, "idle", -1], ["penitent", 760.0, GROUND, "idle", -1], ["thurifer", 880.0, GROUND, "idle", -1],
		["votary", 930.0, GROUND, "idle", -1], ["penitent", 960.0, GROUND, "idle", -1], ["seraph", 1040.0, 145.0, "idle", -1], ["penitent", 1120.0, GROUND, "idle", -1], ["templar", 1210.0, GROUND, "idle", -1], ["bishop", 1290.0, GROUND, "idle", -1],
		["penitent", 1360.0, GROUND, "idle", -1], ["votary", 1540.0, GROUND, "idle", -1], ["seraph", 1600.0, 145.0, "idle", -1], ["penitent", 1720.0, GROUND, "idle", -1],
		["penitent", 1900.0, GROUND, "idle", -1], ["thurifer", 1960.0, GROUND, "idle", -1], ["templar", 2060.0, GROUND, "idle", -1],
	]
	_torches(l, [150, 200, 2270, 200])
	l.decor = {
		"throats": [[560, 3], [1240, 4], [1900, 3]], "basins": [1060], "columns": [280, 1000, 1700, 2150], "drips": [440, 880, 1060, 1620], "grown": [760, 1560], "candelabra": [660],
	}
	return l

static func floor_89() -> Dictionary:
	var l := _floor(89, "The Last Mass", "any", 2740.0)
	l.hint = "They have been singing since you came in. Now you can hear the words."
	l.tint = Color(0.88, 0.66, 0.70)
	l.cathedral = true
	l.elites = ["penitent", "thurifer", "seraph", "votary", "templar", "bishop"]
	l.roses = [[520.0, 40.0, GROUND], [860.0, 120.0, GROUND], [1190.0, 60.0, GROUND], [1480.0, 60.0, GROUND], [1800.0, 60.0, GROUND], [2100.0, 70.0, GROUND]]
	l.censers = [[1000.0, GROUND, 0.0, 0.62, 0.0], [1950.0, GROUND, 0.0, 0.60, 1.4]]
	l.chalices = [[480.0, GROUND], [1500.0, GROUND]]
	l.spawns = [
		["templar", 400.0, GROUND, "idle", -1], ["penitent", 560.0, GROUND, "idle", -1], ["bishop", 690.0, GROUND, "idle", -1], ["votary", 760.0, GROUND, "idle", -1], ["penitent", 820.0, GROUND, "idle", -1], ["penitent", 850.0, GROUND, "idle", -1],
		["seraph", 980.0, 145.0, "idle", -1], ["thurifer", 1060.0, GROUND, "idle", -1], ["penitent", 1120.0, GROUND, "idle", -1], ["votary", 1210.0, GROUND, "idle", -1],
		["templar", 1350.0, GROUND, "idle", -1], ["penitent", 1400.0, GROUND, "idle", -1], ["seraph", 1470.0, 145.0, "idle", -1], ["thurifer", 1510.0, GROUND, "idle", -1], ["penitent", 1580.0, GROUND, "idle", -1],
		["votary", 1760.0, GROUND, "idle", -1], ["bishop", 1830.0, GROUND, "idle", -1], ["penitent", 1900.0, GROUND, "idle", -1], ["seraph", 1960.0, 145.0, "idle", -1],
		["templar", 2050.0, GROUND, "idle", -1], 
	]
	_torches(l, [150, 200, 2350, 200])
	l.decor = {
		"organ": [[1040, 200], [1880, 130]], "altar": [700], "columns": [280, 900, 1500, 2240], "grown": [1230, 1700], "stalls": [[340, 150]], "candelabra": [600, 800, 2140], "robes": [[1540, 90]], "mouths": [1380],
	}
	return l

static func floor_90() -> Dictionary:
	var l := _floor(90, "The Choir", "choir", 1420.0)
	l.hint = "It breathes in."
	l.tint = Color(0.92, 0.72, 0.76)
	l.cathedral = true
	l.mute = true
	l.censers = [[710.0, GROUND, 0.0, 0.05, 0.0, 1]]
	l.roses = [[150.0, 150.0, GROUND], [480.0, 150.0, GROUND], [800.0, 150.0, GROUND], [1120.0, 150.0, GROUND]]
	l.chalices = [[66.0, GROUND]]
	l.spawns = [
		["choir", 880.0, GROUND, "sleep", -1],
	]
	_torches(l, [40, 190, 1342, 190])
	l.decor = {
		"greatorgan": [[420, 580]], "columns": [250, 1160], "candelabra": [120, 330, 1080, 1290], "grown": [350, 1070],
	}
	return l
