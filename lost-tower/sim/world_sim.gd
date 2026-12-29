extends RefCounted
## One floor being played. No graphics and no real clock: the same seed and inputs
## always give the same result, so a server can replay a run and check it.

const Rules := preload("res://sim/rules.gd")
const Levels := preload("res://sim/level_data.gd")
const Player := preload("res://sim/player_sim.gd")
const Enemy := preload("res://sim/enemy_sim.gd")
const Heroes := preload("res://sim/hero.gd")
const Heat := preload("res://sim/heat.gd")
const Siege := preload("res://sim/siege.gd")
const Webs := preload("res://sim/webs.gd")
const Glass := preload("res://sim/glass.gd")
const Garden := preload("res://sim/garden.gd")
const Forge := preload("res://sim/forge.gd")
const Library := preload("res://sim/library.gd")
const Cathedral := preload("res://sim/cathedral.gd")
const Terrain := preload("res://sim/terrain.gd")
const Court := preload("res://sim/court.gd")
const SOUL := 420       # ticks the light of a ghost lies there before it stands up again
const KINDS := {
	"spider": preload("res://sim/spider_sim.gd"), "rat": preload("res://sim/rat_sim.gd"), "villager": preload("res://sim/villager_sim.gd"),
	"guard": preload("res://sim/guard_sim.gd"), "warrior": preload("res://sim/warrior_sim.gd"), "wretch": preload("res://sim/wretch_sim.gd"), "drowned": preload("res://sim/drowned_sim.gd"),
	"eel": preload("res://sim/eel_sim.gd"), "cantor": preload("res://sim/cantor_sim.gd"), "widow": preload("res://sim/widow_sim.gd"), "abbot": preload("res://sim/abbot_sim.gd"), "egg": preload("res://sim/egg_sim.gd"),
	"scullion": preload("res://sim/scullion_sim.gd"), "butcher": preload("res://sim/butcher_sim.gd"), "tallow": preload("res://sim/tallow_sim.gd"), "hound": preload("res://sim/hound_sim.gd"),
	"stoker": preload("res://sim/stoker_sim.gd"), "gristle": preload("res://sim/gristle_sim.gd"),
	"deserter": preload("res://sim/deserter_sim.gd"), "arbalest": preload("res://sim/arbalest_sim.gd"), "halberdier": preload("res://sim/halberdier_sim.gd"), "drummer": preload("res://sim/drummer_sim.gd"), "sapper": preload("res://sim/sapper_sim.gd"),
	"captain": preload("res://sim/captain_sim.gd"),
	"bat": preload("res://sim/bat_sim.gd"), "raven": preload("res://sim/raven_sim.gd"), "lamprey": preload("res://sim/lamprey_sim.gd"),
	"shardling": preload("res://sim/shardling_sim.gd"), "porcelain": preload("res://sim/porcelain_sim.gd"), "silver": preload("res://sim/silver_sim.gd"), "chamberlain": preload("res://sim/chamberlain_sim.gd"), "reflection": preload("res://sim/reflection_sim.gd"),
	"faceless": preload("res://sim/faceless_sim.gd"),
	"graft": preload("res://sim/graft_sim.gd"), "pruner": preload("res://sim/pruner_sim.gd"), "moth": preload("res://sim/moth_sim.gd"), "sower": preload("res://sim/sower_sim.gd"), "strawman": preload("res://sim/strawman_sim.gd"), "briar": preload("res://sim/briar_sim.gd"),
	"gardener": preload("res://sim/gardener_sim.gd"),
	"clinker": preload("res://sim/clinker_sim.gd"), "striker": preload("res://sim/striker_sim.gd"), "ashwing": preload("res://sim/ashwing_sim.gd"), "thrall": preload("res://sim/thrall_sim.gd"), "bellows": preload("res://sim/bellows_sim.gd"), "hollow": preload("res://sim/hollow_sim.gd"),
	"chained": preload("res://sim/chained_sim.gd"),
	"inkling": preload("res://sim/inkling_sim.gd"), "scribe": preload("res://sim/scribe_sim.gd"), "folio": preload("res://sim/folio_sim.gd"), "lector": preload("res://sim/lector_sim.gd"), "binder": preload("res://sim/binder_sim.gd"), "snuffer": preload("res://sim/snuffer_sim.gd"),
	"archivist": preload("res://sim/archivist_sim.gd"),
	"penitent": preload("res://sim/penitent_sim.gd"), "thurifer": preload("res://sim/thurifer_sim.gd"), "seraph": preload("res://sim/seraph_sim.gd"), "votary": preload("res://sim/votary_sim.gd"), "templar": preload("res://sim/templar_sim.gd"), "bishop": preload("res://sim/bishop_sim.gd"),
	"choir": preload("res://sim/choir_sim.gd"),
	"king": preload("res://sim/king_sim.gd"),
}

