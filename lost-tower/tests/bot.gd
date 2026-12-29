extends RefCounted
## A simple player: walks to the nearest enemy, hits it, and answers attacks it notices.
## style: how it answers them. roll, block (rolls when it is short of stamina) or parry.

const P := preload("res://sim/player_sim.gd")
const Rules := preload("res://sim/rules.gd")
const HIDDEN := ["hang", "buried", "sleep", "gone", "up", "under", "surge", "inside", "born", "fallen", "rises", "buried", "stand", "reads", "fade"]
var react := 12 # ticks before it notices an attack
var last := 0
var style := "block"

func danger(e, p) -> bool:
	var near := absf(e.x - p.x)
	if e.flies:
		var left: int = maxi(e.contact_in(p), e.danger_in(p))
		return left >= 0 and left < 13 and Vector2(e.x - p.x, e.y - p.y).length() < 200.0
	if e.species == "wretch" and (p.x - e.x) * e.facing < -4.0: # it claws at the empty air
		return false
	if e.species == "drowned" and e.state == "windup" and e.act == "up":
		return near < 60.0 and e.t >= 33
	if e.species == "abbot" and e.state == "strike" and e.act == "circle":
		return near < 132.0 and e.t >= 20 and e.t < 34
	if e.species == "scullion" and style == "roll": # rolls cost breath: only away from what can reach it
		if e.state == "throw" or near > e.blow(e.act if e.act != "" else "stab").reach + 26.0:
			return false
	if e.species == "faceless" and e.memory_in(p) >= 0 and e.memory_in(p) < 9:
		return true
	if e.species == "choir":
		if e.state in ["note", "verses", "chord", "scream", "breath"]:
			return false
		if e.state == "strike":
			return near < e.blow(e.act).reach + 10.0 and e.t < 3
		if e.state == "windup":
			return near < e.blow(e.act).reach + 40.0 and e.t >= maxi(react, e.windup - 5)
	if e.species == "thurifer" and e.state == "windup":
		return near < e.blow(e.act).reach + 26.0 and near >= e.blow(e.act).get("hollow", 0.0) - 4.0 and e.t >= maxi(react, e.windup - 5)
	if e.species == "bishop" and e.state == "lances":
		return false # it jumps
	if e.species == "gardener":
		var left: int = e.danger_in(p)
		if e.state in ["feast", "throw"]:
			return left >= 0 and left < 9 and near < 170.0
		if e.state == "windup":
			return near < 210.0 and e.t >= maxi(react, e.windup - 5)
	if e.species == "chained":
		var left: int = e.danger_in(p)
		if e.state in ["whirl", "spit", "vault"]:
			return left >= 0 and left < 9 and near < 190.0
		if e.state in ["burst", "call", "drag", "anvil", "crouch"]:
			return false
		if e.state == "windup":
			return near < e.blow(e.act).reach + 40.0 and e.t >= maxi(react, e.windup - 5)
	if e.species == "bellows" and e.state == "breathe":
		return near < e.reach() and (p.x - e.x) * e.facing > 0.0 and e.t > e.DRAW - 9 and e.t < e.DRAW + 30
	if e.species == "thrall":
		if e.state == "throw" and e.t <= e.WHIRLS:
			return near < 90.0 and e.t > e.WHIRLS - 8 and (p.x - e.x) * e.facing > 0.0
		if e.state == "throw":
			return false
	if e.species == "king":
		var m: int = e.memory_in(p)
		if m >= 0 and m < 9:
			return true
		if e.state in ["fall", "sink"]:
			return e.danger_in(p) >= 0 and e.danger_in(p) < 7
		if e.state == "windup":
			return near < e.blow(e.act).reach + 20.0 and e.t >= maxi(react, e.windup - 5) and e.blow(e.act).kind != "wave" and (e.blow(e.act).both or (p.x - e.x) * e.facing > -8.0)
		return false
	match e.state:
		"soar": return near < 90.0 and e.t >= e.SOAR - 10
		"windup": return near < 130.0 and e.t >= maxi(react, e.windup - 5 - (9 if e.species == "widow" else 0))
		"leap": return near < 130.0 and e.t < 4
		"raise": return near < 100.0 and e.t >= 28
		"rush", "dash": return near < 110.0 and (p.x - e.x) * e.facing > 0.0
		"fall": return near < 100.0
		"kick": return near < 120.0 and e.t >= 20 and e.t < 34 and (p.x - e.x) * e.facing < 0.0
		"bash": return near < 60.0 and e.t >= 10
		"flop": return near < 110.0 and e.vy > 60.0 and p.grounded
		"reach": return near < 100.0 and e.t >= 28 and e.t < 44
		"breathe": return near < 175.0 and near > 34.0 and e.t % 24 < 6
		"surge": return near < 56.0 and e.t >= 22
		"note": return false # it jumps over the wave
		"charge": return near < 150.0 and (p.x - e.x) * e.facing > 0.0
		"ready": return near < 90.0 and e.t >= 34
		"aim": return false # it answers the bolt
		"frenzy": return near < 90.0 and e.t >= 22
		"throw": return e.t >= 30
		"hook": return e.danger_in(p) >= 0 and e.danger_in(p) < 7 and near < 230.0
	return false

## A mage: far away is good. Bolts from there, the pillar when it can, and out when something comes close.
func mage(w) -> int:
	var p = w.player
	var target = null
	for e in w.enemies:
		if e.alive() and not e.state in HIDDEN and (target == null or absf(e.x - p.x) < absf(target.x - p.x)):
			target = e
	if target == null:
		return -1
	var dx: float = target.x - p.x
	var near := absf(dx)
	var toward := P.RIGHT if dx > 0.0 else P.LEFT
	var away := P.LEFT if dx > 0.0 else P.RIGHT
	var room: float = p.x if dx > 0.0 else w.level.width - p.x
	if not w.heat.empty(): # fire behind him is a wall
		for d in range(20, 160, 14):
			var x: float = p.x - signf(dx) * d
			if w.heat.fire_at(w, x, p.y):
				room = minf(room, d - 20.0)
	for q: Dictionary in w.terrain.pits: # and so is a pit
		if (q.x - p.x) * dx < 0.0:
			room = minf(room, minf(absf(q.x - p.x), absf(q.x + q.w - p.x)) - 16.0)
	if near > 230.0 or absf(target.y - p.y) > 60.0 or target.state in ["ceiling"]:
		return -1
	if near < 70.0 and room > 90.0 and target.state in ["windup", "chase", "recover"]:
		if p.skill_block("blink") == "" and near < 45.0 and room > 150.0:
			return away | P.SKILL2
		if p.stamina > 50.0 and near < 55.0:
			return away | P.ROLL
	if p.state == "move" and p.facing * dx < 0.0:
		return toward
	if p.barrier == 0 and p.mana > 70.0 and p.skill_block("barrier") == "":
		return P.SKILL3
	if near < 110.0 and p.skill_block("frost") == "" and w.enemies.filter(func(e): return e.alive() and absf(e.x - p.x) < 120.0).size() > 1:
		return P.SKILL4
	var oil: bool = w.heat.grease.any(func(g): return p.x > g.x - 30.0 and p.x < g.x + g.w + 30.0 and target.x > g.x - 40.0 and target.x < g.x + g.w + 40.0)
	if p.mana > 40.0 and p.skill_block("pillar") == "" and target.grounded and not oil:
		return P.SKILL1
	if p.stamina > 30.0:
		return P.ATTACK
	return away if room > 60.0 and near < 150.0 else 0

## Volleys, kegs, a man who loads behind his shield, and the head of the Captain.
func siege(w, bits: int, risk, target) -> int:
	var p = w.player
	if not p.state in ["move", "guard"]:
		return bits
	if risk == null and target.has_method("behind_wood") and target.behind_wood(p.facing) and absf(target.x - p.x) < 46.0 and p.stamina > 30.0 and style != "mage" and (target.x - p.x) * p.facing > 0.0:
		bits = P.HEAVY
	for e in w.enemies:
		if e.species == "captain" and e.alive():
			var h: Dictionary = e.head
			if not h.is_empty() and not h.back and risk == null and absf(h.x - p.x) < 62.0:
				if (h.x - p.x) * p.facing > 0.0 and p.stamina > 20.0:
					bits = P.ATTACK if h.t > 14 else P.BLOCK
				else:
					bits = P.RIGHT if h.x > p.x else P.LEFT
	if not w.siege.empty():
		for k: Dictionary in w.siege.kegs:
			if k.fuse >= 0 and k.fuse < 44 and absf(k.x - p.x) < 100.0 and absf(k.y - p.y) < 74.0:
				var way := P.RIGHT if p.x > k.x else P.LEFT
				if p.x < 60.0 and way == P.LEFT or p.x > w.level.width - 60.0 and way == P.RIGHT:
					way = P.LEFT | P.RIGHT ^ way
				return way | (P.ROLL if k.fuse < 20 and p.stamina > 30.0 else P.SPRINT)
		if w.siege.danger(w, p.x, p.y, 40) and risk == null:
			var way := 0
			for d in range(12, 170, 12): # the next dry place
				for side in [1, -1]:
					var x: float = p.x + side * d
					if way == 0 and x > 20.0 and x < w.level.width - 20.0 and not w.siege.danger(w, x, p.y, 78):
						way = P.RIGHT if side > 0 else P.LEFT
			if w.siege.danger(w, p.x, p.y, 3) and style != "roll":
				return P.BLOCK
			if way != 0:
				return way | P.SPRINT
			return P.BLOCK
	return bits

