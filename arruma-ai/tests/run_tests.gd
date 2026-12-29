extends SceneTree
## godot --headless --path . -s res://tests/run_tests.gd
var fails := 0
var checks := 0

func ok(cond: bool, what: String) -> void:
	checks += 1
	if not cond:
		fails += 1
		printerr("FAIL  ", what)

func js(p: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(p))

func _initialize() -> void:
	var catalog := js("res://data/catalog.json")
	var organize := 0
	var find := 0
	for f in DirAccess.get_files_at("res://data/levels"):
		var l := js("res://data/levels/" + f)
		var errors := LevelValidator.validate(l, catalog)
		ok(errors.is_empty(), f + ": " + ", ".join(errors))
		if not errors.is_empty():
			continue # playing an unsolvable level would never end
		visibility(l, catalog)
		if l.mode == "organize":
			organize += 1
			random_play(l)
		else:
			find += 1
	ok(organize >= 40 and find >= 20, "PRD content volume")
	first_level(js("res://data/levels/BED-001.json"))
	validator_negative(js("res://data/levels/BED-001.json"), catalog)
	find_rules(js("res://data/levels/FIND-001.json"))
	saves()
	scoring(js("res://data/levels/BED-001.json"))
	locks(js("res://data/levels/BED-005.json"), catalog)
	var s := js("res://data/strings.json")
	ok(s.pt_BR.keys() == s.en.keys(), "same string keys in both languages")
	print("%d checks, %d failures" % [checks, fails])
	quit(1 if fails else 0)

## Every wrong and right combination of BED-001, exactly as the PRD lists it.
func first_level(l: Dictionary) -> void:
	var s := OrganizeSession.new(l)
	ok(Array(s.accessible_ids()) == ["BOOK-01", "TOY-02", "CLOTH-03"], "three objects reachable at start")
	ok(s.store_in("BIN-BOOKS").result == OrganizeSession.Result.NONE, "destination without selection does nothing")
	ok(s.select("BOOK-01"), "select")
	ok(not s.select("BOOK-01") and s.selected == "", "tapping again cancels")
	for turn in l.objects.size():
		var id: String = s.accessible_ids()[0]
		for o in l.objects:
			if not s.is_accessible(o.object_id):
				ok(not s.select(o.object_id), "blocked/stored cannot be selected")
		s.select(id)
		for d in l.destinations:
			if not s.accepts(id, d):
				ok(s.store_in(d).result == OrganizeSession.Result.REJECTED and s.selected == id and not s.is_stored(id), "wrong bin keeps the object")
		for d in l.destinations:
			if s.accepts(id, d):
				ok(s.store_in(d).result == OrganizeSession.Result.STORED, "right bin stores")
				break
	ok(s.mistakes == 18, "18 wrong combinations")
	for d in l.destinations:
		ok(s.count_for(d) == 3 and s.total_for(d) == 3, "3/3")

## Random order must always reach the end, and resuming at any point must be equivalent.
func random_play(l: Dictionary) -> void:
	seed(7)
	for run in 20:
		var s := OrganizeSession.new(l)
		while not s.is_complete():
			var a := s.accessible_ids()
			if a.is_empty():
				ok(false, l.level_id + " dead end")
				return
			var pick: String = a.pick_random()
			s.cancel()
			s.select(pick)
			for d in l.destinations:
				if s.accepts(pick, d):
					var locked := s.is_locked(d) and not s.is_key(pick)
					var res: int = s.store_in(d).result
					if res != (OrganizeSession.Result.LOCKED if locked else OrganizeSession.Result.STORED):
						ok(false, l.level_id + " unexpected result")
						return
					break
			var r := OrganizeSession.new(l, s.stored)
			if r.stored.size() != s.stored.size() or r.accessible_ids() != s.accessible_ids():
				ok(false, l.level_id + " resume mismatch")
				return
	ok(true, "random play")