var rng := RandomNumberGenerator.new()
var level: Dictionary
var player := Player.new()
var enemies := []
var shots := []
var spells := []      # what the hero sent out: bolts, fire, stones
var events := []
var freeze := 0
var ticks := 0
var cleared := false
var next_id := 1
var remains := []     # bones of killed skeletons: x, y, species, when, used
var tide_t := 0       # ticks since the tide started its round
var knife_wait := 0   # Scullions throw one after the other
var bell_wait := 0    # the great bell is silent for a while after somebody hit it
var heat := Heat.new() # grease, fire, ovens and the meat rail
var webs := Webs.new()
var siege := Siege.new() # volleys and powder kegs
var glass := Glass.new() # mirrors, splinters on the floor, and what the hero did
var garden := Garden.new() # puffballs, dust, thorns, beds and roots
var forge := Forge.new() # iron from the roof, hammers, belts, and iron that rises
var library := Library.new() # noise, loose shelves, lamps, ink, lines that burn, seals
var cathedral := Cathedral.new() # the hymn, red windows, chalices, censers, wards
var terrain := Terrain.new() # ladders, lifts, wind, chimneys, mirrors to go through
var souls := []       # what is left of a ghost: x, y, species, t, facing
var pain := 1.0       # how hard the things of the floor hit, and how hot the fire is
var heat_pain := 1.0
var recording := []

func setup(p_level: Dictionary, p_seed: int, weapon: Dictionary, flasks: int, stats := {}) -> void:
	level = p_level
	rng.seed = p_seed
	pain = level.get("pain", 1.0)
	heat_pain = level.get("heat", 1.0 if not level.has("ghost") else 2.2)
	heat.setup(level)
	siege.setup(level)
	glass.setup(level)
	garden.setup(level)
	forge.setup(level)
	library.setup(level)
	cathedral.setup(level)
	heat.flues = heat.flues or forge.on # a hot floor burns, too
	terrain.setup(level)
	player.x = level.start
	player.y = level.get("start_y", Levels.GROUND)
	player.weapon = weapon.duplicate()
	player.flasks = flasks
	if not stats.is_empty():
		player.wear(stats)
		player.hp = stats.hp
		player.stamina = stats.stamina
		player.mana = stats.mana
	if level.get("elite", "") == "any": # the last watch: nobody knows who will wake
		var kinds: Array = level.get("elites", ["spider", "rat", "villager", "guard"])
		level.elite = kinds[absi(p_seed) % kinds.size()]
	for s: Array in level.spawns:
		var e := spawn(s[0], s[1], s[2], s[3], "boss" if s[0] in Rules.BOSSES else "normal")
		if s.size() > 4: # which way it looks
			e.facing = s[4]

func spawn(species: String, x: float, y: float, state: String, role := "normal", power := 1) -> Enemy:
	var e: Enemy = KINDS[species].new()
	e.setup(role, power)
	e.outrank(player.gear.get("level", Heroes.TOP), Rules.ghost_level(level.ghost + 90) if level.has("ghost") else 0)
	if level.has("ghost"):
		e.haunt(Court.BOSS.get(species, Court.GHOST.get(species, [1.0, 1.0])))
		e.rested = role != "normal" or species in Rules.WILD or level.has("of")
	e.id = next_id
	next_id += 1
	e.x = x
	e.y = maxf(y, 34.0 + e.h) if state == "drop" else y # tall ones must start below the ceiling
	e.state = state
	enemies.append(e)
	return e

func shoot(kind: String, x: float, y: float, vx: float, vy: float, dmg: float, fall := 300.0, life := 150) -> void:
	shots.append({"kind": kind, "x": x, "y": y, "vx": vx, "vy": vy, "dmg": dmg, "fall": fall, "life": life})

func add_grease(x: float, w: float, left: int, y := Levels.GROUND) -> void:
	heat.add_grease(level, x, w, y, left)

func add_fire(x: float, w: float, left: int, y := Levels.GROUND) -> void:
	heat.add_fire(level, x, w, y, left)

func light(x: float, y: float) -> void:
	heat.light(self, x, y)
	garden.spark(self, x, y - 6.0)

func emit(type: String, x := 0.0, y := 0.0, value := 0.0, who = null) -> void:
	if type == "kill" and player.hp > 0.0:
		player.hp = minf(player.gear.hp, player.hp + player.gear.life)
		player.mana = minf(player.gear.mana, player.mana + Rules.MANA_KILL)
	if type == "kill" and who != null and who.ghost and not who.rested:
		var at: Vector2 = Vector2(who.x, who.y) if not terrain.in_pit(who.x, who.y) else who.firm
		if at == Vector2.INF:
			who.rested = true
		else:
			souls.append({"x": at.x, "y": at.y - 14.0, "species": who.species, "t": 0, "facing": who.facing, "of": who})
	if type == "kill" and who != null and not who.ghost and who.species in ["warrior", "wretch"] and not who.raised and who.role != "elite":
		remains.append({"x": who.x, "y": who.y, "species": who.species, "when": ticks, "used": false})
	events.append({"type": type, "x": x, "y": y, "value": value, "who": who})

