extends Node
## Music and effects with separate volumes.

var _music := AudioStreamPlayer.new()
var _pool: Array[AudioStreamPlayer] = []
var _sounds := {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for n in ["select", "store", "reject", "find", "reveal", "tap", "hint", "complete"]:
		_sounds[n] = load("res://assets/audio/%s.wav" % n)
	for i in 5:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_pool.append(p)
	var stream: AudioStreamWAV = load("res://assets/audio/music.wav")
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = int(stream.get_length() * stream.mix_rate)
	_music.stream = stream
	add_child(_music)
	Game.settings_changed.connect(_apply)
	_apply()
	_music.play()

func _apply() -> void:
	_music.volume_linear = float(Game.setting("music")) * 0.6
	_music.stream_paused = float(Game.setting("music")) <= 0.01

func play(sound: String, pitch := 1.0) -> void:
	var volume := float(Game.setting("sfx"))
	if volume <= 0.01:
		return
	for p in _pool:
		if not p.playing:
			p.stream = _sounds[sound]
			p.volume_linear = volume
			p.pitch_scale = pitch
			p.play()
			return
