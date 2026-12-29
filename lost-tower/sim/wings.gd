extends RefCounted
## The parts of a floor that go up, down or through water. A floor of level_data.gd is cut open at a free place, and a
## wing is built into the gap: rock with rooms cut out of it. "route" is the way through, for the test player.
##
## Kinds: siphon (dive through a tunnel), climb (up a shaft and down another one), under (a gallery below the floor),
## chasm (a deadly gap with something moving over it), ramparts (outside, on the wall), portals (rooms joined by mirrors),
## hothouse (a high room with two ways: over the beams, or through the dust).
## stacks (a high hall of bookcases, one behind the other: rolling ladders lead over them).
## spires (outside: peaks, and narrow arcs of stone from one to the next. Whoever falls can climb up again).
## Ways up ("up", or "out" of a gallery): ledges, sweep, crumble, panes, ladder, ladders, well, stair, storeys, lift, twin,
## chain, rise, vines, caps, both, books, whirl, rolling, ropes, wheel, pipes. Ways down ("down", "in"): ladder, well, stair, storeys, shelves, crumble, lift, dive, fall, float, rolling, cloth, wheel.
## No two wings are the same combination: tests/run_tests.gd "shapes" looks after that.

const G := 304.0
const WIDE := {"lantern": 270.0, "ledges": 250.0, "panes": 250.0, "sweep": 330.0, "crumble": 330.0, "ladders": 250.0, "ladder": 180.0, "well": 90.0, "storeys": 440.0, "lift": 250.0, "twin": 300.0, "chain": 250.0, "rise": 250.0, "vines": 250.0, "caps": 250.0, "both": 250.0, "books": 240.0, "whirl": 260.0, "rolling": 300.0, "ropes": 236.0, "wheel": 300.0}
const WIDE_DOWN := {"ladder": 180.0, "well": 90.0, "storeys": 400.0, "shelves": 250.0, "crumble": 250.0, "lift": 150.0, "dive": 180.0, "fall": 180.0, "float": 250.0, "rolling": 300.0, "cloth": 236.0, "wheel": 300.0}
const RISE := 8.0
const TREAD := 12.0 # one step of a stair

