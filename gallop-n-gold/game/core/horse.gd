class_name Horse extends RefCounted
## One horse. Identity never changes; base attributes, hidden potential and current condition are kept apart.
var id: int; var name := ""; var breed := "thoroughbred"; var sex := "mare"; var birth := 0; var owner := "player"
var genes := {}; var attrs := {}; var potential := {}; var temperament := "Steady"
var cond := {"health": 100.0, "energy": 100.0, "fed": 80.0, "clean": 80.0, "mood": 70.0}
var hoof_day := 0; var injury := {}; var plan := "rest"; var trained_day := -1; var revealed := false; var insight := 0.0
var sire := 0; var dam := 0; var generation := 0
var record := {"runs": 0, "wins": 0, "places": 0, "earnings": 0}; var history: Array = []
var equip := {"saddle": "saddle_race", "cloth": "cloth_white", "bridle": "bridle_brown", "blinkers": "", "legs": ""}
var retired := false; var breed_ready := 0; var pregnant := {}; var turnout := false; var stable := -1; var bought_for := 0; var hint := ""
const FIELDS := ["id", "name", "breed", "sex", "birth", "owner", "genes", "attrs", "potential", "temperament", "cond", "hoof_day", "injury", "plan", "trained_day", "revealed", "insight", "sire", "dam", "generation", "record", "history", "equip", "retired", "breed_ready", "pregnant", "turnout", "stable", "bought_for", "hint"]
const TEMPERS := [["Fiery", 0], ["Nervous", 25], ["Playful", 42], ["Steady", 55], ["Calm", 70], ["Unflappable", 85]]

func to_dict() -> Dictionary:
	var d := {}
	for f in FIELDS: d[f] = get(f)
	return d.duplicate(true)

static func from_dict(d: Dictionary) -> Horse:
	var h := Horse.new()
	for f in FIELDS:
		if not d.has(f): continue
		var v: Variant = d[f]; var cur: Variant = h.get(f)
		if cur is int: h.set(f, int(v))
		elif cur is Dictionary and f in ["cond", "record", "equip"]: cur.merge(v.duplicate(true), true)
		else: h.set(f, v.duplicate(true) if v is Dictionary or v is Array else v)
	return h

static func generate(r: RandomNumberGenerator, rating: float, breed_ := "", age_years := -1.0, day := 0) -> Horse:
	var h := Horse.new()
	h.breed = breed_ if breed_ != "" else pick_breed(r)
	h.sex = "mare" if r.randf() < .5 else "stallion"
	h.genes = Genetics.random_genes(h.breed, r)
	var a := age_years if age_years >= 0 else r.randf_range(2.1, 7.0)
	h.birth = day - int(a * Db.econ.year_days); h.hoof_day = day - r.randi() % 10
	var bias: Dictionary = Db.breeds[h.breed].bias
	for k in Db.ATTRS:
		h.attrs[k] = clampf(rating + bias[k] * .8 + r.randfn(0, 6.5), 5, 96)
		h.potential[k] = clampf(h.attrs[k] + maxf(3, r.randfn(17, 8)) * clampf(1.6 - a * .12, .5, 1.5), h.attrs[k], 99)
	h.name = pick_name(r); h.set_temper()
	for k in h.cond: h.cond[k] = r.randf_range(68, 95)
	h.cond.health = r.randf_range(85, 100)
	return h

static func pick_breed(r: RandomNumberGenerator) -> String:
	var t := 0.0
	for b in Db.breeds: t += Db.breeds[b].weight
	var x := r.randf() * t
	for b in Db.breeds:
		x -= Db.breeds[b].weight
		if x <= 0: return b
	return "thoroughbred"
static func pick_name(r: RandomNumberGenerator) -> String: return Db.names.first[r.randi() % Db.names.first.size()] + " " + Db.names.second[r.randi() % Db.names.second.size()]
func set_temper() -> void:
	for t in TEMPERS: if attrs.temper >= t[1]: temperament = t[0]

func age_days(day: int) -> int: return day - birth
func age(day: int) -> float: return float(day - birth) / Db.econ.year_days
func stage(day: int) -> String:
	var d := age_days(day)
	return "Foal" if d < Db.econ.foal_days else ("Yearling" if d < Db.econ.adult_days else ("Retired" if retired else "Adult"))
func age_text(day: int) -> String:
	var a := age(day); return "%d days" % age_days(day) if a < 1 else "%d yr" % int(a)
func is_adult(day: int) -> bool: return age_days(day) >= Db.econ.adult_days
func overall() -> float: return rate(attrs)
func potential_overall() -> float: return rate(potential)
static func rate(a: Dictionary) -> float: return a.speed * .34 + a.accel * .17 + a.stamina * .21 + a.recovery * .10 + a.agility * .10 + a.temper * .08
func look(day: int) -> Dictionary: return Genetics.look(genes, age_days(day))
func coat_text(day: int) -> String: return Genetics.describe(genes, age_days(day))

## 0..1, how ready the horse is to work or race.
func readiness() -> float: return clampf(cond.energy * .0042 + cond.health * .0025 + cond.fed * .0015 + cond.mood * .001 + cond.clean * .0008, 0, 1)
func weakest() -> String:
	var worst := ""; var lo := 45.0
	for k in cond: if cond[k] < lo: lo = cond[k]; worst = k
	return worst
const COND_NOTE := {"health": "Health is low. Rest, or call the vet.", "energy": "Tired from work. Needs rest.", "fed": "Hungry. Feed before racing.", "clean": "Needs a groom.", "mood": "Low spirits. Turnout or a treat helps."}
func condition_note() -> String:
	if not injury.is_empty(): return "%s: %d days of rest left." % [injury.name, injury.days]
	return COND_NOTE.get(weakest(), "In good shape.")

func can_race(day: int, for_day := -1) -> String:   ## "" when eligible, otherwise the reason
	var d := for_day if for_day >= 0 else day
	if retired: return "%s is retired." % name
	if not is_adult(d): return "Too young. Horses race from two years old."
	if not injury.is_empty() and injury.days > d - day: return "Recovering from: %s." % injury.name
	if not pregnant.is_empty(): return "In foal."
	if for_day < 0 or for_day == day:
		if cond.health < 40: return "Health is too low to race."
		if cond.energy < 25: return "Too tired to race."
	return ""

func best_at() -> String:
	var e: float = attrs.accel * .6 + attrs.speed * .4 - attrs.stamina
	var d := "sprints (600-800 m)" if e > 9 else ("staying races (1600 m and up)" if e < -8 else "middle distances (1000-1200 m)")
	var top := "speed"
	for k in Db.ATTRS: if attrs[k] > attrs[top]: top = k
	return "Best at %s. Strongest trait: %s." % [d, Db.ATTR_NAME[top].to_lower()]
