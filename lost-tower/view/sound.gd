extends Node
## All sounds and all music. The files come from art/sounds/ (see tools/sounds.sh).
## Sound.play("coins") works from everywhere. Files that end in _1, _2, _3 are variants of the same sound.

const Settings := preload("res://view/settings.gd")
const FOLDER := "res://assets/sounds/"
const MUSIC := "res://assets/music/"
const VOICES := 20
## Louder or softer than the rest, in decibels.
const LEVEL := {"ui_move": -9.0, "ui_ok": -5.0, "ui_back": -6.0, "ui_open": -6.0, "ui_close": -6.0, "ui_no": -4.0, "step_stone": -13.0, "step_dirt": -13.0, "step_metal": -20.0, "step_water": -9.0, "plunge_in": -5.0, "drip": -15.0, "bubbles": -9.0, "toll": -4.0,
	"swing_small": -9.0, "swing": -7.0, "swing_big": -5.0, "roll": -9.0, "jump": -12.0, "land": -8.0, "fire": -13.0, "smith": -13.0, "reel_tick": -11.0, "coin": -11.0, "crow": -18.0, "thunder": -8.0, "heart": -5.0, "tired": -8.0}
## These always sound the same.
const EXACT := ["ui_", "jewel_", "forge_win", "forge_break", "drop_", "reel_win", "reel_lose", "bell", "toll", "boss_", "death", "gate", "cleared"]

static var it = null
static var played := {}    # how often each sound was asked for, for the tests
static var missing := {}

var bank := {}             # name -> its variants
var last := {}             # name -> [tick, variant]
var time := 0
var flat := []             # voices without a place, for menus
var placed := []           # voices in the world
var tunes := []            # two players, one fades into the other
var now_tune := ""
var fight := 0.0           # how loud the drums of a fight are, 0 to 1
var airs := []
var now_air := ""
var fire: AudioStreamPlayer2D
var dull := 0.0            # 1 = the music sounds as if it came through a wall
var low: AudioEffectLowPassFilter
var hall: AudioEffectReverb

func _init() -> void:
	it = self
	name = "Sound"
	process_mode = Node.PROCESS_MODE_ALWAYS

func _ready() -> void:
	for b: String in ["Music", "World", "Menu"]:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count - 1, b)
			AudioServer.set_bus_send(AudioServer.bus_count - 1, "Master")
	low = AudioEffectLowPassFilter.new()
	low.cutoff_hz = 20000.0
	_effect("Music", low)
	hall = AudioEffectReverb.new()
	_effect("World", hall)
	var limit := AudioEffectHardLimiter.new()
	limit.ceiling_db = -1.0
	_effect("Master", limit)
	for file: String in ResourceLoader.list_directory(FOLDER):
		if file.ends_with(".ogg"):
			var n := file.trim_suffix(".ogg")
			var end := n.right(1)
			var key := n.left(-2) if end.is_valid_int() and n[-2] == "_" and not n.begins_with("drop_") else n
			if not bank.has(key):
				bank[key] = []
			bank[key].append(load(FOLDER + file))
	for i in 8:
		flat.append(_player("Menu"))
	for i in 2:
		tunes.append(_player("Music"))
		airs.append(_player("World"))
	for i in VOICES:
		placed.append(_placed())
	fire = _placed()
	if bank.has("fire"):
		var s: AudioStream = bank.fire[0].duplicate()
		s.loop = true
		fire.stream = s
	volumes()

func _effect(bus: String, e: AudioEffect) -> void:
	var i := AudioServer.get_bus_index(bus)
	while AudioServer.get_bus_effect_count(i) > 0:
		AudioServer.remove_bus_effect(i, 0)
	AudioServer.add_bus_effect(i, e)