## Floor: [[kind, about where on the old floor, options], ...]. Every wing is there once.
const PLAN := {
	11: [["under", 700, {"in": "stair", "out": "stair", "len": 640, "deep": 536, "mobs": [["warrior", 0.42, 0], ["wretch", 0.6, 0], ["wretch", 0.66, 0], ["bat", 0.3, 1], ["bat", 0.72, 1]], "water": 8, "steps": [[0.5, 60, 24]]}]],
	12: [["climb", 1000, {"h": 430, "up": "ledges", "down": "dive", "bats": 4, "top": 190, "mobs": [["wretch", 0.6], ["wretch", 0.8]]}]],
	13: [["siphon", 690, {"len": 620, "deep": 540, "bends": [[0.5, 0], [1.0, 52]], "pockets": [0.25], "mobs": [0.36, 0.78]}], ["climb", 1760, {"h": 390, "up": "storeys", "down": "dive", "bats": 0, "top": 150, "crew": ["wretch", "", ""], "mobs": []}]],
	14: [["climb", 1650, {"h": 480, "up": "rise", "down": "shelves", "bats": 3, "top": 260, "steps": [[0.3, 90, 36]], "mobs": [["warrior", 0.45], ["warrior", 0.75]]}]],
	15: [["siphon", 775, {"len": 760, "deep": 560, "bends": [[0.3, 0], [0.5, 54], [0.72, 104], [1.0, 52]], "pockets": [0.16, 0.6], "mobs": [0.24, 0.42, 0.86]}], ["under", 1860, {"in": "dive", "out": "ladder", "len": 560, "deep": 500, "water": 24, "mobs": [["wretch", 0.35, 0], ["wretch", 0.45, 0], ["warrior", 0.7, 0]], "steps": []}]],
	16: [["climb", 725, {"h": 380, "up": "sweep", "down": "ladder", "bats": 3, "top": 420, "steps": [[0.42, 130, 36]], "mobs": [["wretch", 0.12], ["warrior", 0.32], ["cantor", 0.55], ["warrior", 0.72], ["wretch", 0.88]]}], ["chasm", 1245, {"len": 470, "with": "loose", "mobs": [["bat", 0.3], ["bat", 0.7]]}]],
	17: [["siphon", 940, {"len": 900, "deep": 640, "bends": [[0.2, -60], [0.42, -8], [0.6, 44], [0.8, -8], [1.0, -60]], "pockets": [0.1, 0.5, 0.9], "mobs": [0.26, 0.38, 0.68, 0.78]}]],
	18: [["under", 705, {"in": "well", "out": "stair", "len": 640, "deep": 544, "open": true, "water": 0, "mobs": [["guard", 0.3, 0], ["warrior", 0.5, 0], ["guard", 0.75, 0], ["bat", 0.5, 1]], "above": [["warrior", 0.5], ["warrior", 0.56]], "steps": [[0.4, 70, 30], [0.62, 60, 24]]}], ["climb", 1795, {"h": 360, "up": "rise", "down": "dive", "bats": 3, "top": 170, "mobs": [["warrior", 0.6]]}]],
	19: [["climb", 870, {"h": 336, "up": "stair", "down": "dive", "bats": 5, "top": 260, "mobs": [["wretch", 0.6], ["cantor", 0.8]]}], ["siphon", 2200, {"len": 700, "deep": 620, "bends": [[0.34, 0], [0.66, -54], [1.0, 0]], "pockets": [0.5], "mobs": [0.2, 0.4, 0.62, 0.86]}]],
	21: [["under", 800, {"in": "stair", "out": "ledges", "len": 560, "deep": 512, "tall": 120, "mobs": [["scullion", 0.3, 0], ["scullion", 0.36, 0], ["butcher", 0.62, 0], ["scullion", 0.8, 0]], "steps": [[0.44, 90, 30], [0.72, 50, 30]]}]],
	22: [["chasm", 780, {"len": 480, "with": "lift", "mobs": []}], ["climb", 1300, {"h": 390, "up": "lift", "down": "storeys", "bats": 0, "top": 330, "crew": ["", "scullion", ""], "mobs": [["scullion", 0.4], ["butcher", 0.65]]}]],
	23: [["chasm", 810, {"len": 700, "with": "raft", "look": "hoist", "island": true, "mobs": [["scullion", 0.5]]}]],
	24: [["climb", 890, {"h": 420, "up": "sweep", "flue": 360, "down": "shelves", "bats": 2, "top": 240, "mobs": [["scullion", 0.5], ["scullion", 0.7]]}]],
	25: [["under", 830, {"in": "well", "out": "ledges", "len": 800, "deep": 540, "open": true, "tall": 120, "mobs": [["hound", 0.3, 0], ["hound", 0.34, 0], ["hound", 0.6, 0], ["hound", 0.64, 0]], "above": [["scullion", 0.45], ["butcher", 0.6]], "steps": [[0.2, 30, 36], [0.48, 30, 36], [0.78, 30, 36]]}]],
	26: [["climb", 820, {"h": 520, "up": "storeys", "down": "crumble", "bats": 0, "top": 300, "crew": ["", "stoker", "", "hound"], "mobs": [["stoker", 0.5]]}], ["under", 1345, {"in": "well", "out": "lift", "len": 700, "deep": 520, "mobs": [["stoker", 0.5, 0], ["scullion", 0.75, 0]], "ovens": [[0.2, 56, 260, 0], [0.42, 56, 260, 90], [0.63, 56, 260, 180]], "steps": []}]],
	27: [["climb", 940, {"h": 480, "up": "twin", "down": "ladder", "bats": 4, "top": 360, "mobs": [["wretch", 0.35], ["wretch", 0.45], ["butcher", 0.7]]}]],
	28: [["chasm", 640, {"len": 560, "with": "lift", "flues": 420, "mobs": []}], ["climb", 1290, {"h": 320, "up": "ledges", "flue": 300, "down": "stair", "bats": 3, "top": 220, "mobs": [["tallow", 0.6]]}]],
	29: [["chasm", 860, {"len": 780, "with": "stumps", "island": true, "mobs": [["hound", 0.5]]}], ["climb", 1500, {"h": 560, "up": "ledges", "flue": 320, "down": "lift", "bats": 4, "top": 300, "mobs": [["scullion", 0.4], ["stoker", 0.7]]}]],
	31: [["ramparts", 800, {"h": 256, "up": "stair", "down": "ladder", "len": 640, "gaps": [[0.5, 170]], "mobs": [["deserter", 0.25], ["deserter", 0.75], ["raven", 0.5]]}]],
	32: [["under", 830, {"in": "shelves", "out": "ladder", "len": 760, "deep": 530, "tall": 116, "mobs": [["deserter", 0.35, 0], ["deserter", 0.55, 0], ["arbalest", 0.8, 0]], "steps": [[0.45, 70, 30]], "kegs": [0.5]}]],
	33: [["ramparts", 900, {"h": 290, "up": "ladder", "down": "shelves", "len": 1120, "gaps": [[0.24, 160], [0.76, 170]], "steps": [[0.43, 150, 36]], "wind": 85, "mobs": [["halberdier", 0.5], ["raven", 0.3], ["raven", 0.7]]}]],
	34: [["climb", 1000, {"h": 336, "up": "ladders", "down": "stair", "bats": 0, "top": 380, "steps": [[0.45, 60, 36]], "mobs": [["deserter", 0.3], ["arbalest", 0.75]]}]],
	35: [["chasm", 900, {"len": 620, "with": "rope", "wind": 60, "mobs": [["raven", 0.3], ["raven", 0.7]]}], ["under", 1500, {"in": "stair", "out": "well", "len": 560, "deep": 520, "tall": 116, "mobs": [["deserter", 0.4, 0], ["drummer", 0.75, 0]], "steps": []}]],
	36: [["under", 900, {"in": "well", "out": "well", "len": 960, "deep": 580, "tall": 112, "open": true, "mobs": [["sapper", 0.4, 0], ["sapper", 0.62, 0], ["deserter", 0.75, 0]], "above": [["deserter", 0.5]], "steps": [[0.5, 60, 28]], "kegs": [0.32, 0.56, 0.7]}]],
	37: [["ramparts", 900, {"h": 336, "up": "ladder", "down": "stair", "len": 1300, "gaps": [[0.2, 160], [0.52, 170], [0.82, 160]], "steps": [[0.31, 90, 34], [0.63, 60, 34]], "wind": 95, "mobs": [["deserter", 0.09], ["arbalest", 0.4], ["halberdier", 0.7], ["raven", 0.32], ["raven", 0.66]]}]],
	38: [["climb", 1100, {"h": 460, "up": "lift", "down": "crumble", "bats": 0, "top": 420, "mobs": [["deserter", 0.3], ["halberdier", 0.6]]}]],
	39: [["ramparts", 900, {"h": 300, "up": "lift", "down": "ladder", "len": 900, "gaps": [[0.32, 180], [0.7, 180]], "wind": 90, "mobs": [["deserter", 0.15], ["drummer", 0.5], ["raven", 0.35], ["raven", 0.7]]}], ["under", 1650, {"in": "crumble", "out": "well", "len": 700, "deep": 540, "tall": 116, "mobs": [["sapper", 0.5, 0], ["deserter", 0.65, 0]], "steps": [], "kegs": [0.36, 0.7]}]],
	41: [["portals", 850, {"at": [[0, 0], [1, 0]], "rooms": [[["shardling", 0.5]], [["shardling", 0.45], ["shardling", 0.6]]]}]],
	42: [["chasm", 1100, {"len": 560, "with": "swing", "mobs": []}]],
	43: [["chasm", 860, {"len": 620, "with": "meet", "mobs": [["porcelain", -0.06]]}]],
	44: [["climb", 1100, {"h": 392, "up": "stair", "down": "storeys", "bats": 0, "top": 280, "crew": ["", "porcelain", ""], "mobs": [["shardling", 0.4], ["silver", 0.7]]}]],
	45: [["chasm", 1100, {"len": 620, "with": "pane", "mobs": []}]],
	46: [["portals", 1200, {"at": [[0, 0], [0, 1], [1, 1]], "rooms": [[["porcelain", 0.5]], [["chamberlain", 0.6]], [["shardling", 0.4], ["shardling", 0.6]]]}]],
	47: [["portals", 700, {"at": [[0, 0], [1, 1], [2, 0], [2, 1]], "rooms": [[["shardling", 0.5]], [["porcelain", 0.5]], [["silver", 0.55]], [["chamberlain", 0.6]]]}], ["chasm", 1500, {"len": 520, "with": "stumps", "mobs": []}]],
	48: [["climb", 1200, {"h": 520, "up": "panes", "down": "lift", "bats": 0, "top": 420, "mobs": [["porcelain", 0.35], ["silver", 0.65]]}]],
	49: [["chasm", 760, {"len": 760, "with": "swing", "island": true, "mobs": [["silver", 0.5]]}], ["portals", 1560, {"at": [[0, 1], [1, 0], [1, 1]], "rooms": [[["porcelain", 0.5]], [["shardling", 0.5]], [["chamberlain", 0.55]]]}]],
	51: [["climb", 1000, {"h": 420, "up": "vines", "down": "shelves", "bats": 3, "top": 330, "steps": [[0.45, 50, 30]], "mobs": [["graft", 0.3], ["graft", 0.4], ["pruner", 0.75]]}]],
	52: [["chasm", 780, {"len": 560, "with": "caps", "mobs": [["moth", 0.35], ["moth", 0.7]]}], ["climb", 1500, {"h": 330, "up": "sweep", "down": "fall", "bats": 0, "top": 300, "mobs": [["graft", 0.4], ["graft", 0.5]]}]],
	53: [["under", 800, {"in": "stair", "out": "caps", "len": 760, "deep": 536, "tall": 130, "mobs": [["sower", 0.36, 0], ["graft", 0.5, 0], ["graft", 0.54, 0], ["sower", 0.8, 0]], "pods": [0.24, 0.3, 0.46, 0.58, 0.64, 0.7], "steps": []}], ["climb", 1500, {"h": 460, "up": "caps", "down": "ladder", "fly": "moth", "bats": 2, "top": 280, "mobs": [["pruner", 0.6]]}]],
	54: [["under", 1100, {"in": "crumble", "out": "vines", "len": 700, "deep": 500, "tall": 100, "mobs": [["graft", 0.25, 0], ["graft", 0.3, 0], ["graft", 0.45, 0], ["graft", 0.5, 0], ["graft", 0.7, 0], ["graft", 0.75, 0]], "pods": [0.38, 0.6], "steps": []}]],
	55: [["hothouse", 820, {"len": 1100, "mobs": [["sower", 0.3], ["pruner", 0.5], ["graft", 0.62], ["graft", 0.66], ["sower", 0.82]], "above": [["moth", 0.3], ["moth", 0.55], ["moth", 0.75]], "pods": [0.22, 0.26, 0.42, 0.46, 0.58, 0.74, 0.78], "ovens": [[0.36, 50, 300, 0], [0.69, 50, 300, 150]]}]],
	56: [["ramparts", 850, {"h": 320, "up": "vines", "down": "fall", "len": 1100, "gaps": [[0.26, 170], [0.74, 170]], "wind": 90, "mobs": [["pruner", 0.12], ["briar", 0.5], ["moth", 0.3], ["moth", 0.72]], "hedges": [[0.4, 34], [0.6, 34]]}]],
	57: [["climb", 760, {"h": 360, "up": "vines", "down": "stair", "bats": 4, "top": 380, "mobs": [["graft", 0.25], ["graft", 0.35], ["strawman", 0.65]]}], ["chasm", 1600, {"len": 760, "with": "caps", "island": true, "mobs": [["briar", 0.5]]}]],
	58: [["siphon", 720, {"len": 860, "deep": 580, "bends": [[0.25, 0], [0.5, 56], [0.75, 0], [1.0, 56]], "pockets": [0.12, 0.62], "mobs": [0.2, 0.38, 0.72, 0.9]}], ["climb", 1600, {"h": 520, "up": "rise", "down": "storeys", "fly": "moth", "bats": 3, "top": 340, "crew": ["", "graft", "", ""], "mobs": [["pruner", 0.35], ["briar", 0.7]]}]],
	59: [["climb", 900, {"h": 900, "up": "both", "down": "ladder", "fly": "moth", "bats": 4, "top": 420, "steps": [[0.5, 80, 34]], "mobs": [["strawman", 0.35], ["briar", 0.75]]}], ["chasm", 1800, {"len": 680, "with": "rope", "island": true, "mobs": [["moth", 0.3], ["briar", 0.5]]}]],
	61: [["climb", 1000, {"h": 360, "up": "chain", "down": "stair", "bats": 3, "top": 300, "mobs": [["striker", 0.35], ["clinker", 0.62], ["clinker", 0.7]]}]],
	62: [["chasm", 1100, {"len": 640, "with": "ladle", "iron": true, "mobs": [["ashwing", 0.35], ["ashwing", 0.7]]}]],
	63: [["under", 950, {"in": "well", "out": "chain", "len": 860, "deep": 540, "tall": 132, "hammers": [[0.14, 60, 240, 0], [0.32, 60, 240, 50], [0.5, 60, 240, 100], [0.68, 60, 240, 150]], "mobs": [["striker", 0.23, 0], ["clinker", 0.41, 0], ["clinker", 0.44, 0], ["thrall", 0.85, 0]], "steps": []}]],
	64: [["climb", 1000, {"h": 520, "up": "crumble", "flue": 440, "down": "ladder", "fly": "ashwing", "bats": 2, "top": 460, "mobs": [["striker", 0.3], ["bellows", 0.8]]}]],
	65: [["under", 900, {"in": "lift", "out": "stair", "len": 900, "deep": 560, "tall": 130, "belts": [[0.1, 250, -52], [0.56, 260, 58]], "pours": [[0.46, 40, 340, 0]], "mobs": [["clinker", 0.2, 0], ["clinker", 0.24, 0], ["thrall", 0.42, 0], ["clinker", 0.62, 0], ["clinker", 0.66, 0], ["clinker", 0.7, 0], ["striker", 0.9, 0]], "steps": []}]],
	66: [["ramparts", 950, {"h": 320, "up": "chain", "down": "crumble", "len": 1100, "gaps": [[0.26, 170], [0.74, 170]], "steps": [[0.44, 130, 36]], "wind": 92, "mobs": [["striker", 0.12], ["hollow", 0.5], ["ashwing", 0.32], ["ashwing", 0.7]]}]],
	67: [["climb", 1000, {"h": 700, "up": "sweep", "iron": 1200, "down": "storeys", "bats": 0, "top": 400, "crew": ["", "clinker", "", "clinker", ""], "mobs": [["thrall", 0.4], ["hollow", 0.72]]}]],
	68: [["siphon", 760, {"len": 820, "deep": 620, "bends": [[0.4, 0], [0.62, -56], [0.82, -112], [1.0, -56]], "pockets": [0.2, 0.72], "mobs": [0.1, 0.32, 0.5, 0.92]}], ["chasm", 1650, {"len": 800, "with": "ladle", "iron": true, "island": true, "mobs": [["hollow", 0.5]]}]],
	69: [["climb", 900, {"h": 720, "up": "twin", "down": "crumble", "fly": "ashwing", "bats": 3, "top": 430, "steps": [[0.52, 70, 36]], "mobs": [["bellows", 0.35], ["hollow", 0.8]]}], ["chasm", 1800, {"len": 600, "with": "stumps", "iron": true, "mobs": [["ashwing", 0.5]]}]],
	71: [["climb", 1185, {"h": 350, "up": "books", "down": "stair", "bats": 0, "top": 380, "steps": [[0.42, 90, 34]], "inks": [[0.62, 70]], "lanterns": [0.3, 0.8], "mobs": [["scribe", 0.36], ["inkling", 0.64], ["inkling", 0.7]]}]],
	72: [["climb", 1050, {"h": 460, "up": "whirl", "down": "float", "fly": "folio", "bats": 2, "top": 420, "lanterns": [0.5], "mobs": [["scribe", 0.35], ["inkling", 0.6], ["inkling", 0.66], ["scribe", 0.8]]}]],
	73: [["under", 950, {"in": "stair", "out": "books", "len": 880, "deep": 544, "tall": 146, "cases": [[0.3, 1], [0.6, -1], [0.8, 1]], "lanterns": [0.12, 0.7], "mobs": [["lector", 0.24, 0], ["lector", 0.46, 0], ["scribe", 0.56, 0], ["lector", 0.74, 0], ["inkling", 0.88, 0], ["inkling", 0.91, 0]], "steps": []}]],
	74: [["stacks", 1000, {"towers": [[170, 120], [210, 250], [170, 370], [200, 230], [150, 110]], "mobs": [["scribe", 0, 0.7], ["binder", 1, 0.6], ["folio", 2, 0.5], ["binder", 3, 0.6], ["scribe", 4, 0.4]], "inks": [1, 4]}]],
	75: [["siphon", 800, {"len": 760, "deep": 620, "bends": [[0.2, 0], [0.42, -58], [0.66, -112], [0.84, -56], [1.0, 0]], "pockets": [0.31, 0.92], "mobs": [0.12, 0.54, 0.62]}], ["under", 1386, {"in": "ladder", "out": "rolling", "len": 640, "deep": 580, "tall": 130, "inks": [[0.3, 120], [0.66, 130]], "lanterns": [0.24, 0.6], "mobs": [["inkling", 0.36, 0], ["inkling", 0.4, 0], ["inkling", 0.44, 0], ["binder", 0.7, 0]], "steps": []}]],
	76: [["chasm", 900, {"len": 900, "with": "wave", "mobs": [["folio", 0.3], ["folio", 0.7]]}], ["climb", 1600, {"h": 400, "up": "rolling", "down": "crumble", "bats": 0, "top": 420, "lanterns": [0.2, 0.75], "mobs": [["snuffer", 0.4], ["scribe", 0.7]]}]],
	77: [["climb", 950, {"h": 720, "up": "rolling", "down": "float", "fly": "folio", "bats": 3, "top": 520, "cases": [[0.36, 1], [0.66, 1]], "lanterns": [0.1], "mobs": [["lector", 0.5], ["binder", 0.84]]}]],
	78: [["stacks", 850, {"towers": [[160, 140], [180, 270], [160, 400], [190, 540], [190, 350], [160, 160]], "doors": [[0, 3], [2, 6]], "mobs": [["lector", 0, 0.6], ["scribe", 1, 0.6], ["binder", 2, 0.6], ["folio", 3, 0.5], ["snuffer", 4, 0.5], ["scribe", 5, 0.5]], "inks": [2, 5]}], ["under", 1750, {"in": "float", "out": "whirl", "len": 640, "deep": 560, "tall": 140, "lanterns": [0.2, 0.7], "cases": [[0.34, 1]], "mobs": [["lector", 0.46, 0], ["snuffer", 0.6, 0], ["inkling", 0.78, 0], ["inkling", 0.82, 0]], "steps": []}]],
	79: [["climb", 900, {"h": 900, "up": "whirl", "pulse": true, "down": "rolling", "fly": "folio", "bats": 3, "top": 480, "cases": [[0.3, 1]], "lanterns": [0.16, 0.62], "mobs": [["lector", 0.26], ["inkling", 0.4], ["inkling", 0.46], ["binder", 0.55], ["scribe", 0.68], ["snuffer", 0.82], ["binder", 0.92]]}], ["chasm", 1800, {"len": 1100, "with": "wave", "island": true, "mobs": [["folio", 0.2], ["folio", 0.3], ["binder", 0.49], ["scribe", 0.51], ["folio", 0.7], ["folio", 0.8]]}]],
	81: [["climb", 1000, {"h": 340, "up": "ropes", "down": "stair", "bats": 0, "top": 420, "steps": [[0.42, 80, 32]], "roses": [[0.62, 110]], "mobs": [["thurifer", 0.34], ["penitent", 0.62], ["penitent", 0.68]]}]],
	82: [["chasm", 1120, {"len": 760, "with": "organ", "mobs": [["seraph", 0.35], ["seraph", 0.7]]}]],
	83: [["under", 1010, {"in": "cloth", "out": "ropes", "len": 860, "deep": 590, "tall": 150, "roses": [[0.18, 110], [0.62, 120]], "mobs": [["penitent", 0.3, 0], ["penitent", 0.34, 0], ["thurifer", 0.45, 0], ["votary", 0.56, 0], ["penitent", 0.8, 0], ["penitent", 0.84, 0]], "steps": []}]],
	84: [["climb", 1180, {"h": 420, "up": "pipes", "down": "cloth", "fly": "seraph", "bats": 1, "top": 480, "steps": [[0.5, 60, 34]], "roses": [[0.2, 100]], "mobs": [["templar", 0.4], ["votary", 0.72], ["templar", 0.84]]}]],
	85: [["climb", 1010, {"h": 520, "up": "wheel", "down": "ladder", "fly": "seraph", "bats": 1, "top": 440, "censers": [[0.34, 84, 0.8]], "mobs": [["penitent", 0.5], ["penitent", 0.55], ["thurifer", 0.8]]}]],
	86: [["under", 860, {"in": "ladder", "out": "pipes", "len": 800, "deep": 584, "tall": 160, "chalices": [0.1], "censers": [[0.36, 110, 0.72], [0.62, 110, 0.72, 2.0]], "mobs": [["bishop", 0.5, 0], ["templar", 0.44, 0], ["penitent", 0.72, 0], ["penitent", 0.76, 0], ["penitent", 0.8, 0]], "steps": []}], ["chasm", 1700, {"len": 340, "with": "wheel", "mobs": []}]],
	87: [["spires", 1000, {"peaks": [[120, 110], [90, 176], [130, 240], [80, 300], [150, 246], [90, 186], [120, 120]], "gap": 186, "broken": [1, 4], "wind": 60, "mobs": [["penitent", 1, 0.5], ["seraph", 2, 0.2], ["templar", 2, 0.6], ["seraph", 3, 0.5], ["votary", 4, 0.8], ["thurifer", 4, 0.35], ["templar", 5, 0.5], ["bishop", 6, 0.5]]}]],
	88: [["siphon", 800, {"len": 840, "deep": 640, "bends": [[0.18, 0], [0.36, 58], [0.6, 0], [0.8, -58], [1.0, 0]], "pockets": [0.27, 0.7], "mobs": [0.1, 0.46, 0.54, 0.9]}], ["climb", 1650, {"h": 700, "up": "wheel", "down": "cloth", "fly": "seraph", "bats": 2, "top": 460, "chalices": [0.12], "roses": [[0.36, 110]], "mobs": [["templar", 0.3], ["bishop", 0.6], ["thurifer", 0.82]]}]],
	89: [["climb", 900, {"h": 960, "up": "ropes", "down": "wheel", "fly": "seraph", "bats": 3, "top": 520, "chalices": [0.08], "censers": [[0.42, 84, 0.8]], "roses": [[0.7, 110]], "mobs": [["templar", 0.3], ["penitent", 0.52], ["penitent", 0.57], ["bishop", 0.88]]}], ["spires", 1850, {"peaks": [[110, 120], [90, 60], [120, 128], [170, 196], [90, 130], [80, 64]], "gap": 200, "broken": [0, 3], "mobs": [["thurifer", 0, 0.6], ["seraph", 2, 0.5], ["templar", 3, 0.4], ["votary", 3, 0.75], ["seraph", 4, 0.5], ["penitent", 5, 0.5]]}]],
	91: [["chasm", 960, {"len": 560, "with": "lantern", "mobs": []}], ["under", 1500, {"in": "stair", "out": "lantern", "len": 620, "deep": 536, "tall": 130, "mobs": [["rat", 0.25, 0], ["rat", 0.3, 0], ["villager", 0.45, 0], ["guard", 0.62, 0], ["spider", 0.8, 0]], "steps": [[0.5, 60, 28]]}]],
	92: [["siphon", 860, {"len": 780, "deep": 600, "bends": [[0.26, 0], [0.48, -54], [0.74, 0], [1.0, 54]], "pockets": [0.2, 0.62], "mobs": [0.34, 0.52, 0.84]}], ["climb", 1700, {"h": 430, "up": "lantern", "down": "dive", "bats": 2, "top": 360, "mobs": [["warrior", 0.35], ["cantor", 0.75]]}]],
	93: [["climb", 1060, {"h": 400, "up": "lantern", "flue": 400, "down": "stair", "bats": 0, "top": 420, "mobs": [["scullion", 0.3], ["stoker", 0.5], ["butcher", 0.8]]}], ["under", 1600, {"in": "well", "out": "sweep", "len": 640, "deep": 520, "tall": 120, "ovens": [[0.4, 56, 260, 0]], "mobs": [["hound", 0.22, 0], ["hound", 0.28, 0], ["tallow", 0.6, 0], ["butcher", 0.8, 0]], "steps": []}]],
	94: [["ramparts", 980, {"h": 320, "up": "lantern", "down": "ladder", "len": 1200, "gaps": [[0.3, 170], [0.72, 170]], "steps": [[0.5, 110, 34]], "wind": 90, "mobs": [["deserter", 0.1], ["halberdier", 0.42], ["arbalest", 0.6], ["raven", 0.35], ["drummer", 0.88]]}]],
	95: [["portals", 960, {"at": [[1, 0], [0, 1], [2, 0], [1, 1]], "rooms": [[["porcelain", 0.5]], [["silver", 0.55]], [["shardling", 0.4], ["shardling", 0.6]], [["chamberlain", 0.6]]]}], ["chasm", 1540, {"len": 820, "with": "lantern", "island": true, "mobs": [["silver", 0.5]]}]],
	96: [["climb", 980, {"h": 620, "up": "lantern", "down": "float", "fly": "moth", "bats": 2, "top": 420, "steps": [[0.5, 60, 34]], "mobs": [["pruner", 0.3], ["briar", 0.62], ["sower", 0.85]]}], ["chasm", 1600, {"len": 560, "with": "pane", "island": true, "mobs": [["strawman", 0.5]]}]],
	97: [["chasm", 1000, {"len": 760, "with": "lantern", "iron": true, "mobs": [["ashwing", 0.4], ["ashwing", 0.7]]}], ["climb", 1600, {"h": 420, "up": "chain", "down": "cloth", "fly": "ashwing", "bats": 1, "top": 400, "mobs": [["striker", 0.35], ["hollow", 0.7]]}]],
	98: [["stacks", 1020, {"towers": [[180, 230], [160, 110], [200, 320], [170, 200]], "mobs": [["scribe", 0, 0.7], ["inkling", 1, 0.4], ["inkling", 1, 0.6], ["binder", 2, 0.6], ["lector", 3, 0.6]], "inks": [2]}], ["climb", 1650, {"h": 520, "up": "lantern", "down": "rolling", "fly": "folio", "bats": 2, "top": 400, "lanterns": [0.4], "mobs": [["snuffer", 0.35], ["binder", 0.8]]}]],
	99: [["spires", 1000, {"peaks": [[120, 130], [90, 210], [140, 150], [90, 250], [150, 130]], "gap": 196, "broken": [1], "wind": 60, "mobs": [["templar", 0, 0.6], ["penitent", 2, 0.3], ["seraph", 1, 0.5], ["votary", 2, 0.7], ["seraph", 3, 0.4], ["bishop", 4, 0.6]]}], ["climb", 1680, {"h": 900, "up": "lantern", "down": "wheel", "fly": "seraph", "bats": 2, "top": 460, "roses": [[0.6, 110]], "mobs": [["templar", 0.3], ["thurifer", 0.5], ["penitent", 0.72], ["penitent", 0.78]]}]],
}
const LOFT := 72.0 # from one great wheel to the next
const ASLEEP := {"graft": "buried", "strawman": "hang", "hollow": "stand", "lector": "reads"} # how they wait

