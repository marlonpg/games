extends RefCounted
## What the bosses made in Blender look like, and what they leave behind. The drawings of each move are in boss_anims.gd.

const Anims := preload("res://view/boss_anims.gd")
const Rules := preload("res://sim/rules.gd")
const Levels := preload("res://sim/level_data.gd")
const Player := preload("res://sim/player_sim.gd")
const Sound := preload("res://view/sound.gd")
const Text := preload("res://view/pixel_text.gd")
const WEBS := preload("res://assets/sprites/webs.png")
const SILK := preload("res://assets/sprites/silk.png")
const SOUL := preload("res://assets/sprites/soul.png")
const THINGS := preload("res://assets/sprites/cook_things.png")
const BREATH := preload("res://assets/sprites/breath.png")
const GHOST := Color("7fe6c8")
const MEMORY := Color(0.7, 1.25, 1.75)
const ROAR := {"abbot": "sing", "gristle": "call", "captain": "ring", "faceless": "mend", "gardener": "ring", "chained": "ring", "archivist": "ring", "choir": "scream"}
## How far they walk per drawing. An Elite is 1.5 times as big.
const STEP := {"penitent": 3.6, "thurifer": 3.4, "votary": 3.2, "templar": 4.6, "bishop": 3.4, "choir": 4.6, "choir_again": 5.0, "graft": 3.4, "pruner": 4.4, "sower": 3.4, "strawman": 4.2, "briar": 3.8, "gardener": 5.5, "gardener_again": 6.0, "striker": 4.0, "thrall": 3.0, "clinker": 3.6, "bellows": 3.0, "hollow": 3.4, "chained": 6.2, "chained_again": 7.0, "inkling": 3.6, "scribe": 3.4, "lector": 2.6, "binder": 3.2, "snuffer": 3.4, "archivist": 5.0, "archivist_again": 5.0}
const PLANTED := ["graft", "pruner", "sower", "strawman", "briar"] # they come from the gardens, and share their moves
const FORGED := ["striker", "thrall", "clinker", "bellows", "hollow"] # and they come from the forge
const THREAD := Color("d6cec2")

var main
var hams := [] # what is left of them on the floor: x, how long
var sheets := {}
var bolts := [] # the light in the water: x, y, how long

func knows(species: String) -> bool:
	return Anims.OF.has(species)

## Sheet, rows, where the feet are, and how far it walks per drawing.
func look(e) -> Array:
	var n := sheet(e)
	var a: Dictionary = Anims.OF[n]
	return [n, a.rows, int(a.foot.x), int(a.foot.y), STEP.get(n, STEP.get(e.species, 5.0) * (1.5 if e.role == "elite" else 1.0))]

## Drawing i of a move. It stops at the last one.
func one(species: String, move: String, i: float) -> int:
	var a: Array = Anims.OF[species][move]
	return a[0] + clampi(int(i), 0, a[1] - 1)

## The same, over and over.
func loop(species: String, move: String, i: float) -> int:
	var a: Array = Anims.OF[species][move]
	return a[0] + posmod(int(i), a[1])

## k from 0 to 1 through the whole move.
func part(species: String, move: String, k: float) -> int:
	return one(species, move, k * Anims.OF[species][move][1])

## A boss that gets up again looks different (art/blender/again.py). The drawings lie in the same places.
func sheet(e) -> String:
	if e.role == "elite" and Anims.OF.has(e.species + "_elite"):
		return e.species + "_elite"
	if e.get("phase") == 4:
		return e.species + "_again"
	if e.species == "captain" and (not e.head.is_empty() or not e.post.is_empty()):
		return "captain_bare"
	return e.species

## It falls. Then everything it did when it died, backwards.
func _again(e, time: int) -> int:
	var n: String = e.species
	if e.state == "fallen":
		return one(n, "dead", e.t / 7.0)
	if n == "gardener": # something else grows out of him
		return part("gardener_again", "grow", (e.t - 6) / 104.0)
	if n == "chained": # the armor stands up without him
		return part("chained_again", "grow", (e.t - 6) / 104.0)
	if n == "king": # he throws off the cloak and the stones
		return part("king_again", "grow", (e.t - 6) / 104.0)
	if n == "choir": # they fall away from her, and one voice is left
		return part("choir_again", "grow", (e.t - 6) / 104.0)
	if n == "archivist": # his ink gets up
		return part("archivist_again", "grow", (e.t - 6) / 104.0)
	if e.t < 62:
		return part(n, "dead", 1.0 - e.t / 62.0)
	return loop(n, ROAR[n], time / 6.0) if e.t < e.RISE - 10 else loop(n, "idle", time / 9.0)

func frame(e, time: int, walked: float) -> int:
	if e.lying():
		return _again(e, time)
	match e.species:
		"king": return main.court.frame(e, time, walked)
		"widow": return _widow(e, time, walked)
		"abbot": return _abbot(e, time, walked)
		"gristle": return _gristle(e, time, walked)
		"captain": return _captain(e, time, walked)
		"faceless": return _faceless(e, time, walked)
		"gardener": return _tree(e, time, walked) if e.phase == 4 else _gardener(e, time, walked)
		"bat", "raven", "lamprey", "moth", "ashwing", "folio", "seraph": return _beast(e, time)
		"chained": return _made(e, time, walked) if e.phase == 4 else _chained(e, time, walked)
		"archivist": return _eyes(e, time, walked) if e.phase == 4 else _archivist(e, time, walked)
		"choir": return _first(e, time, walked) if e.phase == 4 else _choir(e, time, walked)
		"penitent", "thurifer", "votary", "templar", "bishop": return _holy(e, time, walked)
		"inkling", "scribe", "lector", "binder", "snuffer": return _bookish(e, time, walked)
		"striker", "thrall", "clinker", "bellows", "hollow": return _forged(e, time, walked)
		"graft", "pruner", "sower", "strawman", "briar": return _planted(e, time, walked)
	return 0