func _player(bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.bus = bus
	add_child(p)
	return p

func _placed() -> AudioStreamPlayer2D:
	var p := AudioStreamPlayer2D.new()
	p.bus = "World"
	p.max_distance = 760.0
	p.attenuation = 1.4
	p.panning_strength = 1.3
	add_child(p)
	return p

func volumes() -> void:
	for q: Array in [["Master", Settings.now.all], ["Music", Settings.now.music], ["World", Settings.now.effects], ["Menu", Settings.now.effects]]:
		var i := AudioServer.get_bus_index(q[0])
		AudioServer.set_bus_mute(i, q[1] == 0)
		AudioServer.set_bus_volume_db(i, linear_to_db(pow(maxf(0.05, q[1] / 10.0), 1.6)))

## How big the place sounds. 0 is the open air, 1 the hall of a boss.
func room(size: float) -> void:
	hall.room_size = 0.25 + 0.6 * size
	hall.damping = 0.65
	hall.wet = 0.04 + 0.2 * size
	hall.dry = 1.0
	hall.hipass = 0.12

# --- one sound ---------------------------------------------------------------------

## A sound without a place: menus, coins, big moments.
static func play(sound: String, louder := 0.0, pitch := 1.0) -> void:
	if it != null:
		it._start(sound, null, louder, pitch)

## A sound that comes from somewhere in the world.
static func at(sound: String, x: float, y: float, louder := 0.0, pitch := 1.0) -> void:
	if it != null:
		it._start(sound, Vector2(x, y), louder, pitch)

func _start(sound: String, where, louder: float, pitch: float) -> void:
	played[sound] = played.get(sound, 0) + 1
	if not bank.has(sound):
		missing[sound] = true
		return
	var before: Array = last.get(sound, [-99, -1])
	if time - before[0] < 3: # the same thing twice at once is only louder
		return
	var l: Array = bank[sound]
	var i := randi() % l.size()
	if i == before[1] and l.size() > 1: # never the same one twice in a row
		i = (i + 1) % l.size()
	last[sound] = [time, i]
	var p = _free(flat if where == null else placed)
	p.stream = l[i]
	p.volume_db = LEVEL.get(sound, 0.0) + louder
	p.pitch_scale = pitch * (1.0 if EXACT.any(func(e): return sound.begins_with(e)) else randf_range(0.93, 1.07))
	if where != null:
		p.position = where
	p.play()

## A voice that is silent, or the one that is nearest to its end.
func _free(l: Array):
	var best = l[0]
	var most := -1.0
	for p in l:
		if not p.playing:
			return p
		if p.get_playback_position() > most:
			most = p.get_playback_position()
			best = p
	return best

# --- music -------------------------------------------------------------------------

## The new tune fades in while the old one fades out. "" is silence.
## A tune can have a second file with drums, name_fight.ogg, that is always in time with it.
func tune(n: String) -> void:
	if n == now_tune:
		return
	now_tune = n
	tunes.reverse()
	tunes[0].stop()
	var file := MUSIC + n + ".ogg"
	if n == "" or not ResourceLoader.exists(file):
		return
	var s: AudioStream = load(file)
	s.loop = true
	if ResourceLoader.exists(MUSIC + n + "_fight.ogg"):
		var both := AudioStreamSynchronized.new()
		var drums: AudioStream = load(MUSIC + n + "_fight.ogg")
		drums.loop = true
		both.stream_count = 2
		both.set_sync_stream(0, s)
		both.set_sync_stream(1, drums)
		both.set_sync_stream_volume(1, -60.0)
		s = both
	tunes[0].stream = s
	tunes[0].volume_db = -50.0
	tunes[0].play()
	fight = 0.0

func air(n: String) -> void:
	if n == now_air:
		return
	now_air = n
	airs.reverse()
	airs[0].stop()
	if n == "" or not ResourceLoader.exists(MUSIC + n + ".ogg"):
		return
	var s: AudioStream = load(MUSIC + n + ".ogg")
	s.loop = true
	airs[0].stream = s
	airs[0].volume_db = -50.0
	airs[0].play()

## danger: 0 to 1, how close a fight is. muffled: in a menu, or nearly dead.
func step(danger: float, muffled: bool, wind := 0.0) -> void:
	time += 1
	for q: Array in [[tunes, 0.0, 0.7], [airs, -6.0 + wind, 0.5]]:
		q[0][0].volume_db = move_toward(q[0][0].volume_db, q[1], q[2])
		if q[0][1].playing:
			q[0][1].volume_db -= 0.45
			if q[0][1].volume_db < -45.0:
				q[0][1].stop()
	fight = move_toward(fight, danger, 0.016 if danger > fight else 0.004)
	if tunes[0].stream is AudioStreamSynchronized:
		tunes[0].stream.set_sync_stream_volume(1, linear_to_db(maxf(0.001, fight)))
	dull = move_toward(dull, 1.0 if muffled else 0.0, 0.04)
	low.cutoff_hz = lerpf(20000.0, 900.0, sqrt(dull))

## The nearest fire crackles.
func burn(places: Array, x: float) -> void:
	var best := Vector2.INF
	for p: Vector2 in places:
		if absf(p.x - x) < absf(best.x - x):
			best = p
	if best == Vector2.INF or absf(best.x - x) > 700.0:
		fire.stop()
		return
	fire.position = best
	fire.volume_db = LEVEL.fire
	if not fire.playing and fire.stream != null:
		fire.play(randf() * 2.0)