## Splinters, mirrors and the other one of the Faceless.
func glass(w, bits: int, risk, target) -> int:
	var p = w.player
	if not p.state in ["move", "guard"] or not w.glass.watched:
		return bits
	for e in w.enemies:
		if e.species == "faceless" and e.alive():
			if e.state == "inside" and e.gate != null: # break the door, or get away from it
				var dx: float = e.gate.x - p.x
				var way := P.RIGHT if dx > 0.0 else P.LEFT
				if absf(dx) < 200.0 and e.t < 40:
					return way if absf(dx) > 46.0 else (P.ATTACK if dx * p.facing > 0.0 else way)
				if e.t >= 46 and absf(dx) < 120.0:
					return way | P.ROLL if p.stamina > 26.0 and e.t > 50 else (P.BLOCK if dx * p.facing > 0.0 else way)
			if not e.copy.is_empty() and e.copy.age > 40 and risk == null and absf(e.copy.x - p.x) < 80.0 and e.state in ["chase", "recover"]:
				var dx: float = e.copy.x - p.x
				if p.stamina > 40.0:
					return (P.HEAVY if e.state == "recover" else P.ATTACK) | ((P.RIGHT if dx > 0.0 else P.LEFT) if dx * p.facing < 0.0 else 0)
	if risk == null and bits & (P.LEFT | P.RIGHT) and not bits & (P.ROLL | P.JUMP | P.ATTACK):
		var way := 1.0 if bits & P.RIGHT else -1.0
		if w.glass.sharp(p.x + way * 9.0, p.y) or w.glass.sharp(p.x, p.y):
			bits = (bits & ~P.SPRINT) | (P.ROLL if p.stamina > 60.0 and style != "block" else P.BLOCK)
	return bits

## Dust, puffballs, hedges, beds, roots, flowers and the walls of the Gardener.
func garden(w, bits: int, risk, target) -> int:
	var p = w.player
	var g = w.garden
	if not p.state in ["move", "guard"]:
		return bits
	if p.sick > 0 and p.flasks > 1 and risk == null and p.hp < p.gear.hp * 0.7 and w.ticks % 20 == 0:
		return P.DRINK
	for r: Dictionary in g.roots:
		if r.t > 6 and r.t < g.WARN + 9 and absf(r.x - p.x) < 27.0:
			var side := 1.0 if p.x > r.x else -1.0
			if w.level.has("wings") and not Terrain.floor_below(w.level, p.x + side * 60.0, p.y, 60.0):
				side = -side
			return (P.RIGHT if side > 0.0 else P.LEFT) | (P.ROLL if r.t > g.WARN - 14 and p.stamina > 26.0 else 0)
	for e in w.enemies:
		if e.species == "gardener" and e.alive() and risk == null:
			if e.state == "rooted" and not e.flowers.is_empty():
				var f: Dictionary = e.flowers[0] if absf(e.flowers[0].x - p.x) < absf(e.flowers[1].x - p.x) else e.flowers[1]
				var dx: float = f.x - p.x
				return (P.RIGHT if dx > 0.0 else P.LEFT) | (P.SPRINT if absf(dx) > 80.0 else 0) if absf(dx) > 30.0 or dx * p.facing < 0.0 else P.ATTACK
			if not e.walls.is_empty() and (p.x < e.walls[0] + 26.0 or p.x > e.walls[1] - 26.0):
				return (P.RIGHT if p.x < e.x else P.LEFT) | (P.ROLL if absf(e.x - p.x) < 110.0 and p.stamina > 30.0 else 0)
	if risk == null:
		for b: Dictionary in g.beds:
			var dx: float = b.x - p.x
			if b.t > 24 and absf(dx) < 90.0 and p.stamina > 40.0 and (target == null or absf(target.x - p.x) > 80.0):
				return P.ATTACK if absf(dx) < 34.0 and dx * p.facing > 0.0 else (P.RIGHT if dx > 0.0 else P.LEFT)
	var way := 1.0 if bits & P.RIGHT else (-1.0 if bits & P.LEFT else 0.0)
	if g.dusty(p.x, p.y - 12.0) and p.rot > 22.0 and p.sick == 0 and risk == null: # out of it, away from him
		var out := 0.0
		for d in range(16, 200, 16):
			for side in [-1.0, 1.0] if target == null else [signf(p.x - target.x + 0.1), signf(target.x - p.x + 0.1)]:
				if out == 0.0 and p.x + side * d > 24.0 and p.x + side * d < w.level.width - 24.0 and not g.dusty(p.x + side * d, p.y - 12.0):
					out = side
		if out != 0.0:
			return (P.RIGHT if out > 0.0 else P.LEFT) | (P.JUMP if p.blocked and w.ticks % 20 < 14 else 0)
	if way != 0.0 and not bits & P.ROLL and risk == null:
		if p.rot > 12.0 and not g.dusty(p.x, p.y - 12.0) and (g.dusty(p.x + way * 20.0, p.y - 12.0) or g.dusty(p.x + way * 40.0, p.y - 12.0)):
			return P.BLOCK # let it settle
		for q: Dictionary in g.hedges:
			var dx: float = (q.x - p.x) * way
			if absf(q.y - p.y) < 20.0 and dx > 0.0 and dx < 48.0:
				return P.ATTACK if p.facing * way > 0.0 and p.stamina > 20.0 else bits & (P.LEFT | P.RIGHT)
		for q: Dictionary in g.pods:
			var dx: float = (q.x - p.x) * way
			if absf(q.y - p.y) < 20.0 and q.wait == 0 and dx > -20.0 and dx < 92.0:
				if q.swell >= 0:
					return P.BLOCK if dx > 62.0 else (P.LEFT if way > 0.0 else P.RIGHT)
				if dx < 50.0 and not bits & P.JUMP: # slowly, slowly
					bits = (bits & (P.LEFT | P.RIGHT)) | P.BLOCK
	return bits

## Pours, hammers, belts, a ball on a chain, and the Smith.
func forge(w, bits: int, risk, target) -> int:
	var p = w.player
	var f = w.forge
	if not p.state in ["move", "guard"] or not p.grounded:
		return bits
	var wings: bool = w.level.has("wings")
	var firm := func(x: float) -> bool: return x > 20.0 and x < w.level.width - 20.0 and (not wings or Terrain.floor_below(w.level, x, p.y, 60.0))
	if f.danger(w.ticks, p.x, p.y, 14, 12.0): # out of it
		for d in range(12, 150, 12):
			for side in [1, -1] if target == null or target.x < p.x else [-1, 1]:
				if firm.call(p.x + side * d) and not f.danger(w.ticks, p.x + side * d, p.y, 40, 10.0):
					return (P.RIGHT if side > 0 else P.LEFT) | (P.ROLL if p.stamina > 26.0 and f.danger(w.ticks, p.x, p.y, 3, 10.0) else P.SPRINT)
	for e in w.enemies:
		if not e.alive():
			continue
		if e.species == "thrall" and not e.ball.is_empty():
			var dx: float = e.ball.x - p.x
			if absf(dx) < 46.0 and absf(e.y - p.y) < 40.0 and dx * e.ball.vx < 0.0 and absf(e.ball.vx) > 80.0 and not e.ball.done:
				return ((P.RIGHT if dx > 0.0 else P.LEFT) | P.ROLL) if p.stamina > 26.0 else P.JUMP
		if e.species == "bellows" and e.state == "breathe" and e.t < e.DRAW - 9 and absf(e.x - p.x) < e.reach() + 20.0 and absf(e.y - p.y) < 40.0 and (p.x - e.x) * e.facing > 0.0:
			if absf(e.x - p.x) < 80.0 or not firm.call(p.x + signf(p.x - e.x) * 60.0): # behind him
				return (P.RIGHT if e.x > p.x else P.LEFT) | (P.ROLL if absf(e.x - p.x) < 44.0 and p.stamina > 26.0 else 0)
			return (P.LEFT if e.x > p.x else P.RIGHT) | P.SPRINT
		if e.species == "chained":
			var near := absf(e.x - p.x)
			if absf(e.anvil.vx) > 90.0 and not e.anvil.done and absf(e.anvil.x - p.x) < 62.0 and (e.anvil.x - p.x) * e.anvil.vx < 0.0:
				return P.JUMP
			if e.state == "burst" and e.t < e.SWELL and near < e.WIDE + 16.0:
				return (P.RIGHT if p.x > e.x and p.x < w.level.width - 60.0 or p.x < 60.0 else P.LEFT) | (P.ROLL if near < 60.0 and p.stamina > 30.0 and w.ticks % 30 < 4 else P.SPRINT)
			for q: Dictionary in f.hammers: # he stands under it
				if q.pull >= 0.0 and q.t < 0 and absf(e.x - q.x) < 34.0 and absf(p.x - q.pull) < 60.0 and risk == null and p.stamina > 20.0:
					return P.ATTACK if (q.pull - p.x) * p.facing > 0.0 else (P.RIGHT if q.pull > p.x else P.LEFT)
	if bits & (P.LEFT | P.RIGHT) and not bits & P.ROLL:
		var way := 1.0 if bits & P.RIGHT else -1.0
		for d: float in [16.0, 40.0, 60.0]:
			if f.danger(w.ticks, p.x + way * d, p.y, 46 if d < 50.0 else 20, 6.0) and not f.danger(w.ticks, p.x, p.y, 46, 6.0):
				return P.BLOCK if target != null and absf(target.x - p.x) < 90.0 and style != "mage" else 0
			if w.heat.fire_at(w, p.x + way * d, p.y) and not w.heat.fire_at(w, p.x, p.y) and d < 30.0:
				return P.BLOCK if style != "mage" else 0
	return bits