## Changes that come from outside combat. They are recorded with the inputs.
func command(name: String, value = null) -> void:
	recording.append([ticks, name, value])
	match name:
		"elite":
			if level.elite == "eel": # it comes with the water
				spawn("eel", level.chest_x - 150.0, Levels.GROUND, "idle", "elite", value)
			else:
				spawn(level.elite, level.chest_x - 70.0, 90.0, "drop", "elite", value)
			if level.elite == "cantor":
				spawn("wretch", level.chest_x - 130.0, 90.0, "drop", "minion")
		"robber":
			spawn(Rules.BOSSES[level.elite].robber if level.elite in Rules.BOSSES else level.elite, value, 60.0, "drop", "robber", 2)
		"weapon":
			player.weapon = value.duplicate()
		"gear":
			player.wear(value.duplicate())
		"rest":
			player.hp = player.gear.hp
			player.mana = player.gear.mana
		"level": # he grew: new numbers, and all wounds are closed
			player.wear(value.duplicate())
			player.hp = player.gear.hp
			player.mana = player.gear.mana
			player.stamina = player.gear.stamina
		"carry": # he comes from another room of the same floor
			player.hp = minf(player.gear.hp, value.hp)
			player.mana = minf(player.gear.mana, value.mana)
			player.stamina = player.gear.stamina
			player.flasks = value.flasks
		"flasks":
			player.flasks = value

func tick(bits: int) -> void:
	recording.append(bits)
	ticks += 1
	player.remember(bits)
	if freeze > 0:
		freeze -= 1
		return
	_water()
	terrain.tick(self)
	heat.tick(self)
	webs.tick(self)
	siege.tick(self)
	glass.tick(self)
	garden.tick(self)
	forge.tick(self)
	library.tick(self)
	cathedral.tick(self)
	knife_wait = maxi(0, knife_wait - 1)
	player.tick(self, bits)
	_spells()
	for e in enemies.duplicate():
		if e.frozen > 0 and e.alive():
			e.frozen -= 1
			e.vx = 0.0
			e.move(level, Rules.DT)
			if e.frozen == 0:
				emit("thaw", e.x, e.y - e.h * 0.5)
			continue
		if level.has("wings") and _rests(e):
			continue
		e.tick(self)
		if level.has("wings"):
			_heights(e)
	for s: Dictionary in shots:
		s.life -= 1
		s.vy += s.fall * Rules.DT
		s.x += s.vx * Rules.DT
		s.y += s.vy * Rules.DT
		if s.kind == "shield": # it flies through him and comes back
			s.wait = maxi(0, s.wait - 1)
			if s.wait == 0 and Rect2(s.x - 13.0, s.y - 7.0, 26.0, 14.0).intersects(player.rect()) and player.take_hit(self, s.dmg, 1 if s.vx > 0.0 else -1, null, "heavy"):
				s.wait = 45
			continue
		if s.kind == "soul":
			_soul(s)
			continue
		if s.kind == "cleaver":
			_cleaver(s)
			continue
		if s.kind == "ham": # its shadow comes first
			s.wait -= 1
			if s.wait == 0:
				s.vy = 80.0
				s.fall = 900.0
				emit("ham_falls", s.x, s.y)
			elif s.wait < 0:
				if Rect2(s.x - 13.0, s.y - 26.0, 26.0, 26.0).intersects(player.rect()) and not s.get("done", false):
					s.done = player.take_hit(self, s.dmg, 1 if player.x > s.x else -1, null, "wave")
				if s.y >= Levels.GROUND:
					s.life = 0
					emit("ham_lands", s.x, Levels.GROUND, 1.0 if s.get("look", "") == "fruit" else (2.0 if s.get("look", "") == "tomb" else 0.0))
					if s.get("look", "") == "fruit":
						garden.puff(self, s.x, Levels.GROUND, 34.0, 130)
			continue
		if s.kind == "hands": # first bubbles, then they take whoever stands in the water
			if s.life == 34:
				emit("grab", s.x, s.y)
			if s.life <= 34 and s.life > 24 and not s.get("done", false) and player.wet > 14.0 and Rect2(s.x - 22.0, s.y - 26.0, 44.0, 30.0).intersects(player.rect()):
				s.done = player.take_hit(self, s.dmg, 1 if s.vx > 0.0 else -1, null, "wave")
			continue
		var box := Rect2(s.x - 4.0, s.y - 4.0, 8.0, 8.0)
		if s.kind == "bolt":
			box = Rect2(s.x - 9.0, s.y - 3.0, 18.0, 6.0)
			if siege.kegs.any(func(k): return Siege.box(k).intersects(box)):
				siege.spark(self, s.x, s.y, 30.0)
				s.life = 0
		if s.kind != "dust" and box.intersects(player.rect()) and player.take_hit(self, s.dmg * (1.0 - minf(0.8, player.gear.get("bolt", 0.0) / 100.0) if s.kind == "bolt" else 1.0), 1 if s.vx > 0.0 else -1, null, "wave" if s.kind in ["wave", "lance"] else "shot"):
			s.life = 0
			if s.kind == "snare" and player.state == "hurt":
				player.tie_up(self)
				s.by.snared()
			if s.kind in ["hook", "needle"] and not player.state in ["parry", "dead"]:
				s.by.hooked()
		for solid: Rect2 in Terrain.near(level, s.x).solids:
			if box.intersects(solid):
				if s.life > 0 and s.vy > 0.0 and s.y < solid.position.y + 14.0:
					_lands(s, solid.position.y)
				s.life = 0
		if s.life <= 0:
			emit({"venom": "splash", "light": "fade", "tallow": "blot", "pot": "blot", "ember": "spark", "hook": "clink", "knife": "clink", "bolt": "bolt_sticks", "flare": "flare_out", "splinter": "splinter_breaks", "web": "web_land", "snare": "web_land", "seed": "seed_lands", "page": "page_falls", "word": "page_falls", "needle": "clink", "note": "note_ends", "lance": "lance_ends", "clod": "clod_lands"}.get(s.kind, "dust"), s.x, s.y)
	shots = shots.filter(func(s): return s.life > 0)
	for e in enemies:
		if e.y > 2600.0 and e.alive(): # nobody may fall out of the world: without him the chest would stay closed
			var at: Vector2 = e.firm if e.firm != Vector2.INF else Vector2(player.x, player.y - 4.0)
			e.x = at.x
			e.y = at.y
			e.vy = 0.0
	enemies = enemies.filter(func(e): return e.alive() or e.t < 260)
	if not souls.is_empty():
		_souls()
	if not cleared and level.id > 0 and souls.is_empty() and not enemies.any(func(e): return e.alive() and not e.species in Rules.WILD):
		cleared = true
		emit("cleared")

