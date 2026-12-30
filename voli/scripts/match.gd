class_name Match
extends Node3D
## Rules, rotation, tactics and ball contacts. Every contact is planned from the ball's predicted flight:
## who can get there, when, and at what height. The body then plays the matching captured action.

signal point_won(team: int, how: String)
signal said(text: String, sub: String)
signal contact(kind: String, at: Vector3, power: float)
signal whistle()
signal over(winner: int)

enum Phase { SETUP, READY, SERVING, RALLY, DEAD, OVER }
const NAMES := [["Costa", "Almeida", "Duarte", "Moretti", "Vieira", "Santoro"], ["Kovac", "Lindgren", "Okafor", "Petrov", "Haas", "Novak"]]
const ROLES := ["S", "OH", "MB", "OPP", "OH", "MB"]
const REACH := {receive = 0.95, dive = 0.32, set = 2.78, spike = 3.22}

var ball: Ball
var team: Array[Array] = [[], []]
var order: Array[Array] = [[0, 1, 2, 3, 4, 5], [0, 1, 2, 3, 4, 5]]   # order[t][zone-1] = player index
var score := [0, 0]
var sets := [0, 0]
var sets_to_win := 2
var points_to_win := 25
var server := 0
var phase := Phase.SETUP
var now := 0.0
var next := {}                 # the planned contact
var touches := 0
var holder := 0                # team whose turn it is
var last_team := 0
var last_player: Player
var skill_level := [0.80, 0.78]
var stats := {rallies = 0, kills = [0, 0], aces = [0, 0], blocks = [0, 0], errors = [0, 0], digs = [0, 0], fast_spike = 0.0, fast_serve = 0.0, top_jump = 0.0, longest = 0, ends = {}}

# Human control
var human := -1                # team index, or -1 to watch
var aim := Vector3(0, 0, -6)
var press := -9.0
var tip := false
var set_call := 0              # 1 left, 2 middle, 3 right, 4 back row
var serve_power := -1.0        # set by the HUD on release
var float_serve := false
var block_shift := 0.0

var _wait := 0.0
var _toss := false
var _hitters := {}             # option -> {player, point, time}
var _attack := {}              # {team, x, t} the attack the defence reads
var _blocks: Array[Dictionary] = []
var _net_event := {}
var _prev_z := 0.0
var _rally := 0
var _serving: Player
var _serve_t := 0.0

func setup() -> void:
	ball = Ball.new()
	add_child(ball)
	ball.hit_floor.connect(_floor)
	ball.hit_net.connect(func(p: Vector3) -> void: contact.emit("net", p, 0.4))
	var kits := [
		{jersey = Color(0.02, 0.12, 0.42), trim = Color(0.95, 0.75, 0.1), number = Color(1, 1, 1), shorts = Color(0.02, 0.05, 0.2), pads = Color(0.02, 0.02, 0.03)},
		{jersey = Color(0.85, 0.85, 0.87), trim = Color(0.62, 0.03, 0.05), number = Color(0.55, 0.02, 0.04), shorts = Color(0.5, 0.02, 0.04), pads = Color(0.85, 0.85, 0.87)}]
	var looks := [["a", "d", "b", "c", "a", "d"], ["d", "a", "b", "a", "c", "b"]]
	var numbers := [[9, 12, 4, 17, 7, 21], [3, 10, 18, 11, 6, 14]]
	for t in 2:
		for i in 6:
			var p := Player.new()
			add_child(p)
			p.setup(load("res://assets/players/player_%s.glb" % looks[t][i]))
			Kit.dress(p, kits[t], numbers[t][i])
			p.team = t
			p.side = 1.0 if t == 0 else -1.0
			p.role = ROLES[i]
			p.number = numbers[t][i]
			p.player_name = NAMES[t][i]
			p.lefty = p.role == "OPP" and t == 1
			var h: float = {S = 1.93, OH = 1.97, MB = 2.06, OPP = 2.02}[p.role]
			p.tall = h / (p._rest_pos["head"].y + 0.17)
			var k: float = skill_level[t]
			p.skill = {serve = k + randf_range(-0.06, 0.06), receive = k + (0.06 if p.role == "OH" else -0.08), set = k + (0.10 if p.role == "S" else -0.2),
				spike = k + (0.05 if p.role in ["OPP", "OH"] else 0.0), block = k + (0.1 if p.role == "MB" else -0.05), speed = 1.0}
			team[t].append(p)
			p.init_player(Vector3.ZERO)
			p.landed.connect(func(at: Vector3) -> void: contact.emit("land", at, 0.4))
			p.step.connect(func(at: Vector3, hard: bool) -> void: contact.emit("squeak" if hard and randf() < 0.22 else "step", at, 0.25))
	new_set()

