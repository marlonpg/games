extends RefCounted
## Floors 91 to 100, the court of the dead. Floor 90 + k has all monsters of zone k, as ghosts, and the throne of its boss.
## level_data.gd asks for a floor here. arena() is the old room of a boss, where his ghost fights.

const G := 304.0
const FLOORS := {
	91: {"name": "The First Dead", "boss": "widow", "wide": 2560.0, "hint": "You know these faces. You buried them."},
	92: {"name": "The Drowned Court", "boss": "abbot", "wide": 2640.0, "hint": "The water has no weight here. The ones in it do."},
	93: {"name": "The Cold Feast", "boss": "gristle", "wide": 2680.0, "hint": "The ovens burn green, and nothing gets warm."},
	94: {"name": "The Army That Stayed", "boss": "captain", "wide": 2740.0, "hint": "They were told to wait. Death did not change the order."},
	95: {"name": "The Empty Frames", "boss": "faceless", "wide": 2640.0, "hint": "The mirrors show the hall with nobody in it. Not even you."},
	96: {"name": "The Frozen Garden", "boss": "gardener", "wide": 2700.0, "hint": "Something grows on ghosts, too."},
	97: {"name": "The Cold Forge", "boss": "chained", "wide": 2720.0, "hint": "The hammers still fall. Nobody holds them."},
	98: {"name": "The Book of Graves", "boss": "archivist", "wide": 2760.0, "hint": "All of them are in it. The last line is still wet."},
	99: {"name": "The Last Procession", "boss": "choir", "wide": 2800.0, "hint": "They carry a stone with your name. Behind the last door somebody digs."},
}
## How strong the dead of a zone are, for each one alone: the weak ones gained more than the strong ones. [health, damage]
## They come from .godot/z10/ghosts.gd: every zone has the same middle, a third above the ninth zone.
const GHOST := {
	"spider": [38.9, 48.6], "rat": [43.5, 58.2], "villager": [34.5, 42.3], "guard": [32.8, 39.9], "egg": [45.1, 50.0],
	"warrior": [20.8, 28.0], "wretch": [24.4, 33.8], "drowned": [20.2, 27.0], "eel": [21.2, 28.5], "cantor": [21.4, 30.7], "bat": [24.5, 37.3], "lamprey": [18.0, 18.0],
	"scullion": [13.2, 14.0], "butcher": [10.7, 12.8], "tallow": [10.6, 14.0], "hound": [12.4, 13.0], "stoker": [11.3, 13.6],
	"deserter": [8.3, 13.8], "arbalest": [7.9, 12.9], "halberdier": [6.9, 12.0], "drummer": [8.0, 14.0], "sapper": [7.5, 12.9], "raven": [8.3, 13.9],
	"shardling": [8.7, 17.2], "porcelain": [7.6, 15.1], "silver": [6.6, 13.8], "chamberlain": [7.6, 15.3], "reflection": [7.6, 15.6],
	"graft": [5.3, 7.0], "pruner": [4.5, 6.3], "moth": [5.6, 7.7], "sower": [4.4, 6.6], "strawman": [4.1, 6.3], "briar": [4.0, 6.3],
	"clinker": [3.5, 4.2], "striker": [3.0, 3.8], "ashwing": [3.7, 4.6], "thrall": [3.0, 3.9], "bellows": [2.9, 3.9], "hollow": [2.7, 3.7],
	"inkling": [3.1, 3.7], "scribe": [2.6, 3.4], "folio": [3.2, 4.0], "lector": [2.7, 3.5], "binder": [2.4, 3.3], "snuffer": [2.5, 3.2],
	"penitent": [1.7, 2.0], "thurifer": [1.5, 1.8], "seraph": [1.9, 2.1], "votary": [1.7, 1.9], "templar": [1.4, 1.7], "bishop": [1.5, 1.7],
}
const BOSS := {"widow": [34.0, 48.0], "abbot": [24.5, 18.5], "gristle": [10.5, 8.8], "captain": [6.6, 9.3], "faceless": [6.0, 7.0], "gardener": [4.0, 5.0], "chained": [3.1, 3.7], "archivist": [2.15, 2.15], "choir": [1.5, 1.42]}
## What the things of the floor do there: pain is for blows, heat for fire.
const PAIN := {1: 1.0, 2: 1.0, 3: 12.0, 4: 4.6, 5: 1.0, 6: 7.0, 7: 3.0, 8: 1.7, 9: 1.35}