## Whoever is far above, far below or behind the rock does not hear him.
func _rests(e) -> bool:
	if e.role in ["boss", "elite"] or not e.state in ["idle", "chase"]:
		return false
	e.careful = true
	var dx: float = absf(e.x - player.x)
	if dx > 760.0 and e.grounded and (e.state == "idle" or e.flies):
		return true
	if dx < 760.0 and absf(e.y - player.y) < (220.0 if e.flies else 150.0) and not Terrain.hidden(level, Vector2(e.x, e.y - 30.0), Vector2(player.x, player.y - 30.0)):
		e.behind = 0
		if e.state == "chase" and not e.flies and terrain.over_pit(player.x) and (dx < 170.0 or e.species in Rules.SHOOTERS): # it lets him land first
			e.clock()
			e.vx = 55.0 * (1.0 if e.x > player.x else -1.0) if dx < 140.0 else 0.0
			e.face(player.x - e.x)
			e.move(level, Rules.DT)
			return true
		return false
	e.clock()
	e.vx = 0.0
	e.move(level, Rules.DT)
	if e.state == "chase" and not e.flies: # it saw him go, and it knows the stairs
		e.behind += 1
		if e.behind > 420 and dx > 380.0 or e.behind > 900:
			var best := INF
			for q: Dictionary in level.wings: # the end of a wing that is next to him, but out of his sight
				for at: float in [q.x + 22.0, q.x + q.w - 22.0]:
					var far := absf(at - player.x)
					if far > 380.0 and far < best and far < dx + 200.0:
						best = far
						e.x = at
						e.y = Levels.GROUND
						e.peak = e.y
						e.behind = 0
	return true

## Enemies fall as hard as he does.
func _heights(e) -> void:
	e.careful = e.state in ["idle", "chase", "flee"]
	if not e.alive() or e.flies or e.role == "boss":
		return
	if e.ride != null:
		terrain.press(self, e.ride)
	e.choke = e.choke + 1 if e.sunk and e.swim == 0.0 and not e.species in ["drowned", "eel"] else 0
	if terrain.in_pit(e.x, e.y) or e.choke > 150: # the dark, or the water
		e.hp = 0.0
		e.set_state("dead")
		if e.firm != Vector2.INF:
			emit("kill", e.firm.x, e.firm.y - e.h, 0.0, e)
		else:
			emit("kill", player.x, player.y - e.h, 0.0, e)
	elif e.tumble > Terrain.FREE and e.state != "drop" and e.t > 0:
		var part: float = Terrain.hurt_of(e.tumble)
		e.hp -= roundf(e.max_hp * part)
		emit("crash", e.x, e.y, roundf(e.max_hp * part), e)
		if e.hp <= 0.0:
			e.die(self, 1, false)
		elif not e.immune():
			e.set_state("hurt")