func new_set() -> void:
	score = [0, 0]
	order = [[0, 1, 2, 3, 4, 5], [0, 1, 2, 3, 4, 5]]
	server = (sets[0] + sets[1]) % 2
	for t in 2:
		for i in 6:
			var p: Player = team[t][i]
			p.cancel()
			p.position = _spot(p, "receive" if t != server else "serve") + Vector3(0, 0, p.side)
			p.position.y = 0
	_ready_point()

# ---------------------------------------------------------------- positions

func zone(p: Player) -> int:
	return order[p.team].find(team[p.team].find(p)) + 1

func front(p: Player) -> bool:
	return zone(p) in [2, 3, 4]

func _local(p: Player, x: float, z: float) -> Vector3:
	return Vector3(x * p.side, 0, z * p.side)

## Court position by role: hitters attack from the left, middles in the middle, setter and opposite on the right.
func _spot(p: Player, plan: String) -> Vector3:
	var f := front(p)
	match plan:
		"receive":
			if p.role == "S":
				return _local(p, 1.2, 1.4) if f or phase == Phase.RALLY else _local(p, 2.4, 4.0)
			if p.role == "MB":
				return _local(p, -0.6, 2.0) if f else _local(p, 0.0, 6.9)
			if p.role == "OPP":
				return _local(p, 3.9, 2.6) if f else _local(p, 3.9, 8.1)
			return _local(p, -2.9, 6.3) if f else _local(p, 2.9, 6.3)
		"serve", "defend":
			if f:
				return _local(p, {OH = -2.6, MB = 0.0, OPP = 2.6, S = 2.6}[p.role], 0.95 if plan == "defend" else 1.2)
			return _local(p, {OH = 0.0, MB = -2.9, OPP = 3.0, S = 3.0}[p.role], 7.4 if p.role == "OH" else 6.0)
		"cover":
			if f:
				return _local(p, {OH = -3.4, MB = 0.2, OPP = 3.6, S = 1.3}[p.role], 3.4)
			return _local(p, {OH = -0.4, MB = -2.4, OPP = 2.6, S = 1.4}[p.role], 6.0 if p.role != "S" else 2.4)
	return _local(p, 0, 5)

func _formation() -> void:
	for t in 2:
		for p: Player in team[t]:
			p.ball_pos = ball.s.p
			if p.busy() or p == _serving:
				continue
			p.face = Vector3.ZERO
			p.hurry = 0.9
			var plan := "defend"
			if phase in [Phase.SETUP, Phase.READY, Phase.SERVING]:
				plan = "serve" if t == server else "receive"
				p.stance = Player.Stance.IDLE if phase == Phase.SETUP else (Player.Stance.NET if t == server and front(p) else Player.Stance.READY)
				p.hurry = 0.55 if phase == Phase.SETUP else 0.9
			elif phase == Phase.DEAD or phase == Phase.OVER:
				p.stance = Player.Stance.IDLE
				p.hurry = 0.35
				if _wait < 2.0:
					p.target = _local(p, _spot(p, "defend").x * p.side * 0.45, 3.6 + absf(_spot(p, "defend").z) * 0.15)
				continue
			elif holder == t:
				plan = "receive" if touches == 0 else "cover"
				p.stance = Player.Stance.READY
			else:
				p.stance = Player.Stance.NET if front(p) else Player.Stance.READY
			var at := _spot(p, plan)
			if plan == "cover":
				for o: String in _hitters:
					if _hitters[o].player == p:
						at = _hitters[o].start
						p.stance = Player.Stance.IDLE
			if plan == "defend" and not _attack.is_empty() and _attack.team != t:
				at = _defence(p, at)
			p.target = at
			if phase == Phase.RALLY:
				p.face = Vector3(ball.s.p.x, 0, ball.s.p.z if signf(ball.s.p.z) != p.side else -p.side * 2.0)

## Defence shifts once the set shows where the attack will come from.
func _defence(p: Player, base: Vector3) -> Vector3:
	var x: float = _attack.x
	var local_x := x * p.side
	if front(p):
		return base
	match p.role:
		"MB": return _local(p, clampf(-3.3 + local_x * 0.10, -3.9, -2.4), 5.4 + (0.9 if local_x < 0 else -0.4))
		"OH": return _local(p, clampf(-local_x * 0.35, -2.0, 2.0), 7.7)
	return _local(p, clampf(3.3 + local_x * 0.10, 2.4, 3.9), 5.4 + (0.9 if local_x > 0 else -0.4))

# ---------------------------------------------------------------- serving

func _ready_point() -> void:
	phase = Phase.SETUP
	_wait = 0.0
	next = {}
	_hitters = {}
	_attack = {}
	_blocks = []
	_net_event = {}
	touches = 0
	_rally = 0
	_toss = false
	serve_power = -1.0
	_serving = team[server][order[server][0]]
	ball.live = false
	ball.s.w = Vector3.ZERO

