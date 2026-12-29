extends Node
## Read-only game data. All tunable values come from res://data/*.json.
var breeds: Dictionary; var coats: Dictionary; var names: Dictionary; var stables: Array; var silks: Array; var colors: Array
var tiers: Array; var courses: Array; var race: Dictionary; var econ: Dictionary; var items: Array; var buildings: Dictionary; var staff: Dictionary
var item: Dictionary = {}
var sheets: Dictionary; var sprites: Dictionary
const ATTRS := ["speed", "accel", "stamina", "recovery", "agility", "temper"]
const ATTR_NAME := {"speed": "Speed", "accel": "Acceleration", "stamina": "Stamina", "recovery": "Recovery", "agility": "Agility", "temper": "Temperament"}
const ATTR_DESC := {"speed": "Top speed on the straight.", "accel": "How fast they leave the gate and respond to a burst.", "stamina": "How long they can hold a pace. Decides long races.", "recovery": "Faster burst cooldown, and less tired after work.", "agility": "Quick lane changes and speed through the bends.", "temper": "Calm horses run to form. Nervous ones can spook."}

func _init() -> void:
	breeds = j("breeds"); coats = j("coats"); names = j("names"); stables = j("stables"); silks = j("silks"); colors = j("colors")
	tiers = j("tiers"); courses = j("courses"); race = j("race"); econ = j("economy"); items = j("items"); buildings = j("buildings"); staff = j("staff")
	for i in items: item[i.id] = i
	var m: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/art/manifests/sprites.json"))
	sheets = m.sheets; sprites = m.sprites

## Captures and tests keep their files away from the player's save.
static func sandbox() -> bool: return OS.has_environment("GNG_SHOT") or "game/tests/run_tests.gd" in " ".join(OS.get_cmdline_args())
static func j(n: String) -> Variant:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % n))
	assert(v != null, "bad data file " + n)
	return v

func tier(id: String) -> Dictionary:
	for t in tiers: if t.id == id: return t
	return tiers[0]
func course(id: String) -> Dictionary:
	for c in courses: if c.id == id: return c
	return courses[0]

static func money(v: float) -> String:
	var s := str(absi(roundi(v))); var o := ""
	for i in s.length():
		if i > 0 and (s.length() - i) % 3 == 0: o += ","
		o += s[i]
	return ("-$" if v < 0 else "$") + o