## Lines that burn, seals, shelves that fall, lamps, ink, bells and the great eye.
func library(w, bits: int, risk, target) -> int:
	var p = w.player
	var lib = w.library
	if not p.state in ["move", "guard"] or not p.grounded:
		return bits
	var firm := func(x: float) -> bool: return x > 20.0 and x < w.level.width - 20.0 and (not w.level.has("wings") or Terrain.floor_below(w.level, x, p.y, 60.0))
	for e in w.enemies: # who moves is seen
		if e.species == "archivist" and e.state == "gaze" and e.t > e.OPENS - 14 and e.t < e.OPENS + e.LOOKS:
			return 0
	if lib.danger(p.x, p.y, 20, 11.0):
		for d in range(12, 210, 12):
			for side in [1, -1] if target == null or target.x < p.x else [-1, 1]:
				if firm.call(p.x + side * d) and not lib.danger(p.x + side * d, p.y, 46, 11.0):
					return (P.RIGHT if side > 0 else P.LEFT) | (P.ROLL if p.stamina > 26.0 and lib.danger(p.x, p.y, 5, 8.0) else P.SPRINT)
	if risk != null:
		return bits
	var near: float = absf(target.x - p.x) if target != null else 999.0
	for e in w.enemies:
		if e.species != "archivist" or not e.alive():
			continue
		if e.phase < 4 and e.state in ["chase", "listen", "recover"] and near > 110.0 and near < 330.0:
			for b: Dictionary in lib.bells:
				var dx: float = b.x - p.x
				if b.t == 0 and absf(dx) < 130.0:
					return (P.RIGHT if dx > 0.0 else P.LEFT) if absf(dx) > 26.0 else (P.ATTACK if dx * p.facing > 0.0 or absf(dx) < 12.0 else (P.RIGHT if dx > 0.0 else P.LEFT))
		if e.phase == 4 and e.dry_wait > 0:
			return bits
	for l: Dictionary in lib.lamps:
		var dx: float = l.x - p.x
		var use: bool = target != null and (target.species == "archivist" and target.phase == 4 and absf(target.x - l.x) < 150.0 or target.species in ["inkling", "snuffer"] and near > 70.0 and near < 260.0)
		if l.lit < 200 and use and absf(dx) < 110.0 and absf(l.y - p.y) < 12.0:
			return (P.RIGHT if dx > 0.0 else P.LEFT) if absf(dx) > 34.0 or dx * p.facing < 0.0 else P.ATTACK
	var way := 1.0 if bits & P.RIGHT else (-1.0 if bits & P.LEFT else 0.0)
	if way != 0.0 and not bits & P.ROLL and near > 70.0 and lib.ink_at(p.x + way * 13.0, p.y) and not lib.ink_at(p.x, p.y) and not p.prev & P.JUMP:
		return bits | P.JUMP
	return bits

## The King: jump over the low shovel, stay out of the graves and out of the light, and stand beside an open grave when it falls.
func king(w, e, bits: int, risk) -> int:
	var p = w.player
	if not p.state in ["move", "guard"]:
		return bits
	var near := absf(e.x - p.x)
	if risk != null: # nothing of this is stopped by a shield, only by not being there
		if e.state in ["fall", "sink"] or e.memory_in(p) >= 0 and e.memory_in(p) < 9:
			var way: int = P.RIGHT if (p.x > e.tip if e.state == "fall" else p.x < e.x) else P.LEFT
			if p.x < 90.0: way = P.RIGHT
			if p.x > w.level.width - 90.0: way = P.LEFT
			return way | P.ROLL
		return bits
	if e.state in ["windup", "strike"] and e.blow().kind == "wave" and near < e.blow().reach + 14.0 and (p.x - e.x) * e.facing > -10.0:
		if e.state == "windup" and e.windup - e.t < 7 or e.state == "strike" and e.t < 3:
			return P.JUMP
	if e.state in ["reap", "chase"] and not p.grounded:
		return bits | P.JUMP
	var left: int = e.light_in(p.x)
	if left >= 0 and left < 60:
		for d in range(10, 130, 10):
			for side in [1.0, -1.0]:
				if e.light_in(p.x + side * d) < 0 and p.x + side * d > 20.0 and p.x + side * d < w.level.width - 20.0:
					return P.RIGHT if side > 0.0 else P.LEFT
	if e.state == "fall" and e.t < e.FALL - e.LOCK: # to the edge of an open one
		var g: Dictionary = e.grave_at(p.x, 110.0)
		if not g.is_empty() and (e.t + int(e.x)) % 1 == 0 and (g.x - e.x) * e.facing > e.NEAREST - 20.0:
			var goal: float = g.x + 26.0 * signf(p.x - g.x + 0.01)
			bits = 0 if absf(p.x - goal) < 5.0 else _to(p, goal)
	var way := 1.0 if bits & P.RIGHT else (-1.0 if bits & P.LEFT else 0.0)
	if way != 0.0 and not bits & P.ROLL and p.grounded: # over the graves
		for g: Dictionary in e.graves:
			var gap: float = (g.x - p.x) * way
			if gap > 8.0 and gap < 34.0:
				bits |= P.JUMP
	return bits

## The light of the windows, censers, oaths, singers, and the Choir.
func cathedral(w, bits: int, risk, target) -> int:
	var p = w.player
	var c = w.cathedral
	if not p.state in ["move", "guard"] or not p.grounded:
		return bits
	var firm := func(x: float) -> bool: return x > 20.0 and x < w.level.width - 20.0 and (not w.level.has("wings") or Terrain.floor_below(w.level, x, p.y, 60.0))
	for e in w.enemies:
		if e.species == "choir" and e.alive() and e.phase < 5: # the second voice goes through a shield
			var left: int = e.memory_in(p)
			if left >= 0 and left < 10 and e.state != "note":
				var side := 1.0 if e.x > p.x else -1.0
				if p.x < 90.0: side = 1.0
				elif p.x > w.level.width - 90.0: side = -1.0
				return ((P.RIGHT if side > 0.0 else P.LEFT) | P.ROLL) if p.stamina > 26.0 else P.JUMP
		if e.species == "choir" and e.alive() and e.state == "note": # to her
			var dx: float = e.x - p.x
			return ((P.RIGHT if dx > 0.0 else P.LEFT) | (P.ROLL if absf(dx) > 130.0 and p.stamina > 30.0 else P.SPRINT)) if absf(dx) > e.CLOSE - 26.0 else (P.ATTACK if dx * p.facing > 0.0 and p.stamina > 40.0 and e.t < e.HOLDS - 20 else 0)
		if e.species == "seraph" and e.state == "beam" and e.t > e.AIMS - 3 and e.t < e.BURNS + e.LONG and absf(e.x - p.x) < 36.0 and e.y < p.y: # out from under it
			for side: float in [signf(p.x - e.x + 0.01), signf(e.x - p.x - 0.01)]:
				if firm.call(p.x + side * 50.0) and firm.call(p.x + side * 90.0) and not (p.blocked and p.facing * side > 0.0):
					return (P.RIGHT if side > 0.0 else P.LEFT) | (P.ROLL if e.t > e.BURNS - 8 and p.stamina > 26.0 else P.SPRINT)
		if e.species == "bishop" and e.state == "lances" and (p.x - e.x) * e.facing > 0.0 and absf(p.x - e.x) < 92.0 and absf(e.y - p.y) < 30.0 and (e.t > 33 and e.t < 40 or e.t > 60 and e.t < 67):
			return P.JUMP
	if bits & P.JUMP:
		return bits
	if c.danger(p.x, p.y, 74, 11.0):
		for d in range(12, 230, 12):
			for side in [1, -1] if target == null or target.x < p.x else [-1, 1]:
				if firm.call(p.x + side * d) and not c.danger(p.x + side * d, p.y, 90, 11.0):
					if risk != null and not c.danger(p.x, p.y, 24, 11.0):
						return bits
					return (P.RIGHT if side > 0 else P.LEFT) | (P.ROLL if p.stamina > 26.0 and c.danger(p.x, p.y, 6, 8.0) else (P.SPRINT if c.danger(p.x, p.y, 50, 11.0) else 0)) | (P.JUMP if p.blocked and w.ticks % 20 < 14 else 0)
	var iron: int = c.iron_in(p.x, p.y, 26)
	if iron >= 0 and risk == null:
		var best := {}
		for q: Dictionary in c.censers:
			if best.is_empty() or absf(q.x - p.x) < absf(best.x - p.x): best = q
		var side: float = signf(c.bob(best).x - p.x + 0.01)
		if iron < 9:
			return ((P.RIGHT if side > 0.0 else P.LEFT) | P.ROLL) if p.stamina > 26.0 else P.JUMP
		if side * p.facing > 0.0 and p.stamina > 30.0 and iron < 9 + Rules.WEAPONS[p.weapon.id].windup and style != "mage":
			return P.ATTACK
	for q: Dictionary in c.censers: # who stands behind it?
		if q.great and q.hot == 0 and risk == null and target != null and target.species == "choir" and target.phase < 4 and target.wary == 0 and target.alive():
			var b: Vector2 = c.bob(q)
			var side := signf(target.x - b.x)
			if absf(target.x - b.x) < 175.0 and absf(target.x - b.x) > 20.0 and (b.x - p.x) * side > -4.0 and absf(b.x - p.x) < 60.0:
				return P.ATTACK if p.facing * side > 0.0 and absf(b.x - p.x) < 44.0 else (P.RIGHT if side > 0.0 else P.LEFT)
	if risk != null:
		return bits
	if target != null and target.species == "templar" and target.state == "oath" and absf(target.x - p.x) < 130.0:
		var others: bool = w.enemies.any(func(e): return e != target and e.alive() and not e.state in HIDDEN and absf(e.x - p.x) < 70.0)
		if not others:
			return P.BLOCK if style != "mage" else 0
		return bits & ~(P.ATTACK | P.HEAVY | P.SKILL1 | P.SKILL4)
	var way := 1.0 if bits & P.RIGHT else (-1.0 if bits & P.LEFT else 0.0)
	if way != 0.0 and not bits & P.ROLL: # not into the light that will burn, and not under the iron
		if c.danger(p.x + way * 26.0, p.y, 60, 8.0) and not c.danger(p.x, p.y, 60, 8.0):
			return bits & ~(P.LEFT | P.RIGHT | P.SPRINT)
		if c.iron_in(p.x + way * 22.0, p.y, 14) >= 0 and iron < 0:
			return bits & ~(P.LEFT | P.RIGHT | P.SPRINT)
	return bits