func _serve_point() -> Vector3:
	return _local(_serving, 1.8, 8.75) + Vector3(0, 3.05 if not float_now() else 2.75, 0)

func float_now() -> bool:
	return float_serve if server == human else _serving.role in ["MB", "S"]

func _tick_serve(dt: float) -> void:
	_wait += dt
	var s := _serving
	var head := PI if s.side > 0 else 0.0
	if phase == Phase.SETUP:
		s.stance = Player.Stance.IDLE
		s.play("serve", "jump_serve", 50.0, _serve_point(), head)
		s.act = {}
		s.face = Vector3(s.position.x, 0, 0)
		s.hurry = 0.6
		var ok := s.position.distance_to(s.target) < 0.25
		for t in 2:
			for p: Player in team[t]:
				if p != s and p.position.distance_to(p.target) > 0.6:
					ok = false
		_hold()
		if (ok and _wait > 1.2) or _wait > 7.0:
			phase = Phase.READY
			_wait = 0.0
			serve_power = -1.0
			whistle.emit()
	elif phase == Phase.READY:
		s.target = s.position
		_hold()
		if server != human and _wait > 1.3:
			serve_power = clampf(randfn(0.82, 0.10), 0.5, 1.0)
		if serve_power >= 0.0:
			phase = Phase.SERVING
			_serve_t = now + 1.72
			s.play("serve", "jump_serve", 1.72, _serve_point(), head, {dir = Vector3(0, -0.1, -s.side).normalized()})
			_toss = false
	elif phase == Phase.SERVING:
		if not _toss:
			_hold()
			if now >= _serve_t - 1.42:
				_toss = true
				ball.s.p = s.hand_point(0) + Vector3(0, 0.1, 0)
				ball.launch(Ball.aim(ball.s.p, _serve_point(), _serve_t - now, Vector3(s.side * -9.0, 0, 0)), Vector3(s.side * -9.0, 0, 0))
				last_team = server
		if _toss and now < _serve_t - 0.75:
			s.follow_toss(ball.s.p, 0.95 * (1.0 - smoothstep(_serve_t - 1.15, _serve_t - 0.78, now)))
		if now >= _serve_t:
			_strike_serve()

## The server waits with the ball resting on the front hand.
func _hold() -> void:
	var s := _serving
	var b := Basis(Vector3.UP, s.yaw)
	var bounce := 0.0
	if phase == Phase.SERVING:
		bounce = smoothstep(_serve_t - 1.72, _serve_t - 1.42, now) * 0.35
	var at := s.position + b * Vector3(0.12, 1.18 + bounce, 0.46)
	s.hold_ball(at)
	ball.s.p = at + Vector3(0, 0.12, 0)
	ball.s.v = Vector3.ZERO

func _strike_serve() -> void:
	var s := _serving
	var power := serve_power
	var goal: Vector3
	var err: float
	if server == human:
		goal = aim
		var g := _grade()
		err = 0.45 + (power * power) * 1.0 - g * 0.6
	else:
		goal = Vector3(randf_range(-3.6, 3.6), 0, -s.side * randf_range(5.5, 8.3))
		err = 0.5 + power * power * 1.0
	err *= 1.7 - s.skill.serve
	goal += Vector3(randfn(0, 0.55), 0, randfn(0, 0.8)) * err
	goal.y = Ball.RADIUS
	var fl := float_now()
	var speed := lerpf(12.5, 19.0, power) if fl else lerpf(17.0, 30.5, power)
	var d := Ball.drive(ball.s.p, goal, speed, 0.0 if fl else 48.0, 0.10)
	var v: Vector3 = d.v
	if randf() < 0.05 * power * (1.6 - s.skill.serve):
		v.y -= 1.3                       # into the net now and then
	ball.launch(v, d.spin, 1.0 if fl else 0.0)
	stats.fast_serve = maxf(stats.fast_serve, v.length())
	contact.emit("serve", ball.s.p, power)
	if server == human or not fl:
		said.emit("%d km/h" % roundi(v.length() * 3.6), "float serve" if fl else "jump serve")
	phase = Phase.RALLY
	last_team = server
	last_player = s
	_serving = null
	holder = 1 - server
	touches = 0
	_plan_touch(holder, 0.18)

# ---------------------------------------------------------------- planning

## Picks who plays the ball next, where and how.
func _plan_touch(t: int, react: float) -> void:
	next = {}
	var side := 1.0 if t == 0 else -1.0
	var path := ball.predict()
	var end: Dictionary = path[-1]
	if signf(end.p.z) != side and not _reachable_before_cross(path, side):
		return
	if touches == 0 and last_team != t:
		var out := maxf(absf(end.p.x) - 4.6, absf(end.p.z) - 9.1)
		if end.floor and out > 0.0 and randf() < 0.25 + out * 1.1 and signf(end.p.z) == side:
			return                        # judged out: let it go
	if touches == 1 and _plan_set(t, path, side, react):
		return
	var best := _best(t, path, side, react, 0.55, 1.35, REACH.receive)
	if best.is_empty():
		return
	if best.slack >= -0.05:
		_book("pass", best.player, best)
	else:
		var low := _best(t, path, side, react, 0.17, 0.60, REACH.dive, 0.36)
		if not low.is_empty() and low.slack > -1.15:
			_book("dive", low.player, low)