## The lights of the ghosts. Who walks through one lays it to rest: he has always done that. The others stand up again.
func _souls() -> void:
	for s: Dictionary in souls:
		s.t += 1
		var on := INF # it sinks to the ground
		var q := Terrain.near(level, s.x)
		for r: Rect2 in q.solids + q.planks:
			if s.x > r.position.x and s.x < r.end.x and r.position.y >= s.y and r.position.y < on:
				on = r.position.y
		if on < INF:
			s.y = minf(s.y + 1.5, on - 12.0)
		if player.hp > 0.0 and s.t > 14 and absf(s.x - player.x) < 26.0 and s.y > player.y - 58.0 and s.y < player.y + 12.0:
			s.t = -1
			player.hp = minf(player.gear.hp, player.hp + player.gear.hp * 0.03)
			player.mana = minf(player.gear.mana, player.mana + 3.0)
			emit("rest", s.x, s.y, 0.0, s.of)
		elif s.t >= SOUL:
			s.t = -1
			var e := spawn(s.species, s.x, s.y + 12.0, "chase")
			e.rested = true
			e.facing = s.facing
			for r: Rect2 in Terrain.near(level, e.x).solids: # it fell right beside a wall: not into it
				if e._hits(r) and e.y - r.position.y > 4.0:
					e.x = r.position.x - e.w * 0.5 if e.x < r.get_center().x else r.end.x + e.w * 0.5
			e.max_hp = roundf(e.max_hp * 0.5)
			e.hp = e.max_hp
			e.cooldown = 50
			emit("ghost_rises", s.x, s.y, 0.0, e)
	souls = souls.filter(func(s): return s.t >= 0)

## A lost soul circles its master, flies at the hero, and goes home when he strikes it.
func _soul(s: Dictionary) -> void:
	var by = s.by
	if not by.alive():
		s.life = 0
	elif s.back:
		var home := Vector2(by.x - s.x, by.y - 70.0 - s.y)
		var fast := home.normalized() * 330.0
		s.vx = fast.x; s.vy = fast.y
		if home.length() < 24.0:
			s.life = 0
			emit("soul_burst", s.x, s.y)
			by.take_hit(self, roundf(by.max_hp * 0.03), 1 if s.vx > 0.0 else -1, 34.0)
	elif s.wait > 0:
		s.wait -= 1
		s.a += 0.045
		s.x = by.x + cos(s.a) * 62.0
		s.y = by.y - 74.0 + sin(s.a) * 26.0
		if s.wait == 0:
			var way := Vector2(player.x - s.x, player.y - 24.0 - s.y).normalized() * 170.0
			s.vx = way.x; s.vy = way.y; s.life = 170
			emit("soul_go", s.x, s.y)
	else:
		if s.life > 110: # it turns after him, but not for long
			var now := Vector2(s.vx, s.vy)
			var goal := Vector2(player.x - s.x, player.y - 24.0 - s.y)
			now = now.rotated(clampf(now.angle_to(goal), -0.035, 0.035))
			s.vx = now.x; s.vy = now.y
		if Rect2(s.x - 6.0, s.y - 6.0, 12.0, 12.0).intersects(player.rect()) and player.take_hit(self, s.dmg, 1 if s.vx > 0.0 else -1, null, "shot"):
			if player.state == "parry":
				_send_back(s)
			else:
				s.life = 0
		if s.y > Levels.GROUND - 2.0 or s.x < 0.0 or s.x > level.width:
			s.life = 0
		if s.life <= 0:
			emit("fade", s.x, s.y)

## The cleaver of Mother Gristle: out, slower and slower, and back to her hand.
func _cleaver(s: Dictionary) -> void:
	s.t += 1
	s.wait = maxi(0, s.wait - 1)
	if not s.by.alive():
		s.life = 0
		return
	var home: bool = s.vx * s.way < 0.0
	s.vx = move_toward(s.vx, -s.way * 430.0, 8.0)
	if s.x < 24.0 and s.vx < 0.0 and not home or s.x > level.width - 24.0 and s.vx > 0.0 and not home: # it bites into the wall for a moment
		s.vx = -s.way * 20.0
		emit("clink", s.x, s.y)
	if s.wait == 0 and Rect2(s.x - 20.0, s.y - 12.0, 40.0, 24.0).intersects(player.rect()) and player.take_hit(self, s.dmg, 1 if s.vx > 0.0 else -1, null, "heavy"):
		s.wait = 30
	if s.t % 14 == 0:
		emit("cleaver_turns", s.x, s.y)
	if home and (s.x - s.by.x) * s.way < 34.0:
		s.life = 0
		emit("caught", s.by.x + s.way * 34.0, s.y - 26.0)