## The next ledge of a great wheel: get on where it comes by, stand, and get off on the other side.
func _wheel(w, p, q: Array) -> int:
	if p.ride != null and p.ride.kind == "spoke" and absf(p.ride.cx - q[3]) < 1.0 and absf(p.ride.cy - q[4]) < 1.0:
		var c: float = p.ride.x + p.ride.w * 0.5
		if absf(q[7] - c) < 56.0 and p.ride.y > q[8] - 23.0 and p.ride.y < q[8] + 16.0:
			return _to(p, q[7])
		for e in foes:
			if e.flies and absf(e.x - p.x) < 50.0 and absf(e.y - p.y + 18.0) < 44.0 and p.stamina > 25.0:
				return ((P.RIGHT if e.x > p.x else P.LEFT) if (e.x - p.x) * p.facing < 0.0 else 0) | (P.ATTACK if w.ticks % 24 < 3 else 0)
		return _to(p, c) & ~P.JUMP if absf(p.x - c) > 5.0 else 0
	if p.grounded and absf(p.y - q[8]) < 6.0 and (p.x - q[3]) * q[6] > 0.0:
		leg += 1
		return 0
	if not p.grounded:
		var over = null
		for k in q[2]:
			var m: Dictionary = w.level.movers[q[1] + k]
			if over == null or absf(m.x + 24.0 - p.x) + absf(m.y - p.y) < absf(over.x + 24.0 - p.x) + absf(over.y - p.y): over = m
		var to: float = over.x + 24.0 if absf(p.y - q[8]) > 40.0 or (p.x - q[3]) * q[6] < 0.0 else q[7]
		return (_to(p, to) & ~P.JUMP if absf(p.x - to) > 4.0 else 0) | (P.JUMP if p.vy < -20.0 else 0)
	if p.y > q[10] + 30.0:
		leg = _nearest(w, w.level.wings[stage / 2].route)
		return 0
	if absf(p.x - q[9]) > 7.0:
		return _to(p, q[9])
	for k in q[2]:
		var m: Dictionary = w.level.movers[q[1] + k]
		var gap: float = maxf(m.x - p.x, p.x - m.x - m.w)
		var up: float = p.y - m.y
		if gap < 34.0 and up > -4.0 and up < 20.0 and m.dy < 0.0 and (m.x + 24.0 - q[3]) * q[6] < 6.0:
			return (P.RIGHT if m.x + 24.0 > p.x else P.LEFT) | (P.JUMP if not p.prev & P.JUMP else 0)
	return 0

# --- floors with wings: up, down and through water ---------------------------------------

const Terrain := preload("res://sim/terrain.gd")
var stage := 0       # 0: the floor before the first wing, 1: the first wing, 2: the floor behind it ...
var leg := 0         # which part of the way through the wing
var foes := []       # whom it thinks about now
var lost_at := 0
var low := 999.0
var spot := Vector2.ZERO # where it is, more or less, and since when
var spot_at := 0
var waits := 0       # it is through, but somebody was left behind in a wing

func _to(p, x: float) -> int:
	return (P.RIGHT if x > p.x else P.LEFT) | (P.JUMP if p.blocked and p.grounded and not p.prev & P.JUMP or p.vy < -20.0 and not p.sunk and p.state != "climb" else 0)

func _near(w, e) -> bool:
	var p = w.player
	var far := Vector2(e.x - p.x, e.y - p.y)
	return e.alive() and not e.state in HIDDEN and (far.length() < 230.0 if e.flies else absf(far.x) < 250.0 and absf(far.y) < 62.0) and not (e.flies and e.state == "idle") and not Terrain.hidden(w.level, Vector2(p.x, p.y - 30.0), Vector2(e.x, e.y - 12.0))

## Good stone, nothing that moves or breaks.
func _stone(w, x: float, y: float) -> bool:
	var q := Terrain.near(w.level, x)
	return (q.solids + q.planks).any(func(s): return x > s.position.x and x < s.end.x and s.position.y > y - 60.0 and s.position.y < y + 120.0)

func _tap(w, key: int) -> int:
	return key if w.ticks % 14 < 3 else 0

## The part of the way that begins next to him.
func _nearest(w, route: Array) -> int:
	var p = w.player
	var best := 0
	var worth := INF
	for j in route.size():
		var q: Array = route[j]
		var at := Vector2.INF
		match q[0]:
			"go", "font", "swim", "breathe", "portal": at = Vector2(q[1], q[2])
			"ladder": at = Vector2(q[1], q[3])
			"rope": at = Vector2(q[3], q[4])
			"spoke": at = Vector2(q[9], q[10])
			"roll": at = Vector2(q[3], w.terrain.ladders[q[1]].bottom if q[2] < w.terrain.ladders[q[1]].bottom - 5.0 else w.terrain.ladders[q[1]].top)
			"whirl": at = Vector2(q[1], q[2] + 60.0)
			"drop": at = Vector2(q[1], q[2] + 4.0) # he has landed there
			"mover": at = Vector2(w.level.movers[q[1]].x0 + w.level.movers[q[1]].w * 0.5, w.level.movers[q[1]].y0)
		if at != Vector2.INF:
			var far := absf(at.x - p.x) + 4.0 * maxf(0.0, absf(at.y - p.y) - 12.0) + (900.0 if Terrain.hidden(w.level, Vector2(p.x, p.y - 20.0), at - Vector2(0, 20)) else 0.0)
			if far < worth - 1.0:
				worth = far
				best = mini(j + 1, route.size() - 1) if q[0] == "drop" else j
	return best