static func build(l: Dictionary) -> Dictionary:
	if not PLAN.has(l.id):
		return l
	l.merge({"wings": [], "rocks": [], "ladders": [], "movers": [], "winds": [], "flues": [], "portals": [], "pits": [], "fonts": [], "lamps": [], "route": [], "props": []})
	for k in ["basins", "grease", "ovens", "kegs", "pods", "hedges", "hammers", "pours", "belts", "lavas", "lanterns", "inks", "cases", "roses", "chalices", "censers"]:
		if not l.has(k):
			l[k] = []
	var moved := 0.0
	for p: Array in PLAN[l.id]:
		var at := _free(l, p[1] + moved)
		var g := {"rooms": [], "sky": [], "solids": [], "planks": [], "ladders": [], "movers": [], "winds": [], "flues": [], "portals": [], "pits": [], "fonts": [], "lamps": [], "basins": [], "spawns": [], "grease": [], "ovens": [], "kegs": [], "pods": [], "hedges": [], "hammers": [], "pours": [], "belts": [], "lavas": [], "lanterns": [], "inks": [], "cases": [], "roses": [], "chalices": [], "censers": [], "slabs": [], "ropes": [], "route": [], "kind": p[0]}
		var wide: float = {"siphon": _siphon, "climb": _climb, "under": _under, "chasm": _chasm, "ramparts": _ramparts, "portals": _portals, "hothouse": _hothouse, "stacks": _stacks, "spires": _spires}[p[0]].call(g, at, p[2])
		for s: Array in g.spawns:
			s[3] = ASLEEP.get(s[0], s[3])
		l.torches = l.torches.map(func(t): return Vector2(at + (34.0 if t.x >= at else -34.0), t.y) if absf(t.x - at) < 34.0 else t)
		for s: Array in g.spawns: # on the block, not in it
			for r: Rect2 in g.solids:
				if s[1] > r.position.x - 12.0 and s[1] < r.end.x + 12.0 and s[2] > r.position.y and s[2] <= r.end.y + 1.0 and r.size.y < 90.0:
					s[2] = r.position.y
		for s: Array in g.route:
			for r: Rect2 in g.solids:
				if s[0] == "go" and s[1] > r.position.x and s[1] < r.end.x and s[2] > r.position.y and s[2] <= r.end.y + 1.0 and r.size.y < 90.0:
					s[2] = r.position.y
		_cut(l, at, wide)
		moved += wide
		_carve(l, g, at, wide)
	return l

# --- making room --------------------------------------------------------------------

## The next place where the floor can be cut: no ledge, no water, nobody.
static func _free(l: Dictionary, near: float) -> float:
	for split in [false, true]: # through a wide block only if there is no other place
		for away in range(0, 300 if not split else 700, 5):
			for side in [1, -1]:
				var x: float = near + away * side
				if x > 220.0 and x < l.chest_x - 330.0 and _clear(l, x, split):
					return x
	push_error("floor %d has no room at %d" % [l.id, near])
	return near