func _send_back(s: Dictionary) -> void:
	s.back = true
	s.wait = 0
	s.life = 200
	emit("soul_back", s.x, s.y)

## What a thing that falls on the floor leaves there.
func _lands(s: Dictionary, y: float) -> void:
	match s.kind:
		"web":
			webs.add(self, s.x, 78.0, y)
		"seed":
			garden.plant(s.x, y)
		"dust":
			garden.puff(self, s.x, y, 34.0, 170)
		"tallow":
			add_grease(s.x, 64.0, 900, y)
		"pot":
			add_grease(s.x, 84.0, 900, y)
			if s.get("hot", false):
				add_fire(s.x, 84.0, 120, y)
		"ember":
			add_fire(s.x, 34.0, 80, y)
			light(s.x, y)
			siege.spark(self, s.x, y)
		"bolt", "flare":
			if s.get("hot", false):
				add_fire(s.x, 40.0, 80, y)
				light(s.x, y)

# --- water ------------------------------------------------------------------------

func basin_at(x: float, y := INF) -> Dictionary:
	for b: Dictionary in level.get("basins", []):
		if x >= b.x and x <= b.x + b.w and (y == INF and not b.has("bottom") or y != INF and y <= b.get("bottom", 99999.0) + 1.0 and y >= b.get("roof", -99999.0)):
			return b
	return {}

## How many drowned ones swim awake below the surface. Never more than two.
func swimmers() -> int:
	return enemies.filter(func(e): return e.species == "drowned" and e.awake and e.alive() and e.hidden()).size()

## Nobody has to search in the dark: when only sleepers are left, they come.
func only_sleepers() -> bool:
	return enemies.all(func(e): return not e.alive() or (e.species == "drowned" and not e.awake))

## The depth of the tide. It is counted in ticks, so the server gets the same water.
func tide_depth() -> float:
	var d: Dictionary = level.tide
	var at := tide_t
	if at < d.low_ticks: return d.low
	at -= d.low_ticks
	if at < d.move: return lerpf(d.low, d.high, at / float(d.move))
	at -= d.move
	if at < d.high_ticks: return d.high
	return lerpf(d.high, d.low, (at - d.high_ticks) / float(d.move))

func _water() -> void:
	bell_wait = maxi(0, bell_wait - 1)
	if level.has("tide"):
		var d: Dictionary = level.tide
		var turn: int = d.low_ticks + d.move + d.high_ticks
		tide_t = (tide_t + 1) % (turn + d.move)
		if tide_t == d.low_ticks - 180: # the warning: once when it will rise, twice when it will fall
			emit("tide", level.get("bell", {}).get("x", player.x), 200.0, 1.0)
		elif tide_t == turn - 180:
			emit("tide", level.get("bell", {}).get("x", player.x), 200.0, 2.0)
		if level.get("tide_on", true):
			for b: Dictionary in level.basins:
				if b.get("tide", false):
					b.y = Levels.GROUND - tide_depth()
	for b: Dictionary in level.get("basins", []):
		if not b.get("flood", false): # the chest room fills when the Elite wakes, and dries when it is dead
			continue
		var goal := 0.0
		for e in enemies:
			if e.role == "elite" and e.alive():
				goal = 30.0
				if e.species == "eel": # this one has a tide of its own
					b.pulse = b.get("pulse", 0) + 1
					var low := 260 if e.power < 4 else 200
					goal = 30.0 if b.pulse % (560 + low) < 560 else 6.0
		b.y = move_toward(b.y, Levels.GROUND - goal, 0.5)

## The hero hit the great bell. The tide turns at once.
func ring() -> void:
	if bell_wait > 0:
		return
	bell_wait = 900
	emit("ring", level.bell.x, level.bell.y)
	for e in enemies:
		if e.has_method("rung"):
			e.rung()
	if level.has("tide"):
		var d: Dictionary = level.tide
		var k: float = (tide_depth() - d.low) / maxf(1.0, d.high - d.low)
		var falls: bool = tide_t >= d.low_ticks and tide_t < d.low_ticks + d.move + d.high_ticks
		tide_t = d.low_ticks + d.move + d.high_ticks + int((1.0 - k) * d.move) if falls else d.low_ticks + int(k * d.move)

# --- the magic of the hero ---------------------------------------------------------

