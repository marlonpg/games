extends Node3D
## Wires the hall, the match, the camera, sound and input together.

const VIEWS := ["Behind", "Broadcast", "Courtside", "Net"]
var arena: Arena
var game: Match
var hud: Hud
var audio: GameAudio
var cam: Camera3D
var view := 0
var mode := ""
var _look := Vector3(0, 1.5, 0)
var _eye := Vector3(0, 6, 17)
var _mouse := Vector2(960, 420)
var _charging := false
var _power := 0.0
var _shake := 0.0
var _spin := 0.0
var _sun_ref: Array[Player] = []

func _ready() -> void:
	randomize()
	arena = Arena.new(); add_child(arena); arena.build()
	audio = GameAudio.new(); add_child(audio)
	cam = Camera3D.new(); cam.fov = 48; cam.position = _eye; add_child(cam); cam.current = true
	cam.attributes = CameraAttributesPractical.new()
	var layer := CanvasLayer.new(); add_child(layer)
	hud = Hud.new(); hud.cam = cam; layer.add_child(hud)
	hud.chosen.connect(_menu)
	_referees()
	start("demo")

func _referees() -> void:
	var c := {jersey = Color(0.75, 0.76, 0.8), trim = Color(0.05, 0.07, 0.15), number = Color(0.75, 0.76, 0.8), shorts = Color(0.02, 0.025, 0.05), pads = Color(0.02, 0.025, 0.05)}
	for q in [[Vector3(-6.22, 1.325, 0), PI / 2, "c"], [Vector3(6.6, 0, 1.4), -PI / 2 - 0.4, "a"]]:
		var r := Player.new()
		add_child(r)
		r.setup(load("res://assets/players/player_%s.glb" % q[2]))
		Kit.dress(r, c, 1)
		r.tall = 0.9
		r.init_player(q[0])
		r.stance = Player.Stance.IDLE
		r.yaw = q[1]
		r.face = q[0] + Basis(Vector3.UP, q[1]).z * 5.0
		r.set_meta("at", q[0])
		_sun_ref.append(r)

func start(m: String) -> void:
	mode = m
	if game:
		game.queue_free()
	game = Match.new()
	add_child(game)
	game.setup()
	game.human = 0 if m in ["play", "quick"] else -1
	if m == "quick":
		game.sets_to_win = 1
		game.points_to_win = 15
	hud.game = game
	hud.menu = m == "demo"
	hud.result = ""
	hud.paused = false
	view = 0 if game.human >= 0 else 1
	game.contact.connect(_on_contact)
	game.said.connect(hud.shout)
	game.whistle.connect(func() -> void: if mode != "demo": audio.whistle())
	game.point_won.connect(_on_point)
	game.over.connect(func(t: int) -> void: hud.result = "You win the match!" if t == game.human else ("Aurora win" if t == 0 else "Nordica win"))

func _menu(item: String) -> void:
	match item:
		"Play match": start("play")
		"Quick set to 15": start("quick")
		"Watch CPU match": start("watch")
		"Play again": start(mode)
		"Resume": hud.paused = false
		"Main menu": start("demo")
		"Quit": get_tree().quit()

func _on_contact(kind: String, at: Vector3, power: float) -> void:
	audio.hit(kind, at, power)
	if kind == "net":
		arena.shake_net(at, signf(game._prev_z) * -1.0)
	if kind in ["spike", "serve", "block"]:
		_shake = maxf(_shake, power * 0.035)
		arena.hype = maxf(arena.hype, 0.25)

func _on_point(_team: int, how: String) -> void:
	var big: float = {ace = 1.0, block = 1.0, kill = 0.75}.get(how, 0.35) + minf(game._rally * 0.03, 0.3)
	arena.hype = maxf(arena.hype, big)
	audio.cheer(minf(big, 1.0))

func _input(e: InputEvent) -> void:
	if e is InputEventMouse:
		_mouse = e.position

