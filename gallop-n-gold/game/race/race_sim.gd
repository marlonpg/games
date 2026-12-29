class_name RaceSim extends RefCounted
## Deterministic race model, shared by the playable race, instant results and tests. No nodes, no globals beyond tuning data.
class Runner:
	var name := ""; var hid := 0; var stable := -1; var is_player := false; var horse: Horse; var style := "stalker"; var skill := .6
	var speed := 50.0; var accel := 50.0; var stam := 50.0; var rec := 50.0; var agi := 50.0; var temper := 50.0
	var vmax := 17.0; var endurance := 100.0; var form := 1.0; var gate := 0
	var s := 0.0; var v := 0.0; var lane := 0.0; var target := 0; var pace := 1; var st := 1.0; var burst := 0.0; var burst_pow := 0.0; var cool := 0.0
	var tired := false; var draft := false; var blocked := false; var spook := 0.0; var finish := -1.0; var place := 0; var think := 0.0
	var phase := 0.0; var react := 0.0; var t_draft := 0.0; var t_block := 0.0; var t_tired := 0.0; var bursts := 0; var perfect := 0; var splits: Array = []

var C: Dictionary = Db.race; var rng := RandomNumberGenerator.new(); var runners: Array[Runner] = []; var distance := 1000.0; var time := 0.0; var started := false; var done := false; var surface := "turf"
var order: Array[Runner] = []; var events: Array = []
const DT := 1.0 / 60.0

func setup(entries: Array, dist: float, seed_: int, surf := "turf") -> RaceSim:
	rng.seed = seed_; distance = dist; surface = surf
	var gates := range(entries.size()); for i in range(gates.size() - 1, 0, -1): var j := rng.randi() % (i + 1); var t: int = gates[i]; gates[i] = gates[j]; gates[j] = t
	for i in entries.size():
		var e: Dictionary = entries[i]; var h: Horse = e.horse; var r := Runner.new()
		r.horse = h; r.name = h.name; r.hid = h.id; r.stable = e.get("stable", h.stable); r.is_player = e.get("player", false); r.style = e.get("style", "stalker"); r.skill = e.get("skill", .7)
		var f := lerpf(C.condition_floor, 1.0, h.readiness()); r.form = f * (1.0 + clampf(rng.randfn(0, .006 + .012 * (1 - h.attrs.temper / 100.0)), -.03, .03))
		r.speed = h.attrs.speed; r.accel = h.attrs.accel; r.stam = h.attrs.stamina; r.rec = h.attrs.recovery; r.agi = h.attrs.agility; r.temper = h.attrs.temper
		r.vmax = (C.speed_base + C.speed_per * r.speed) * r.form; r.endurance = (C.endurance_base + C.endurance_per * r.stam) * f
		r.st = .72 + .28 * h.cond.energy / 100.0; r.gate = gates[i]; r.lane = gates[i]; r.target = gates[i]; r.phase = rng.randf(); r.react = rng.randf_range(.05, .32) * (1.3 - r.skill)
		runners.append(r); order.append(r)
	return self

func bend_at(s: float) -> float:   ## 0 straight .. 1 on a bend; finish line sits near the end of the home straight
	var p := fposmod(s - distance + C.straight * .85, C.loop); var half: float = C.loop / 2.0
	p = fposmod(p, half)
	return 0.0 if p < C.straight else 1.0

func radius() -> float: return (C.loop - 2.0 * C.straight) / TAU

func start() -> void: started = true; for r in runners: if r.is_player: r.react = .22

func command(r: Runner, what: String, power := 0.0) -> bool:
	match what:
		"pace_up": if r.pace < 2: r.pace += 1; return true
		"pace_down": if r.pace > 0: r.pace -= 1; return true
		"in": if r.target > 0: r.target -= 1; return true
		"out": if r.target < C.lanes - 1: r.target += 1; return true
		"burst":
			if r.burst > 0 or r.cool > 0 or r.st < .06 or r.finish >= 0: return false
			r.burst = C.burst_time; r.burst_pow = 1.0 + C.perfect_bonus * power; r.st = maxf(0, r.st - C.burst_cost * (1.0 - .35 * power)); r.cool = C.burst_cool_base - C.burst_cool_per * r.rec; r.bursts += 1
			if power > .8: r.perfect += 1
			return true
	return false