static func _clear(l: Dictionary, x: float, split: bool) -> bool:
	for s: Rect2 in l.solids.slice(4):
		if s.position.y > 10.0 and s.position.y < G - 1.0 and x > s.position.x - 14.0 and x < s.end.x + 14.0 and not (split and x > s.position.x + 21.0 and x < s.end.x - 21.0):
			return false
	for s: Rect2 in l.planks:
		if x > s.position.x - 14.0 and x < s.end.x + 14.0:
			return false
	for b: Dictionary in l.basins:
		if x > b.x - 2.0 and x < b.x + b.w + 2.0:
			return false
	for k: Array in [["spawns", 1, 11.0, false], ["mirrors", 0, 30.0, false], ["kegs", 0, 24.0, false], ["shards", 0, 8.0, true], ["grease", 0, 8.0, true], ["ovens", 0, 12.0, true], ["volleys", 0, 8.0, true], ["rails", 0, 20.0, false], ["pods", 0, 22.0, false], ["hedges", 0, 30.0, false], ["hammers", 0, 64.0, false], ["pours", 0, 16.0, true], ["belts", 0, 10.0, true], ["lanterns", 0, 24.0, false], ["inks", 0, 10.0, true], ["cases", 0, 126.0, false], ["roses", 0, 12.0, true], ["chalices", 0, 34.0, false], ["censers", 0, 150.0, false]]:
		for q: Array in l.get(k[0], []):
			var end: float = q[k[1]] + (q[1] if k[3] else 0.0)
			if k[0] == "rails":
				end = q[1]
			if x > q[k[1]] - k[2] and x < end + k[2]:
				return false
	for m: Dictionary in l.movers + l.ladders:
		if x > m.x - 60.0 and x < m.x + m.get("w", 0.0) + 60.0:
			return false
	for w: Dictionary in l.wings:
		if x > w.x - 40.0 and x < w.x + w.w + 40.0:
			return false
	return (not l.has("bell") or absf(l.bell.x - x) > 110.0)

static func _far(v, at: float, by: float):
	if v is Array:
		if v[0] >= at:
			v[0] += by
		return v
	return v + by if v >= at else v

## Everything right of this place moves to the right.
static func _cut(l: Dictionary, at: float, by: float) -> void:
	var solids := []
	for s: Rect2 in l.solids:
		if s.position.x >= at:
			solids.append(Rect2(s.position + Vector2(by, 0), s.size))
		elif s.end.x > at:
			solids.append(Rect2(s.position, Vector2(at - s.position.x, s.size.y)))
			solids.append(Rect2(at + by, s.position.y, s.end.x - at, s.size.y))
		else:
			solids.append(s)
	l.solids = solids
	l.planks = l.planks.map(func(s): return Rect2(s.position + Vector2(by, 0), s.size) if s.position.x >= at else s)
	l.torches = l.torches.map(func(t): return t + Vector2(by, 0) if t.x >= at else t)
	for s: Array in l.spawns:
		if s[1] >= at:
			s[1] += by
	for k in ["mirrors", "kegs", "shards", "grease", "ovens", "volleys", "spill", "pods", "hedges", "hammers", "pours", "belts", "lanterns", "inks", "cases", "roses", "chalices", "censers"]:
		if l.has(k):
			l[k] = l[k].map(func(q): return _far(q.map(func(v): return float(v)) if k == "x" else q, at, by))
	for r: Array in l.get("rails", []):
		if r[0] >= at:
			r[0] += by
			r[1] += by
	for b: Dictionary in l.basins + l.movers + l.ladders:
		if b.x >= at:
			b.x += by
	for k: String in l.decor:
		if k == "breach":
			if l.decor.breach[0] >= at:
				l.decor.breach[0] += by
		elif l.decor[k] is Array:
			l.decor[k] = l.decor[k].map(func(q): return _far(q, at, by))
	if l.has("bell") and l.bell.x >= at:
		l.bell.x += by
	l.width += by
	l.chest_x += by
	l.door_x += by
	if l.has("throne_x"):
		l.throne_x += by

## The rock is everything that is no room.
static func _carve(l: Dictionary, g: Dictionary, at: float, wide: float) -> void:
	var top := 0.0
	var bottom := 384.0
	for r: Rect2 in g.rooms:
		top = minf(top, r.position.y - 48.0)
		bottom = maxf(bottom, r.end.y + 60.0)
	var ys := {top: true, bottom: true}
	for r: Rect2 in g.rooms:
		ys[r.position.y] = true
		ys[r.end.y] = true
	var lines := ys.keys()
	lines.sort()
	var open := [] # rocks that may still grow downwards
	for i in lines.size() - 1:
		var y0: float = lines[i]
		var y1: float = lines[i + 1]
		var holes: Array = g.rooms.filter(func(r): return r.position.y < y1 and r.end.y > y0)
		holes.sort_custom(func(a, b): return a.position.x < b.position.x)
		var x := at
		var here := []
		for r: Rect2 in holes:
			if r.position.x > x + 0.5:
				here.append(Rect2(x, y0, r.position.x - x, y1 - y0))
			x = maxf(x, r.end.x)
		if x < at + wide - 0.5:
			here.append(Rect2(x, y0, at + wide - x, y1 - y0))
		var still := []
		for r: Rect2 in here:
			var grown := false
			for j in open.size():
				if absf(open[j].position.x - r.position.x) < 0.5 and absf(open[j].size.x - r.size.x) < 0.5:
					still.append(Rect2(open[j].position, Vector2(r.size.x, open[j].size.y + r.size.y)))
					open.remove_at(j)
					grown = true
					break
			if not grown:
				still.append(r)
		l.rocks.append_array(open)
		open = still
	l.rocks.append_array(open)
	var mine: Array = l.rocks.filter(func(r): return r.position.x >= at - 0.5 and r.end.x <= at + wide + 0.5)
	l.solids.append_array(mine)
	l.solids.append_array(g.solids)
	l.rocks.append_array(g.slabs) # nobody looks through them
	l.stairs = l.get("stairs", false) or g.has("stairs")
	var shift: int = l.movers.size()
	var steps: int = l.ladders.size()
	var doors: int = l.portals.size()
	for q: Dictionary in g.portals:
		q.to += doors
	for q: Array in g.route:
		if q[0] == "mover":
			q[1] += shift
		elif q[0] == "spoke":
			q[1] += shift
		elif q[0] in ["roll", "rope"]:
			q[1] += steps
	for k in ["planks", "ladders", "movers", "winds", "flues", "portals", "pits", "fonts", "lamps", "spawns", "grease", "ovens", "kegs", "pods", "hedges", "hammers", "pours", "belts", "lavas", "lanterns", "inks", "cases", "roses", "chalices", "censers"]:
		l[k].append_array(g[k])
	l.basins = g.basins + l.basins
	l.wings.append({"x": at, "w": wide, "top": top, "bottom": bottom, "rooms": g.rooms, "sky": g.sky, "kind": g.kind, "route": g.route, "solids": g.solids, "planks": g.planks, "ropes": g.ropes})

# --- small tools ----------------------------------------------------------------------

static func _room(g: Dictionary, x: float, y: float, w: float, h: float) -> void:
	g.rooms.append(Rect2(x, y, w, h))

static func _plank(g: Dictionary, x: float, y: float, w: float) -> void:
	g.planks.append(Rect2(x, y, w, 8))

static func _go(g: Dictionary, x: float, y := G) -> void:
	g.route.append(["go", x, y])

static func _font(g: Dictionary, x: float, y := G) -> void:
	g.fonts.append({"x": x, "y": y})
	g.route.append(["font", x, y])

static func _pool(g: Dictionary, x: float, w: float, y: float, bottom: float, roof := 0.0) -> Dictionary:
	var b := {"x": x, "w": w, "y": y, "bottom": bottom}
	if roof > 0.0:
		b.roof = roof
	g.basins.append(b)
	return b

## The way between two heights, by ladders with a landing in between. Returns the route, from below.
static func _ladders(g: Dictionary, x: float, w: float, top: float, bottom: float) -> Array:
	var n := maxi(1, roundi((bottom - top) / 150.0))
	var way := []
	for i in n:
		var a := lerpf(bottom, top, i / float(n))
		var b := lerpf(bottom, top, (i + 1) / float(n))
		var at := x + (30.0 if i % 2 == 0 else w - 30.0)
		g.ladders.append({"x": at, "top": b, "bottom": a})
		_plank(g, x, b, w)
		way.append(["ladder", at, b, a])
	return way

static func _down(way: Array) -> Array:
	var back := []
	for i in range(way.size() - 1, -1, -1):
		back.append(["ladder", way[i][1], way[i][3], way[i][2]])
	return back

## Vines, side by side. He climbs to the next one before the dry ones tear.
static func _vines(g: Dictionary, x: float, w: float, top: float, bottom: float) -> void:
	var n := ceili((bottom - top) / 92.0)
	var step := (bottom - top) / n
	var wide := w * 0.31
	var at := []
	for i in n:
		at.append(x + w * 0.5 + wide * [1, 0, -1, 0][(n - 1 - i) % 4])
	g.route.append(["go", at[0], bottom])
	for i in n:
		var v := {"x": at[i], "w": wide, "top": bottom - (i + 1) * step, "bottom": bottom - i * step + (42.0 if i > 0 else 0.0)}
		if i > 0: v.hangs = true
		if i == n - 1: v.ledge = true
		elif i % 2 == 1: v.dry = true
		g.ladders.append(v)
		g.route.append(["vine", at[mini(i + 1, n - 1)], v.top + (20.0 if i < n - 1 else 0.0)])
	_plank(g, x + w * 0.5 + wide * 0.5, top, w * 0.5 - wide * 0.5)
	if n > 3: # a root across the shaft: halfway nobody falls to his death
		_plank(g, x, bottom - (n / 2) * step, w)

## Caps on both walls: each one throws him to the next.
static func _caps(g: Dictionary, x: float, w: float, top: float, bottom: float) -> void:
	var n := ceili((bottom - top) / 92.0)
	var step := (bottom - top) / n
	for i in n:
		var right := (n - i) % 2 == 0
		var y := bottom - i * step
		if i > 0:
			_plank(g, x + (w - 50.0 if right else 0.0), y, 50)
		g.route.append(["mover", g.movers.size()])
		g.movers.append({"kind": "cap", "x": x + (w - 102.0 if right else 50.0), "y": y - (14.0 if i == 0 else 0.0), "w": 52.0})
	_plank(g, x + w - 104.0, top, 104)

## Big books that come out of the wall and go back into it. Two from this wall, two from the other one.
static func _books(g: Dictionary, a: float, w: float, top: float, bottom: float) -> void:
	var n := ceili((bottom - top) / 50.0)
	var step := (bottom - top) / n
	for i in range(1, n + 1):
		var right := (n - i) / 2 % 2 == 0
		var y := bottom - i * step
		var long := 104.0 if (n - i) % 2 == 1 else 84.0
		var x := a + w - long if right else a
		if i == n or i % 5 == 0: # one that nobody has moved for a long time
			_plank(g, x, y, long)
			g.route.append(["go", x + (30.0 if right else long - 30.0), y])
		else:
			g.route.append(["mover", g.movers.size()])
			g.movers.append({"kind": "book", "x": x, "y": y, "w": long, "side": 1.0 if right else -1.0, "period": 380, "on": 290, "offset": 380 - i * 40 % 380})