## -1: think about "foes" as on any other floor.
func path(w) -> int:
	var p = w.player
	var wings: Array = w.level.wings
	var here := stage / 2
	if Vector2(p.x, p.y).distance_to(spot) > 70.0 or p.ride != null:
		spot = Vector2(p.x, p.y)
		spot_at = w.ticks
	if stage % 2 == 0 and here > 0 and p.grounded and (p.x < wings[here - 1].x + wings[here - 1].w - 110.0 or p.y > 340.0): # thrown back into the wing
		stage -= 1
		here = stage / 2
		leg = _nearest(w, wings[here].route)
	if stage % 2 == 1 and p.grounded and p.y < 310.0 and p.y > 180.0 and p.x > wings[here].x + wings[here].w + 30.0: # he fought his way out already
		stage += 1
		here = stage / 2
	if stage % 2 == 1 and here + 1 < wings.size() and p.grounded and p.y > 340.0 and p.x > wings[here + 1].x:
		stage += 1
		here += 1
	if stage % 2 == 0 and here < wings.size() and p.grounded and p.y > 340.0 and p.x > wings[here].x: # fallen in
		stage += 1
		leg = _nearest(w, wings[here].route)
	if stage % 2 == 1 and leg == 0 and p.y < 320.0 and p.x < wings[here].x + 90.0 and w.enemies.any(func(e): return e.alive() and not e.species in Rules.WILD and not e.state in HIDDEN and e.x < wings[here].x + 20.0 and absf(e.x - p.x) < 400.0 and absf(e.y - p.y) < 90.0):
		stage -= 1 # somebody came after him: first that one
	if stage % 2 == 0: # an old part of the floor
		var from: float = 0.0 if here == 0 else wings[here - 1].x + wings[here - 1].w
		var to: float = w.level.width if here == wings.size() else wings[here].x
		foes = w.enemies.filter(func(e): return e.x > from - 30.0 and e.x < to + 30.0 and e.y > -20.0 and e.y < 330.0)
		if foes.any(func(e): return e.alive() and not e.species in Rules.WILD):
			return -1
		if here == wings.size(): # somebody was left behind
			foes = w.enemies.filter(func(e): return e.x > from - 60.0)
			if foes.any(func(e): return e.alive() and not e.species in Rules.WILD):
				return -1
			var left: Array = w.enemies.filter(func(e): return e.alive() and not e.species in Rules.WILD)
			foes = w.enemies.filter(func(e): return _near(w, e))
			if foes.is_empty() and not left.is_empty(): # somebody stands in the wing, and cannot come: as near as possible
				var at := maxf(from - 50.0, left.map(func(e): return e.x).max())
				waits += 1
				return _to(p, at) if absf(p.x - at) > 12.0 else 0
			return (_to(p, from + 420.0) if absf(p.x - from - 420.0) > 20.0 else 0) if foes.is_empty() else -1
		stage += 1
		leg = 0
	var route: Array = wings[here].route
	if leg >= route.size():
		stage += 1
		return 0
	if p.flung > 34 and route[leg][0] == "mover": # thrown
		var m: Dictionary = w.level.movers[route[leg][1]]
		if m.kind == "cap" and absf(m.x + m.w * 0.5 - p.x) < m.w * 0.5 + 12.0 and absf(m.y - p.y) < 30.0:
			leg += 1
			return 0
		for j in range(leg - 1, -1, -1): # he fell on one that he had already used: go on from there
			var o: Dictionary = w.level.movers[route[j][1]] if route[j][0] == "mover" else {}
			if o.get("kind") == "cap" and absf(o.x + o.w * 0.5 - p.x) < o.w * 0.5 + 12.0 and absf(o.y - p.y) < 30.0:
				leg = j + 1
				return 0
	if p.state in ["hurt", "broken", "dead", "webbed", "passage", "crit", "skill"]:
		if p.state == "passage" and p.t == 20 and route[leg][0] == "portal":
			leg += 1
		return 0
	if w.ticks - spot_at > 500 and p.grounded: # lost: from the nearest place that it knows
		leg = _nearest(w, route)
		spot_at = w.ticks
	var q: Array = route[leg]
	foes = w.enemies.filter(func(e): return _near(w, e))
	if q[0] == "mover" and p.ride == null: # first those on this side
		foes = foes.filter(func(e): return e.flies and e.state != "idle" or e.x < p.x + 40.0)
	var after: Array = route[mini(leg + 1, route.size() - 1)]
	if q[0] == "go" and (q[2] < p.y - 14.0 or after[0] == "go" and after[2] < p.y - 14.0): # on the way up nobody turns back
		foes = foes.filter(func(e): return e.y < p.y + 24.0)
	var firm: bool = p.grounded and q[0] != "ride" and p.ride == null and not p.sunk and not w.terrain.over_pit(p.x)
	if p.state == "climb":
		if p.swat == 0 and w.ticks % 25 == 0 and foes.any(func(e): return absf(e.x - p.x) < 44.0 and absf(e.y - p.y + 26.0) < 40.0):
			return P.ATTACK
		if q[0] == "vine":
			if absf(p.x - q[1]) < 7.0 and absf(p.y - q[2]) < 7.0:
				leg += 1
			elif leg > 0 and route[leg - 1][0] == "vine" and p.y < p.ladder.top + 4.0 and absf(route[leg - 1][2] - p.ladder.top - 20.0) < 2.0: # the next one is torn: wait here
				leg -= 1
			return (P.UP if q[2] < p.y - 2.0 else (P.DOWN if q[2] > p.y + 2.0 else 0)) | (0 if absf(p.x - q[1]) < 3.0 else (P.RIGHT if q[1] > p.x else P.LEFT))
		if q[0] == "rope":
			return P.UP
		if q[0] in ["walk", "go"] and wings[here].kind == "spires":
			return P.UP
		if q[0] == "roll":
			return 0 if absf(p.y - q[2]) < 0.01 else (P.UP if q[2] < p.y else P.DOWN)
		if q[0] != "ladder":
			return _to(p, q[1] if q[0] != "mover" else p.x + 20.0) | P.JUMP
	elif p.sunk:
		var l = foes.filter(func(e): return absf(e.y - p.y) < 34.0 and absf(e.x - p.x) < 62.0)
		if not l.is_empty() and p.air > 0.35 and p.stamina > 25.0:
			if (l[0].x - p.x) * p.facing < 0.0:
				return _to(p, l[0].x)
			if w.ticks % 30 < 2:
				return P.ATTACK
	elif firm and not foes.is_empty() and w.ticks - lost_at < (260 if q[0] in ["mover", "vine"] and foes.all(func(e): return e.flies) else 1500):
		return -1
	if foes.is_empty():
		lost_at = w.ticks
	else:
		spot_at = maxi(spot_at, w.ticks - 200)
	if p.hp < p.gear.hp * 0.45 and p.flasks > 0 and firm and w.ticks % 20 == 0 and _stone(w, p.x - 44.0, p.y) and _stone(w, p.x + 44.0, p.y):
		return P.DRINK
	if wings[here].kind == "spires" and p.y > q[2] + 34.0 and p.y > Rules.GROUND - (4.0 if p.grounded else 64.0): # it fell off the arc: up again
		var up := {}
		for l: Dictionary in w.terrain.ladders:
			if absf(l.bottom - p.y) < 8.0 and l.top < p.y - 40.0 and absf(l.x - p.x) < 320.0 and not Terrain.hidden(w.level, Vector2(p.x, p.y - 20.0), Vector2(l.x, p.y - 20.0)):
				if up.is_empty() or absf(l.x - p.x) < absf(up.x - p.x): up = l
		if not up.is_empty():
			for j in route.size():
				if route[j][0] == "go" and route[j][1] > up.x and absf(route[j][2] - up.top) < 4.0:
					leg = j
					break
			return _to(p, up.x) if absf(p.x - up.x) > 6.0 else _tap(w, P.UP)
	if q[0] == "go" and not p.grounded and p.blocked and p.y > q[2] + 130.0: # against the foot of a cliff: land first, then think
		return 0
	if q[0] == "go" and p.grounded and p.blocked and absf(p.y - q[2]) < 60.0 and absf(q[1] - p.x) > 200.0 and Terrain.hidden(w.level, Vector2(p.x, p.y - 60.0), Vector2(q[1], q[2] - 60.0)): # thrown back down on this side of the cliff
		for j in range(leg - 1, -1, -1):
			if route[j][0] == "chain":
				leg = j
				break
		q = route[leg]
	if q[0] == "go" and p.grounded and p.y > q[2] + 60.0: # it fell: back to where the way can be reached
		for j in range(leg, -1, -1):
			var y: float = route[j][2] if route[j].size() > 2 and route[j][0] != "mover" else p.y
			if route[j][0] == "mover" and w.level.movers[route[j][1]].kind == "cap" and absf(w.level.movers[route[j][1]].y - p.y) < 24.0:
				leg = j
				break
			if route[j][0] in ["chain", "walk"] or route[j][0] == "rope" and absf(route[j][4] - p.y) < 14.0 or route[j][0] == "whirl" and j > 0 and route[j - 1][0] != "whirl" or route[j][0] == "ladder" and absf(route[j][3] - p.y) < 14.0 or route[j][0] == "go" and p.y - y < 58.0 and p.y - y > -8.0 and absf(route[j][1] - p.x) < 260.0 and not Terrain.hidden(w.level, Vector2(p.x, p.y - 20.0), Vector2(route[j][1], y - 20.0)):
				leg = j
				break
			if j == 0 and leg > 0: # not from there: perhaps he has jumped over a part of the way
				leg = _nearest(w, route)
				break
			if j == 0:
				var on := range(leg + 1, route.size()).filter(func(i): return route[i][0] == "ladder" and absf(route[i][3] - p.y) < 14.0 or route[i][0] == "go" and absf(route[i][2] - p.y) < 14.0)
				leg = 0 if on.is_empty() else on[0]
		q = route[leg]
	if q[0] == "go" and p.grounded and p.y < q[2] - 14.0: # it is higher already
		for j in range(leg, mini(leg + 9, route.size())):
			if route[j][0] == "go" and absf(route[j][2] - p.y) < 10.0 and absf(route[j][1] - p.x) < 110.0:
				leg = j
				q = route[leg]
	if q[0] == "mover" and p.grounded and p.ride == null and leg > 0: # thrown off the caps: to the last one he can reach
		var m: Dictionary = w.level.movers[q[1]]
		if m.kind in ["cap", "lift", "book"] and p.y < 640.0 and maxf(m.y, m.y0 + maxf(0.0, m.get("high", 0.0))) < p.y - 60.0:
			for j in range(leg - 1, -1, -1):
				var y: float = w.level.movers[route[j][1]].y if route[j][0] == "mover" else route[j][2]
				if absf(y - p.y) < 24.0:
					leg = j
					break
			q = route[leg]
	if q[0] == "go" and p.grounded and p.y < q[2] - 40.0 and leg + 1 < route.size() and route[leg + 1][0] == "vine" and route[leg + 1][2] < q[2]:
		leg += 1
		q = route[leg]
	match q[0]:
		"vine":
			if p.grounded and absf(p.y - q[2]) < 6.0 and absf(p.x - q[1]) < 60.0:
				leg += 1
				return 0
			if p.grounded: # he stands under some of them, or fell
				if q[2] > p.y + 6.0: # down again
					return _to(p, q[1]) if absf(p.x - q[1]) > 10.0 else P.DOWN
				var best := {}
				for l: Dictionary in w.terrain.ladders:
					if l.has("w") and l.top < p.y - 20.0 and l.bottom > p.y - 4.0 and l.get("t", 0) >= 0 and (best.is_empty() or absf(l.x - p.x) < absf(best.x - p.x)):
						best = l
				if best.is_empty():
					return 0
				while leg > 0 and route[leg - 1][0] == "vine" and route[leg - 1][2] < p.y - 20.0:
					leg -= 1
				return _to(p, best.x) if absf(p.x - best.x) > best.w * 0.3 else P.UP
			return P.UP | (P.RIGHT if q[1] > p.x else P.LEFT)
		"go", "font":
			return _go(w, p, q)
		"walk": # a stair
			if absf(p.x - q[1]) < 12.0:
				leg += 1
			return _to(p, q[1])
		"ladder":
			if p.state == "climb":
				return P.UP if q[2] < p.y else P.DOWN
			if p.grounded and absf(p.y - q[2]) < 8.0 and absf(p.x - q[1]) < 60.0:
				leg += 1
				return 0
			if p.grounded and leg > 0 and q[2] < q[3] and p.y > q[3] + 40.0: # a bat threw him down: the ladder before this one
				leg -= 1
				return 0
			if absf(p.x - q[1]) > 5.0:
				return _to(p, q[1]) if absf(p.x - q[1]) > 22.0 or absf(p.vx) < 30.0 else 0
			return P.UP if q[2] < p.y else P.DOWN
		"spoke":
			return _wheel(w, p, q)
		"rope": # it hangs beside the ledge: jump, and hold on
			var l: Dictionary = w.terrain.ladders[q[1]]
			if p.grounded and absf(p.y - q[2]) < 8.0:
				leg += 1
				return 0
			if p.grounded and p.y > q[4] + 40.0:
				for j in range(leg - 1, -1, -1):
					if route[j][0] == "rope" and absf(route[j][4] - p.y) < 14.0:
						leg = j
						return 0
				leg = _nearest(w, route)
				return 0
			var far := absf(p.x - l.x)
			if not p.grounded:
				return (_to(p, l.x) & ~P.JUMP if far > 4.0 else 0) | (P.JUMP if p.vy < -20.0 else 0) | (_tap(w, P.UP) if far < 14.0 else 0)
			if Terrain.floor_below(w.level, l.x, p.y, 8.0):
				return _to(p, l.x) if far > 6.0 else _tap(w, P.UP)
			var side := signf(l.x - p.x)
			return _to(p, l.x) | (P.JUMP if not Terrain.floor_below(w.level, p.x + side * 10.0, p.y, 8.0) and not p.prev & P.JUMP else 0)
		"roll": # it comes and goes
			var l: Dictionary = w.terrain.ladders[q[1]]
			var up: bool = q[2] < l.bottom - 5.0
			var from: float = l.bottom if up else l.top
			if p.grounded and absf(p.y - q[2]) < 8.0:
				leg += 1
				return 0
			if p.grounded and p.y > from + 40.0:
				for o: Dictionary in w.terrain.ladders: # between two bookcases one ladder always stands
					if not o.has("far") and not o.has("w") and absf(o.bottom - p.y) < 8.0 and absf(o.x - p.x) < 135.0 and not Terrain.hidden(w.level, Vector2(p.x, p.y - 20.0), Vector2(o.x, o.bottom - 20.0)):
						return _to(p, o.x) if absf(o.x - p.x) > 6.0 else _tap(w, P.UP)
				for j in range(leg - 1, -1, -1):
					if route[j][0] == "roll" and absf(w.terrain.ladders[route[j][1]].bottom - p.y) < 14.0:
						leg = j
						return 0
				leg = _nearest(w, route)
				return 0
			if absf(p.x - q[3]) > 6.0 and absf(l.x - p.x) > 11.0:
				return _to(p, q[3]) if absf(p.x - q[3]) > 22.0 or absf(p.vx) < 30.0 else 0
			return _tap(w, P.UP if up else P.DOWN) if absf(l.x - p.x) < 11.0 else 0
		"whirl": # the pages carry him, but he has to steer round the shelves
			if p.y < q[2] and (p.grounded or absf(p.x - q[1]) < 40.0):
				leg += 1
				return 0
			while leg > 0 and route[leg - 1][0] == "whirl" and p.y >= route[leg - 1][2]:
				leg -= 1 # they have pushed him down again
			while leg + 1 < route.size() and route[leg + 1][0] == "whirl" and p.y < route[leg][2]:
				leg += 1
			q = route[leg]
			var bite: Array = foes.filter(func(e): return absf(e.x - p.x) < 60.0 and absf(e.y - p.y + 20.0) < 44.0)
			if not bite.is_empty() and w.ticks % 24 < 3 and p.stamina > 30.0:
				return P.JUMP | P.ATTACK | (P.RIGHT if bite[0].x > p.x else P.LEFT)
			var steer := (P.RIGHT if q[1] > p.x else P.LEFT) if absf(p.x - q[1]) > 7.0 else 0
			if p.grounded:
				return steer if steer != 0 and not p.blocked else (P.JUMP if w.ticks % 20 < 14 else 0)
			return steer | P.JUMP
		"drop":
			if p.sunk or p.y > q[2] or p.flung > 0:
				leg += 1
			return _to(p, q[1]) if absf(p.x - q[1]) > 8.0 else 0
		"swim", "breathe":
			if q[0] == "breathe" and absf(p.x - q[1]) > 50.0:
				q = [q[0], q[1], q[2] + 50.0]
			if absf(p.x - q[1]) < 16.0 and absf(p.y - q[2]) < 16.0:
				if q[0] == "breathe" and p.air < 0.95:
					return P.JUMP
				leg += 1
			return (_to(p, q[1]) if absf(p.x - q[1]) > 7.0 else 0) | (0 if not p.sunk else (P.JUMP if p.y > q[2] + 7.0 else (P.DOWN if p.y < q[2] - 7.0 else 0)))
		"float":
			if p.y < q[2] + 44.0:
				leg += 1
			return P.JUMP | (_to(p, q[1]) if absf(p.x - q[1]) > 7.0 else 0)
		"chain": # wait for a plate, and stay on it
			if p.y < q[2] + 4.0:
				leg += 1
				return P.RIGHT
			if p.ride == null and p.grounded and not foes.is_empty():
				return -1
			return _to(p, q[1]) if absf(p.x - q[1]) > 8.0 else 0
		"ride":
			if absf(p.y - q[2]) < 5.0:
				leg += 1
			elif p.y > 302.0 and not foes.is_empty() and p.ride == null:
				return -1
			elif p.y > 302.0 and p.ride == null:
				leg -= 1
			return _to(p, q[1]) if absf(p.x - q[1]) > 10.0 else 0
		"portal":
			if p.grounded and absf(p.y - q[2]) > 120.0: # another room
				leg = _nearest(w, route)
				return 0
			if absf(p.x - q[1]) > 9.0:
				return _to(p, q[1])
			return _tap(w, P.UP)
		"mover":
			return _hop(w, p, w.level.movers[q[1]])
	return 0

