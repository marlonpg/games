extends Node
## Music cross-fades, layered ambience and pooled one-shots.
var cache := {}; var music: AudioStreamPlayer; var music_name := ""; var amb := {}; var pool: Array[AudioStreamPlayer] = []; var pi := 0
func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	for i in 18: var p := AudioStreamPlayer.new(); p.bus = "SFX"; add_child(p); pool.append(p)
func stream(n: String, loop := false) -> AudioStream:
	var k := n + str(loop)
	if not cache.has(k):
		var s: AudioStream = load("res://assets/audio/%s.wav" % n)
		if loop and s is AudioStreamWAV: s = s.duplicate(); s.loop_mode = AudioStreamWAV.LOOP_FORWARD; s.loop_begin = 0; s.loop_end = int(s.get_length() * s.mix_rate)
		cache[k] = s
	return cache[k]
func sfx(n: String, vol := 0.0, pitch := 1.0, vary := .04) -> void:
	var p := pool[pi]; pi = (pi + 1) % pool.size(); p.stream = stream("sfx/" + n); p.volume_db = vol; p.pitch_scale = maxf(.1, pitch * randf_range(1 - vary, 1 + vary)); p.play()
func play_music(n: String, loop := true, fade := 1.2) -> void:
	if n == music_name: return
	music_name = n
	if music: var o := music; var t := create_tween(); t.tween_property(o, "volume_db", -50.0, fade); t.tween_callback(o.queue_free); music = null
	if n == "": return
	music = AudioStreamPlayer.new(); music.bus = "Music"; music.stream = stream("music/" + n, loop); music.volume_db = -40.0 if loop else 0.0; add_child(music); music.play()
	if loop: create_tween().tween_property(music, "volume_db", 0.0, fade)
func ambience(levels: Dictionary) -> void:   ## name -> linear level; others fade out
	for n in levels: if not amb.has(n): var p := AudioStreamPlayer.new(); p.bus = "Ambience"; p.stream = stream("ambience/" + n, true); p.volume_db = -60; add_child(p); p.play(); amb[n] = p
	for n in amb: amb[n].set_meta("to", linear_to_db(maxf(.0005, levels.get(n, 0.0))))
func _process(d: float) -> void:
	for n in amb.keys():
		var p: AudioStreamPlayer = amb[n]; p.volume_db = move_toward(p.volume_db, p.get_meta("to", -66.0), d * 34)
		if p.volume_db < -62: p.queue_free(); amb.erase(n)