## Shelves that stick out of the walls, left and right, and the pages between them go up or down.
static func _pages(g: Dictionary, a: float, w: float, top: float, bottom: float, up: bool, pulse: bool) -> void:
	var wind := {"x": a, "w": w, "top": top - (70.0 if up else 0.0), "bottom": bottom, "push": 0.0, "lift": -128.0 if up else 72.0, "period": 0, "on": 0, "offset": 0}
	if pulse:
		wind.merge({"period": 420, "on": 300}, true)
	g.winds.append(wind)
	var n := roundi((bottom - top) / 128.0)
	var s := (bottom - top) / n
	var way := []
	for i in range(1, n): # counted from below
		var right := (n - i) % 2 == 1
		var long: float = w * [0.56, 0.64, 0.5][i % 3]
		_slab(g, a + w - long if right else a, bottom - i * s, long)
		var open: float = a + (w - long) * 0.5 if right else a + w - (w - long) * 0.5
		way.append([open, bottom - i * s])
	if up:
		_plank(g, a + w - 60.0, top, 60)
		for q: Array in way:
			g.route.append(["whirl", q[0], q[1] - 14.0])
		g.route.append(["whirl", a + w - 30.0, top - 6.0])
	else:
		way.reverse()
		for q: Array in way:
			g.route.append(["drop", q[0], q[1] + 12.0])
		g.route.append(["drop", a + w * 0.5, bottom - 4.0])

## A ladder that rolls along the shelves. from: where he gets on, to: where he gets off again, both ways.
static func _roll(g: Dictionary, from: float, to: float, top: float, bottom: float, offset: int, up: bool) -> void:
	g.route.append(["roll", g.ladders.size(), top if up else bottom, from if up else to])
	g.ladders.append({"x": from, "top": top, "bottom": bottom, "far": to - from, "period": maxi(300, int(absf(to - from) * 2.6)), "offset": offset})

static func _rolling(g: Dictionary, a: float, w: float, top: float, bottom: float, up: bool) -> void:
	var n := maxi(1, roundi((bottom - top) / 138.0))
	var s := (bottom - top) / n
	for i: int in range(1, n + 1):
		var right := (n - i) % 2 == (0 if up else 1)
		_plank(g, a + w - 88.0 if right else a, bottom - i * s, 88)
	var way := []
	for i: int in n:
		var right := (n - i - 1) % 2 == (0 if up else 1) # where the upper end leads
		var here := a + (40.0 if right else w - 40.0)
		_roll(g, here, a + (w - 40.0 if right else 40.0), bottom - (i + 1) * s, bottom - i * s, i * 70, up)
		way.append(g.route.pop_back())
	if not up:
		way.reverse()
	g.route.append_array(way)

## Bell ropes. Each one begins a little beside the ledge: he has to jump and catch it. Somebody pulls at the other end.
static func _ropes(g: Dictionary, a: float, w: float, top: float, bottom: float) -> void:
	var n := maxi(2, roundi((bottom - top) / 150.0))
	var s := (bottom - top) / n
	for i in n:
		var right := (n - 1 - i) % 2 == 0 # where this one leads
		var x := a + (152.0 if right else w - 152.0)
		var y := bottom - i * s
		_plank(g, a + w - 128.0 if right else a, y - s, 128)
		g.route.append(["rope", g.ladders.size(), y - s, x, y])
		g.ladders.append({"x": x, "top": y - s, "bottom": y - (14.0 if i > 0 else 2.0), "rope": true, "heave": 21.0, "period": 176, "offset": i * 62})

## Great wheels with ledges, one over the other. They carry him over their top, or down to their foot. Between two of
## them is a ladder.
static func _wheels(g: Dictionary, a: float, w: float, top: float, bottom: float, up: bool) -> void:
	var h := bottom - top
	var n := maxi(1, roundi((h + LOFT) / 250.0))
	var r: float = ((h - (n - 1) * LOFT) / n - 8.0) / 1.9 if up else (h - (n - 1) * LOFT - 8.0) / (1.8 * n + 0.1)
	var cx := a + w * 0.5
	var beside := 0.436 * r + 30.0
	var wide := w * 0.5 - beside
	var at := bottom if up else top
	if not up:
		_plank(g, a, top, wide)
	for i in n:
		var right := (n - 1 - i) % 2 == 0 if up else i % 2 == 0 # where he gets off
		var side := 1.0 if right else -1.0
		var cy: float = at - 8.0 - r if up else at + 0.9 * r
		var to: float = at - 1.9 * r - 8.0 if up else (at + 1.8 * r if i < n - 1 else bottom)
		if up or i < n - 1:
			_plank(g, cx + beside if right else a, to, wide)
		_wheel(g, cx, cy, r, 6, 560, side, [cx + side * (beside + 14.0), to, cx - side * (beside + 10.0), at])
		at = to
		if i < n - 1:
			at = to - LOFT if up else to + LOFT
			var x := cx + side * (w * 0.5 - 20.0)
			_plank(g, cx + beside if right else a, at, wide)
			g.route.append(["ladder", x, at, to])
			g.ladders.append({"x": x, "top": minf(at, to), "bottom": maxf(at, to)})

## side: 1 when it turns over the top to the right. ends: where he gets off, and where he gets on.
static func _wheel(g: Dictionary, cx: float, cy: float, r: float, n: int, turn: int, side: float, ends: Array) -> void:
	g.route.append(["spoke", g.movers.size(), n, cx, cy, r, side, ends[0], ends[1], ends[2], ends[3]])
	for k in n:
		var m := {"kind": "spoke", "x": cx, "y": cy, "w": 48.0, "cx": cx, "cy": cy, "r": r, "turn": turn * int(side), "offset": int(turn * k / float(n))}
		if k == 0:
			m.hub = n
		g.movers.append(m)

## The pipes of the organ: each one lifts him to the foot of the next.
static func _pipes(g: Dictionary, a: float, w: float, top: float, bottom: float) -> void:
	var n := roundi((bottom - top) / 70.0)
	var s := (bottom - top) / n
	for i in n:
		var low := bottom - i * s
		g.route.append_array([["mover", g.movers.size()], ["ride", a + 46.0 + i * 50.0 + 22.0, bottom - (i + 1) * s]])
		g.movers.append({"kind": "lift", "look": "pipe", "foot": bottom, "x": a + 46.0 + i * 50.0, "y": low, "w": 44.0, "far": 0.0, "high": bottom - (i + 1) * s - low, "period": 280, "offset": 140 * (i % 2)})
	_plank(g, a + 46.0 + n * 50.0, top, w - 46.0 - n * 50.0)

## Banners. He holds on, and it tears from the top to the bottom.
static func _cloths(g: Dictionary, a: float, w: float, top: float, bottom: float) -> void:
	var n := maxi(1, roundi((bottom - top) / 205.0))
	var s := (bottom - top) / n
	for i in n:
		var left := i % 2 == 0
		var long := 128.0 if i == 0 else 150.0
		var x := a + (104.0 if left else w - 104.0)
		_plank(g, a if left else a + w - long, top + i * s, long)
		g.route.append(["ladder", x, top + (i + 1) * s, top + i * s])
		g.ladders.append({"x": x, "top": top + i * s, "bottom": top + (i + 1) * s - 18.0, "cloth": true})

# --- ways up and ways down ---------------------------------------------------------------

static func _wide_up(kind: String, h: float) -> float:
	if kind == "pipes":
		return roundi(h / 70.0) * 50.0 + 126.0
	return h / RISE * TREAD + 110.0 if kind == "stair" else WIDE[kind]

static func _wide_down(kind: String, h: float) -> float:
	return h / RISE * TREAD + 110.0 if kind == "stair" else WIDE_DOWN[kind]

## A stair of stone with a landing half way, solid down to its foot.
static func _stair(g: Dictionary, x: float, w: float, top: float, bottom: float, up: bool) -> void:
	var n := roundi((w - 110.0) / TREAD)
	var rise := (bottom - top) / n
	var half := n / 2
	g.stairs = true
	for i in n: # counted from the lower end
		var at := 50.0 + i * TREAD + (60.0 if i >= half else 0.0)
		var y := bottom - (i + 1) * rise
		var wide := TREAD
		if i == half - 1:
			g.solids.append(Rect2(x + at + TREAD if up else x + w - at - TREAD - 60.0, y, 60.0, bottom - y))
		g.solids.append(Rect2(x + at if up else x + w - at - TREAD, y, wide, bottom - y))

## From the left foot (bottom) to the right edge (top).
static func _up(g: Dictionary, kind: String, a: float, w: float, top: float, bottom: float, o: Dictionary) -> void:
	var h := bottom - top
	var b := a + w
	match kind:
		"ledges", "panes":
			var n := ceili(h / 51.0)
			var step: float = h / n
			for i in range(1, n + 1):
				var right := (n - i) % 2 == 0
				var at := b - 92.0 if right else a
				var y := bottom - i * step
				if kind == "panes" and i < n and i % 2 == 1: # glass that is not always there
					g.movers.append({"kind": "pane", "x": at + (0.0 if right else 14.0), "y": y, "w": 78.0, "period": 300, "on": 215, "offset": 300 - i * 46})
				else:
					_plank(g, at, y, 92)
				g.route.append(["go", at + (30.0 if right else 62.0), y])
		"lantern": # it goes up, and the steps are only there in its light
			var n := ceili(h / 48.0)
			var step: float = h / n
			var go := int(n * 58.0)
			g.movers.append({"kind": "lantern", "x": a + w * 0.5, "y": bottom - 62.0, "w": 0.0, "far": 0.0, "high": -h, "go": go, "wait": 150, "offset": 0})
			for i in range(1, n + 1):
				var right := (n - i) % 2 == 0
				if i == n:
					_plank(g, b - 92.0, top, 92)
				else:
					var at := b - 118.0 if right else a + 32.0
					g.movers.append({"kind": "road", "x": at, "y": bottom - i * step, "w": 86.0, "at": (i - 0.4) / n, "go": go, "wait": 150, "offset": 0})
				g.route.append(["go", b - 62.0 if i == n else (b - 75.0 if right else a + 75.0), bottom - i * step])
		"sweep", "crumble": # from wall to wall and back again. Loose stones, but every second one is good
			var n := ceili(h / 50.0)
			var step: float = h / n
			for i in range(1, n + 1):
				var col: int = [2, 1, 0, 1][(n - i) % 4]
				var at := a + col * (w - 78.0) * 0.5
				var y := bottom - i * step
				if kind == "crumble" and (n - i) % 2 != 0:
					g.movers.append({"kind": "loose", "x": at + 4.0, "y": y, "w": 70.0})
				else:
					_plank(g, at, y, 78)
				g.route.append(["go", at + 39.0, y])
		"ladder", "ladders":
			g.route.append_array(_ladders(g, a, w, top, bottom))
		"well":
			_plank(g, a, top, w)
			g.ladders.append({"x": a + w * 0.5, "top": top, "bottom": bottom})
			g.route.append(["ladder", a + w * 0.5, top, bottom])
		"stair":
			_stair(g, a, w, top, bottom, true)
			g.route.append(["walk", b - 8.0, top])
		"storeys": # a floor over a floor over a floor
			var n := roundi(h / 130.0)
			var s := h / n
			for i in range(1, n + 1):
				var right := i % 2 == 1
				var y := bottom - i * s
				var hole := b - 96.0 if right else a
				_slab(g, a if right else a + 96.0, y, w - 96.0)
				var near := hole if right else hole + 52.0
				var far := hole + 52.0 if right else hole
				_plank(g, near, y + s * 0.655, 44)
				_plank(g, far, y + s * 0.32, 44)
				_go(g, near + 22.0, y + s * 0.655)
				_go(g, far + 22.0, y + s * 0.32)
				if i < n or not right:
					_go(g, hole - 26.0 if right else hole + 122.0, y)
			_crew(g, a, w, bottom, -s, n, o)
		"vines":
			_vines(g, a, w, top, bottom)
		"caps":
			_caps(g, a, w, top, bottom)
		"books":
			_books(g, a, w, top, bottom)
		"whirl":
			_pages(g, a, w, top, bottom, true, o.get("pulse", false))
		"rolling":
			_rolling(g, a, w, top, bottom, true)
		"ropes":
			_ropes(g, a, w, top, bottom)
		"wheel":
			_wheels(g, a, w, top, bottom, true)
		"pipes":
			_pipes(g, a, w, top, bottom)
		"both": # vines, a place to breathe, and caps
			var half: float = bottom - h * 0.5
			_vines(g, a, w, half, bottom)
			_caps(g, a, w, top, half)
		"chain": # two columns of plates that never stop. He steps off on the right
			var n := roundi((h + 34.0) * 2.0 / 128.0)
			for i in n:
				g.movers.append({"kind": "chain", "x": a + 108.0, "y": bottom + 14.0, "w": 62.0, "far": -92.0, "high": h + 34.0, "speed": 1.15, "offset": (h + 34.0) * 2.0 * i / n})
			_plank(g, b - 74, top, 74)
			g.route.append(["chain", a + 139.0, top])
		"lift":
			g.movers.append({"kind": "lift", "look": "cage", "x": a + 78, "y": bottom, "w": 92.0, "far": 0.0, "high": -h, "period": int(h * 1.9), "offset": 0})
			_plank(g, b - 78, top, 78)
			g.route.append_array([["mover", g.movers.size() - 1], ["ride", a + 124.0, top]])
		"twin": # one cage to the middle, another one from there
			var half := bottom - h * 0.5
			g.movers.append({"kind": "lift", "look": "cage", "x": a + 14.0, "y": bottom, "w": 92.0, "far": 0.0, "high": -h * 0.5, "period": int(h * 1.1), "offset": 0})
			_plank(g, a + 112.0, half, 76)
			g.route.append_array([["mover", g.movers.size() - 1], ["ride", a + 60.0, half], ["go", a + 150.0, half]])
			g.movers.append({"kind": "lift", "look": "cage", "x": b - 106.0, "y": half, "w": 92.0, "far": 0.0, "high": -h * 0.5, "period": int(h * 1.1), "offset": int(h * 0.55)})
			g.route.append_array([["mover", g.movers.size() - 1], ["ride", b - 60.0, top]])
		"rise": # the water carries him
			_room(g, a, bottom, w, 150)
			var pool := _pool(g, a, w, bottom + 8.0, bottom + 150.0)
			pool.rise = {"low": bottom + 8.0, "high": top + 8.0, "wait": 240, "up": int(h * 1.0), "down": int(h * 0.8)}
			g.ladders.append({"x": a + 10.0, "top": bottom, "bottom": bottom + 148.0})
			_plank(g, a, bottom, 20)
			g.route.append_array([["swim", a + w * 0.5, bottom + 36.0], ["float", b - 26.0, top + 8.0]])