## The people of the gardens (art/blender/walker.py) and the skulls that walk on roots.
func _planted(e, time: int, walked: float) -> int:
	var n: String = e.species
	var move: String = {"snap": "back", "wide": "big", "run": "big", "swing": "big", "belly": "back", "cross": "back", "fall": "big", "back": "back", "lash": "lash"}.get(e.act, "")
	var up := "up" if move == "" else move + "_up"
	var hit := "hit" if move == "" else move
	match e.state:
		"buried": return one(n, "rise", 0.0)
		"rise": return part(n, "rise", e.t / 30.0)
		"hang": return loop(n, "hang", (time + e.id * 11) / 14.0)
		"windup": return part(n, up, minf(float(e.t) / e.windup * 1.2, 1.0))
		"strike": return one(n, up, 9.0) if e.act == "run" and e.t < 22 else one(n, hit, e.t / 2.4)
		"leap": return one(n, "leap", e.t / 5.0) if n == "graft" else one(n, "big_up", 9.0)
		"recover": return one(n, hit, 2.0 + e.t / 9.0) if e.t < e.rest * 0.6 else loop(n, "idle", time / 9.0)
		"throw", "call":
			var go := float(e.THROW if e.state == "throw" else e.CALL)
			return one(n, "cast", e.t / go * 5.0) if e.t < go else one(n, "cast", 5.0 + (e.t - go) / 8.0)
		"pull": return one(n, "lash", 4.0 - e.t / 8.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 8.0)
		"dead": return one(n, "dead", e.t / 6.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", (time + e.id * 7) / 9.0)

## The people of the forge.
func _forged(e, time: int, walked: float) -> int:
	var n: String = e.species
	var move: String = {"back": "back", "butt": "back", "over": "big", "cleave": "big", "stomp": "big", "bash": "bash"}.get(e.act, "")
	var up := "up" if move == "" else move + "_up"
	var hit := "hit" if move == "" else move
	match e.state:
		"stand": return one(n, "stand", 0.0)
		"windup": return part(n, up, minf(float(e.t) / e.windup * 1.2, 1.0))
		"strike": return one(n, hit, e.t / (1.8 if e.act == "round" else 2.4))
		"leap": return one(n, "leap", e.t / 5.0)
		"recover": return one(n, hit, 2.0 + e.t / 9.0) if e.t < e.rest * 0.6 else loop(n, "idle", time / 9.0)
		"throw": return part(n, "cast", e.t / float(e.WHIRLS + 4)) if e.t < e.WHIRLS + 4 else loop(n, "hold", e.t / 9.0)
		"breathe":
			if e.t < e.DRAW: return part(n, "draw", e.t / float(e.DRAW))
			return loop(n, "blow", e.t / 4.0) if e.t < e.DRAW + e.BLOW_T else loop(n, "idle", time / 9.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 8.0)
		"dead": return one(n, "dead", e.t / 6.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", (time + e.id * 7) / 9.0)

func _chained(e, time: int, walked: float) -> int:
	var n := "chained"
	match e.state:
		"sleep": return loop(n, "sleep", fposmod((e.t - 40) / 78.0 * 8.0 + 5.3, 8.0)) # the blow is at 40
		"wake": return part(n, "wake", e.t / 46.0) if e.t < 46 else loop(n, "ring", e.t / 6.0)
		"ring": return loop(n, "ring", e.t / 6.0) if e.t > 8 and e.t < 80 else loop(n, "idle", time / 9.0)
		"drag": return part(n, "drag_up", e.t / float(e.PULL)) if e.t < e.PULL else one(n, "drag", (e.t - e.PULL) / 6.0)
		"anvil":
			for r: int in e.RINGS:
				if e.t >= r and e.t < r + 9: return one(n, "anvil", (e.t - r) / 3.0)
			for r: int in e.RINGS:
				if e.t < r: return part(n, "anvil_up", 1.0 - (r - e.t) / (44.0 if r == e.RINGS[0] else 17.0))
			return part(n, "recover", 0.4 + (e.t - e.RINGS[2]) / 60.0)
		"whirl":
			if e.t < e.PULL: return part(n, "sweep_up", e.t / float(e.PULL))
			return loop(n, "whirl", (e.t - e.PULL) / float(e.TURN) * 8.0) if e.t < e.PULL + e.TURN * 2 else loop(n, "dizzy", e.t / 9.0)
		"windup": return part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.15, 1.0))
		"strike": return one(n, e.act, e.t / 2.6)
		"recover":
			if e.act == "over": return one(n, "over", 3.0 + e.t / 12 % 2) if e.t < e.rest - 26 else part(n, "recover", 0.4 + (e.t - e.rest + 26) / 42.0)
			if e.act == "kick": return one(n, "kick", 3) if e.t < 10 else loop(n, "idle", time / 9.0)
			if e.act in ["sweep", "high"] and e.t < 14: return one(n, e.act, 4)
			return part(n, "recover", e.t / 38.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 7.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", time / 9.0)

## The armor that he made for the King.
func _made(e, time: int, walked: float) -> int:
	var n := "chained_again"
	match e.state:
		"burst": return part(n, "burst_up", e.t / float(e.SWELL)) if e.t < e.SWELL else (one(n, "burst", (e.t - e.SWELL) / 9.0) if e.t < e.SWELL + 70 else part(n, "recover", (e.t - e.SWELL - 70) / 26.0))
		"spit": return part(n, "spit_up", e.t / float(e.SPIT)) if e.t < e.SPIT else (loop(n, "spit", e.t / 4.0) if e.t < e.SPIT + 32 else part(n, "recover", (e.t - e.SPIT - 32) / 34.0))
		"call": return part(n, "call", e.t / 78.0)
		"crouch": return part(n, "crouch", e.t / float(e.JUMP))
		"vault": return one(n, "vault", 0 if e.vy < -120.0 else (1 if e.vy < 120.0 else 2))
		"windup": return part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.15, 1.0))
		"strike": return one(n, e.act, e.t / 3.0)
		"recover":
			if e.act == "fists" and e.t < e.rest - 26: return one(n, "fists", 4)
			return part(n, "recover", (e.t - (e.rest - 26 if e.act == "fists" else 0)) / 30.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 9.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", time / 10.0)

## The people of the library.
func _bookish(e, time: int, walked: float) -> int:
	var n: String = e.species
	var move: String = {"again": "back", "stroke": "big", "snap": "back", "press": "big", "pull": "back", "cap": "big"}.get(e.act, "")
	var up := "up" if move == "" else move + "_up"
	var hit := "hit" if move == "" else move
	match e.state:
		"windup": return part(n, up, minf(float(e.t) / e.windup * 1.2, 1.0))
		"strike": return one(n, hit, e.t / 2.4)
		"leap": return one(n, "leap", e.t / 5.0)
		"recover": return one(n, hit, 2.0 + e.t / 9.0) if e.t < e.rest * 0.6 else loop(n, "idle", time / 9.0)
		"write": return part(n, "write", e.t / float(e.WRITE + 40))
		"reads": return loop(n, "reads", (time + e.id * 13) / 13.0)
		"name": return part(n, "name", e.t / 96.0)
		"word": return loop(n, "word", e.t / 14.0)
		"needle": return part(n, "aim", e.t / 37.0) if e.t < 37 else one(n, "throw", (e.t - 37) / 5.0)
		"pull": return loop(n, "pull", e.t / 5.0)
		"snuff": return part(n, "snuff", e.t / 48.0)
		"fade": return part(n, "fade", e.t / float(e.FADE))
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 8.0)
		"dead": return one(n, "dead", e.t / 6.0)
	if n == "lector" and e.t < 20 and e.cooldown > 0 and absf(e.vx) < 30.0:
		return one(n, "wake", e.t / 5.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", (time + e.id * 7) / 9.0)

## The people of the cathedral.
func _holy(e, time: int, walked: float) -> int:
	var n: String = e.species
	var move: String = {"above": "big", "push": "shove", "fall": "big", "back": "back", "turn": "back", "answer": "answer"}.get(e.act, "")
	var up := "up" if move == "" else move + "_up"
	var hit := "hit" if move == "" else move
	if n == "thurifer" and move == "":
		hit = "round"
	match e.state:
		"windup":
			if move == "answer": return one(n, "answer", 0.0)
			if n == "votary": return part(n, "up", minf(float(e.t) / e.windup * 1.2, 1.0))
			return part(n, up, minf(float(e.t) / e.windup * 1.2, 1.0))
		"strike":
			if move == "answer": return one(n, "answer", 1.0 + e.t / 2.4)
			return loop(n, "round", e.t / 1.6) if hit == "round" else one(n, hit, e.t / 2.4)
		"recover":
			if hit == "round": return one(n, "round", 8.0 + e.t / 12.0) if e.t < 20 else loop(n, "idle", time / 9.0)
			return one(n, hit, (3.0 if move == "answer" else 2.0) + e.t / 9.0) if e.t < e.rest * 0.6 else loop(n, "idle", time / 9.0)
		"sing": return loop(n, "sing", (time + e.id * 13) / 9.0)
		"voice": return part(n, "voice", e.t / 72.0)
		"oath": return one(n, "oath", e.t / 7.0) if e.t < e.OATH - 14 else one(n, "oath", (e.OATH - e.t) / 3.0)
		"lances": return part(n, "cast", e.t / 104.0)
		"drinks": return part(n, "drinks", e.t / float(e.DRINKS + 26))
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 8.0)
		"dead": return one(n, "dead", e.t / 6.0)
	if absf(e.vx) > 5.0:
		return loop(n, "run" if n == "penitent" and absf(e.vx) > 105.0 else "walk", walked / look(e)[4])
	return loop(n, "idle", (time + e.id * 7) / 9.0)

