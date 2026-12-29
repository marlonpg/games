extends RefCounted
## Who climbs: a calling, a level and four numbers, like in MU Online. Shared by the client and, later, the server.
## A hero is a plain Dictionary: {"name", "cls", "level", "exp", "points", "str", "agi", "vit", "ene"}.

const Rules := preload("res://sim/rules.gd")

const TOP := 400            # the highest level: four for every floor of the tower
const POINTS := 5           # for each level
const STATS := ["str", "agi", "vit", "ene"]
const STAT := {
	"str": {"name": "Strength", "about": "Damage, and what you can carry"},
	"agi": {"name": "Agility", "about": "Faster blows and more stamina"},
	"vit": {"name": "Vitality", "about": "Health"},
	"ene": {"name": "Energy", "about": "Mana, staffs and skills"},
}
## What they begin with, and what one point more gives.
const CALLINGS := {
	"knight": {"name": "Knight", "str": 28, "agi": 20, "vit": 25, "ene": 10, "hp": 100.0, "stamina": 100.0, "mana": 50.0, "bare": "shovel",
		"per_hp": 0.25, "per_mana": 0.3, "about": ["He buried the village, one by one.", "Heavy armor, any blade, and a shield.", "Close to his enemy he is at home."]},
	"mage": {"name": "Mage", "str": 18, "agi": 18, "vit": 15, "ene": 30, "hp": 90.0, "stamina": 95.0, "mana": 90.0, "bare": "branch",
		"per_hp": 0.25, "per_mana": 0.4, "about": ["She read what the graves say.", "Her staff throws fire from far away.", "Weak bones: keep your distance."]},
}
const LEVEL_HP := 0.2       # health for each level
const PER := {"dmg": 0.1, "carry": 0.03, "stamina": 0.1, "speed": 0.04, "armor": 0.05}
const SPEED_MAX := 30.0

## Skills cost mana. key: the number that casts it. ticks: how long the hero is busy. at: when it works.
const SKILLS := {
	"whirl": {"cls": "knight", "key": 1, "level": 5, "mana": 16, "name": "Whirl", "ticks": 30, "at": 9, "power": 1.5, "about": "A full turn with the weapon. It hits everyone around you."},
	"wave": {"cls": "knight", "key": 2, "level": 15, "mana": 22, "name": "Grave Wave", "ticks": 36, "at": 18, "power": 1.9, "about": "A blow on the floor. The stones run at your enemies and break guards."},
	"iron": {"cls": "knight", "key": 3, "level": 35, "mana": 35, "name": "Iron Will", "ticks": 26, "at": 14, "power": 0.0, "lasts": 600, "about": "For 10 seconds you take a third less damage and no blow stops you."},
	"burial": {"cls": "knight", "key": 4, "level": 60, "mana": 48, "name": "Burial", "ticks": 58, "at": 26, "power": 3.4, "about": "You jump, and come down like the lid of a grave."},
	"pillar": {"cls": "mage", "key": 1, "level": 5, "mana": 18, "name": "Pillar of Fire", "ticks": 34, "at": 14, "power": 2.1, "about": "Fire comes out of the floor under the next enemy in front of you."},
	"blink": {"cls": "mage", "key": 2, "level": 15, "mana": 14, "name": "Blink", "ticks": 14, "at": 5, "power": 0.0, "about": "You are gone, and stand somewhere else. Nothing can hit you on the way."},
	"barrier": {"cls": "mage", "key": 3, "level": 35, "mana": 30, "name": "Soul Barrier", "ticks": 26, "at": 14, "power": 0.0, "lasts": 900, "about": "For 15 seconds your mana takes half of every blow."},
	"frost": {"cls": "mage", "key": 4, "level": 60, "mana": 45, "name": "Grave Frost", "ticks": 40, "at": 18, "power": 1.9, "about": "Cold runs out of you to all sides. Small enemies freeze for two seconds."},
}
const FROZEN := 120

static func fresh(cls := "knight", name := "") -> Dictionary:
	var c: Dictionary = CALLINGS[cls]
	return {"name": name if name != "" else c.name, "cls": cls, "level": 1, "exp": 0, "points": 0, "str": c.str, "agi": c.agi, "vit": c.vit, "ene": c.ene}

## Experience from this level to the next.
static func need(level: int) -> int:
	return 24 + 5 * level

## A hero of this level who already used the points: parts of strength, agility, vitality and energy.
static func grown(cls: String, level: int, parts := []) -> Dictionary:
	if parts.is_empty():
		parts = [0.45, 0.2, 0.3, 0.05] if cls == "knight" else [0.12, 0.13, 0.25, 0.5]
	var h := fresh(cls)
	h.level = clampi(level, 1, TOP)
	for i in 4:
		h[STATS[i]] += int((h.level - 1) * POINTS * parts[i])
	return h

## Adds experience. Returns how many levels it gave.
static func gain(h: Dictionary, amount: int) -> int:
	var ups := 0
	if h.level >= TOP:
		return 0
	h.exp += amount
	while h.level < TOP and h.exp >= need(h.level):
		h.exp -= need(h.level)
		h.level += 1
		h.points += POINTS
		ups += 1
	if h.level >= TOP:
		h.exp = 0
	return ups

## What a kill teaches. Weak monsters teach a strong hero almost nothing.
static func worth(species: String, role: String, power: int, level: int, at := 0) -> int:
	at = Rules.MONSTER_LEVEL.get(species, 1) if at == 0 else at
	var x := 8.0 + 1.5 * at
	match role:
		"minion": return 0
		"elite": x *= 2.0 + 1.5 * power
		"boss": x *= 14.0
		"robber": x *= 2.0
	if species in Rules.SWARM:
		x *= 0.6
	return maxi(1, roundi(x * clampf(1.0 - (level - at - 12) * 0.035, 0.08, 1.0)))

## Points spent in this stat.
static func above(h: Dictionary, stat: String) -> float:
	return float(h[stat] - CALLINGS[h.cls][stat])

## Adds what the hero himself can do to the numbers of the gear.
static func add_to(s: Dictionary, h: Dictionary, magic: bool) -> void:
	var c: Dictionary = CALLINGS[h.cls]
	s.cls = h.cls
	s.level = h.level
	s.hp += c.hp - 100.0 + floorf(above(h, "vit") * c.per_hp + (h.level - 1) * LEVEL_HP)
	s.stamina += c.stamina - 100.0 + floorf(above(h, "agi") * PER.stamina)
	s.mana += c.mana + floorf(above(h, "ene") * c.per_mana)
	s.armor += floorf(above(h, "agi") * PER.armor)
	s.speed += minf(SPEED_MAX, above(h, "agi") * PER.speed)
	s.carry += above(h, "str") * PER.carry
	s.dmg += above(h, "ene" if magic else "str") * PER.dmg
	s.magic += above(h, "ene") * PER.dmg

static func skills(cls: String) -> Array:
	return SKILLS.keys().filter(func(k): return SKILLS[k].cls == cls)

static func skill_of(cls: String, key: int) -> String:
	for k: String in SKILLS:
		if SKILLS[k].cls == cls and SKILLS[k].key == key:
			return k
	return ""