## From the left edge (top) to the right foot (bottom).
static func _way_down(g: Dictionary, kind: String, a: float, w: float, top: float, bottom: float, o: Dictionary) -> void:
	var h := bottom - top
	var b := a + w
	match kind:
		"ladder":
			g.route.append_array(_down(_ladders(g, a, w, top, bottom)))
		"well":
			_plank(g, a, top, w)
			g.ladders.append({"x": a + w * 0.5, "top": top, "bottom": bottom})
			g.route.append(["ladder", a + w * 0.5, bottom, top])
		"stair":
			_stair(g, a, w, top, bottom, false)
			g.route.append(["walk", b - 20.0, bottom])
		"storeys":
			var n := roundi(h / 130.0)
			var s := h / n
			for i in n:
				var right := i % 2 == 0
				_slab(g, a if right else a + 90.0, top + i * s, w - 90.0)
				g.route.append(["drop", b - 45.0 if right else a + 45.0, top + (i + 1) * s - 6.0])
			_crew(g, a, w, top + s, s, n - 1, o)
		"shelves": # one look down, and a drop
			var n := maxi(2, roundi(h / 96.0))
			for i in range(1, n):
				var at := b - 96.0 if i % 2 == 1 else a
				_plank(g, at, top + h * i / n, 96)
				g.route.append(["drop", at + 48.0, top + h * i / n - 4.0])
			g.route.append(["drop", a + 124.0, bottom - 4.0])
		"crumble": # nothing here holds him for long
			var n := maxi(2, roundi(h / 84.0))
			for i in range(1, n):
				var at := a + (128.0 if i % 2 == 1 else 14.0)
				g.movers.append({"kind": "loose", "x": at, "y": top + h * i / n, "w": 108.0})
				g.route.append(["drop", at + 54.0, top + h * i / n - 4.0])
			g.route.append(["drop", b - 24.0, bottom - 4.0])
		"lift":
			g.movers.append({"kind": "lift", "look": "cage", "x": a + 8.0, "y": top, "w": 92.0, "far": 0.0, "high": h, "period": int(h * 1.9), "offset": 0})
			g.route.append_array([["mover", g.movers.size() - 1], ["ride", a + 54.0, bottom]])
		"dive":
			_room(g, a, bottom, w, 196)
			_pool(g, a, w, bottom + 8.0, bottom + 196.0)
			g.ladders.append({"x": a + 14.0, "top": top, "bottom": bottom + 40.0})
			_plank(g, a, top, 28)
			_go(g, a - 14.0, top)
			g.route.append_array([["drop", a + w * 0.51, bottom + 26.0], ["swim", b - 26.0, bottom + 34.0]])
		"float":
			_pages(g, a, w, top, bottom, false, false)
		"rolling":
			_rolling(g, a, w, top, bottom, false)
		"cloth":
			_cloths(g, a, w, top, bottom)
		"wheel":
			_wheels(g, a, w, top, bottom, false)
		"fall": # he has to believe in the big one down there
			g.movers.append({"kind": "cap", "x": a + 34.0, "y": bottom - 16.0, "w": 112.0, "big": true})
			_go(g, a - 12.0, top)
			g.route.append(["drop", a + 90.0, bottom - 60.0])
			g.lamps.append(Vector2(a + 90, bottom - 60))

## Lamps, ink and loose shelves of a room that is so wide.
static func _shelved(g: Dictionary, o: Dictionary, x: float, wide: float, y: float) -> void:
	for k: float in o.get("lanterns", []):
		g.lanterns.append([x + wide * k, y])
	for q: Array in o.get("inks", []):
		g.inks.append([x + wide * q[0], q[1], y])
	for q: Array in o.get("cases", []):
		g.cases.append([x + wide * q[0], q[1], y])
	for q: Array in o.get("roses", []):
		g.roses.append([x + wide * q[0], q[1], y])
	for k: float in o.get("chalices", []):
		g.chalices.append([x + wide * k, y])
	for q: Array in o.get("censers", []): # how long, how far, where it begins
		g.censers.append([x + wide * q[0], y, q[1], q[2], q[3] if q.size() > 3 else 0.0])

static func _slab(g: Dictionary, x: float, y: float, w: float) -> void:
	g.solids.append(Rect2(x, y, w, 18))
	g.slabs.append(Rect2(x, y, w, 18))

## Who lives on the storeys: one kind for each, "" for nobody.
static func _crew(g: Dictionary, a: float, w: float, from: float, step: float, n: int, o: Dictionary) -> void:
	for i in n:
		var y := from + step * i
		if i < o.get("crew", []).size() and o.crew[i] != "":
			g.spawns.append([o.crew[i], a + w * 0.5, y, "idle", -1])
		g.lamps.append(Vector2(a + w * 0.5, y - 74.0))

# --- the wings ------------------------------------------------------------------------

## The floor ends in black water. The way goes on below it. bends: where the tunnel goes higher or lower [until, how much].
static func _siphon(g: Dictionary, x: float, o: Dictionary) -> float:
	var a := x + 90.0
	var b := a + 130.0
	var c: float = b + o.len
	var d := c + 130.0
	var parts: Array = o.bends
	var deep := func(f: float) -> float:
		for q: Array in parts:
			if f <= q[0] + 0.001:
				return o.deep + q[1]
		return o.deep
	var first: float = deep.call(0.0)
	var last: float = deep.call(1.0)
	_room(g, x, 70, 220, G - 70)
	_room(g, c, 70, 220, G - 70)
	_room(g, a, G, 130, first - G)
	_room(g, c, G, 130, last - G)
	g.route.append_array([["go", a - 16.0, G], ["swim", a + 65.0, 400.0], ["swim", b + 20.0, first - 42.0]])
	var f0 := 0.0
	for k in parts.size():
		var f1: float = parts[k][0]
		var low: float = o.deep + parts[k][1]
		var from: float = b + o.len * f0
		var to: float = b + o.len * f1
		_room(g, from, low - 116, to - from, 116)
		if k > 0:
			var y := minf(low, o.deep + parts[k - 1][1]) - 10.0
			g.route.append_array([["swim", from - 58.0, o.deep + parts[k - 1][1] - 42.0], ["swim", from - 26.0, y], ["swim", from + 26.0, y], ["swim", from + 58.0, low - 42.0]])
		for f: float in o.pockets:
			if f > f0 and f < f1:
				var p: float = b + o.len * f
				_room(g, p - 50, low - 186, 100, 70)
				_pool(g, p - 50, 100, low - 126, low)
				_pool(g, from, p - 50 - from, 312, low, low - 116)
				g.lamps.append(Vector2(p + 30, low - 150))
				g.route.append_array([["swim", p - 30.0, low - 42.0], ["breathe", p, low - 92.0], ["swim", p + 30.0, low - 42.0]])
				from = p + 50
		_pool(g, from, to - from, 312, low, low - 116)
		f0 = f1
	_pool(g, a, 130, 312, first)
	_pool(g, c, 130, 312, last)
	var n := int(o.len / 150.0)
	for i in n: # what fell in, and what hangs down
		var f := (i + 0.5) / n
		var at: float = b + o.len * f
		var low: float = deep.call(f)
		if not o.pockets.any(func(f): return absf(b + o.len * f - at) < 78.0) and not parts.any(func(q): return absf(b + o.len * q[0] - at) < 64.0):
			g.solids.append(Rect2(at - 18, low - 28, 36, 28) if i % 2 == 0 else Rect2(at - 16, low - 116, 32, 26))
	for f: float in o.mobs:
		g.spawns.append(["lamprey", b + o.len * f, deep.call(f) - 54.0, "idle"])
	g.lamps.append_array([Vector2(x + 40, 210), Vector2(d + 50, 210)])
	g.route.append_array([["swim", c + 65.0, last - 42.0], ["swim", c + 96.0, 336.0], ["go", d + 24.0, G]])
	_font(g, d + 50.0)
	return d + 90.0 - x