func _reachable_before_cross(path: Array[Dictionary], side: float) -> bool:
	return path.any(func(q: Dictionary) -> bool: return q.t > 0.5 and signf(q.p.z) == side and q.p.y < 1.2)

func _best(t: int, path: Array[Dictionary], side: float, react: float, lo: float, hi: float, ideal: float, soonest := 0.0) -> Dictionary:
	var best := {}
	var top := -99.0
	for p: Player in team[t]:
		if p == last_player and last_team == t:
			continue
		if p.acting() and p.act.t < p.act.tc + 0.35:
			continue
		var bias := 0.0
		if touches == 0:
			bias = -1.1 if p.role == "S" else (0.35 if p.role == "OH" or not front(p) else -0.5)
		var ready := react + (0.35 if p.acting() else 0.0)
		for i in range(2, path.size()):
			var q: Dictionary = path[i]
			if q.t < soonest or q.p.y < lo or q.p.y > hi or signf(q.p.z) != side or absf(q.p.z) < 0.35 or absf(q.p.z) > 14.0 or absf(q.p.x) > 9.0:
				continue
			var d := Vector2(q.p.x - p.position.x, q.p.z - p.position.z).length()
			var run: float = maxf(q.t - ready, 0.0)
			var can: float = 0.62 + (0.5 * Player.ACCEL * run * run if run < 0.36 else 0.85 + (run - 0.36) * 4.7) * p.skill.speed
			var slack := can - d
			var s := minf(slack, 0.7) * 2.0 - absf(q.p.y - ideal) * 0.9 + bias - d * 0.12
			if s > top:
				top = s
				best = {player = p, t = q.t, p = q.p, v = q.v, slack = slack}
	return best

func _plan_set(t: int, path: Array[Dictionary], side: float, react: float) -> bool:
	var setter: Player = null
	for p: Player in team[t]:
		if p.role == "S":
			setter = p
	var who: Array[Player] = [setter]
	for p: Player in team[t]:
		if p != setter and p.role != "MB":
			who.append(p)
	for p in who:
		if p == last_player or (p.acting() and p.act.t < p.act.tc + 0.3):
			continue
		for h: float in [2.72, 2.5, 2.25]:
			for i in range(8, path.size()):
				var q: Dictionary = path[i]
				if q.v.y > 0.0 or q.p.y > h or signf(q.p.z) != side or absf(q.p.z) < 0.25 or absf(q.p.z) > 8.5:
					continue
				var d := Vector2(q.p.x - p.position.x, q.p.z - p.position.z).length()
				var can: float = 0.25 + maxf(q.t - react - 0.25, 0.0) * 4.5
				if d < can and q.t > 0.45:
					_book("set", p, {t = q.t, p = q.p, v = q.v, slack = can - d})
					_plan_hitters(t, q, can - d)
					return true
				break
	return false

func _book(kind: String, p: Player, b: Dictionary) -> void:
	var at: Vector3 = b.p
	next = {kind = kind, player = p, t = now + b.t, p = at, slack = b.slack, team = p.team, v = b.v}
	var clip := "pass"
	var head := 0.0
	match kind:
		"pass", "dive":
			var from: Vector3 = -b.v
			from.y = 0
			head = atan2(from.x, from.z) if from.length() > 1.0 else (PI if p.side > 0 else 0.0)
			var net := PI if p.side > 0 else 0.0
			head = net + clampf(wrapf(head - net, -PI, PI), -0.8, 0.8)
			if kind == "dive":
				clip = "dive"
				var to := at - p.position
				head = atan2(to.x, to.z)
		"set":
			clip = "jump_set"
			head = -p.side * PI / 2.0 + (PI if p.side > 0 else 0.0) * 0.0
			head = atan2(-p.side, -p.side * 0.25)        # shoulders square to the left antenna
	p.play(kind, clip, b.t, at, head)