func tick(dt := DT) -> void:
	if not started or done: return
	time += dt
	for r in runners: _step(r, dt)
	order.sort_custom(func(a: Runner, b: Runner) -> bool:
		if a.finish >= 0 and b.finish >= 0: return a.finish < b.finish
		if (a.finish >= 0) != (b.finish >= 0): return a.finish >= 0
		return a.s > b.s if a.s != b.s else a.hid < b.hid)
	var n := 0
	for i in order.size(): order[i].place = i + 1; n += int(order[i].finish >= 0)
	if n == order.size(): done = true

func _step(r: Runner, dt: float) -> void:
	if time < r.react: return
	if r.finish >= 0:
		r.v = move_toward(r.v, 9.0, dt * 1.6); r.s += r.v * dt; return
	if not r.is_player: _ai(r, dt)
	var bend := bend_at(r.s); var vt: float = r.vmax * C.pace_speed[r.pace]
	r.burst = maxf(0, r.burst - dt)
	if r.burst <= 0: r.cool = maxf(0, r.cool - dt)
	if r.burst > 0: vt = maxf(vt, r.vmax * C.pace_speed[1]) + r.vmax * C.burst_speed * r.burst_pow
	# neighbours: slipstream and traffic
	r.draft = false; r.blocked = false; var ahead_v := 99.0
	for o in runners:
		if o == r: continue
		var gap := o.s - r.s; var dl := absf(o.lane - r.lane)
		if gap > 0 and dl < .8:
			if gap < C.body_len + .25: r.blocked = true; ahead_v = minf(ahead_v, o.v)
			elif gap < C.draft_far: r.draft = true
	if r.draft and r.burst <= 0: vt *= 1 + C.draft_speed
	if bend > 0: vt *= 1.0 - .035 * (1 - r.agi / 100.0)
	if r.tired: vt = minf(vt, r.vmax * C.tired_speed)
	if r.spook > 0: r.spook -= dt; vt *= .93
	elif rng.randf() < C.spook * dt * 60.0 * .06 * pow(1 - r.temper / 100.0, 2): r.spook = 1.6; events.append([time, "spook", r])
	var a: float = (C.accel_base + C.accel_per * r.accel) * clampf(1.25 - r.v / r.vmax, .12, 1.0)
	r.v = move_toward(r.v, vt, (a if vt > r.v else 2.6) * dt)
	if r.blocked and r.v > ahead_v: r.v = move_toward(r.v, ahead_v, 9.0 * dt); r.t_block += dt
	# stamina
	var drain: float = C.pace_drain[r.pace] * (1 - C.draft_save if r.draft else 1.0) / r.endurance
	if r.pace == 0: drain -= C.recovery_base + C.recovery_per * r.rec
	r.st = clampf(r.st - drain * dt, 0, 1)
	if r.st <= 0.001 and not r.tired: r.tired = true; events.append([time, "tired", r])
	if r.tired:
		r.st = minf(1, r.st + (.012 + .0004 * r.rec) * dt); r.t_tired += dt
		if r.st > .10: r.tired = false
	if r.draft: r.t_draft += dt
	# lane change, refused when the neighbour lane is occupied alongside
	if absf(r.lane - r.target) > .01:
		var nl := move_toward(r.lane, float(r.target), (C.lane_rate_base + C.lane_rate_per * r.agi) * dt); var free := true
		for o in runners:
			if o != r and absf(o.s - r.s) < C.body_len and absf(o.lane - nl) < .9 and absf(o.lane - nl) < absf(o.lane - r.lane): free = false; break
		if free: r.lane = nl
		elif absf(r.lane - roundf(r.lane)) > .02: r.lane = move_toward(r.lane, roundf(r.lane), dt)
		if not free and not r.is_player: r.target = roundi(r.lane)
	var ds := r.v * dt
	if bend > 0: var rad := radius(); ds *= rad / (rad + r.lane * C.lane_width * .55)
	var s0 := r.s; r.s += ds; r.phase = fposmod(r.phase + r.v * dt / 6.0, 1.0)
	if r.s >= distance: r.finish = time - dt + dt * (distance - s0) / maxf(ds, .0001); events.append([time, "finish", r])

