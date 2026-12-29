class_name OrganizeSession
extends RefCounted
## Pure rules of the "Organizar" mode. Knows nothing about sprites or UI.

enum Result { NONE, STORED, REJECTED, LOCKED }
const POINTS := 100
const STREAK_BONUS := 20
const STREAK_CAP := 5
const MISTAKE_COST := 50

var level: Dictionary
var stored: Array[String] = []
var selected := ""
var mistakes := 0
var score := 0
var streak := 0
var _objects := {}

func _init(level_data: Dictionary, stored_ids: Array = [], past := {}) -> void:
	level = level_data
	mistakes = int(past.get("mistakes", 0))
	score = int(past.get("score", 0))
	streak = int(past.get("streak", 0))
	for o in level.objects:
		_objects[o.object_id] = o
	# Restore in a legal order, ignoring anything that no longer fits the level.
	var pending := stored_ids.duplicate()
	var progressed := true
	while progressed:
		progressed = false
		for id in pending.duplicate():
			if _objects.has(id) and is_accessible(id):
				stored.append(id)
				pending.erase(id)
				progressed = true

func is_stored(id: String) -> bool:
	return stored.has(id)

func is_accessible(id: String) -> bool:
	if not _objects.has(id) or is_stored(id):
		return false
	for b in _objects[id].blockers:
		if not is_stored(b):
			return false
	return true

func accessible_ids() -> Array[String]:
	var out: Array[String] = []
	for id in _objects:
		if is_accessible(id):
			out.append(id)
	return out

## Selecting the selected object again cancels. Returns true when something is selected.
func select(id: String) -> bool:
	if not is_accessible(id):
		return false
	selected = "" if selected == id else id
	return selected != ""

func cancel() -> void:
	selected = ""

func accepts(id: String, destination_id: String) -> bool:
	return _objects.has(id) and _objects[id].valid_destination_ids.has(destination_id)

func locks() -> Dictionary:
	return level.get("locks", {})

func is_key(id: String) -> bool:
	return locks().values().has(id)

## A locked destination takes nothing until its key has been used on it.
func is_locked(destination_id: String) -> bool:
	return locks().has(destination_id) and not is_stored(locks()[destination_id])

func stars() -> int:
	return 3 if mistakes == 0 else (2 if mistakes <= 2 else 1)

func progress_data() -> Dictionary:
	return {"ids": stored.duplicate(), "mistakes": mistakes, "score": score, "streak": streak}

## Tries to store the selected object. {result, object_id, revealed, points}
func store_in(destination_id: String) -> Dictionary:
	if selected == "":
		return {"result": Result.NONE, "object_id": "", "revealed": [], "points": 0}
	var id := selected
	# Trying a locked chest teaches the rule; it is not a mistake.
	if is_locked(destination_id) and not is_key(id):
		return {"result": Result.LOCKED, "object_id": id, "revealed": [], "points": 0}
	if not accepts(id, destination_id):
		mistakes += 1
		streak = 0
		var lost := mini(MISTAKE_COST, score)
		score -= lost
		return {"result": Result.REJECTED, "object_id": id, "revealed": [], "points": -lost}
	var before := accessible_ids()
	stored.append(id)
	selected = ""
	streak += 1
	var points := POINTS + STREAK_BONUS * mini(streak - 1, STREAK_CAP)
	score += points
	var revealed: Array[String] = []
	for a in accessible_ids():
		if not before.has(a):
			revealed.append(a)
	return {"result": Result.STORED, "object_id": id, "revealed": revealed, "points": points}

func total_for(destination_id: String) -> int:
	return _objects.keys().filter(func(id): return accepts(id, destination_id) and not is_key(id)).size()

func count_for(destination_id: String) -> int:
	return stored.filter(func(id): return accepts(id, destination_id) and not is_key(id)).size()

func total() -> int:
	return _objects.size()

func done_count() -> int:
	return stored.size()

func is_complete() -> bool:
	return stored.size() == _objects.size()