## All attackers start their runs before the set, so the block has to read the setter.
func _plan_hitters(t: int, q: Dictionary, slack: float) -> void:
	_hitters = {}
	var side := 1.0 if t == 0 else -1.0
	var good: bool = absf(q.p.z) < 3.4 and slack > 0.2
	for p: Player in team[t]:
		if p == next.player or p == last_player and p.acting() and p.act.kind == "dive":
			continue
		var o := ""
		var at := Vector3.ZERO
		var fly := 1.2
		if front(p):
			match p.role:
				"OH": o = "left"; at = Vector3(-3.75, 0, 0.75)
				"OPP", "S": o = "right"; at = Vector3(3.6, 0, 0.75); fly = 1.1
				"MB":
					if good:
						o = "middle"; at = Vector3(clampf(q.p.x * side - 1.1, -2.2, 2.2), 0, 0.65); fly = 0.40
		elif p.role == "OPP":
			o = "right" if not _hitters.has("right") else ""
			at = Vector3(3.2, 0, 2.9); fly = 1.15
		elif p.role == "OH" and good:
			o = "back"; at = Vector3(-0.4, 0, 2.7); fly = 0.95
		if o == "" or (o == "right" and p.role == "OPP" and front(p) == false and _hitters.has("right")):
			continue
		if not good:
			fly = maxf(fly, 1.35)
		var tall: float = REACH.spike + (p.tall - 1.0) * 1.5 - (0.1 if p.role == "S" else 0.0)
		var point := Vector3(at.x * side, tall, at.z * side)
		_hitters[o] = {player = p, point = point, fly = fly, start = _approach(p, point)}
	if _hitters.has("middle"):       # the quick is timed off the setter's hands
		var m: Dictionary = _hitters.middle
		m.player.play("spike", "spike", q.t + m.fly, m.point, _attack_heading(m.player, m.point), {hands = false})

func _attack_heading(p: Player, at: Vector3) -> float:
	var to := Vector3(-at.x * 0.45, 0, -p.side * 6.0)
	return atan2(to.x, to.z)

func _approach(p: Player, at: Vector3) -> Vector3:
	var keep := p.act
	var tg := p.target
	var fc := p.face
	p.play("spike", "spike", 9.0, at, _attack_heading(p, at))
	var s := p.target
	p.act = keep
	p.target = tg
	p.face = fc
	return s

# ---------------------------------------------------------------- contacts

func tick(dt: float) -> void:
	now += dt
	ball.tick(dt)
	if phase in [Phase.SETUP, Phase.READY, Phase.SERVING]:
		_tick_serve(dt)
	elif phase == Phase.RALLY:
		if not _net_event.is_empty() and now >= _net_event.t:
			_block_touch()
		if not next.is_empty() and now >= next.t:
			_contact()
		if _prev_z * ball.s.p.z < 0.0 and ball.s.p.y < 1.35 and absf(ball.s.p.x) < 4.7:
			under = [last_player.act.get("kind", "-") if last_player else "block", _rally, ball.s.v, ball.s.p]
			_end(1 - last_team, "under the net")
		_prev_z = ball.s.p.z
	elif phase == Phase.DEAD:
		_wait += dt
		if _wait > 3.4:
			_after_point()
	_formation()
	_make_room(dt)
	for t in 2:
		for p: Player in team[t]:
			p.tick(dt)
			stats.top_jump = maxf(stats.top_jump, p.jump_peak)
	press_age += dt

## Team-mates step around each other instead of through each other.
func _make_room(dt: float) -> void:
	for t in 2:
		for i in 6:
			for j in range(i + 1, 6):
				var a: Player = team[t][i]
				var b: Player = team[t][j]
				var d := Vector3(a.position.x - b.position.x, 0, a.position.z - b.position.z)
				var gap := d.length()
				if gap > 0.72 or gap < 0.001:
					continue
				var push := d / gap * (0.72 - gap) * minf(dt * 6.0, 1.0)
				if not a.acting():
					a.position += push
				if not b.acting():
					b.position -= push

var press_age := 9.0
var under := []

## Human timing: 1 is perfect, 0 is no help.
const PRESS_LEAD := 0.07
func _grade() -> float:
	# The touch is settled the moment the ball arrives, so the window sits just ahead of it.
	var off := absf(now - press - PRESS_LEAD)
	press = -9.0
	if off < 0.07:
		return 1.0
	if off < 0.16:
		return 0.55
	return 0.0

func _contact() -> void:
	var n := next
	next = {}
	var p: Player = n.player
	var miss := ball.s.p.distance_to(n.p)
	if miss > 0.6:                    # the ball was deflected away
		_plan_touch(n.team, 0.1)
		return
	var bonus := 0.0
	if p.team == human:
		bonus = _grade()
		if bonus > 0.9:
			said.emit("PERFECT", n.kind)
	touches += 1
	last_team = p.team
	last_player = p
	_rally += 1
	match n.kind:
		"pass", "dive":
			_do_pass(p, n, bonus)
		"set":
			_do_set(p, n, bonus)
		"spike":
			_do_spike(p, n, bonus)