func _go(w, p, q: Array) -> int:
	var dx: float = q[1] - p.x
	var to := _to(p, q[1])
	if q[0] == "font" and absf(dx) < 12.0:
		var f: Array = w.terrain.fonts.filter(func(f): return absf(f.x - q[1]) < 4.0)
		if f.is_empty() or f[0].used:
			leg += 1
			return 0
		return _tap(w, P.UP)
	if absf(dx) < 12.0 and absf(p.y - q[2]) < 10.0 and p.grounded:
		leg += 1
		return 0
	if p.sunk or p.wet > 8.0 and p.y > q[2] + 10.0:
		return to | (P.JUMP if w.ticks % 14 < 11 else 0)
	var up: bool = q[2] < p.y - 14.0
	if not p.grounded:
		if p.coyote > 0 and not p.prev & P.JUMP and absf(dx) > 30.0 and not Terrain.floor_below(w.level, p.x + signf(dx) * 14.0, p.y, 130.0): # one step too far, but not too late
			return to | P.JUMP
		return (to if absf(dx) > 5.0 else 0) | (P.JUMP if p.vy < 60.0 and (p.vy < -20.0 or p.coyote == 0) else 0)
	var way := signf(dx)
	var edge: bool = not Terrain.floor_below(w.level, p.x + way * 14.0, p.y, 30.0 if up else 130.0) and not Terrain.floor_below(w.level, p.x + way * 18.0, p.y, 30.0 if up else 130.0) # a crack is no edge
	if edge and not up and p.ride != null and not Terrain.floor_below(w.level, p.x + way * 60.0, p.y - 8.0, 140.0):
		return 0
	if edge and p.ride != null and p.ride.get("far", 0.0) != 0.0 and signf(p.ride.dx) != way and absf(dx) > 90.0:
		return 0
	if (edge or absf(dx) < 44.0) and up or edge or p.blocked:
		for f: Dictionary in w.terrain.flues:
			var at: int = (w.ticks + f.offset) % f.period
			if at > 20 and at < 132 and f.x > minf(p.x, q[1]) - 30.0 and f.x < maxf(p.x, q[1]) + 10.0:
				return 0
		for m: Dictionary in w.level.movers: # the pane is not there yet
			if absf(m.x + m.w * 0.5 - q[1]) < 40.0 and absf(m.y - q[2]) < 4.0 and (not m.solid or m.kind in ["pane", "book", "road"] and m.on - m.t < 50):
				return 0
		return to | (P.JUMP if not p.prev & P.JUMP else 0)
	return to if absf(dx) > 5.0 else 0

func _hop(w, p, m: Dictionary) -> int:
	var c: float = (m.x if m.kind != "book" else m.x0) + m.w * 0.5
	if p.ride == m:
		if absf(p.x - c) < m.w * 0.5 - 4.0:
			leg += 1
		return _to(p, c)
	if not p.grounded:
		return (_to(p, c) & ~P.JUMP if absf(p.x - c) > 6.0 else 0) | (P.JUMP if p.vy < 60.0 and (p.vy < -20.0 or p.coyote == 0) and m.y < p.firm.y + low else 0)
	var to := _to(p, c)
	low = 999.0 if p.ride == null else p.ride.y + 12.0 - p.firm.y # a short jump is enough for a lower one
	if p.ride != null and absf(p.ride.y - m.y) < 3.0 and m.solid and maxf(m.x - p.ride.x - p.ride.w, p.ride.x - m.x - m.w) < 14.0: # the next slab: only a step
		return to
	var way := 1.0 if c > p.x else -1.0
	var gap: float = absf(c - p.x) - m.w * 0.5
	var up: float = p.y - m.y
	up -= m.dy * 14.0 # where it will be
	var ready: bool = m.solid and (not m.kind in ["pane", "wave", "book", "road"] or m.on - m.t > (110 if p.ride == null else (35 if m.kind != "road" else 48)))
	if p.ride == null:
		for q: Dictionary in w.level.winds: # not into the storm
			if q.period == 0 or q.has("lift"):
				continue
			var at: int = (w.ticks + q.offset) % q.period
			ready = ready and at > q.on and at < q.period - 110
		if gap < 40.0: # a bolt is on its way, or somebody aims
			var shot: Array = w.shots.filter(func(s): return s.kind in Rules.LIGHT_SHOTS and absf(s.x - p.x) < 340.0 and (p.x - s.x) * s.vx > 0.0 and absf(s.y - p.y + 24.0) < 60.0)
			if not shot.is_empty():
				return P.BLOCK if (shot[0].x - p.x) * p.facing > 0.0 else (P.RIGHT if shot[0].x > p.x else P.LEFT)
			if w.enemies.any(func(e): return e.species in Rules.SHOOTERS and e.state in ["aim", "throw", "cast", "coal", "spit"] and absf(e.x - p.x) < 420.0 and absf(e.y - p.y) < 60.0):
				return P.BLOCK
	var edge: bool = p.x + way * 12.0 > p.ride.x + p.ride.w or p.x + way * 12.0 < p.ride.x if p.ride != null else not Terrain.floor_below(w.level, p.x + way * 12.0, p.y, 6.0)
	if m.kind == "cap" and gap < 30.0 and up > 3.0 and up < 44.0:
		return to | (P.JUMP if w.ticks % 40 < 30 else 0)
	if m.kind == "book" and gap < (30.0 if p.ride == null else 5.0) and up > 3.0: # straight up, through it
		return ((to if absf(p.x - c) > 12.0 else 0) | (P.JUMP if ready and not p.prev & P.JUMP else 0)) if gap < 0.0 or p.ride == null and ready else 0
	if gap < 14.0 and absf(up) < 3.0 and ready:
		return to
	if p.ride == null and not ready and gap < 26.0: # the storm first
		return 0
	if not edge:
		return to
	if gap > 60.0 and p.ride == null and Terrain.floor_below(w.level, p.x + way * 14.0, p.y, 130.0):
		return to
	for f: Dictionary in w.terrain.flues:
		var at: int = (w.ticks + f.offset) % f.period
		if at > 5 and at < 132 and absf(f.x + f.w * 0.5 - c) < 20.0:
			return 0
	if ready and gap < 72.0 and up < (44.0 if m.kind != "book" else 54.0) and up > -110.0:
		return to | P.JUMP
	return 0

# --- halls: to somebody who stands higher or lower -----------------------------------------

var steps := []        # the places to stand on, from here to the target
var steps_at := -99
var planned := false  # this tick he follows that way

## A stone or a ledge that carries this body.
func _under(places: Array, x: float, y: float, half := 6.0) -> int:
	var best := -1
	for i in places.size():
		var r: Rect2 = places[i][0]
		if x > r.position.x - half and x < r.end.x + half and r.position.y > y - 6.0 and (best < 0 or r.position.y < places[best][0].position.y):
			best = i
	return best