## Something leaves his hands. dmg: times the damage of his weapon. full: how long he held it back, 0 to 1.
func cast(kind: String, dmg: float, force: float, full := 0.0) -> void:
	var p := player
	var w: Dictionary = Rules.WEAPONS[p.weapon.id]
	match kind:
		"bolt", "orb":
			var from := Vector2(p.x + p.facing * 24.0, p.y - 31.0)
			var way := Vector2(p.facing, 0.0)
			var foe = _aim(250.0)
			if foe != null: # it leans a little towards the next enemy
				way = way.rotated(clampf(way.angle_to(Vector2(foe.x, foe.y - foe.h * 0.5) - from), -0.5, 0.5))
			way *= w.get("fast", 290.0) * (0.85 if kind == "orb" else 1.0)
			spells.append({"kind": kind, "x": from.x, "y": from.y, "vx": way.x, "vy": way.y, "t": 0, "life": 56 if kind == "orb" else 50, "dmg": dmg * (1.0 + full * Rules.CHARGE_DMG), "force": force * (1.0 + full), "full": full, "hit": [], "look": w.get("bolt", 0), "way": p.facing})
			emit("cast_" + kind, from.x, from.y, full)
		"stones":
			spells.append({"kind": kind, "x": p.x + p.facing * 26.0, "y": p.y, "vx": p.facing * 270.0, "vy": 0.0, "t": 0, "life": 50, "dmg": dmg, "force": force, "full": 0.0, "hit": [], "look": 0, "way": p.facing})
		"pillar":
			var foe = _aim(270.0)
			var at := Vector2(p.x + p.facing * 110.0, p.y) if foe == null else Vector2(foe.x + foe.vx * 0.16, foe.y)
			for q: Rect2 in Terrain.near(level, at.x).solids: # out of the floor, not out of the air
				if at.x > q.position.x and at.x < q.end.x and q.position.y >= at.y - 4.0 and q.position.y < at.y + 90.0:
					at.y = q.position.y
			spells.append({"kind": kind, "x": at.x, "y": at.y, "vx": 0.0, "vy": 0.0, "t": 0, "life": 40, "dmg": dmg, "force": force, "full": 0.0, "hit": [], "look": 0, "way": p.facing})

## The next enemy in front of him.
func _aim(far: float):
	var best = null
	for e in enemies:
		if e.alive() and not e.immune() and not e.state in ["buried", "under", "gone", "up"] and (e.x - player.x) * player.facing > 0.0 and absf(e.y - player.y) < 110.0 and absf(e.x - player.x) < (far if best == null else absf(best.x - player.x)):
			best = e
	return best

func _spells() -> void:
	for s: Dictionary in spells:
		s.t += 1
		s.life -= 1
		s.x += s.vx * Rules.DT
		s.y += s.vy * Rules.DT
		match s.kind:
			"bolt", "orb":
				var box := Rect2(s.x - 7.0, s.y - 6.0, 14.0, 12.0)
				_touch(box, false)
				for q: Dictionary in shots: # it bursts on a soul. Only a blow from near sends one back
					if q.kind == "soul" and not q.back and q.wait == 0 and box.intersects(Rect2(q.x - 11.0, q.y - 11.0, 22.0, 22.0)):
						q.life = 0
						s.life = 0
						emit("fade", q.x, q.y)
					elif q.kind in Rules.LIGHT_SHOTS and q.life > 0 and box.grow(9.0).intersects(Rect2(q.x - 6.0, q.y - 6.0, 12.0, 12.0)):
						q.life = 0 # a mage has no shield: the staff knocks it out of the air, and flies on
				for e in enemies:
					if s.life > 0 and e.alive() and not e.immune() and not e.state in ["buried", "under"] and box.intersects(e.rect()):
						if s.kind == "bolt":
							hurt(e, s.dmg, s.force, false, false, s.way)
						s.life = 0
						s.burst = true
				for q: Rect2 in Terrain.near(level, s.x).solids:
					if box.grow(-3.0).intersects(q):
						s.life = 0
				if s.life <= 0:
					if s.kind == "orb":
						var r: float = 34.0 + 22.0 * s.full
						for e in enemies.duplicate():
							if e.alive() and Rect2(s.x - r, s.y - r, r * 2.0, r * 2.0).intersects(e.rect()):
								hurt(e, s.dmg, s.force, true, false, s.way)
						light(s.x, Levels.GROUND if s.y > Levels.GROUND - 40.0 and s.y < Levels.GROUND else s.y)
					emit("burst_" + s.kind, s.x, s.y, s.look)
			"stones":
				if not s.get("stop", false) and level.solids.any(func(q): return q.has_point(Vector2(s.x + s.way * 8.0, s.y - 12.0))):
					s.life = 0
				_hit_once(s, Rect2(s.x - 20.0, s.y - 34.0, 40.0, 36.0), true)
			"pillar":
				if s.t == 12:
					emit("pillar", s.x, s.y)
					light(s.x, s.y)
				if s.t >= 12 and s.t < 30:
					_hit_once(s, Rect2(s.x - 24.0, s.y - 112.0, 48.0, 114.0), true)
	spells = spells.filter(func(s): return s.life > 0)