func scoring(l: Dictionary) -> void:
	var s := OrganizeSession.new(l)
	s.select("BOOK-01")
	ok(s.store_in("BIN-TOYS").points == 0 and s.score == 0, "score never goes below zero")
	ok(s.store_in("BIN-BOOKS").points == 100, "first correct is 100")
	s.select("TOY-02")
	ok(s.store_in("BIN-TOYS").points == 120, "streak adds a bonus")
	s.select("CLOTH-03")
	ok(s.store_in("BIN-TOYS").points == -50 and s.score == 170 and s.streak == 0, "mistake costs 50 and breaks the streak")
	ok(s.stars() == 2, "2 mistakes = 2 stars")
	var r := OrganizeSession.new(l, s.stored, s.progress_data())
	ok(r.score == 170 and r.mistakes == 2, "score survives a resume")
	var f := FindSession.new(js("res://data/levels/FIND-001.json"))
	f.try_find(f.level.targets[0])
	ok(f.stars() == 3 and f.use_hint() == -50 and f.score == 50 and f.stars() == 2, "hints cost points and a star")

func locks(l: Dictionary, catalog: Dictionary) -> void:
	var s := OrganizeSession.new(l)
	ok(s.is_locked("BIN-TOYS"), "chest starts locked")
	s.select("BOOK-01")
	ok(s.store_in("BIN-TOYS").result == OrganizeSession.Result.LOCKED and s.mistakes == 0, "locked chest is not a mistake")
	s.store_in("BIN-BOOKS")
	s.select("KEY-01")
	ok(s.store_in("BIN-TOYS").result == OrganizeSession.Result.STORED and not s.is_locked("BIN-TOYS"), "key opens the chest")
	ok(s.count_for("BIN-TOYS") == 0, "key is not counted as a toy")
	var c: Dictionary = l.duplicate(true)
	for o in c.objects:
		if o.object_id == "KEY-01":
			o.blockers = [c.objects.filter(func(x): return x.object_id.begins_with("TOY"))[0].object_id]
	ok(not LevelValidator.validate(c, catalog).is_empty(), "key behind its own lock detected")

func validator_negative(l: Dictionary, catalog: Dictionary) -> void:
	var c: Dictionary = l.duplicate(true)
	c.objects[0].blockers = [c.objects[2].object_id]
	ok(not LevelValidator.validate(c, catalog).is_empty(), "circular blockers detected")
	c = l.duplicate(true)
	c.objects[0].valid_destination_ids = ["BIN-TOYS"]
	ok(not LevelValidator.validate(c, catalog).is_empty(), "wrong destination detected")
	ok(OrganizeSession.new(l, ["CLOTH-01", "nope"]).stored.is_empty(), "illegal save is ignored")

func find_rules(l: Dictionary) -> void:
	var s := FindSession.new(l)
	for o in l.objects:
		if not s.is_target(o.object_id):
			ok(not s.try_find(o.object_id), "distractor ignored")
	for t in l.targets:
		ok(s.try_find(t) and not s.try_find(t), "target counted once")
	ok(s.is_complete(), "find completes")

func saves() -> void:
	var p := "user://test_save.json"
	var s := SaveStore.new(p)
	ok(s.write({"a": 1}) and s.write({"a": 2}) and s.read().a == 2, "save roundtrip")
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string("{broken")
	f.close()
	ok(s.read().get("a") == 1, "corrupted save falls back to backup")
	for x in ["", ".bak"]:
		DirAccess.remove_absolute(p + x)

## Fairness: reachable objects / find targets must show enough pixels.
func visibility(l: Dictionary, catalog: Dictionary) -> void:
	var owner := {}
	var totals := {}
	var objs: Array = l.objects.duplicate()
	objs.sort_custom(func(a, b): return a.layer < b.layer)
	for o in objs:
		var img := Image.load_from_file(ProjectSettings.globalize_path("res://assets/art/items/%s.png" % catalog.items[o.item].sprite))
		totals[o.object_id] = 0
		for y in img.get_height():
			for x in img.get_width():
				if img.get_pixel(x, y).a > 0.5:
					owner[Vector2i(o.position[0] - 28 + x, o.position[1] - 24 + y)] = o.object_id
					totals[o.object_id] += 1
	var seen := {}
	for k in owner:
		seen[owner[k]] = seen.get(owner[k], 0) + 1
	for o in objs:
		var ratio: float = float(seen.get(o.object_id, 0)) / totals[o.object_id]
		if l.mode == "find" and l.targets.has(o.object_id):
			ok(ratio >= 0.4, "%s %s (%s) only %d%% visible" % [l.level_id, o.object_id, o.item, ratio * 100])
		elif l.mode == "organize" and o.blockers.is_empty():
			ok(ratio >= 0.6, "%s %s (%s) reachable but only %d%% visible" % [l.level_id, o.object_id, o.item, ratio * 100])
