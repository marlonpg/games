extends SceneTree
## Plays CPU rallies as fast as possible and checks the rules and the balance: -s tools/dev/sim.gd -- <rallies> <seed>
func _init() -> void:
	_go.call_deferred()
func _go() -> void:
	var args := OS.get_cmdline_user_args()
	seed(int(args[1]) if args.size() > 1 else 1)
	var m := Match.new(); root.add_child(m); m.setup(); m.points_to_win = 9999
	var hits := {}; var miss := {n = 0, sum = 0.0, worst = 0.0}; var slides := 0
	m.contact.connect(func(k: String, _a: Vector3, _p: float) -> void: hits[k] = hits.get(k, 0) + 1)
	var want := int(args[0]); var steps := 0; var stuck := 0.0; var bad := 0; var last := 0
	var t0 := Time.get_ticks_msec()
	while m.stats.rallies < want and Time.get_ticks_msec() - t0 < 50000:
		var due: Dictionary = m.next
		if m.under: print("under ", m.under); m.under = []
		m.tick(1.0 / 60.0); steps += 1
		if not due.is_empty() and m.next != due and due.t <= m.now:      # distance from the playing hands to the ball at contact
			var p: Player = due.player
			var h := p.hand_point(0 if p.lefty else 1) if due.kind == "spike" else (p.hand_point(0) + p.hand_point(1)) * 0.5
			var d: float = maxf(h.distance_to(due.p) - 0.105, 0.0); var k: String = due.kind
			if not miss.has(k): miss[k] = []
			miss[k].append(d)
			if k == "dive" and miss[k].size() <= 8:
				var q: Vector3 = Basis(Vector3.UP, -p.yaw) * (h - due.p)
				print(k, " off ", q.snappedf(0.01), " gain ", snappedf(p.act.get("gain", -1), 0.01), " point.y ", snappedf(due.p.y, 0.01), " slack ", snappedf(due.slack, 0.01), " act ", p.act.get("clip") != null, " t-tc ", snappedf(p.act.get("t", 0) - p.act.get("tc", 0), 0.001), " pos err ", (p.position - p._root(p.act.t)).snappedf(0.01))
		for t in 2:
			for p: Player in m.team[t]:
				if not p.position.is_finite() or p.position.length() > 25.0: bad += 1
		if m.stats.rallies != last: last = m.stats.rallies; stuck = 0.0
		stuck += 1.0 / 60.0
		if stuck > 40.0:
			print("STUCK phase ", m.phase, " next ", m.next.keys(), " ball ", m.ball.s.p, " touches ", m.touches); break
	print("rallies ", m.stats.rallies, " sim-s ", steps / 60, " bad positions ", bad, " score ", m.score)
	print("ends ", m.stats.ends, " aces ", m.stats.aces, " digs ", m.stats.digs, " spike ", snappedf(m.stats.fast_spike, 0.1), " serve ", snappedf(m.stats.fast_serve, 0.1), " jump ", snappedf(m.stats.top_jump, 0.01), " longest ", m.stats.longest)
	print("contacts ", hits)
	for k: String in ["pass", "dive", "set", "spike"]:
		if miss.has(k):
			var a: Array = miss[k]; a.sort(); print("hand-to-ball gap ", k, " n=", a.size(), " median ", snappedf(a[a.size() / 2], 0.01), " p90 ", snappedf(a[int(a.size() * 0.9)], 0.01))
	quit()
