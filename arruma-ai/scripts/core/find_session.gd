class_name FindSession
extends RefCounted
## Pure rules of the "Encontrar" mode.

var level: Dictionary
var found: Array[String] = []
var hints := 0
var score := 0

const POINTS := 100
const HINT_COST := 50

func _init(level_data: Dictionary, found_ids: Array = [], past := {}) -> void:
	level = level_data
	hints = int(past.get("mistakes", 0))
	score = int(past.get("score", 0))
	for id in found_ids:
		if level.targets.has(id) and not found.has(id):
			found.append(id)

func is_target(id: String) -> bool:
	return level.targets.has(id)

## True only the first time a target is tapped.
func try_find(id: String) -> bool:
	if not is_target(id) or found.has(id):
		return false
	found.append(id)
	score += POINTS
	return true

## Wrong taps are free in this mode; only hints cost points and stars.
func use_hint() -> int:
	hints += 1
	var lost := mini(HINT_COST, score)
	score -= lost
	return -lost

func stars() -> int:
	return 3 if hints == 0 else (2 if hints == 1 else 1)

func progress_data() -> Dictionary:
	return {"ids": found.duplicate(), "mistakes": hints, "score": score}

func remaining() -> Array:
	return level.targets.filter(func(id): return not found.has(id))

func total() -> int:
	return level.targets.size()

func done_count() -> int:
	return found.size()

func is_complete() -> bool:
	return found.size() == level.targets.size()
