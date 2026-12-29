class_name LevelValidator
extends RefCounted
## Content checklist from PRD 15.5. Returns a list of problems (empty = valid).

const VISIBLE_AREA := Rect2(0, 200, 360, 306) # art pixels never covered by the interface at 16:9

static func validate(level: Dictionary, catalog: Dictionary) -> PackedStringArray:
	var errors := PackedStringArray()
	for key in ["level_id", "name", "environment", "mode", "objects", "destinations"]:
		if not level.has(key):
			errors.append("missing field %s" % key)
	if not errors.is_empty():
		return errors
	var ids := {}
	for o in level.objects:
		if ids.has(o.object_id):
			errors.append("duplicate id %s" % o.object_id)
		ids[o.object_id] = o
		if not catalog.items.has(o.item):
			errors.append("%s: unknown item %s" % [o.object_id, o.item])
		if not VISIBLE_AREA.has_point(Vector2(o.position[0], o.position[1])):
			errors.append("%s: outside the tappable area" % o.object_id)
	for o in level.objects:
		for b in o.blockers:
			if not ids.has(b):
				errors.append("%s: unknown blocker %s" % [o.object_id, b])
	if not errors.is_empty():
		return errors
	if level.mode == "find":
		if level.targets.is_empty():
			errors.append("no targets")
		for t in level.targets:
			if not ids.has(t):
				errors.append("unknown target %s" % t)
		return errors
	for o in level.objects:
		var category: String = catalog.items[o.item].category
		if level.get("locks", {}).values().has(o.object_id):
			continue # a key belongs to the chest it opens, whatever its category
		if o.valid_destination_ids.is_empty():
			errors.append("%s: no destination" % o.object_id)
		for d in o.valid_destination_ids:
			if not level.destinations.has(d):
				errors.append("%s: destination %s not in level" % [o.object_id, d])
			elif not catalog.destinations[d].accepts.has(category):
				errors.append("%s: %s does not accept %s" % [o.object_id, d, category])
	for d in level.get("locks", {}):
		var key_id: String = level.locks[d]
		if not level.destinations.has(d) or not ids.has(key_id) or not ids[key_id].valid_destination_ids.has(d):
			errors.append("bad lock on %s" % d)
			return errors
	# Play it greedily: storing never blocks anything, so greedy play proves solvability.
	var s := OrganizeSession.new(level)
	if s.accessible_ids().is_empty():
		errors.append("no initial action")
	var moved := true
	while moved:
		moved = false
		for id in s.accessible_ids():
			var d: String = ids[id].valid_destination_ids[0]
			if s.is_locked(d) and not s.is_key(id):
				continue
			s.cancel()
			s.select(id)
			moved = s.store_in(d).result == OrganizeSession.Result.STORED
			break
	if not s.is_complete():
		errors.append("unsolvable (circular blockers or key behind its own lock)")
	return errors