func _do_pass(p: Player, n: Dictionary, bonus: float) -> void:
	var side := p.side
	var speed: float = n.v.length()
	if speed > 17.0:
		stats.digs[p.team] += 1
	contact.emit("pass", ball.s.p, clampf(speed / 25.0, 0.2, 1.0))
	if touches >= 3:                   # nothing left: send it over high and deep
		var deep := Vector3(randf_range(-2.8, 2.8), 0.1, -side * randf_range(5.5, 7.8))
		ball.launch(Ball.aim(ball.s.p, deep, 1.45, Vector3.ZERO))
		_cross(1 - p.team, 0.2)
		return
	var err: float = (0.35 + maxf(speed - 9.0, 0.0) * 0.12) * (1.75 - p.skill.receive) * (1.9 if n.kind == "dive" else 1.0)
	err *= 1.0 + clampf(0.3 - n.slack, 0.0, 0.8)
	err *= lerpf(1.75 if p.team == human else 1.0, 0.45, bonus)
	var goal := Vector3(0.9 * side, 2.6, 1.25 * side) + Vector3(randfn(0, 0.62), 0, absf(randfn(0, 0.75)) * side * (1.0 if randf() < 0.90 else -1.0)) * err
	if touches == 2:
		goal = Vector3((-3.4 if randf() < 0.6 else 3.2) * side, 2.9, 1.6 * side) + Vector3(randfn(0, 0.6), 0, randfn(0, 0.5))
	var far := Vector2(goal.x - ball.s.p.x, goal.z - ball.s.p.z).length()
	var time := randf_range(1.30, 1.45) + clampf(far - 4.0, 0.0, 4.0) * 0.04 + (0.15 if speed > 17.0 else 0.0)
	var shank := (err - 1.5) * 0.20
	if _rally == 1:                    # serve reception: pace, stretch and skill decide
		shank = maxf(shank, clampf((speed - 13.0) * 0.022, 0.02, 0.22) * (1.9 - p.skill.receive) * lerpf(1.0, 0.3, bonus) + clampf(0.25 - n.slack, 0.0, 0.5) * 0.5)
	if randf() < shank:                # off the arms and away
		goal = ball.s.p + Vector3(randf_range(3.0, 7.0) * (1.0 if randf() < 0.5 else -1.0), 0, side * randf_range(0.0, 7.0))
		goal.y = 0.3
		time = randf_range(0.85, 1.2)
	ball.launch(Ball.aim(ball.s.p, goal, time, Vector3.ZERO), Vector3(randfn(0, 4), 0, randfn(0, 4)))
	if touches == 2:
		_third(p.team)
	else:
		_cross_or_plan(p.team, 0.1)

func _third(t: int) -> void:
	# After a bump set the ball is attacked if a hitter is near, otherwise sent over.
	var path := ball.predict()
	var side := 1.0 if t == 0 else -1.0
	for i in range(20, path.size()):
		var q: Dictionary = path[i]
		if q.v.y < 0.0 and q.p.y < 3.15 and signf(q.p.z) == side:
			for p: Player in team[t]:
				if p != last_player and not p.acting() and front(p) and absf(q.p.z) < 3.0 and p.position.distance_to(Vector3(q.p.x, 0, q.p.z)) < 0.8 + q.t * 3.2:
					_start_attack(p, q.p, q.t)
					return
			break
	_cross_or_plan(t, 0.1)

func _do_set(p: Player, n: Dictionary, bonus: float) -> void:
	contact.emit("set", ball.s.p, 0.3)
	var pick := _choose(p.team)
	if pick == "":
		var deep := Vector3(randf_range(-2, 2), 0.1, -p.side * 6.5)
		ball.launch(Ball.aim(ball.s.p, deep, 1.3))
		_cross(1 - p.team, 0.2)
		return
	var h: Dictionary = _hitters[pick]
	var err: float = (0.24 if p.role == "S" else 0.5) * (1.7 - p.skill.set) * lerpf(1.0, 0.4, bonus) * (1.0 + maxf(0.3 - n.slack, 0.0))
	var at: Vector3 = h.point + Vector3(randfn(0, 0.55), 0, 0) * err
	at.z += p.side * absf(randfn(0, 0.35)) * err
	var fly: float = h.fly
	ball.launch(Ball.aim(ball.s.p, at, fly, Vector3.ZERO), Vector3(randfn(0, 1), 0, randfn(0, 1)))
	_start_attack(h.player, at, fly, pick)

func _choose(t: int) -> String:
	if t == human and set_call > 0:
		var want: String = ["", "left", "middle", "right", "back"][set_call]
		set_call = 0
		if _hitters.has(want):
			return want
	var bag: Array[String] = []
	var w := {left = 5, middle = 4, right = 4, back = 2}
	for o: String in _hitters:
		for k: int in w[o]:
			bag.append(o)
	return bag.pick_random() if not bag.is_empty() else ""