func _unhandled_input(e: InputEvent) -> void:
	hud.menu_input(e)
	if hud.menu or hud.result != "":
		return
	if e.is_action_pressed("ui_cancel"):
		hud.paused = not hud.paused
		return
	if hud.paused or not (e is InputEventKey or e is InputEventMouseButton):
		return
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_C: view = (view + 1) % VIEWS.size()
			KEY_F: game.float_serve = not game.float_serve
			KEY_1, KEY_2, KEY_3, KEY_4: game.set_call = e.physical_keycode - KEY_0
	if game.human < 0:
		return
	var hit: bool = (e is InputEventKey and e.physical_keycode == KEY_SPACE and not e.echo) or (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT)
	if hit:
		if game.phase == Match.Phase.READY and game.server == game.human:
			if e.pressed:
				_charging = true
				_power = 0.0
			elif _charging:
				_charging = false
				game.serve_power = clampf(_power, 0.15, 1.0)
		elif e.pressed:
			game.press = game.now

func _physics_process(dt: float) -> void:
	if hud.paused:
		return
	if game.human >= 0:
		_aim()
		game.tip = Input.is_physical_key_pressed(KEY_SHIFT)
		game.block_shift = 0.45 * (float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)))
		if _charging:
			if game.phase == Match.Phase.READY:
				_power = pingpong(_power + dt * 0.85, 1.0) if _power < 1.0 else 1.0
			else:
				_charging = false
	hud.power = _power if _charging else -1.0
	game.tick(dt)
	for r in _sun_ref:
		r.ball_pos = game.ball.s.p
		r.target = r.get_meta("at")
		var y: float = r.target.y
		r.tick(dt)
		r.position = r.get_meta("at")
		r.position.y = y
	arena.hype = maxf(arena.hype, clampf(game._rally * 0.03, 0.0, 0.3) if game.phase == Match.Phase.RALLY else 0.0)
	audio.level = clampf(arena.hype + 0.15, 0.0, 1.0)

func _aim() -> void:
	var m := _mouse
	var o := cam.project_ray_origin(m)
	var d := cam.project_ray_normal(m)
	if d.y < -0.01:
		var p := o - d * (o.y / d.y)
		game.aim = Vector3(clampf(p.x, -4.3, 4.3), 0, clampf(p.z, -8.8, -0.8))

func _process(dt: float) -> void:
	var b := game.ball.s.p
	var eye: Vector3
	var look: Vector3
	var fov := 46.0
	if hud.menu:
		_spin += dt * 0.07
		eye = Vector3(sin(_spin) * 12.5, 3.6, cos(_spin) * 14.0)
		look = Vector3(-cos(_spin) * 3.0, 1.7, sin(_spin) * 3.0)
		fov = 42.0
	else:
		match view:
			0:
				eye = Vector3(b.x * 0.22, 5.6, 17.2)
				look = Vector3(b.x * 0.35, 1.2 + clampf(b.y - 2.5, 0, 5) * 0.22, -0.8 + clampf(b.z, -9, 9) * 0.12)
				fov = 45.0
			1:
				eye = Vector3(17.0, 7.4, clampf(b.z, -9, 9) * 0.22)
				look = Vector3(0, 1.3 + clampf(b.y - 2.5, 0, 5) * 0.2, clampf(b.z, -9, 9) * 0.45)
				fov = 42.0
			2:
				eye = Vector3(8.6, 1.5, 7.5)
				look = Vector3(b.x * 0.5, 1.5 + clampf(b.y - 1.5, 0, 5) * 0.4, b.z * 0.6 - 1.0)
				fov = 52.0
			3:
				eye = Vector3(-7.2, 3.6, 1.9)
				look = Vector3(b.x * 0.6, 1.7 + clampf(b.y - 2.0, 0, 5) * 0.35, b.z * 0.55)
				fov = 58.0
	hud.cam_name = VIEWS[view]
	var k := 1.0 - exp(-dt * 4.5)
	_eye = _eye.lerp(eye, k)
	_look = _look.lerp(look, k)
	cam.fov = lerpf(cam.fov, fov, k)
	_shake = move_toward(_shake, 0.0, dt * 0.12)
	cam.position = _eye + Vector3(randfn(0, 1), randfn(0, 1), 0) * _shake
	cam.look_at(_look)