static func of(id: int) -> int:
	return id - 90 if id > 90 and id < 100 else 0

## Everybody who waits there: "who x x x ...". The high ones fly or sit on what is at that height.
static func _who(l: Dictionary, list: Dictionary) -> void:
	for s: String in list:
		for q in list[s]:
			var x: float = q[0] if q is Array else q
			var y: float = q[1] if q is Array else {"bat": 145.0, "raven": 145.0, "moth": 145.0, "ashwing": 145.0, "folio": 145.0, "seraph": 145.0}.get(s, G)
			var state: String = {"graft": "buried", "strawman": "hang", "hollow": "stand", "lector": "reads"}.get(s, "idle")
			l.spawns.append([s, x, y, state, -1])
	l.spawns.sort_custom(func(a, b): return a[1] < b[1])

static func dress(l: Dictionary) -> Dictionary:
	var k: int = l.id - 90
	l.hint = FLOORS[l.id].hint
	l.ghost = k
	l.pain = PAIN[k]
	l.tint = Color(0.62, 0.80, 0.78)
	l.throne_x = l.width - 206.0
	l.chest_x = l.width - 440.0
	var w: float = l.width
	l.torches = [Vector2(150, 200), Vector2(w - 330.0, 200)]
	match k:
		1:
			_who(l, {"spider": [420, 700, 740, 1500], "rat": [560, 600, 1240, 1280, 1320, 1840], "villager": [660, 1060, 1420, 1760], "guard": [860, 1380, 1700]})
			l.elites = ["spider", "rat", "villager", "guard"]
			l.decor = {"graves": [330, 980, 1340, 1900], "roots": [560, 1180, 1640], "kings": [760, 1560]}
		2:
			l.basins = [{"x": 420.0, "w": 330.0, "y": G - 8.0}, {"x": 1220.0, "w": 360.0, "y": G - 28.0}]
			_who(l, {"warrior": [360, 830, 1100, 1660], "wretch": [500, 900, 940, 1700, 1740], "drowned": [600, 1300, 1480], "eel": [1400], "cantor": [780, 1160, 1840], "bat": [980]})
			l.elites = ["warrior", "wretch", "drowned", "cantor"]
			l.decor = {"graves": [300, 1050, 1900], "chains": [[560, 90], [1370, 110]], "kings": [860, 1620]}
		3:
			l.ovens = [[770.0, 56.0, 300, 0], [1450.0, 56.0, 300, 120]]
			l.grease = [[850.0, 60.0], [1540.0, 60.0]]
			_who(l, {"scullion": [380, 660, 1180, 1760], "butcher": [560, 1660], "tallow": [900, 1600], "hound": [460, 1340, 1380], "stoker": [1420, 1860]})
			l.elites = ["scullion", "butcher", "tallow", "hound", "stoker"]
			l.decor = {"tables": [470, 1150, 1700], "bones": [[620, 60], [1880, 60]], "hoods": [798, 1478], "kings": [1010]}
		4:
			l.kegs = [[760], [1400], [1900]]
			_who(l, {"deserter": [420, 464, 900, 944, 1500, 1544], "arbalest": [640, 1180, 1800], "halberdier": [560, 1060, 1640], "drummer": [820, 1720], "sapper": [1300, 1960], "raven": [1120]})
			l.elites = ["deserter", "arbalest", "halberdier", "drummer", "sapper"]
			l.decor = {"standards": [360, 700, 1020, 1460, 1860], "kings": [1240], "graves": [1960]}
		5:
			l.mirrors = [[470], [880], [1290], [1720]]
			_who(l, {"shardling": [420, 460, 700, 740, 1340, 1380, 1880, 1920], "porcelain": [560, 980, 1200, 1430, 1660], "silver": [640, 1130, 1580, 1840], "chamberlain": [840, 1480, 1800], "reflection": [1060, 1820]})
			l.elites = ["shardling", "porcelain", "silver", "chamberlain"]
			l.decor = {"frames": [[590, 0], [1010, 1], [1420, 2], [1640, 0]], "kings": [760, 1880]}
		6:
			l.pods = [[660], [1210], [1690]]
			_who(l, {"graft": [420, 460, 760, 1100, 1140, 1640, 1780], "pruner": [560, 1040, 1440, 1720], "moth": [820, 1500], "sower": [700, 1400], "strawman": [930, 1560], "briar": [860, 1300, 1600, 1860]})
			l.elites = ["graft", "pruner", "sower", "strawman", "briar"]
			l.decor = {"trees": [340, 980, 1480, 1920], "graves": [600, 1240], "kings": [780, 1660]}
		7:
			l.forge = true
			l.hammers = [[720.0, 66.0, 230, 0], [1480.0, 66.0, 230, 70]]
			l.pours = [[1010.0, 48.0, 320, 0]]
			_who(l, {"clinker": [400, 440, 860, 900, 1360, 1400, 1840], "striker": [560, 1120, 1700], "ashwing": [960], "thrall": [660, 1300, 1900], "bellows": [1180, 1760], "hollow": [820, 1600]})
			l.elites = ["clinker", "striker", "thrall", "bellows", "hollow"]
			l.decor = {"hugechain": [[300, 1700]], "kings": [600, 1260], "graves": [1960]}
		8:
			l.library = true
			l.lanterns = [[250.0, G, 1], [820.0, G], [1240.0, G, 1], [1700.0, G]]
			l.inks = [[900.0, 90.0, G], [1520.0, 90.0, G]]
			l.cases = [[1080.0, -1, G], [1820.0, 1, G]]
			_who(l, {"inkling": [420, 460, 940, 980, 1540, 1580, 1900], "scribe": [560, 1140, 1300, 1660], "folio": [760, 1440], "lector": [700, 1340], "binder": [860, 1440, 1860], "snuffer": [1260, 1960]})
			l.elites = ["inkling", "scribe", "folio", "lector", "binder", "snuffer"]
			l.decor = {"shelves": [[330, 180], [960, 200], [1600, 220]], "kings": [700, 1400], "names": [1160, 1980]}
		9:
			l.cathedral = true
			l.roses = [[640.0, 80.0, G], [1210.0, 80.0, G], [1760.0, 80.0, G]]
			l.censers = [[960.0, G, 0.0, 0.62, 0.0], [1560.0, G, 0.0, 0.60, 1.4]]
			l.chalices = [[300.0, G], [1420.0, G]]
			_who(l, {"penitent": [420, 460, 800, 840, 1320, 1360, 1660, 1880], "thurifer": [560, 1060, 1700], "seraph": [900, 1640], "votary": [720, 1480], "templar": [660, 1140, 1540, 1820], "bishop": [1260, 1980]})
			l.elites = ["penitent", "thurifer", "seraph", "votary", "templar", "bishop"]
			l.decor = {"candelabra": [520, 1100, 1960], "kings": [740, 1300], "robes": [[1620, 90]]}
	return l

## The place under the open sky where he digs. The last floor.
static func last(l: Dictionary) -> Dictionary:
	l.hint = "The roof of the tower. Somebody digs up here."
	l.tint = Color(0.92, 0.74, 0.76)
	l.spawns = [["king", 1130.0, G, "digs", -1]]
	l.graves = true
	l.torches = [Vector2(286.0, G - 58.0), Vector2(610.0, G - 58.0), Vector2(968.0, G - 58.0), Vector2(1300.0, G - 58.0)]
	l.decor = {}
	return l

## The room of that boss, as he knew it. It keeps its old number (the pictures, its tricks); "of" is the floor of the throne.
static func arena(l: Dictionary, id: int) -> Dictionary:
	l.ghost = id - 90
	l.pain = PAIN[id - 90]
	l.of = id
	l.heat = 1.3
	return l
