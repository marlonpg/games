class_name GameAudio
extends Node3D

var _pool: Array[AudioStreamPlayer3D] = []
var _i := 0
var _snd := {}
var _crowd: AudioStreamPlayer
var _cheer: AudioStreamPlayer
var _whistle: AudioStreamPlayer
var level := 0.0

func _ready() -> void:
	for n in ["spike", "serve", "pass", "set", "block", "tip", "floor", "net", "step", "land", "squeak0", "squeak1", "squeak2", "whistle", "crowd", "cheer", "ooh"]:
		_snd[n] = load("res://assets/audio/%s.wav" % n)
	(_snd.crowd as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
	(_snd.crowd as AudioStreamWAV).loop_end = 44100 * 8
	for k in 20:
		var p := AudioStreamPlayer3D.new()
		p.unit_size = 14.0
		p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		add_child(p); _pool.append(p)
	_crowd = _flat("crowd", -20.0); _crowd.play()
	_cheer = _flat("cheer", -8.0)
	_whistle = _flat("whistle", -14.0)

func _flat(n: String, db: float) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = _snd[n]; p.volume_db = db
	add_child(p)
	return p

func hit(kind: String, at: Vector3, power: float) -> void:
	var n := kind
	if kind == "squeak":
		n = "squeak%d" % (randi() % 3)
	if not _snd.has(n):
		return
	var p := _pool[_i]
	_i = (_i + 1) % _pool.size()
	p.stream = _snd[n]
	p.position = at
	p.pitch_scale = randf_range(0.93, 1.08)
	p.volume_db = {step = -26.0, squeak = -24.0, land = -14.0}.get(kind, linear_to_db(0.25 + power * 0.9))
	p.play()

func whistle() -> void:
	_whistle.pitch_scale = randf_range(0.98, 1.03)
	_whistle.play()

func cheer(big: float) -> void:
	_cheer.volume_db = lerpf(-15.0, -4.0, big)
	_cheer.pitch_scale = randf_range(0.95, 1.05)
	_cheer.play()

func _process(dt: float) -> void:
	_crowd.volume_db = lerpf(_crowd.volume_db, lerpf(-22.0, -10.0, level), dt * 2.0)