func _start_attack(p: Player, at: Vector3, time: float, option := "") -> void:
	var dir := Vector3(0, -0.35, -p.side).normalized()
	if p.acting() and p.act.kind == "spike":
		p.act.hands = true
		p.act.point = at
	else:
		p.play("spike", "spike", time, at, _attack_heading(p, at), {dir = dir})
	next = {kind = "spike", player = p, t = now + time, p = at, slack = 1.0, team = p.team, v = Vector3.ZERO}
	_attack = {team = p.team, x = at.x, t = now + time, option = option}
	_plan_block(1 - p.team, at, time)

## Blockers read the set, close to the ball and jump just after the hitter.
func _plan_block(t: int, at: Vector3, time: float) -> void:
	_blocks = []
	var line: Array[Player] = []
	for p: Player in team[t]:
		if front(p) and not p.acting():
			line.append(p)
	line.sort_custom(func(a: Player, b: Player) -> bool: return absf(a.position.x - at.x) < absf(b.position.x - at.x))
	var n := 0
	for p in line.slice(0, 2 if time > 0.7 else 1):
		if absf(at.z) > 3.4:
			break
		var x := clampf(at.x + (block_shift if t == human else randfn(0, 0.16)), -4.2, 4.2)
		if n == 1:
			x += 0.52 * signf(p.position.x - x) if absf(p.position.x - x) > 0.05 else 0.52
		var top: float = 2.92 + (p.tall - 1.0) + (0.10 if p.role == "MB" else 0.0)
		var when: float = time + 0.05 + randfn(0, 0.05) * (1.6 - p.skill.block)
		var d := absf(p.position.x - x)
		if d > 0.6 + time * 4.0:
			continue
		p.play("block", "block", when, Vector3(x, top, p.side * 0.10), PI if p.side > 0 else 0.0)
		_blocks.append({player = p, x = x, top = top, t = now + when})
		n += 1

func _do_spike(p: Player, n: Dictionary, bonus: float) -> void:
	var a := ball.s.p
	var human_hit := p.team == human
	var goal: Vector3
	var soft := false
	if human_hit:
		goal = aim
		soft = tip
	else:
		goal = _open_court(p, a)
		soft = randf() < 0.10
	var tight := clampf(1.0 - a.distance_to(n.p), 0.4, 1.0)
	var err: float = (0.55 if not soft else 0.3) * (1.75 - p.skill.spike) * lerpf(1.7 if human_hit else 1.0, 0.4, bonus)
	goal += Vector3(randfn(0, 0.9), 0, randfn(0, 1.05)) * err
	goal.y = Ball.RADIUS
	var speed := lerpf(22.0, 30.0, clampf(p.skill.spike + randf_range(-0.35, 0.15) + bonus * 0.2, 0, 1)) * tight
	if absf(a.z) > 2.2:
		speed *= 0.9
	if human_hit:
		speed *= lerpf(0.72, 1.06, bonus)
	var d: Dictionary
	if soft:
		if not human_hit:
			goal = Vector3(clampf(a.x * 0.6, -3, 3) + randf_range(-1, 1), Ball.RADIUS, -p.side * randf_range(2.4, 3.8))
		d = {v = Ball.aim(a, goal, 0.95), spin = Vector3.ZERO}
	else:
		d = Ball.drive(a, goal, speed, 42.0, 0.04)
		d.v += Vector3(randfn(0, 0.3), randfn(0, 0.42), 0) * err
	ball.launch(d.v, d.spin)
	contact.emit("tip" if soft else "spike", a, 0.3 if soft else clampf(d.v.length() / 28.0, 0.5, 1.0))
	if not soft:
		stats.fast_spike = maxf(stats.fast_spike, d.v.length())
		if human_hit or d.v.length() > 26.0:
			said.emit("%d km/h" % roundi(d.v.length() * 3.6), "%s attacks" % p.player_name)
	_attack = {}
	_check_block(p, d.v.length())
	if _net_event.is_empty():
		_cross(1 - p.team, lerpf(0.26, 0.0, bonus) if human_hit else 0.06)   # a mistimed swing is easy to read

## Looks for the emptiest place that also avoids the block.
func _open_court(p: Player, a: Vector3) -> Vector3:
	var best := Vector3.ZERO
	var top := -99.0
	for i in 16:
		var g := Vector3(randf_range(-4.1, 4.1), 0, -p.side * randf_range(3.2, 8.5))
		var near := 9.0
		for q: Player in team[1 - p.team]:
			near = minf(near, Vector2(q.position.x - g.x, q.position.z - g.z).length())
		var k := absf(a.z) / (absf(a.z) + absf(g.z))
		var x := lerpf(a.x, g.x, k)
		var wall := 0.0
		for b in _blocks:
			if absf(b.x - x) < 0.42:
				wall += 1.6
		var s: float = near - wall * p.skill.spike + randf() * 1.6
		if s > top:
			top = s
			best = g
	return best