## Up one way and down another.
static func _climb(g: Dictionary, x: float, o: Dictionary) -> float:
	var f: float = G - o.h
	var a := x + 70.0
	var wide := _wide_up(o.up, o.h)
	var b := a + wide
	var c: float = b + o.top
	var d := c + _wide_down(o.down, o.h)
	_room(g, x, 100, 70, G - 100)
	_room(g, a, f - 130, d - a, 130)
	_room(g, a, f - 10, wide, o.h + 10)
	_room(g, d, 100, 80, G - 100)
	_up(g, o.up, a, wide, f, G, o if o.up in ["storeys", "whirl"] else {})
	if o.has("flue"):
		g.flues.append({"x": a + wide * 0.5 - 27.0, "w": 54.0, "top": f - 90.0, "bottom": G, "period": o.flue, "offset": 0})
	if o.has("iron"): # it wakes when he is on his way
		g.lavas.append({"x": a, "w": wide, "low": G + 6.0, "high": f + 74.0, "up": int(o.iron), "wake": 60.0})
	for i in int(o.bats):
		var at := a + (60.0 if i % 2 == 0 else wide - 60.0)
		g.spawns.append([o.get("fly", "bat"), at, G - o.h * (i + 1.0) / (o.bats + 0.6) + 30.0 - (120.0 if o.up == "stair" else 0.0), "idle"])
		if o.up == "whirl": # between the shelves, not in them
			var n := roundi(o.h / 128.0)
			g.spawns[-1][2] = G - o.h / n * (1.5 + i * ((n - 2) / maxi(1, int(o.bats) - 1)))
	_go(g, b + 26.0, f)
	for s: Array in o.get("steps", []):
		g.solids.append(Rect2(b + o.top * s[0], f - s[2], s[1], s[2]))
	for m: Array in o.mobs:
		g.spawns.append([m[0], b + o.top * m[1], f, "idle", -1])
	_shelved(g, o, b, o.top, f)
	g.lamps.append_array([Vector2(a + wide * 0.5, G - 92), Vector2(b + o.top * 0.5, f - 76), Vector2(d + 44, 208)])
	if o.h > 380:
		g.lamps.append(Vector2(a + wide * 0.5, G - o.h * 0.62))
	_room(g, c, f - 10, d - c, o.h + 10)
	_go(g, c - 14.0, f)
	_way_down(g, o.down, c, d - c, f, G, o if o.down == "storeys" else {})
	if o.down in ["stair", "storeys"]:
		g.lamps.append(Vector2((c + d) * 0.5, f - 40))
	_go(g, d + 30.0)
	_font(g, d + 46.0)
	return d + 80.0 - x

## A gallery below the floor. open: the old way over it is still there too, and somebody guards it.
static func _under(g: Dictionary, x: float, o: Dictionary) -> float:
	var deep: float = o.deep
	var tall: float = o.get("tall", 140.0)
	var from := x + 60.0
	var a: float = from + _wide_down(o.in, deep - G)
	var b: float = a + o.len
	var end := b + _wide_up(o.out, deep - G)
	if o.get("open", false):
		_room(g, x, 60, end + 60.0 - x, G - 60)
	else:
		_room(g, x, 90, a - x, G - 90)
		_room(g, b, 90, end + 60.0 - b, G - 90)
	_room(g, a, deep - tall, o.len, tall)
	_room(g, from, G - 10, a - from, deep - G + 10)
	_room(g, b, G - 10, end - b, deep - G + 10)
	if o.has("above"):
		_go(g, a + o.len * 0.5)
		_go(g, from - 20.0)
	_way_down(g, o.in, from, a - from, G, deep, {})
	for s: Array in o.get("steps", []):
		g.solids.append(Rect2(a + o.len * s[0], deep - s[2], s[1], s[2]))
	if o.get("water", 0) > 0:
		_pool(g, a, o.len, deep - o.water, deep)
	for m: Array in o.mobs:
		g.spawns.append([m[0], a + o.len * m[1], deep - (84.0 if m[2] == 1 else 0.0), "idle", -1])
	for m: Array in o.get("above", []):
		g.spawns.append([m[0], a + o.len * m[1], G, "idle", -1])
	_shelved(g, o, a, o.len, deep)
	for q: Array in o.get("ovens", []):
		g.ovens.append([a + o.len * q[0], q[1], q[2], q[3], deep])
	for k: float in o.get("kegs", []):
		g.kegs.append([a + o.len * k, deep])
	for k: float in o.get("pods", []):
		g.pods.append([a + o.len * k, deep])
	for q: Array in o.get("hammers", []):
		g.hammers.append([a + o.len * q[0], q[1], q[2], q[3], deep, tall - 60.0])
	for q: Array in o.get("pours", []):
		g.pours.append([a + o.len * q[0], q[1], q[2], q[3], deep])
	for q: Array in o.get("belts", []):
		g.belts.append([a + o.len * q[0], q[1], q[2], deep])
	g.route.append_array([["go", a + o.len * 0.35, deep], ["go", a + o.len * 0.7, deep], ["go", b - 16.0, deep]])
	_up(g, o.out, b, end - b, G, deep, {})
	_go(g, end + 24.0)
	for i in int(o.len / 260.0):
		g.lamps.append(Vector2(a + 130 + i * 260, deep - tall * 0.62))
	g.lamps.append_array([Vector2(x + 28, 208), Vector2(end + 34, 208)])
	for q: Array in [[from, a], [b, end]]:
		if q[1] - q[0] > 200.0:
			g.lamps.append(Vector2((q[0] + q[1]) * 0.5, G - 40))
	_font(g, end + 34.0)
	return end + 60.0 - x

## A gap without a ground.
static func _chasm(g: Dictionary, x: float, o: Dictionary) -> float:
	var a := x + 90.0
	var b: float = a + o.len
	_room(g, x, -30, o.len + 180, G + 30)
	var parts := [[a, b]]
	if o.get("island", false):
		var m := (a + b) * 0.5
		parts = [[a, m - 60.0], [m + 60.0, b]]
	var count := 0
	for q: Array in parts:
		var wide: float = q[1] - q[0]
		_room(g, q[0], G, wide, 420)
		g.pits.append({"x": q[0], "w": wide, "y": G + (44.0 if o.has("iron") else 330.0), "iron": o.has("iron")})
		if o.with in ["swing", "ladle"]:
			var n := maxi(1, roundi(wide / 172.0))
			var s := (wide - 14.0) / n
			for i in n:
				g.movers.append({"kind": "lift", "look": "lamp" if o.with == "swing" else "ladle", "x": q[0] + 12.0 + s * i, "y": G - 8.0 - 14.0 * (i % 2), "w": 72.0, "far": s - 84.0, "high": 0.0, "period": 330, "offset": 165 * (i % 2)})
		elif o.with == "lift":
			var n := ceili(wide / 124.0)
			var s := wide / n
			for i in n:
				g.movers.append({"kind": "lift", "look": "hoist", "x": q[0] + s * (i + 0.5) - 32.0, "y": G - 34.0, "w": 64.0, "far": 0.0, "high": 74.0, "period": 330, "offset": 82 * i})
		elif o.with == "raft": # one thing that goes all the way
			var w: float = {"lamp": 72.0, "hoist": 64.0, "cage": 92.0}[o.look]
			g.movers.append({"kind": "lift", "look": o.look, "x": q[0] + 8.0, "y": G - 6.0, "w": w, "far": wide - w - 16.0, "high": 0.0, "period": int((wide - w) * 1.5), "offset": 0})
		elif o.with == "meet": # one from each side, and for a moment they are together
			for i in 2:
				g.movers.append({"kind": "lift", "look": "lamp", "x": q[0] + 10.0 + (wide * 0.5 + 6.0) * i, "y": G - 8.0, "w": 72.0, "far": wide * 0.5 - 98.0, "high": 0.0, "period": int(wide * 1.1), "offset": int(wide * 0.55) * i})
		elif o.with == "stumps": # what is left of the pillars
			var n := roundi((wide + 52.0) / 104.0)
			var s := (wide + 52.0) / n
			for i in range(1, n):
				var y: float = G - [18.0, -14.0, 34.0, 4.0, 22.0][i % 5]
				g.solids.append(Rect2(q[0] - 52.0 + s * i, y, 52, G + 420.0 - y))
				_go(g, q[0] - 26.0 + s * i, y)
		elif o.with == "rope": # boards on two ropes. Some are gone, some will be
			var n := roundi(wide / 28.0)
			for i in n:
				var t := (i + 0.5) / n
				var y := G + 88.0 * t * (1.0 - t)
				if i % 9 in [5, 6]:
					continue
				if i % 9 == 2:
					g.movers.append({"kind": "loose", "x": q[0] + wide * t - 14.0, "y": y, "w": 28.0})
				else:
					_plank(g, q[0] + wide * t - 14.0, y, 28)
			g.ropes.append([q[0], q[1], 22.0])
			count = g.movers.size()
		elif o.with == "caps":
			var n := roundi((wide + 70.0) / 110.0)
			var s := (wide + 70.0) / n
			for i in n - 1:
				g.movers.append({"kind": "cap", "x": q[0] - 35.0 + s * (i + 1) - 28.0, "y": G + [6.0, -16.0, 14.0, -4.0][i % 4], "w": 56.0, "tall": true})
		elif o.with == "lantern": # the King's road
			var n := roundi((wide + 26.0) / 78.0)
			var s := (wide + 26.0) / n
			var go := int(wide / 1.55)
			for i in n:
				g.movers.append({"kind": "road", "x": q[0] + s * i + 2.0, "y": G - [0.0, 18.0, 34.0, 12.0, 26.0][i % 5], "w": s - 30.0, "at": (i + 0.5) / n, "go": go, "wait": 130, "offset": 0})
			for i in n:
				g.route.append(["mover", count + i])
			g.movers.append({"kind": "lantern", "x": q[0] - 10.0, "y": G - 92.0, "w": 0.0, "far": wide + 20.0, "high": 0.0, "go": go, "wait": 130, "offset": 0})
			count = g.movers.size()
		elif o.with == "pane":
			var n := roundi((wide + 40.0) / 100.0)
			var s := (wide + 40.0) / n
			for i in n:
				g.movers.append({"kind": "pane", "x": q[0] + s * i + 2.0, "y": G - [0.0, 26.0, 48.0, 22.0][i % 4], "w": s - 44.0, "period": 330, "on": 236, "offset": 660 - i * 42})
		elif o.with == "organ": # pipes that breathe, one after the other. The longest stand in the middle
			var n := roundi(wide / 66.0)
			var s := (wide - 10.0) / n
			for i in n:
				g.movers.append({"kind": "lift", "look": "pipe", "foot": G + 420.0, "x": q[0] + 12.0 + s * i, "y": G - 6.0 - 62.0 * sin(PI * (i + 0.5) / n), "w": s - 14.0, "far": 0.0, "high": 58.0, "period": 300, "offset": 600 - i * 27})
		elif o.with == "wheel":
			var r: float = wide * 0.5 - 27.0
			_wheel(g, q[0] + wide * 0.5, G - 34.0, r, 8, 760, 1.0, [q[1] + 14.0, G, q[0] - 10.0, G])
			count = g.movers.size()
		elif o.with == "wave": # books that open one after the other. He runs with them
			var n := roundi(wide / 46.0)
			var s := wide / n
			for i in n:
				g.movers.append({"kind": "wave", "x": q[0] + s * i + 2.0, "y": G, "w": s - 4.0, "period": 400, "on": 150, "offset": -int(s * i / 1.8)})
		else:
			var n := roundi(wide / 58.0)
			var s := wide / n
			for i in n:
				g.movers.append({"kind": "loose", "x": q[0] + s * i + 3.0, "y": G, "w": s - 6.0})
		for i in g.movers.size() - count:
			g.route.append(["mover", count + i])
		count = g.movers.size()
		_go(g, q[1] + 30.0)
		if o.has("flues"):
			for i in range(1, ceili(wide / 124.0), 2):
				var s := wide / ceili(wide / 124.0)
				g.flues.append({"x": q[0] + s * (i + 0.5) - 30.0, "w": 60.0, "top": 60.0, "bottom": G + 420.0, "period": o.flues, "offset": 120 * i})
	if o.has("wind"):
		g.winds.append({"x": a, "w": o.len, "top": -30.0, "bottom": G + 200.0, "push": o.wind, "period": 420, "on": 170, "offset": 0})
	for m: Array in o.mobs:
		g.spawns.append([m[0], a + o.len * m[1], 120.0 if m[0] in ["bat", "raven", "moth", "ashwing", "folio", "seraph"] else G, "idle", -1])
	g.lamps.append_array([Vector2(x + 44, 200), Vector2(b + 60, 200)])
	if o.get("island", false):
		g.lamps.append(Vector2((a + b) * 0.5, 190))
	_font(g, b + 60.0)
	return o.len + 180.0