## Where he leaves a to get on b, or INF.
func _leave(a: Array, b: Array, x: float, places: Array) -> float:
	var from: Rect2 = a[0]
	var to: Rect2 = b[0]
	var up := from.position.y - to.position.y
	var far := 68.0 if up > 45.0 else 84.0 # measured: a jump is 60 high, and 76 to 109 far without running
	if up > 58.5 or up < -145.0 or to.position.x > from.end.x + far or to.end.x < from.position.x - far:
		return INF
	var best := INF
	var worth := INF
	if b[1] and up > 0.0 or a[1] and up < 0.0: # through a ledge
		var left := maxf(from.position.x + 6.0, to.position.x + 8.0)
		var right := minf(from.end.x - 6.0, to.end.x - 8.0)
		if left <= right:
			best = clampf(x, left, right)
			worth = absf(best - x)
	for q: Array in [[from.position.x + 5.0, 1.0], [from.end.x - 5.0, -1.0], [to.position.x - 14.0, 1.0], [to.end.x + 14.0, -1.0]]:
		var at: float = q[0]
		if at < from.position.x or at > from.end.x or absf(at - x) + 2.0 * maxf(0.0, maxf(to.position.x - at, at - to.end.x)) > worth:
			continue
		var gap := maxf(to.position.x - at, at - to.end.x)
		if gap > 20.0 and places.any(func(q): return not q[1] and q[0].position.y < minf(from.position.y, to.position.y) + (-2.0 if up > -4.0 else 2.0) and q[0].position.x < maxf(at, to.position.x) and q[0].end.x > minf(at, to.end.x) and q[0] != from and q[0] != to and not (at > q[0].position.x and at < q[0].end.x)):
			continue # a wall stands there: first up on that one
		if up > 0.0 and gap > 4.0 and gap < far or up <= 0.0 and gap < far and (at < from.position.x + 6.0 or at > from.end.x - 6.0):
			best = at
			worth = absf(at - x) + 2.0 * maxf(0.0, gap)
	return best

## All places to stand on between these two heights: [stone, is it a ledge]. What stands on a stone cuts it in pieces.
static func places_of(level: Dictionary, left: float, right: float, top: float, bottom: float) -> Array:
	var places := []
	var solids: Array = level.solids.filter(func(r): return r.end.x > left and r.position.x < right and r.end.y > top - 60.0 and r.position.y < bottom)
	for r: Rect2 in solids + level.planks:
		if r.end.x <= left or r.position.x >= right or r.position.y < top or r.position.y > bottom:
			continue
		var pieces := [r]
		for s: Rect2 in solids:
			if s.position.y < r.position.y - 1.0 and s.end.y > r.position.y - 36.0 and s != r:
				var cut := []
				for q: Rect2 in pieces:
					if s.end.x <= q.position.x or s.position.x >= q.end.x:
						cut.append(q)
						continue
					if s.position.x > q.position.x + 7.0: cut.append(Rect2(q.position, Vector2(s.position.x - q.position.x, q.size.y)))
					if s.end.x < q.end.x - 7.0: cut.append(Rect2(s.end.x, q.position.y, q.end.x - s.end.x, q.size.y))
				pieces = cut
		for q: Rect2 in pieces:
			places.append([q, r.size.y <= 8.0 and r in level.planks])
	return places

func _way(w, target) -> Array:
	var p = w.player
	var places := places_of(w.level, minf(p.x, target.x) - 520.0, maxf(p.x, target.x) + 520.0, minf(p.y, target.y) - 180.0, maxf(p.y, target.y) + 180.0)
	return find(places, _under(places, p.x, p.y), _under(places, target.x, target.y), p.x)

func find(places: Array, from: int, to: int, x0: float) -> Array:
	if from < 0 or to < 0 or from == to:
		return []
	var cost := {from: 0.0}
	var by := {}
	var at := {from: x0}
	var open := [from]
	while not open.is_empty():
		var a: int = open[0]
		for i: int in open:
			if cost[i] < cost[a]: a = i
		open.erase(a)
		if a == to:
			break
		for b in places.size():
			if b == a:
				continue
			var x := _leave(places[a], places[b], at[a], places)
			if x == INF:
				continue
			var r: Rect2 = places[b][0]
			var lands := clampf(x, r.position.x + minf(8.0, r.size.x * 0.5), r.end.x - minf(8.0, r.size.x * 0.5))
			var c: float = cost[a] + absf(x - at[a]) + absf(lands - x) + 25.0
			if c < cost.get(b, INF):
				cost[b] = c
				by[b] = [a, x]
				at[b] = lands
				if not b in open: open.append(b)
	if not by.has(to):
		return []
	var list := []
	while to != from:
		list.push_front([by[to][1], places[to][0], places[by[to][0]][0], places[by[to][0]][1]])
		to = by[to][0]
	return list

## -1: no way, or none needed.
func climb(w, target) -> int:
	var p = w.player
	if p.grounded and absf(target.y - p.y) <= 20.0 and w.ticks - steps_at > 40 and not p.blocked:
		steps = [] # nearly the same height, and no way that he has begun
	elif p.grounded and (w.ticks - steps_at > 12 or steps.is_empty()):
		steps = _way(w, target)
		if not steps.is_empty(): steps_at = w.ticks
	if steps.is_empty():
		return -1
	var q: Array = steps[0]
	var to: Rect2 = q[1]
	var goal := clampf(p.x, to.position.x + minf(9.0, to.size.x * 0.5), to.end.x - minf(9.0, to.size.x * 0.5))
	var go := 0 if absf(goal - p.x) < 4.0 else (P.RIGHT if goal > p.x else P.LEFT)
	var up: float = p.y - to.position.y
	if not p.grounded:
		return go | (P.JUMP if p.vy < -20.0 and up > -4.0 else 0)
	planned = true
	if up < -4.0 and not (q[3] and go == 0): # over the end
		var side := -1.0 if q[0] < q[2].get_center().x else 1.0
		if (p.x - q[0]) * side > -6.0:
			return (P.RIGHT if side > 0.0 else P.LEFT) | (P.JUMP if go != 0 and maxf(to.position.x - p.x, p.x - to.end.x) > 24.0 and not p.prev & P.JUMP else 0)
	var beside := maxf(to.position.x - p.x, p.x - to.end.x)
	if absf(p.x - q[0]) > 6.0 and not (up > 9.0 and beside > 0.0 and beside < 18.0):
		return _to(p, q[0])
	if up < -4.0 and go == 0:
		return P.JUMP | P.DOWN if w.ticks % 20 < 5 else 0
	return go | (P.JUMP if (up > 9.0 or beside > 20.0) and not p.prev & P.JUMP else 0)

## The light of a ghost lies near: he lays it to rest first, if nobody disturbs him. -1: there is nothing to do.
func bury(w) -> int:
	var p = w.player
	if w.souls.is_empty() or not p.grounded or p.ride != null or p.state != "move" or p.sunk:
		return -1
	var best = null
	for s: Dictionary in w.souls:
		if s.t < 330 and absf(s.x - p.x) < 180.0 and absf(s.y + 12.0 - p.y) < 14.0 and (best == null or absf(s.x - p.x) < absf(best.x - p.x)):
			best = s
	if best == null or w.enemies.any(func(e): return e.alive() and not e.state in ["idle"] + HIDDEN and absf(e.x - p.x) < 150.0 and absf(e.y - p.y) < 70.0):
		return -1
	var way := signf(best.x - p.x)
	if not Terrain.floor_below(w.level, p.x + way * 16.0, p.y, 14.0) or p.blocked:
		return -1
	return _to(p, best.x)

func input(w) -> int:
	var p = w.player
	var soul := bury(w)
	if soul > 0:
		last = soul
		return soul
	foes = w.enemies
	var safe := false
	if w.level.has("wings"):
		var b := path(w)
		if b >= 0:
			var press := P.ROLL | P.ATTACK | P.DRINK
			if not w.garden.empty() and p.grounded and p.state in ["move", "guard"]:
				b = garden(w, b, null, null)
			if w.forge.on and not (stage % 2 == 1 and leg < w.level.wings[stage / 2].route.size() and w.level.wings[stage / 2].route[leg][0] in ["mover", "ride", "chain"]):
				b = forge(w, b, null, null)
			if w.library.on and not (stage % 2 == 1 and leg < w.level.wings[stage / 2].route.size() and w.level.wings[stage / 2].route[leg][0] in ["mover", "ride", "roll", "whirl"]):
				b = library(w, b, null, null)
			if w.cathedral.on and not (stage % 2 == 1 and leg < w.level.wings[stage / 2].route.size() and w.level.wings[stage / 2].route[leg][0] in ["mover", "ride", "spoke", "rope"]):
				b = cathedral(w, b, null, null)
			if last & b & press:
				b &= ~press
			last = b
			return b
		safe = true
	planned = false
	var bits := think(w)
	if safe and p.grounded and not planned: # it does not walk into the dark while it fights
		var way := 1.0 if bits & P.RIGHT else (-1.0 if bits & P.LEFT else 0.0)
		if way != 0.0 and (not _stone(w, p.x + way * 16.0, p.y) and not Terrain.floor_below(w.level, p.x + way * 16.0, p.y, 14.0) or bits & P.ROLL and not (_stone(w, p.x + way * 70.0, p.y) and _stone(w, p.x + way * 130.0, p.y))):
			bits &= ~(P.LEFT | P.RIGHT | P.ROLL | P.SPRINT | P.JUMP)
			last = bits
	return bits