func _check_block(p: Player, speed: float) -> void:
	_net_event = {}
	var path := ball.predict(1.0)
	for i in range(1, path.size()):
		if path[i].p.z * path[i - 1].p.z > 0.0:
			continue
		var c: Vector3 = path[i].p
		for b in _blocks:
			var late := absf(now + path[i].t - b.t)
			if absf(c.x - b.x) < 0.36 and c.y < b.top + 0.12 and c.y > 2.4:
				var g := 0.0
				if b.player.team == human:
					g = _grade()
				var ch: float = (1.0 - smoothstep(0.10, 0.30, late)) * (0.55 + 0.35 * b.player.skill.block) * (lerpf(0.5, 1.0, g) if b.player.team == human else 1.0) + g * 0.2
				if randf() < ch:
					_net_event = {t = now + path[i].t, by = b.player, speed = speed, c = c, good = g}
					return
		return

func _block_touch() -> void:
	var e := _net_event
	_net_event = {}
	next = {}
	var b: Player = e.by
	var dir := -b.side                    # from the blocker towards the attackers
	var r: float = randf() - e.good * 0.25
	contact.emit("block", ball.s.p, 0.9)
	last_team = b.team
	last_player = null
	touches = 0
	if r < 0.42:
		ball.s.p.z = dir * 0.12
		ball.launch(Vector3(randfn(0, 1.6), randf_range(-6.0, -2.0), dir * randf_range(5.0, 9.0)))
		_cross(1 - b.team, 0.22, "block")
	elif r < 0.74:
		ball.launch(Vector3(randfn(0, 1.5), randf_range(4.5, 6.5), -dir * randf_range(2.0, 5.5)))
		_cross(b.team, 0.15)
	else:
		ball.launch(Vector3(signf(ball.s.p.x + randfn(0, 0.6)) * randf_range(3.5, 7.0), randf_range(1.5, 4.5), -dir * randf_range(3.0, 8.0)))
		_cross(b.team, 0.2)

func _cross_or_plan(t: int, react: float) -> void:
	var end: Dictionary = ball.predict()[-1]
	var side := 1.0 if t == 0 else -1.0
	if signf(end.p.z) != side:
		_cross(1 - t, react)
	else:
		holder = t
		_plan_touch(t, react)

func _cross(t: int, react: float, _why := "") -> void:
	holder = t
	touches = 0
	_hitters = {}
	_plan_touch(t, react)

# ---------------------------------------------------------------- scoring

func _floor(at: Vector3, speed: float) -> void:
	if speed > 1.0:
		contact.emit("floor", at, clampf(speed / 14.0, 0.1, 1.0))
	if phase != Phase.RALLY:
		return
	var inside := absf(at.x) <= 4.5 + Ball.RADIUS * 0.6 and absf(at.z) <= 9.0 + Ball.RADIUS * 0.6
	var side_team := 0 if at.z > 0 else 1
	if inside:
		var how := "ace" if _rally == 0 and last_team == server and side_team != server else "kill"
		if side_team == last_team:
			how = _forced("error")
		elif last_player == null:
			how = "block"
		_end(1 - side_team, how)
	else:
		_end(1 - last_team, _forced("out"))

## A first touch that could not be kept in play is credited to the serve or attack that forced it.
func _forced(otherwise: String) -> String:
	if touches != 1 or last_player == null:
		return otherwise
	return "ace" if _rally == 1 else "kill"

func _end(winner: int, how: String) -> void:
	if phase != Phase.RALLY:
		return
	phase = Phase.DEAD
	_wait = 0.0
	next = {}
	_net_event = {}
	stats.rallies += 1
	stats.longest = maxi(stats.longest, _rally)
	stats.ends[how] = stats.ends.get(how, 0) + 1
	match how:
		"kill": stats.kills[winner] += 1
		"ace": stats.aces[winner] += 1
		"block": stats.blocks[winner] += 1
		_: stats.errors[1 - winner] += 1
	score[winner] += 1
	whistle.emit()
	said.emit({ace = "ACE!", kill = "POINT", block = "BLOCKED!", out = "OUT", error = "FAULT"}.get(how, "FAULT"), "%d - %d" % [score[0], score[1]])
	point_won.emit(winner, how)
	for t in 2:
		for p: Player in team[t]:
			p.cheer(1 if t == winner else -1, randf_range(1.4, 2.4))
	if winner != server:
		server = winner
		var o: Array = order[winner]
		o.push_back(o.pop_front())

func _after_point() -> void:
	var need := points_to_win if sets[0] + sets[1] < sets_to_win * 2 - 2 else mini(points_to_win, 15)
	for t in 2:
		if score[t] >= need and score[t] - score[1 - t] >= 2:
			sets[t] += 1
			if sets[t] >= sets_to_win:
				phase = Phase.OVER
				_wait = 0.0
				over.emit(t)
				return
			new_set()
			said.emit("SET %d" % (sets[0] + sets[1] + 1), "sets %d - %d" % [sets[0], sets[1]])
			return
	_ready_point()