func _hit_once(s: Dictionary, box: Rect2, heavy: bool) -> void:
	_touch(box)
	for e in enemies.duplicate():
		if e.alive() and not e.id in s.hit and box.intersects(e.rect()):
			s.hit.append(e.id)
			hurt(e, s.dmg, s.force, heavy, true, s.way)

## Cold to all sides.
func frost(dmg: float) -> void:
	emit("frost", player.x, player.y - 20.0)
	for e in enemies.duplicate():
		if e.alive() and Vector2(e.x - player.x, (e.y - player.y) * 1.4).length() < 135.0:
			hurt(e, dmg, 16.0, false, true, 1 if e.x > player.x else -1)
			if e.alive() and not e.role in ["elite", "boss"] and not e.immune():
				e.frozen = Heroes.FROZEN

func skill_strike(box: Rect2, dmg: float, force: float, heavy: bool) -> void:
	_touch(box)
	for e in enemies.duplicate():
		if e.alive() and not e.id in player.hit_ids and box.intersects(e.rect()):
			player.hit_ids.append(e.id)
			hurt(e, dmg, force, heavy, true, 1 if e.x > player.x else -1)

## One enemy feels his weapon or his magic.
func hurt(e, scale: float, force: float, heavy: bool, by_skill: bool, dir: int) -> void:
	var magic: bool = Rules.WEAPONS[player.weapon.id].get("magic", false)
	var amount: float = Rules.damage_of(player.weapon) * (1.0 + player.gear.dmg / 100.0) * scale
	if by_skill and not magic: # energy helps the skills of a knight
		amount *= 1.0 + player.gear.magic / 100.0
	amount *= cathedral.power()
	if cathedral.on and cathedral.warded(self, e):
		amount *= cathedral.HELD
		force *= 0.3
		emit("warded", e.x, e.y - e.h * 0.6)
	if e.state == "idle" and e.species != "eel":
		e.set_state("chase")
	if e.role == "boss": # they stand firm against magic
		force *= 0.45
	e.take_hit(self, roundf(amount), dir, force * (1.0 + player.gear.force / 100.0), heavy)

## What a blow or a spell does to the things in the room.
func _touch(box: Rect2, back := true) -> void:
	if level.has("bell") and box.intersects(Rect2(level.bell.x - 24.0, level.bell.y - 46.0, 48.0, 46.0)):
		ring()
	heat.strike(self, box)
	webs.strike(self, box)
	siege.strike(self, box, player.facing)
	forge.strike(self, box)
	library.strike(self, box)
	cathedral.strike(self, box)
	garden.strike(self, box, player.act.get("heavy", false) or player.state == "skill")
	glass.strike(self, box, player.act.get("heavy", false) or player.state == "skill")
	for e in enemies.duplicate():
		if e.has_method("touched"):
			e.touched(self, box, player.facing)
	for s: Dictionary in shots if back else []:
		if s.kind == "soul" and not s.back and box.intersects(Rect2(s.x - 13.0, s.y - 13.0, 26.0, 26.0)):
			_send_back(s)

func player_strike(box: Rect2, scale: float, force: float, heavy := false, kick := false) -> void:
	_touch(box)
	for e in enemies.duplicate():
		if e.alive() and not e.id in player.hit_ids and box.intersects(e.rect()):
			player.hit_ids.append(e.id)
			var held := 1.0
			if cathedral.on and cathedral.warded(self, e): # somebody sings for this one
				held = cathedral.HELD
				emit("warded", e.x, e.y - e.h * 0.6)
			e.take_hit(self, roundf(cathedral.power() * held * Rules.damage_of(player.weapon) * (1.0 + player.gear.dmg / 100.0) * scale * (Rules.on_bones(player.weapon.id, player.act.name) if e.bones else 1.0)), player.facing, force * minf(1.0, held + 0.02) * (1.0 + player.gear.force / 100.0), heavy, kick)

func fingerprint() -> int:
	var s := [ticks, player.x, player.y, player.hp, player.stamina, player.state, player.t, rng.state, player.wet, tide_t, player.mana, spells.size()]
	s.append_array(heat.marks())
	s.append_array(webs.marks())
	s.append_array(siege.marks())
	s.append_array(glass.marks())
	s.append_array(garden.marks())
	s.append_array(forge.marks())
	s.append_array(library.marks())
	s.append_array(cathedral.marks())
	s.append_array([player.rot, player.sick])
	s.append_array(terrain.marks())
	s.append_array([player.air, player.flasks])
	for q: Dictionary in souls:
		s.append_array([q.x, q.y, q.t])
	for e in enemies:
		s.append_array([e.id, e.x, e.y, e.hp, e.state, e.t])
		if e.has_method("marks"):
			s.append_array(e.marks())
	return hash(s)