func think(w) -> int:
	var p = w.player
	var target = null
	for e in foes:
		if e.alive() and not e.state in HIDDEN and (target == null or absf(e.x - p.x) < absf(target.x - p.x)):
			target = e
	if target != null and w.cathedral.on and w.cathedral.warded(w, target): # first who sings
		for e in foes:
			if e.species == "votary" and e.state == "sing" and absf(e.x - p.x) < 260.0 and absf(e.y - p.y) < 60.0:
				target = e
	var bits := 0
	if target == null:
		for e in foes:
			if e.alive():
				target = e
	if target == null:
		return 0
	if p.state == "webbed": # about eight keys in a second
		return P.LEFT if w.ticks / 7 % 2 == 0 else P.RIGHT
	var dx: float = target.x - p.x
	var toward := P.RIGHT if dx > 0.0 else P.LEFT
	if p.hp < 50.0 and p.flasks > 0 and absf(dx) > 90.0 and p.grounded and w.ticks % 20 < 2:
		return P.DRINK
	var risk = null
	for e in foes:
		if e.alive() and danger(e, p):
			risk = e
	var disc: bool = w.shots.any(func(s): return s.kind == "shield" and absf(s.x - p.x) < 60.0 and (p.x - s.x) * s.vx > 0.0)
	var wave: bool = w.shots.any(func(s): return s.kind in ["wave", "lance"] and absf(s.x - p.x) < 46.0 and (p.x - s.x) * s.vx > 0.0)
	wave = wave or p.wet > 14.0 and w.shots.any(func(s): return s.kind == "hands" and absf(s.x - p.x) < 32.0 and s.life > 26 and s.life < 41)
	var light: bool = w.shots.any(func(s): return s.kind == "light" and absf(s.x - p.x) < 52.0 and absf(s.y - p.y + 22.0) < 40.0 and (p.x - s.x) * s.vx > 0.0)
	# between two enemies it sometimes takes the hit, instead of rolling back and forth for ever
	if risk != null and risk != target and target.state in ["recover", "open"] and w.ticks / 90 % 3 == 0:
		risk = null
	var near := absf(dx)
	if risk == target and risk != null and risk.species == "wretch" and risk.role != "elite" and risk.state == "windup" and risk.t < 15 and p.state == "move" and p.stamina > 30.0 and near < Rules.WEAPONS[p.weapon.id].reach and dx * p.facing > 0.0 and Rules.WEAPONS[p.weapon.id].windup < 10:
		bits = P.ATTACK # a quick blow comes first
	elif risk != null and style != "roll" and style != "mage" and p.stamina > 35.0 and risk.state != "raise" and p.state in ["move", "guard"] and (risk.x - p.x) * p.facing > 0.0:
		bits = P.BLOCK
		if style == "parry" and risk.state == "windup": # not always in time
			var left: int = risk.windup - risk.t
			if left > 3 + (w.ticks / 40 + risk.id) % 5 and p.state != "guard":
				bits = 0
	elif risk != null:
		var through: bool = risk.species != "warrior" or not risk.covered() or risk.state == "bash" and (p.x - risk.x) * risk.facing < 0.0 and near < 20.0
		bits = (P.RIGHT if (risk.x > p.x) == through else P.LEFT) | P.ROLL # its back is the wrong place
	elif target.state == "open" and near < 90.0 and absf(target.y - p.y) < 26.0: # finish it
		bits = P.ATTACK if near < 32.0 + target.w * 0.5 and dx * p.facing > 0.0 else toward
	elif target.has_method("guarding") and target.guarding(p.facing) and near < 48.0 and dx * p.facing > 0.0 and p.stamina > 45.0:
		if p.state == "guard" and p.t > 3: bits = P.BLOCK | P.ATTACK # kick
		elif w.ticks / 60 % 2 == 0 or p.state == "guard": bits = P.BLOCK
		else: bits = P.HEAVY
	elif light:
		bits = P.BLOCK if style != "roll" else (toward | P.ROLL)
	elif wave or disc:
		bits = P.JUMP
	elif target.flies and target.state != "idle" and near < 235.0: # it comes by itself
		if near < Rules.WEAPONS[p.weapon.id].reach + 6.0 and target.y > p.y - 62.0 and target.y < p.y + 12.0 and p.stamina > 25.0:
			bits = P.ATTACK | (toward if dx * p.facing < 0.0 else 0)
		elif dx * p.facing < 0.0 and near > 8.0:
			bits = toward
	elif near > 0.8 * Rules.WEAPONS[p.weapon.id].reach + 3.0 + target.w * 0.25 or absf(target.y - p.y) > 45.0:
		bits = toward
		var other := climb(w, target) if near < 700.0 and p.state == "move" and not p.sunk and not target.flies and target.grounded else -1
		if other >= 0:
			bits = other
		elif (p.blocked or target.y < p.y - 45.0) and w.ticks % 50 < 25:
			bits |= P.JUMP
		elif target.y > p.y + 30.0 and absf(dx) < 60.0 and w.ticks % 50 < 5:
			bits |= P.JUMP | P.DOWN
	elif p.stamina > 45.0 and target.state != "windup":
		bits = P.ATTACK | (toward if (dx > 0.0) != (p.facing > 0) else 0)
	if risk == null and p.state == "move" and style != "mage" and near < 60.0 and p.skill_block("whirl") == "" and w.enemies.filter(func(e): return e.alive() and absf(e.x - p.x) < 62.0).size() > 1:
		bits = P.SKILL1
	if style == "mage" and risk == null and not light and not wave and not target.flies:
		var b := mage(w)
		if b >= 0:
			bits = b
	if target.state == "ceiling" and risk == null: # jump under her and cut her down
		bits = toward if near > 20.0 else 0
		if near < 60.0 and p.stamina > 40.0 and p.grounded and w.ticks % 40 < 6:
			bits |= P.JUMP
		elif not p.grounded:
			bits |= P.JUMP | (P.ATTACK if p.vy > -130.0 else 0)
	for e in w.enemies: # out of the water when he says three
		if e.species == "abbot" and e.state == "count" and e.t > 158 and e.t < 182 and p.wet > 3.0:
			bits = P.JUMP
	for e in w.enemies: # the ghost of the Abbot
		if e.species == "abbot" and risk == null:
			for g: Dictionary in e.echoes:
				if g.t > e.ECHO - 8 and g.t < e.ECHO + 8 and (p.x - g.x) * g.facing > -6.0 and absf(p.x - g.x) < 124.0:
					bits = P.BLOCK if style != "roll" and (g.x - p.x) * p.facing > 0.0 else ((P.RIGHT if g.x > p.x else P.LEFT) | P.ROLL)
	for s: Dictionary in w.shots:
		if s.kind == "soul" and s.wait == 0 and not s.back and absf(s.x - p.x) < 52.0 and absf(s.y - p.y + 24.0) < 44.0 and risk == null:
			bits = P.ATTACK if (s.x - p.x) * p.facing > 0.0 and p.stamina > 20.0 else (P.LEFT if s.x < p.x else P.RIGHT)
		if s.kind == "ham" and (s.wait < 24) and absf(s.x - p.x) < 24.0 and risk == null:
			bits = P.RIGHT if p.x > s.x else P.LEFT
		if s.kind in ["snare", "cleaver"] and absf(s.x - p.x) < 66.0 and (p.x - s.x) * s.vx > 0.0:
			bits = ((P.RIGHT if s.x > p.x else P.LEFT) | P.ROLL) if style in ["roll", "mage"] else (P.BLOCK if (s.x - p.x) * p.facing > 0.0 else (P.LEFT if s.x < p.x else P.RIGHT))
	# fire and meat: wait in front of it, or get out
	if not w.heat.empty() and p.state in ["move", "guard"]:
		var way := 1.0 if bits & P.RIGHT else (-1.0 if bits & P.LEFT else 0.0)
		if w.heat.fire_at(w, p.x, p.y):
			way = 0.0
			for d in range(12, 260, 12): # the shortest way out
				for side in [signf(p.x - target.x + 0.1), signf(target.x - p.x + 0.1)]:
					if way == 0.0 and p.x + side * d > 20.0 and p.x + side * d < w.level.width - 20.0 and not w.heat.fire_at(w, p.x + side * d, p.y):
						way = side
			bits = (P.RIGHT if way > 0.0 else P.LEFT) | (P.ROLL if p.stamina > 30.0 else 0)
		elif way != 0.0 and not bits & P.ROLL and (w.heat.fire_at(w, p.x + way * 16.0, p.y) or w.heat.fire_at(w, p.x + way * 34.0, p.y)):
			bits &= ~(P.LEFT | P.RIGHT)
		for r: Dictionary in w.heat.rails:
			if w.heat.stop == 0 and risk == null:
				for x: float in w.heat.meat(r):
					if x > p.x and x - p.x < 74.0 and p.y > r.y - 40.0 and p.x > r.from:
						bits = P.RIGHT if p.facing < 0 else (P.ATTACK if x - p.x > 34.0 and p.stamina > 30.0 else P.BLOCK)
	for e in w.enemies: # a burning one bursts: step back
		if e.species == "tallow" and e.lit and not e.burst and not e.alive() and absf(e.x - p.x) < 84.0 and p.state in ["move", "guard"]:
			bits = P.RIGHT if p.x > e.x else P.LEFT
	for s: Dictionary in w.shots:
		if s.kind in ["knife", "hook", "ember", "tallow", "pot", "bolt", "flare", "splinter", "page", "word", "note", "clod"] and absf(s.x - p.x) < 60.0 and (p.x - s.x) * s.vx > 0.0 and absf(s.y - p.y + 24.0) < 34.0 and risk == null:
			bits = P.BLOCK if (s.x - p.x) * p.facing > 0.0 else (P.LEFT if s.x < p.x else P.RIGHT)
	if style == "mage" and risk == null and p.state == "move": # a staff is no shield: shoot it down, or roll under it
		for s: Dictionary in w.shots:
			var d := absf(s.x - p.x)
			if s.kind in Rules.LIGHT_SHOTS and d < 130.0 and (p.x - s.x) * s.vx > 0.0 and absf(s.y - p.y + 26.0) < 40.0:
				var at := P.RIGHT if s.x > p.x else P.LEFT
				if d > 55.0 and p.stamina > 18.0:
					bits = P.ATTACK if (s.x - p.x) * p.facing > 0.0 else at
				elif d < 50.0:
					bits = at | (P.ROLL if p.stamina > 26.0 else 0)
	bits = siege(w, bits, risk, target)
	bits = glass(w, bits, risk, target)
	if not w.garden.empty() or p.sick > 0 or w.level.get("id", 0) == 60:
		bits = garden(w, bits, risk, target)
	if w.forge.on:
		bits = forge(w, bits, risk, target)
	if w.library.on:
		bits = library(w, bits, risk, target)
	if w.cathedral.on:
		bits = cathedral(w, bits, risk, target)
	for e in w.enemies:
		if e.species == "king" and e.alive():
			bits = king(w, e, bits, risk)
	# buttons must be released before they can be pressed again
	var taps := P.ROLL | P.ATTACK | P.DRINK | P.HEAVY | P.SKILL1 | P.SKILL2 | P.SKILL3 | P.SKILL4
	if last & bits & taps:
		bits &= ~taps
	last = bits
	return bits