func _choir(e, time: int, walked: float) -> int:
	var n := "choir"
	match e.state:
		"sleep": return loop(n, "sleep", time / 14.0)
		"wake": return part(n, "wake", e.t / 46.0) if e.t < 46 else (loop(n, "scream", e.t / 6.0) if e.t < 86 else loop(n, "idle", time / 9.0))
		"ring": return part(n, "ring", e.t / 40.0) if e.t < 40 else loop(n, "scream", e.t / 6.0)
		"chord": return part(n, "chord", e.t / 76.0)
		"scream": return one(n, "scream", e.t / 12.0) if e.t < 44 else (one(n, "scream", 4.0 + (e.t - 44) % 30 / 8.0) if e.t < 134 else loop(n, "idle", time / 9.0))
		"verses": return part(n, "verses", e.t / 110.0)
		"windup": return part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.15, 1.0))
		"strike": return one(n, e.act, e.t / 2.6)
		"recover":
			if e.act == "pound" and e.t < e.rest - 26: return one(n, "pound", 4)
			return part(n, "recover", (e.t - (e.rest - 26 if e.act == "pound" else 0)) / 34.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 7.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", time / 9.0)

## The First Voice.
func _first(e, time: int, walked: float) -> int:
	var n := "choir_again"
	match e.state:
		"note": return one(n, "note", e.t / float(e.HOLDS) * 5.0) if e.t < e.HOLDS else one(n, "note", 5.0 + (e.t - e.HOLDS) / 4.0)
		"breath": return loop(n, "breath", e.t / 10.0)
		"verses": return part(n, "verses", e.t / 80.0)
		"windup": return part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.15, 1.0))
		"strike": return loop(n, "glide", e.t / 4.0) if e.act == "glide" else one(n, e.act, e.t / 2.6)
		"recover": return one(n, e.act, 3) if e.t < e.rest - 30 else part(n, "recover", (e.t - e.rest + 30) / 30.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 9.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", time / 9.0)

func _archivist(e, time: int, walked: float) -> int:
	var n := "archivist"
	var act: String = "stamp" if e.act == "ring" else e.act # he strikes the bell with the same blow
	match e.state:
		"sleep": return loop(n, "sleep", time / 15.0)
		"wake": return part(n, "wake", e.t / 46.0) if e.t < 46 else (loop(n, "ring", e.t / 6.0) if e.t < 86 else loop(n, "idle", time / 9.0))
		"ring": return loop(n, "ring", e.t / 6.0) if e.t > 8 and e.t < 80 else loop(n, "idle", time / 9.0)
		"listen": return loop(n, "listen", e.t / 11.0)
		"maddened": return loop(n, "run", walked / 9.0)
		"write": return part(n, "write", e.t / 104.0)
		"books": return part(n, "books", e.t / 96.0)
		"name": return part(n, "name", e.t / 84.0)
		"windup": return part(n, act + "_up", minf(float(e.t) / e.windup * 1.15, 1.0))
		"strike": return one(n, act, e.t / 2.6)
		"recover":
			if act == "stamp" and e.t < e.rest - 26: return one(n, "stamp", 4)
			return part(n, "recover", (e.t - (e.rest - 26 if act == "stamp" else 0)) / 34.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 7.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", time / 9.0)

## What he wrote, all of it.
func _eyes(e, time: int, walked: float) -> int:
	var n := "archivist_again"
	match e.state:
		"gaze":
			if e.t < e.OPENS: return part(n, "gaze_up", e.t / float(e.OPENS))
			return loop(n, "gaze", e.t / 8.0) if e.t < e.OPENS + e.LOOKS else part(n, "gaze_end", (e.t - e.OPENS - e.LOOKS) / 36.0)
		"arms": return part(n, "arms", e.t / 100.0)
		"sink": return part(n, "sink", e.t / float(e.SINK))
		"under": return loop(n, "under", e.t / 6.0)
		"erupt":
			if e.t < e.RISES: return part(n, "erupt_up", e.t / float(e.RISES))
			return part(n, "erupt", (e.t - e.RISES) / 44.0) if e.t < e.RISES + 44 else loop(n, "idle", time / 9.0)
		"windup": return part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.15, 1.0))
		"strike": return one(n, e.act, e.t / 3.0)
		"recover":
			if e.act == "crash" and e.t < e.rest - 26: return one(n, "crash", 4)
			return part(n, "recover", (e.t - (e.rest - 26 if e.act == "crash" else 0)) / 30.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 9.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", time / 10.0)

func _gardener(e, time: int, walked: float) -> int:
	var n := "gardener"
	match e.state:
		"sleep": return loop(n, "sleep", time / 9.0)
		"wake": return part(n, "wake", e.t / 44.0) if e.t < 44 else (loop(n, "ring", e.t / 6.0) if e.t < 84 else loop(n, "idle", time / 9.0))
		"ring": return loop(n, "ring", e.t / 6.0) if e.t > 8 and e.t < 78 else loop(n, "idle", time / 9.0)
		"water": return one(n, "water", e.t / 40.0 * 5.0) if e.t < 40 else one(n, "water", 5.0 + (e.t - 40) / 14.0)
		"sow": return one(n, "sow", e.t / float(e.SOW) * 5.0) if e.t < e.SOW else one(n, "sow", 5.0 + (e.t - e.SOW) / 9.0)
		"dig": return one(n, "dig", e.t / float(e.DIG) * 5.0) if e.t < e.DIG else one(n, "dig", 5.0 + (e.t - e.DIG) / 14.0)
		"shake": return loop(n, "shake", e.t / 4.0)
		"throw":
			if e.t < e.THROW: return part(n, "throw_up", e.t / float(e.THROW - 4))
			return one(n, "throw", (e.t - e.THROW) / 4.0) if e.t < e.THROW + 12 else loop(n, "bare", time / 8.0)
		"rooted":
			if e.t < 26: return part(n, "root", e.t / 26.0)
			return loop(n, "rooted", time / 9.0) if e.t < e.ROOTED - 20 else part(n, "root", (e.ROOTED - e.t) / 20.0)
		"windup": return part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.15, 1.0))
		"strike": return one(n, e.act, e.t / 2.6)
		"recover":
			if e.act == "fell": return one(n, "fell", 3.0 + e.t / 12 % 2) if e.t < e.rest - 24 else part(n, "recover", 0.4 + (e.t - e.rest + 24) / 42.0)
			if e.act == "kick": return one(n, "kick", 3) if e.t < 10 else loop(n, "idle", time / 9.0)
			return part(n, "recover", e.t / 38.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 7.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", time / 9.0)

## What he became.
func _tree(e, time: int, walked: float) -> int:
	var n := "gardener_again"
	match e.state:
		"dig": return one(n, "dig", e.t / float(e.DIG) * 5.0) if e.t < e.DIG else one(n, "dig", 5.0 + (e.t - e.DIG) / 14.0)
		"shake": return loop(n, "shake", e.t / 4.0)
		"feast": return part(n, "feast_up", minf(1.0, e.t / float(e.FEAST - 5))) if e.t < e.FEAST - 2 else one(n, "feast", (e.t - e.FEAST + 2) / 3.5)
		"windup": return part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.15, 1.0))
		"strike": return one(n, e.act, e.t / 3.0)
		"recover":
			if e.act == "slam" and e.t < e.rest - 26: return one(n, "slam", 4)
			return part(n, "recover", (e.t - (e.rest - 26 if e.act == "slam" else 0)) / 30.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 9.0)
	return loop(n, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(n, "idle", time / 10.0)

## Bats, ravens, moths and lampreys: they have the same moves (art/blender/fly.py).
func _beast(e, time: int) -> int:
	var n: String = e.species
	match e.state:
		"idle": return loop(n, "idle", (time + e.id * 7) / 9.0)
		"windup": return part(n, "windup", e.t / float(e.windup))
		"beam": return part(n, "beam", e.t / float(e.BURNS + e.LONG + 22))
		"shed": return part(n, "shed", e.t / 40.0)
		"spit": return one(n, "spit", e.t / 11.0 if e.t < e.SPIT else 3.0)
		"leap":
			if n == "lamprey":
				return loop(n, "bite" if e.struck else "leap", e.t / 3.0)
			return loop(n, "shove" if n == "raven" and e.act == "shove" else "leap", e.t / 4.0)
		"hurt": return one(n, "hurt", e.t / 8.0)
		"open", "held": return loop(n, "open", e.t / 6.0)
		"dead": return one(n, "dead", e.t / 5.0)
	return loop(n, "fly", (time + e.id * 5) / (5.0 if n == "lamprey" else (2.6 if n == "bat" else 4.0)))

func _walk(e, walked: float, time: int) -> int:
	return loop(e.species, "walk", walked / look(e)[4]) if absf(e.vx) > 5.0 else loop(e.species, "idle", time / 9.0)

func _widow(e, time: int, walked: float) -> int:
	var n := "widow"
	match e.state:
		"sleep": return loop(n, "sleep", time / 20.0)
		"wake": return one(n, "roar", e.t / 5.0) if e.t < 25 else (one(n, "roar", 5 + e.t / 4 % 5) if e.t < 72 else loop(n, "idle", time / 9.0))
		"windup":
			var left: int = e.windup - e.phase * 3
			return part(n, "windup2", 1.0 - (left - e.t) / 22.0) if e.other else part(n, "windup", e.t / float(left))
		"strike": return one(n, "strike2" if e.other else "strike", e.t / 2.4)
		"recover": return one(n, "recover", e.t / 7.0) if e.t < 42 else loop(n, "idle", time / 9.0)
		"web": return one(n, "web", e.t / 5.4)
		"spit": return one(n, "spit", e.t / 8.2)
		"snare": return one(n, "spit", e.t / 8.8)
		"lay": return one(n, "lay", e.t / 7.0)
		"ready": return part(n, "rush_ready", e.t / 40.0)
		"rush": return loop(n, "rush", e.t / 2.6)
		"kick": return part(n, "kick", e.t / 51.0)
		"open", "held": return one(n, "crash", e.t / 6.0) if e.t < 24 and e.open_ticks == 135 and e.state == "open" else loop(n, "open", e.t / 8.0)
		"hurt": return loop(n, "crash", 2.0 + e.t / 12.0 if e.t < 24 else 3.0)
		"crouch": return part(n, "crouch", e.t / 30.0)
		"up": return one(n, "up", e.t / 6.0)
		"fall": return loop(n, "fall", time / 4.0)
		"ceiling":
			for s: int in e.SILK_AT:
				if e.t > s - 16 and e.t < s + 14:
					return part(n, "hang_web", (e.t - s + 16) / 30.0)
			return loop(n, "hang", walked / 4.0 if absf(e.vx) > 5.0 else time / 12.0)
		"drop": return loop(n, "hang", time / 2.0)
		"dead": return one(n, "dead", e.t / 7.0)
	return _walk(e, walked, time)

func _abbot(e, time: int, walked: float) -> int:
	var n := "abbot"
	match e.state:
		"sleep": return loop(n, "sleep", time / 16.0)
		"wake": return one(n, "wake", e.t / 7.0) if e.t < 40 else (loop(n, "sing", e.t / 6.0) if e.t < 78 else loop(n, "idle", time / 9.0))
		"ring": return loop(n, "sing", e.t / 7.0) if e.t > 8 and e.t < 76 else loop(n, "idle", time / 9.0)
		"verse": return loop(n, "sing", e.t / 7.0)
		"count": return loop(n, "call" if e.t > e.COUNT[2] - 12 else "sing", e.t / 6.0)
		"walk": return loop(n, "call", e.t / 7.0)
		"hands": return loop(n, "call", e.t / 6.0) if e.t < 78 else loop(n, "idle", time / 9.0)
		"souls": return part(n, "souls", e.t / 62.0)
		"sink": return part(n, "sink", e.t / 40.0)
		"under", "surge": return one(n, "sink", 6)
		"rise": return one(n, "rise", e.t / 4.0 if e.t < 12 else 2.0 + (e.t - 12) / 9.0)
		"windup":
			var k: float = float(e.t) / e.windup
			return part(n, {"swing": "windup", "back": "back_up", "chain": "chain_up", "push": "push_up", "circle": "circle_up"}[e.act], minf(k * 1.25, 1.0))
		"strike":
			if e.act == "circle": return loop(n, "circle", e.t / 2.4)
			return one(n, {"swing": "strike", "back": "back", "chain": "chain", "push": "push"}[e.act], e.t / 2.6)
		"recover":
			var rest: int = e.ATTACKS[e.act].rest
			if e.act == "chain": return one(n, "chain", 3.0 + e.t / 11.0) if e.t < rest - 16 else part(n, "recover", 0.45 + (e.t - rest + 16) / 30.0)
			if e.act == "push": return one(n, "push", 3) if e.t < 12 else part(n, "recover", 0.4 + e.t / 60.0)
			return part(n, "recover", e.t / 38.0)
		"open": return loop(n, "cough", e.t / 8.0) if e.verse and e.open_ticks == 120 or e.open_ticks == 130 else loop(n, "open", e.t / 9.0)
		"held": return loop(n, "open", time / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 7.0)
	return _walk(e, walked, time)

func _gristle(e, time: int, walked: float) -> int:
	var n := "gristle"
	match e.state:
		"sleep": return loop(n, "stir", time / 12.0)
		"wake": return one(n, "wake", e.t / 8.0) if e.t < 40 else (loop(n, "call", e.t / 6.0) if e.t < 80 else loop(n, "idle", time / 9.0))
		"ring":
			if e.phase == 2: return one(n, "pour", e.t / 9.0) if e.t < 80 else loop(n, "idle", time / 9.0)
			return loop(n, "call", e.t / 7.0) if e.t > 8 and e.t < 76 else loop(n, "idle", time / 9.0)
		"call": return loop(n, "call", e.t / 6.0)
		"eat": return one(n, "eat", e.t / 6.0) if e.t < 12 else (loop(n, "eat", 2.0 + e.t / 9 % 2) if e.t < 66 else one(n, "eat", 4.0 + (e.t - 66) / 9.0))
		"coal": return part(n, "hook_up", e.t / 34.0) if e.t < 38 else one(n, "hook", (e.t - 38) / 7.0)
		"hook": return part(n, "hook_up", e.t / 34.0) if e.t < 38 else one(n, "hook", (e.t - 38) / 7.0)
		"pull": return one(n, "hook", 1)
		"throw":
			if e.t < e.THROW: return one(n, "throw", e.t / 7.0)
			return one(n, "throw", 4.0 + (e.t - e.THROW) / 5.0) if e.t < e.THROW + 10 else loop(n, "bare", time / 8.0)
		"crouch": return part(n, "crouch", e.t / 26.0)
		"flop": return one(n, "leap", e.t / 11.0)
		"flat": return one(n, "land", e.t / 11.0)
		"reach": return part(n, "grab_up", e.t / 30.0) if e.t < e.GRAB else (one(n, "grab", (e.t - e.GRAB) / 3.0) if e.t < e.GRAB + 24 else part(n, "bare", 0.0))
		"bite": return loop(n, "chew", (e.t % 34) / 34.0 * 6.0)
		"gulp": return part(n, "breathe_up", e.t / 36.0)
		"breathe": return loop(n, "breathe", e.t / 4.0)
		"windup": return part(n, {"slice": "slice_up", "back": "back_up", "chop": "chop_up", "ladle": "ladle_up", "kick": "kick_up"}[e.act], minf(float(e.t) / e.windup * 1.2, 1.0))
		"strike": return one(n, e.act, e.t / 2.6)
		"recover":
			if e.act == "chop": return one(n, "chop", 3.0 + e.t / 10 % 3) if e.t < e.rest - 20 else part(n, "recover", 0.5 + (e.t - e.rest + 20) / 40.0)
			if e.act == "ladle": return one(n, "ladle", 3.0 + e.t / 10.0) if e.t < 28 else loop(n, "idle", time / 9.0)
			if e.act == "kick": return one(n, "kick", 3) if e.t < 10 else loop(n, "idle", time / 9.0)
			return part(n, "recover", e.t / 38.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 7.0)
	return _walk(e, walked, time)

func _captain(e, time: int, walked: float) -> int:
	var n := "captain"
	match e.state:
		"sleep": return loop(n, "kneel", time / 14.0)
		"wake": return one(n, "wake", e.t / 7.0) if e.t < 42 else (loop(n, "ring", e.t / 6.0) if e.t < 86 else loop(n, "idle", time / 9.0))
		"ring":
			if e.phase == 3: return one(n, "plant", e.t / 11.5) if e.t < 74 else loop(n, "idle", time / 9.0)
			return loop(n, "ring", e.t / 7.0) if e.t > 8 and e.t < 80 else loop(n, "idle", time / 9.0)
		"call": return loop(n, "ring", e.t / 6.0) if e.t < 50 else loop(n, "idle", time / 9.0)
		"shout": return part(n, "shout_up", e.t / 28.0) if e.t < e.SHOUT else (one(n, "shout", (e.t - e.SHOUT) / 4.0) if e.t < 60 else loop(n, "idle", time / 9.0))
		"hop": return part(n, "hop", e.t / 26.0)
		"soar": return part(n, "ready", e.t / 18.0) if e.t < 18 else (one(n, "hop", 1) if e.t < e.SOAR - 8 else one(n, "fell_up", 5))
		"march": return part(n, "shout_up", e.t / 28.0) if e.t < 30 else (one(n, "shout", (e.t - 30) / 4.0) if e.t < 62 else loop(n, "idle", time / 9.0))
		"ready": return part(n, "ready", e.t / float(e.READY - 6))
		"charge": return loop(n, "charge", e.t / 3.0)
		"bowl":
			if e.t < e.BOWL: return part(n, "bowl_up", e.t / 28.0)
			return one(n, "bowl", (e.t - e.BOWL) / 5.0) if e.t < e.BOWL + 22 else loop(n, "wait", time / 9.0)
		"windup": return part(n, {"one": "slice_up", "two": "back_up", "three": "slice_up", "four": "turn_up", "slice": "slice_up", "back": "back_up", "turn": "turn_up", "fell": "fell_up", "kick": "kick_up"}[e.act], minf(float(e.t) / e.windup * 1.2, 1.0))
		"strike": return one(n, {"one": "slice", "two": "back", "three": "slice", "four": "turn"}.get(e.act, e.act), e.t / (1.4 if e.act in ["turn", "four"] else 2.6))
		"recover":
			if e.act == "fell": return one(n, "fell", 3.0 + e.t / 12 % 2) if e.t < e.rest - 24 else part(n, "recover", 0.4 + (e.t - e.rest + 24) / 42.0)
			if e.act in ["turn", "four"]: return one(n, "turn", 6.0 + e.t / 12.0) if e.t < 24 else loop(n, "idle", time / 9.0)
			if e.act == "kick": return one(n, "kick", 3) if e.t < 10 else loop(n, "idle", time / 9.0)
			return part(n, "recover", e.t / 38.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 7.0)
	return _walk(e, walked, time)

func _faceless(e, time: int, walked: float) -> int:
	var n := "faceless"
	match e.state:
		"shed": return part(n, "rise", (e.t - 52) / 50.0) if e.phase == 2 else loop(n, "mend", e.t / 6.0)
		"enter": return part(n, "enter", e.t / 26.0)
		"mend", "recall": return loop(n, "mend", e.t / 8.0)
		"fan": return part(n, "fan_up", e.t / float(e.FAN)) if e.t < e.FAN else one(n, "fan", (e.t - e.FAN) % 22 / 4.0)
		"windup": return part(n, e.act + "_up", minf(float(e.t) / e.windup * 1.2, 1.0))
		"strike": return one(n, e.act, e.t / 2.6)
		"recover":
			if e.act in ["spike", "rip", "out"] and e.t < e.rest - 26: return one(n, e.act, 3.0 + e.t / 10 % 2)
			return part(n, "recover", e.t / 38.0 if not e.act in ["spike", "rip", "out"] else 0.3 + (e.t - e.rest + 26) / 38.0)
		"open", "held": return loop(n, "open", e.t / 9.0)
		"hurt": return one(n, "hurt", e.t / 9.0)
		"dead": return one(n, "dead", e.t / 8.0)
	return _walk(e, walked, time)

## The light a boss carries, in the drawing it shows now.
func lamp(e, drawing: int) -> Vector2:
	var all: Array = Anims.OF[sheet(e)].lights
	var at: Array = all[mini(drawing, all.size() - 1)]
	return Vector2(at[0] * e.facing, at[1])

## A drawing of a boss as a ghost.
func _ghost(on: CanvasItem, species: String, drawing: int, at: Vector2, facing: int, tone: Color) -> void:
	var a: Dictionary = Anims.OF[species]
	if not sheets.has(species): # keep it: a picture that is loaded while drawing is gone before it is shown
		sheets[species] = load("res://assets/sprites/%s.png" % species)
	var tex: Texture2D = sheets[species]
	var size := Vector2(tex.get_width() / a.cols, tex.get_height() / a.rows)
	on.draw_set_transform(at, 0.0, Vector2(facing, 1.0))
	on.draw_texture_rect_region(tex, Rect2(-a.foot, size), Rect2(Vector2(drawing % int(a.cols), drawing / int(a.cols)) * size, size), tone)
	on.draw_set_transform(Vector2.ZERO)

## Pictures and sounds of what they do. Returns true if it knew the event.
func event(e: Dictionary) -> bool:
	match e.type:
		"falls": # the bar goes, the music stops. It looks like the end
			Sound.at("falls", e.x, e.y)
			main._burst(e.x, e.y, 40, main._blood(e.who).darkened(0.2), 150)
			main.service.flasks = main.world.player.flasks
			main.shake = 9.0
			main.ui.boss = null
			main.ui.big(Rules.BOSSES[e.who.species].dead if e.who.species != "king" else "The gravedigger is dead", "", 110, main.UI.GOLD)
		"gets_up":
			Sound.play("gets_up")
			main.rumble(1.0, 1.2)
			main.flare = 2.0
			main.ui.boss = e.who
			main.ui.big(e.who.title(), Rules.BOSSES[e.who.species].again, 130)
		"counts":
			Sound.at("count_" + ["one", "two", "three"][int(e.value) - 1], e.x, 150.0)
			main.shake = maxf(main.shake, 2.0 + e.value)
			if e.value == 1.0:
				main.ui.toast("Do not stand in the water at three", main.UI.DIM)
		"lightning":
			Sound.at("lightning", e.x, e.y)
			bolts.append([e.x, e.y, 0])
			main.rumble(1.0, 0.4)
			main.shake = 10.0
			main.flare = 2.6
		"remembers":
			Sound.at("remembers", e.x, e.y)
			main._burst(e.x, e.y, 26, Color("a9d6e6") if not main.world.level.has("graves") else GHOST, 90)
		"memory_strikes":
			Sound.at("memory_strikes", e.x, e.y, 0.0, [1.15, 1.3, 0.8, 1.0, 1.1, 0.7][int(e.value)])
			main._burst(e.x, e.y + 24.0, 26, Color("a9d6e6"), 180)
			main.shake = maxf(main.shake, 6.0)
		"web_shot":
			Sound.at("web_shot", e.x, e.y)
			main._burst(e.x, e.y, 14, THREAD, 100)
		"web_land":
			Sound.at("web_land", e.x, e.y, -3.0)
			main._burst(e.x, e.y, 10, THREAD, 70)
		"web_cut":
			Sound.at("web_cut", e.x, e.y)
			main._burst(e.x, e.y, 22, THREAD, 110)
		"web_pull":
			Sound.at("web_cut", e.x, e.y, -9.0, 1.35)
			main._burst(e.x, e.y, 4, THREAD, 70)
			main.shake = maxf(main.shake, 2.0)
		"wrapped":
			Sound.at("web_wrap", e.x, e.y)
			main._burst(e.x, e.y, 24, THREAD, 90)
			main.rumble(0.8, 0.3)
			main.shake = maxf(main.shake, 5.0)
		"souls":
			Sound.at("souls", e.x, e.y)
			main._burst(e.x, e.y, 40, GHOST, 130)
		"soul_go":
			Sound.at("soul_go", e.x, e.y)
			main._burst(e.x, e.y, 8, GHOST, 60)
		"soul_back":
			Sound.at("soul_back", e.x, e.y)
			main._burst(e.x, e.y, 20, GHOST, 150)
			main.shake = maxf(main.shake, 3.0)
		"soul_burst":
			Sound.at("soul_burst", e.x, e.y)
			main._burst(e.x, e.y, 34, GHOST, 160)
			main.shake = maxf(main.shake, 4.0)
		"cleaver_turns":
			Sound.at("cleaver_turns", e.x, e.y)
		"caught":
			Sound.at("clink", e.x, e.y)
			main._burst(e.x, e.y, 8, Color("e8c65a"), 90)
		"quake":
			Sound.at("quake", e.x, e.y)
			main._burst(e.x - 30.0, e.y, 26, Color("6b6270"), 150)
			main._burst(e.x + 30.0, e.y, 26, Color("6b6270"), 150)
			main.rumble(1.0, 0.45)
			main.shake = 12.0
		"ham_falls":
			Sound.at("ham_falls", e.x, 150.0)
			main._burst(e.x, 44.0, 6, Color("6b6270"), 40)
		"ham_lands":
			Sound.at("ham_lands", e.x, e.y)
			main._burst(e.x, e.y - 4.0, 22, Color("7a1c1a"), 140)
			main.shake = maxf(main.shake, 3.0)
			if e.get("value", 0.0) != 1.0: # the heads of the gardens leave dust (view/garden_view.gd)
				hams.append([e.x, 0])
		"flames":
			Sound.at("flames", e.x, e.y)
			main.shake = maxf(main.shake, 6.0)
			main.flare = 2.0
		"grabbed":
			Sound.at("snicker", e.x, e.y, 2.0, 0.8)
			main.ui.toast("She has you! Break free before she bites", main.UI.RED)
			main.shake = maxf(main.shake, 5.0)
		"broke_free":
			Sound.at("guard_broken", e.x, e.y, -2.0, 1.2)
			main._burst(e.x, e.y, 26, Color("a3262a"), 140)
			main.shake = maxf(main.shake, 5.0)
		"echo":
			Sound.at("echo", e.x, e.y)
		"lunge":
			Sound.at("swing_big", e.x, e.y, 1.0, 0.8)
		"scratch":
			Sound.at("scrape", e.x, e.y, -5.0, 1.3)
			main._burst(e.x, Levels.GROUND, 6, Color("6b6270"), 90)
		"crash":
			Sound.at("guard_broken", e.x, e.y, 2.0, 0.7)
			main._burst(e.x, e.y, 34, Color("6b6270"), 190)
			main.rumble(1.0, 0.4)
			main.shake = 11.0
		_:
			return false
	return true

## What lies on the floor and flies through the air. Returns true if it knew the shot.
func shot(on: CanvasItem, s: Dictionary, time: int) -> bool:
	if s.kind == "snare": # a thread from her to its tip
		on.draw_set_transform(Vector2.ZERO)
		var from := Vector2(s.by.x + s.by.facing * 52.0, s.by.y - 26.0)
		var tip := Vector2(s.x, s.y)
		for i in 3:
			var points := PackedVector2Array()
			for k in 13:
				var t := k / 12.0
				points.append(from.lerp(tip, t) + Vector2(0, sin(t * PI) * 5.0 * sin(time * 0.9 + i * 2.1) + (i - 1) * 2.0 * (1.0 - t)))
			on.draw_polyline(points, Color(THREAD, 0.9 - i * 0.22), 1.0)
		on.draw_set_transform(tip, 0.0, Vector2(signf(s.vx), 1.0))
		on.draw_texture_rect_region(SILK, Rect2(-28, -30, 56, 60), Rect2(time / 3 % 4 * 56, 0, 56, 60))
		return true
	if s.kind == "cleaver":
		for i in 3: # it leaves a shine behind
			on.draw_set_transform(Vector2(s.x - s.vx * 0.016 * i, s.y), (time - i * 2) * 0.42 * s.way)
			on.draw_texture_rect_region(THINGS, Rect2(-36, -36, 72, 72), Rect2(0, 0, 72, 72), Color(0.95, 0.93, 0.95, [1.0, 0.28, 0.12][i]))
		return true
	if s.kind == "ham":
		var near := clampf(1.0 - s.wait / 60.0, 0.0, 1.0)
		on.draw_set_transform(Vector2(s.x, Levels.GROUND + 1.0), 0.0, Vector2(1.0, 0.2))
		on.draw_circle(Vector2.ZERO, 8.0 + 10.0 * near, Color(0.05, 0.0, 0.0, 0.25 + 0.4 * near))
		on.draw_arc(Vector2.ZERO, 20.0, 0.0, TAU, 24, Color(1.0, 0.3, 0.2, 0.3 + 0.5 * near), 1.5)
		on.draw_set_transform(Vector2(s.x + (sin(time * 1.3) * 1.5 if s.wait > 0 else 0.0), s.y - 18.0), 0.0 if s.wait > 0 else s.vy * 0.0006)
		on.draw_texture_rect_region(THINGS, Rect2(-36, -36, 72, 72), Rect2(72, 0, 72, 72), Color(0.86, 0.8, 0.76))
		return true
	if s.kind == "soul":
		var way := Vector2(s.vx, s.vy) if s.wait == 0 else Vector2(-sin(s.a) * 62.0, cos(s.a) * 26.0)
		var near: bool = s.wait > 0 and s.wait < 26 # it wakes up before it flies
		on.draw_set_transform(Vector2(s.x, s.y))
		for c: Array in [[17.0, 0.07], [11.0, 0.13]]:
			on.draw_circle(Vector2.ZERO, c[0] + (4.0 * sin(time * 0.9) if near else sin(time * 0.2)), Color(GHOST, c[1] * (2.2 if near else 1.0)))
		on.draw_set_transform(Vector2(s.x, s.y), way.angle() if way.x >= 0.0 else way.angle() + PI, Vector2(1.0 if way.x >= 0.0 else -1.0, 1.0))
		on.draw_texture_rect_region(SOUL, Rect2(-28, -12, 40, 24), Rect2(time / 4 % 6 * 40, 0, 40, 24), Color(1.0, 0.75, 0.6) if near and time / 3 % 2 else Color.WHITE)
		if s.wait == 0 and time % 2 == 0:
			main.particles.append([s.x + randf_range(-4, 4), s.y + randf_range(-4, 4), 0.0, randf_range(-0.2, 0.2), GHOST, randi_range(12, 34), 0.0])
		return true
	if s.kind == "web":
		on.draw_set_transform(Vector2(s.x, s.y), atan2(s.vy, s.vx))
		on.draw_texture_rect_region(SILK, Rect2(-28, -30, 56, 60), Rect2(time / 4 % 4 * 56, 0, 56, 60))
		if s.vy > 0.0: # where it will land
			on.draw_set_transform(Vector2(s.x + s.vx * 0.2, Levels.GROUND + 1.0), 0.0, Vector2(1.0, 0.14))
			on.draw_circle(Vector2.ZERO, 30.0, Color(0.02, 0.0, 0.02, 0.5))
		return true
	return false

func draw(on: CanvasItem, time: int) -> void:
	on.draw_set_transform(Vector2.ZERO)
	for q: Dictionary in main.world.webs.list:
		var f: int = mini(2, q.age / 4) if q.age < 12 else 3 + (time / 40 + int(q.x)) % 2
		var on_it: bool = main.world.player.stuck == q and absf(main.world.player.vx) > 4.0
		on.draw_texture_rect_region(WEBS, Rect2(q.x - 52 + (sin(time * 1.7) if on_it else 0.0), q.y - 29, 104, 40), Rect2(f * 104, 0, 104, 40), Color(0.86, 0.83, 0.86, minf(1.0, q.left / 60.0)))
	for h: Array in hams:
		h[1] += 1
		for i in 2:
			on.draw_texture_rect_region(THINGS, Rect2(h[0] - 36 + (i * 2 - 1) * mini(h[1], 9), Levels.GROUND - 64, 72, 72), Rect2(144 + i * 72, 0, 72, 72), Color(0.8, 0.74, 0.7, clampf((240 - h[1]) / 60.0, 0.0, 1.0)))
	hams = hams.filter(func(h): return h[1] < 240)
	for e in main.world.enemies:
		if e.species == "gristle" and e.state == "breathe":
			var from: Vector2 = Vector2(e.x, e.y) + lamp(e, _gristle(e, time, 0.0)) + Vector2(e.facing * 5.0, 0.0)
			var long := clampf(e.flame() - 40.0 + 8.0, 20.0, 176.0)
			on.draw_set_transform(from, 0.0, Vector2(e.facing, 1.0))
			on.draw_texture_rect_region(BREATH, Rect2(-8, -16, long, 112), Rect2(time / 3 % 6 * 176, 0, 176, 112), Color(1, 1, 1, clampf((e.FLAME - e.t) / 8.0, 0.0, 1.0)))
			on.draw_set_transform(Vector2.ZERO)
			for i in 3:
				main.particles.append([from.x + e.facing * randf_range(30.0, long), e.y - randf_range(2, 26), e.facing * randf_range(0.2, 1.4), randf_range(-1.6, -0.4), [Color("f7a83c"), Color("e8782a"), Color("fdd467")][i], randi_range(12, 30), 0.0])
		if e.species == "abbot":
			for g: Dictionary in e.echoes.filter(func(q): return q.t >= 0): # the ghost stands where he stood, and lifts its arm
				var up: String = {"swing": "windup", "back": "back_up", "chain": "chain_up"}[g.act]
				var hit: String = {"swing": "strike", "back": "back", "chain": "chain"}[g.act]
				var f: int = part("abbot", up, g.t / 40.0) if g.t < e.ECHO else one("abbot", hit, (g.t - e.ECHO) / 2.6)
				_ghost(on, "abbot", f, Vector2(g.x, e.y), g.facing, Color(0.35, 1.5, 1.15, (0.12 + 0.5 * g.t / e.ECHO) if g.t < e.ECHO else 0.62 * (1.0 - (g.t - e.ECHO) / 22.0)))
			_counting(on, e, time)
		if e.species == "captain" and e.state == "soar" and e.t > 18: # his shadow follows the hero, then it stays
			_mark(on, e.x, 62.0, clampf((e.t - 18) / float(e.SOAR - 18), 0.0, 1.0), e.t > e.SOAR - 30)
		if e.species == "faceless":
			for g: Dictionary in e.past:
				_memory(on, g, e.PAST[g.who][0], time)
		if e.get("phase") == 4 and e.alive() and not e.state in ["under", "surge", "inside", "soar"]:
			_specks(e)
		if e.species == "widow" and e.state in ["up", "gone", "drop", "ceiling"] and e.climb_wait > 0 and (e.state == "ceiling" or e.state == "up" and e.climb): # the thread she climbs
			on.draw_line(Vector2(e.x - e.facing * 70.0, 32.0), Vector2(e.x - e.facing * 62.0, e.y - (150.0 if e.state == "ceiling" else 60.0)), Color(THREAD, 0.7), 1.0)

## Where something heavy comes down. Red: it is too late to follow you.
func _mark(on: CanvasItem, x: float, wide: float, k: float, red: bool) -> void:
	on.draw_set_transform(Vector2(x, Levels.GROUND + 1.0), 0.0, Vector2(1.0, 0.11))
	on.draw_circle(Vector2.ZERO, wide * (0.3 + 0.7 * k), Color(0.02, 0.0, 0.02, 0.35 + 0.4 * k))
	if red:
		on.draw_arc(Vector2.ZERO, wide, 0.0, TAU, 40, Color(0.88, 0.25, 0.18, 0.9), 5.0)
	on.draw_set_transform(Vector2.ZERO)

## What falls off a body that should not stand.
func _specks(e) -> void:
	if randf() > (0.45 if e.species != "king" else 0.14):
		return
	var c: Color = {"abbot": GHOST, "gristle": Color("f7a83c"), "captain": Color("cf4238"), "faceless": Color("e8c65a"), "gardener": Color("d3ac5c"), "chained": Color("f7a83c"), "archivist": Color("6a55b0"), "choir": Color("ffe9c4"), "king": Color("ffab52")}[e.species]
	main.particles.append([e.x + randf_range(-20, 20), e.y - randf_range(8, e.h), randf_range(-0.2, 0.2), randf_range(-0.9, -0.2), c, randi_range(18, 44), 0.0])

## One, two, three. The water fills with light, and at three it strikes.
func _counting(on: CanvasItem, e, time: int) -> void:
	var y: float = Levels.GROUND - e.depth
	if e.state == "count":
		var n: int = e.COUNT.filter(func(c): return e.t >= c).size()
		var k := clampf(e.t / float(e.COUNT[2]), 0.0, 1.0)
		for b: Dictionary in main.world.level.get("basins", []):
			on.draw_rect(Rect2(b.x, y, b.w, e.depth), Color(GHOST, 0.05 + 0.2 * k * k + (0.05 * sin(time * 0.8) if n == 2 else 0.0)))
			on.draw_rect(Rect2(b.x, y, b.w, 1.0), Color(GHOST, 0.3 + 0.6 * k))
		if n > 0:
			var since: int = e.t - e.COUNT[n - 1]
			var fade := clampf(1.0 - (since - 34) / 16.0, 0.0, 1.0)
			Text.draw(on, e.x, e.y - 178.0 - minf(since, 8.0), ["I", "II", "III"][n - 1], Color(GHOST if n < 3 else Color("eafff6"), fade), Text.HUGE, 1)
	for b: Array in bolts:
		b[2] += 1
		var a: float = 1.0 - b[2] / 24.0
		for q: Dictionary in main.world.level.get("basins", []):
			on.draw_rect(Rect2(q.x, b[1], q.w, Levels.GROUND - b[1]), Color(0.8, 1.0, 0.92, 0.7 * a))
			for i in 3: # it runs over the water
				var points := PackedVector2Array()
				var x: float = q.x
				while x <= q.x + q.w:
					points.append(Vector2(x, b[1] - 3.0 + randf_range(-9.0, 6.0)))
					x += 13.0
				if points.size() > 1:
					on.draw_polyline(points, Color(0.85, 1.0, 0.95, a * (1.0 - i * 0.25)), 1.0)
	bolts = bolts.filter(func(b): return b[2] < 24)

## A dead boss that the Faceless remembers: made of cold glass, and gone after one blow.
func _memory(on: CanvasItem, g: Dictionary, hit: int, time: int, color := MEMORY) -> void:
	var ground: float = Levels.GROUND
	var at := Vector2(g.x, ground)
	var since: int = g.t - hit
	var k := clampf(g.t / float(hit), 0.0, 1.0)
	var f := 0
	match g.who:
		"widow":
			_mark(on, g.x, 52.0, k, g.t > hit - 14)
			if since < -14:
				f = loop("widow", "hang", time / 6.0)
				at.y = 232.0 - 90.0 * (1.0 - minf(1.0, g.t / 20.0))
			elif since < 0:
				f = loop("widow", "fall", time / 4.0)
				at.y = lerpf(ground - 150.0, ground, 1.0 + since / 14.0)
			else:
				f = one("widow", "land", since / 4.0)
		"abbot":
			f = part("abbot", "windup", k * 1.1) if since < 0 else one("abbot", "strike", since / 2.6)
		"gristle":
			_mark(on, g.x, 64.0, k, g.t > hit - 26)
			if since < -26:
				f = part("gristle", "crouch", g.t / float(hit - 26))
			elif since < 0:
				f = one("gristle", "leap", (since + 26) / 9.0)
				at.y -= 88.0 * sin(PI * (since + 26) / 26.0)
			else:
				f = one("gristle", "land", since / 7.0)
		"captain":
			f = part("captain", "ready", k) if since < 0 else loop("captain", "charge", g.t / 3.0)
			if since < 0: # the way he will run
				on.draw_rect(Rect2(minf(g.x, g.x + g.facing * 900.0), ground - 1.0, 900.0, 2.0), Color(0.88, 0.25, 0.18, 0.15 + 0.5 * k))
	var a: float = 0.12 + 0.6 * k if since < 0 else 0.8 * clampf(1.0 - (since - (52 if g.who == "captain" else 6)) / 22.0, 0.0, 1.0)
	_ghost(on, g.who, f, at, g.facing, Color(color, a))

## Over the hero: the silk around him, and what to do.
func over(on: CanvasItem, at: Vector2, time: int) -> void:
	var p = main.world.player
	if p.state != "webbed":
		return
	var pull: bool = p.silk % 5 < 3
	on.draw_set_transform(Vector2(at.x, at.y), 0.0, Vector2(p.facing, 1.0))
	if p.jaws == null and not main.court.buried(on, at): on.draw_texture_rect_region(SILK, Rect2(-28, -54, 56, 60), Rect2((4 + (time / 4 % 3 if pull else 0)) * 56, 0, 56, 60), Color(0.9, 0.87, 0.9))
	on.draw_set_transform(Vector2.ZERO)
	var w := 34.0
	on.draw_rect(Rect2(at.x - w * 0.5 - 1, at.y - 66, w + 2, 5), Color("0b090d"))
	on.draw_rect(Rect2(at.x - w * 0.5, at.y - 65, ceilf(w * clampf(p.silk / float(Player.WRAPPED), 0.0, 1.0)), 3), THREAD)
	Text.draw(on, at.x, at.y - 82, "Press keys fast to break free", Color("eeb76e") if time / 8 % 2 else Color("fdf0b6"), Text.BOLD, 1)