## Outside, on the wall: up a tower, over the wind, down another tower.
static func _ramparts(g: Dictionary, x: float, o: Dictionary) -> float:
	var f: float = G - o.h
	var a := x + 60.0
	var b := a + (110.0 if o.up == "ladder" else _wide_up(o.up, o.h))
	var c: float = b + o.len
	var d := c + (110.0 if o.down == "ladder" else _wide_down(o.down, o.h))
	_room(g, x, 100, 60, G - 100)
	_room(g, d, 100, 90, G - 100)
	_room(g, a, f - 120, b - a, o.h + 120)
	_room(g, c, f - 120, d - c, o.h + 120)
	_room(g, b, f - 330, o.len, 330)
	g.sky.append(Rect2(b, f - 330, o.len, 330))
	_up(g, o.up, a, b - a, f, G, {})
	_go(g, b + 30.0, f)
	for s: Array in o.get("steps", []):
		g.solids.append(Rect2(b + o.len * s[0], f - s[2], s[1], s[2]))
	var count: int = g.movers.size()
	for q: Array in o.gaps:
		var from: float = b + o.len * q[0] - q[1] * 0.5
		_room(g, from, f, q[1], 250)
		g.sky.append(Rect2(from, f, q[1], 250))
		g.pits.append({"x": from, "w": q[1], "y": f + 190.0})
		var n := roundi(q[1] / 56.0)
		var s: float = q[1] / n
		_go(g, from - 26.0, f)
		for i in n:
			g.movers.append({"kind": "loose", "x": from + s * i + 2.0, "y": f, "w": s - 4.0})
			g.route.append(["mover", count + i])
		count += n
		_go(g, from + q[1] + 30.0, f)
	for q: Array in o.get("hedges", []):
		g.hedges.append([b + o.len * q[0], q[1], f])
	if o.has("wind"):
		g.winds.append({"x": b, "w": o.len, "top": f - 330.0, "bottom": f + 200.0, "push": -o.wind, "period": 460, "on": 180, "offset": 0})
	for m: Array in o.mobs:
		var at: float = b + o.len * m[1]
		g.spawns.append([m[0], at, f - (150.0 if m[0] in ["raven", "moth", "ashwing", "folio", "seraph"] else 0.0), "idle", -1])
	_go(g, c - 20.0, f)
	_way_down(g, o.down, c, d - c, f, G, {})
	g.lamps.append_array([Vector2((a + b) * 0.5, G - 80), Vector2((c + d) * 0.5, G - 80), Vector2(b + 60, f - 60), Vector2(c - 60, f - 60)])
	_go(g, d + 30.0)
	_font(g, d + 50.0)
	return d + 90.0 - x

## High and hot. The beams under the roof are clean, but narrow. Below lies the dust.
static func _hothouse(g: Dictionary, x: float, o: Dictionary) -> float:
	var beam := G - 150.0
	var a := x + 70.0
	var b: float = a + o.len
	_room(g, x, 100, 70, G - 100)
	_room(g, b, 100, 90, G - 100)
	_room(g, a, G - 340, o.len, 340)
	for s: float in [a + 12.0, b - 78.0]:
		g.ladders.append({"x": s + 33.0, "w": 66.0, "top": beam, "bottom": G, "ledge": true})
	var n := roundi((o.len - 24.0) / 230.0)
	var s: float = (o.len - 24.0 + 58.0) / n
	for i in n:
		_plank(g, a + 12.0 + s * i, beam, s - 58.0)
		g.lamps.append(Vector2(a + 12.0 + s * (i + 0.5) - 29.0, G - 214.0))
	for m: Array in o.mobs:
		g.spawns.append([m[0], a + o.len * m[1], G, "idle", -1])
	for m: Array in o.above:
		g.spawns.append([m[0], a + o.len * m[1], beam - 100.0, "idle", -1])
	for q: Array in o.get("ovens", []):
		g.ovens.append([a + o.len * q[0], q[1], q[2], q[3], G])
	for k: float in o.pods:
		g.pods.append([a + o.len * k, G])
	for k: float in [0.2, 0.4, 0.6, 0.8]:
		_go(g, a + o.len * k)
	g.lamps.append_array([Vector2(x + 34, 208), Vector2(b + 50, 208)])
	g.fonts.append({"x": a + 12.0 + s * int(n / 2.0) + 80.0, "y": beam})
	_go(g, b + 30.0)
	_font(g, b + 54.0)
	return o.len + 160.0

## Rooms without doors. Each mirror leads to another one.
static func _portals(g: Dictionary, x: float, o: Dictionary) -> float:
	var n: int = o.rooms.size()
	var cols: int = o.at.reduce(func(m, q): return maxi(m, q[0] + 1), 1)
	var wide := maxf(420.0, cols * 330.0 + 60.0)
	_room(g, x, 80, 170, G - 80)
	_room(g, x + wide - 170, 80, 170, G - 80)
	var doors := [[x + 120.0, G]]
	for i in n:
		var col: int = o.at[i][0]
		var row: int = o.at[i][1]
		var rx := x + 45.0 + col * 330.0
		var ry := 560.0 + row * 210.0
		_room(g, rx, ry - 146, 300, 146)
		doors.append([rx + 40.0, ry])
		doors.append([rx + 260.0, ry])
		for m: Array in o.rooms[i]:
			g.spawns.append([m[0], rx + 300.0 * m[1], ry, "idle", -1])
		g.lamps.append(Vector2(rx + 150, ry - 92))
	doors.append([x + wide - 120.0, G])
	for i in doors.size(): # 0-1, 2-3, ...
		g.portals.append({"x": doors[i][0], "y": doors[i][1], "to": i + 1 if i % 2 == 0 else i - 1})
		if i % 2 == 0:
			g.route.append(["portal", doors[i][0], doors[i][1]])
	g.lamps.append_array([Vector2(x + 50, 200), Vector2(x + wide - 50, 200)])
	_go(g, x + wide - 70.0)
	_font(g, x + wide - 60.0)
	return wide

## Bookcases as high as houses, one behind the other. Ladders roll from the top of one to the top of the next.
## towers: [width, height]. doors: a book on the ground of this gap leads to that one.
static func _stacks(g: Dictionary, x: float, o: Dictionary) -> float:
	var gap := 134.0
	var a := x + 70.0
	var high: float = o.towers.reduce(func(m, q): return maxf(m, q[1]), 0.0)
	var wide: float = o.towers.reduce(func(m, q): return m + q[0], 0.0) + gap * (o.towers.size() + 1)
	var b := a + wide
	_room(g, x, 100, 70, G - 100)
	_room(g, a, G - high - 150, wide, high + 150)
	_room(g, b, 100, 90, G - 100)
	var at := a
	var was := G
	var pits := []
	for i in o.towers.size() + 1:
		var q: Array = o.towers[i] if i < o.towers.size() else [0.0, 0.0]
		var top: float = G - q[1]
		var end := at + gap
		if top < was: # up: he gets on from the lower one, and off on a shelf of the higher one
			_plank(g, end - 52.0, top, 52)
			if i > 0:
				_plank(g, at, was, 26)
				g.ladders.append({"x": at + 13.0, "top": was, "bottom": G})
			_go(g, at - 24.0, was)
			_roll(g, at - 6.0, end - 26.0, top, was, i * 90, true)
		else:
			_plank(g, at, was, 52)
			if i < o.towers.size():
				_plank(g, end - 26.0, top, 26)
				g.ladders.append({"x": end - 13.0, "top": top, "bottom": G})
			_roll(g, end + 6.0, at + 26.0, was, top, i * 90, false)
			g.route[-1][3] = at + 26.0
			_go(g, end + 24.0, top)
		pits.append(at + gap * 0.5)
		if i in o.get("inks", []):
			g.inks.append([at + 30.0, gap - 60.0, G])
		if i < o.towers.size():
			g.solids.append(Rect2(end, top, q[0], G - top))
			g.slabs.append(Rect2(end, top, q[0], G - top))
			g.lamps.append(Vector2(end + q[0] * 0.5, top - 66.0))
			g.lanterns.append([end + q[0] * (0.25 if i % 2 == 0 else 0.8), top])
			for m: Array in o.mobs:
				if m[1] == i:
					g.spawns.append([m[0], end + q[0] * m[2], top - (90.0 if m[0] == "folio" else 0.0), "idle", -1])
		at = end + q[0]
		was = top
	for q: Array in o.get("doors", []):
		for k in 2:
			g.portals.append({"x": pits[q[k]], "y": G, "to": g.portals.size() + (1 if k == 0 else -1)})
	g.lamps.append_array([Vector2(x + 34, 208), Vector2(b + 46, 208)])
	_go(g, b + 30.0)
	_font(g, b + 50.0)
	return wide + 160.0

## Outside, over the roofs. Peaks of stone, and arcs from one to the next, as wide as a foot. Some are broken.
## peaks: [width, height]. mobs: [who, which peak, where on it].
static func _spires(g: Dictionary, x: float, o: Dictionary) -> float:
	var gap: float = o.gap
	var a := x + 70.0
	var high: float = o.peaks.reduce(func(m, q): return maxf(m, q[1]), 0.0)
	var wide: float = o.peaks.reduce(func(m, q): return m + q[0], 0.0) + gap * (o.peaks.size() - 1) + 200.0
	var b := a + wide
	_room(g, x, 100, 70, G - 100)
	_room(g, a, G - high - 200, wide, high + 200)
	_room(g, b, 100, 90, G - 100)
	g.sky.append(Rect2(a, G - high - 200, wide, high + 200))
	g.stairs = true
	var at := a + 100.0
	var was := G
	for i in o.peaks.size():
		var q: Array = o.peaks[i]
		var top: float = G - q[1]
		g.solids.append(Rect2(at, top, q[0], G - top))
		g.slabs.append(Rect2(at, top, q[0], G - top))
		g.ladders.append({"x": at - 14.0, "top": top, "bottom": G})
		if i == 0:
			_plank(g, at - 28.0, top, 28)
			_go(g, at - 40.0)
			g.route.append(["ladder", at - 14.0, top, G])
		else: # the arc that leads here
			var from: float = at - gap
			var n := int((gap - 28.0) / 14.0)
			var s := (gap - 28.0) / n
			_plank(g, at - 28.0, top, 28) # the ladder comes up here
			var broken: bool = i - 1 in o.get("broken", [])
			for k in n:
				var f := (k + 0.5) / n
				if not (broken and absf(f - 0.5) < 0.15):
					g.solids.append(Rect2(from + k * s, lerpf(was, top, f) - 10.0 * sin(PI * f), s, 14.0))
			if broken:
				g.route.append(["walk", from + (gap - 28.0) * 0.35 - 12.0, lerpf(was, top, 0.33) - 9.0])
				_go(g, from + (gap - 28.0) * 0.65 + 18.0, lerpf(was, top, 0.72) - 8.0)
			g.route.append(["walk", at + 14.0, top])
		_go(g, at + q[0] * 0.5, top)
		for m: Array in o.mobs:
			if m[1] == i:
				g.spawns.append([m[0], at + q[0] * m[2], top - (96.0 if m[0] == "seraph" else 0.0), "idle", -1])
		g.lamps.append(Vector2(at + q[0] * 0.5, top - 50.0))
		at += q[0] + gap
		was = top
	at -= gap
	_plank(g, at, was, 28)
	g.ladders.append({"x": at + 14.0, "top": was, "bottom": G})
	g.route.append(["ladder", at + 14.0, G, was])
	if o.has("wind"):
		g.winds.append({"x": a + 100.0, "w": wide - 200.0, "top": G - high - 200.0, "bottom": G - 90.0, "push": -o.wind, "period": 520, "on": 170, "offset": 0})
	g.lamps.append_array([Vector2(x + 34, 208), Vector2(b + 46, 208)])
	_go(g, b + 30.0)
	_font(g, b + 50.0)
	return wide + 160.0