func _ai(r: Runner, dt: float) -> void:
	r.think -= dt
	if r.think > 0: return
	r.think = rng.randf_range(.18, .4)
	var left := distance - r.s; var frac := r.s / distance; var tl := left / (r.vmax * .9); var have := r.st * r.endurance
	var bias: float = {"front": 1.12, "stalker": 1.0, "closer": .9}[r.style] + rng.randfn(0, .10 * (1.2 - r.skill))
	# spend evenly: work out which pace the remaining stamina can pay for
	var ratio := have / maxf(tl, .1) * bias
	if frac < .55: r.pace = 2 if ratio > (1.75 if r.style == "front" else 2.05) else (1 if ratio > (.80 if r.style != "closer" else 1.0) else 0)
	else: r.pace = 2 if ratio > 1.62 else (1 if ratio > .74 else 0)
	if frac < .08 and r.style == "front" and r.stam > 25: r.pace = 2
	var want: float = {"front": .82, "stalker": .72, "closer": .64}[r.style]
	if (frac > want and r.st > .14 or r.st * r.endurance > tl * 2.1) and r.cool <= 0 and not r.blocked and rng.randf() < .3 + r.skill * .5: command(r, "burst", 1.0 if rng.randf() < r.skill * .55 else .2)
	# lanes: go round traffic, otherwise drift to the rail
	if absf(r.lane - r.target) < .05:
		if r.blocked or r.draft and frac > want and r.burst > 0:
			for d in ([-1, 1] if rng.randf() < .5 else [1, -1]): if _free(r, r.target + d, 3.5): r.target += d; break
		elif r.target > 0 and frac > .05 and _free(r, r.target - 1, 4.2) and not _wall(r, r.target - 1): r.target -= 1

func _free(r: Runner, l: int, gap: float) -> bool:
	if l < 0 or l >= C.lanes: return false
	for o in runners: if o != r and absf(o.lane - l) < .9 and absf(o.s - r.s) < gap: return false
	return true
func _wall(r: Runner, l: int) -> bool:   # slower horse just ahead on that lane
	for o in runners: if o != r and absf(o.lane - l) < .9 and o.s > r.s and o.s - r.s < 9 and o.v < r.v + .25: return true
	return false

func run_all(dt := .05) -> RaceSim:   ## headless resolve; the player's horse is ridden by the jockey AI
	for r in runners: r.is_player = false
	start()
	while not done and time < 400: tick(dt)
	return self

func result() -> Array:
	var o := []
	for r in order: o.append({"hid": r.hid, "name": r.name, "stable": r.stable, "time": r.finish, "place": r.place})
	return o

func explain(r: Runner) -> Array:   ## plain-language reasons for the result screen
	var o := []
	if r.perfect > 0: o.append(["good", "%d perfect burst%s" % [r.perfect, "" if r.perfect == 1 else "s"]])
	if r.t_draft > distance / 170.0: o.append(["good", "Saved stamina in the slipstream (%.0f s)" % r.t_draft])
	if r.t_tired > 1.0: o.append(["bad", "Ran out of stamina and faded (%.0f s)" % r.t_tired])
	elif r.st > .30: o.append(["bad", "%d%% stamina left unused. Push earlier next time" % roundi(r.st * 100)])
	else: o.append(["good", "Stamina was judged well"])
	if r.t_block > 2.0: o.append(["bad", "Boxed in behind other horses (%.0f s)" % r.t_block])
	if r.horse.readiness() < .7: o.append(["bad", "Started in poor condition"])
	var best: Runner = order[0]
	if best != r: o.append(["info", "%s was stronger on %s" % [best.name, "speed" if best.speed > r.speed + 4 else ("stamina" if best.stam > r.stam + 4 else "race craft")]])
	return o

## Rough expected finishing time from form, used for odds.
static func estimate(h: Horse, dist: float) -> float:
	var c: Dictionary = Db.race; var f := lerpf(c.condition_floor, 1.0, h.readiness()); var vm: float = (c.speed_base + c.speed_per * h.attrs.speed) * f
	var e: float = (c.endurance_base + c.endurance_per * h.attrs.stamina) * f * (.72 + .28 * h.cond.energy / 100.0); var t: float = dist / (vm * .9); var ratio := e / t
	var p: float = lerpf(.80, .885, clampf((ratio - .42) / .58, 0, 1)) if ratio < 1 else lerpf(.885, .97, clampf((ratio - 1) / 1.1, 0, 1))
	return dist / (vm * p) + 6.0 / (c.accel_base + c.accel_per * h.attrs.accel) * 2.0 - h.attrs.agility * .004

static func win_chances(hs: Array, dist: float) -> Array:
	var ts := []; var best := 1e9; var o := []; var sum := 0.0
	for h in hs: var t := estimate(h, dist); ts.append(t); best = minf(best, t)
	for t in ts: var w := exp(-(t - best) / (dist * .00135)); o.append(w); sum += w
	for i in o.size(): o[i] /= sum
	return o
