extends Node
## Musik dan efek suara. Jika file audio belum ada, SFX memakai bunyi sintetis sementara.

const SFX_TABLE := {
	"jump": [520.0, 0.12, 0.25],
	"land": [260.0, 0.06, 0.2],
	"collect": [880.0, 0.14, 0.3],
	"star": [1175.0, 0.3, 0.3],
	"letter": [988.0, 0.3, 0.3],
	"talk": [660.0, 0.05, 0.18],
	"checkpoint": [740.0, 0.25, 0.3],
	"button": [600.0, 0.08, 0.25],
	"wrong": [220.0, 0.2, 0.3],
	"right": [784.0, 0.12, 0.3],
	"gate": [330.0, 0.5, 0.3],
}

var _music: AudioStreamPlayer
var _sfx_pool: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _current_music: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("Music")
	_ensure_bus("SFX")
	_music = AudioStreamPlayer.new()
	_music.bus = "Music"
	add_child(_music)
	for i in 6:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_sfx_pool.append(p)
	SaveManager.settings_changed.connect(_apply_settings)
	_apply_settings()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) != -1:
		return
	AudioServer.add_bus()
	var idx := AudioServer.bus_count - 1
	AudioServer.set_bus_name(idx, bus_name)
	AudioServer.set_bus_send(idx, "Master")


func _apply_settings() -> void:
	var s: Dictionary = SaveManager.settings
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Music"), linear_to_db(maxf(float(s["music"]), 0.0001)))
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("SFX"), linear_to_db(maxf(float(s["sfx"]), 0.0001)))
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), bool(s["mute"]))


func play_music(music_id: String) -> void:
	if music_id == _current_music:
		return
	_current_music = music_id
	var path := "res://assets/audio/music/%s.ogg" % music_id
	if not ResourceLoader.exists(path):
		_music.stop()
		return
	var stream: AudioStream = load(path)
	if "loop" in stream:
		stream.loop = true
	_music.stream = stream
	_music.play()


func stop_music() -> void:
	_current_music = ""
	_music.stop()


func play_sfx(sfx_id: String) -> void:
	var stream: AudioStream = _get_sfx(sfx_id)
	if stream == null:
		return
	for p in _sfx_pool:
		if not p.playing:
			p.stream = stream
			p.play()
			return


func _get_sfx(sfx_id: String) -> AudioStream:
	if _cache.has(sfx_id):
		return _cache[sfx_id]
	var stream: AudioStream = null
	var path := "res://assets/audio/sfx/%s.ogg" % sfx_id
	if ResourceLoader.exists(path):
		stream = load(path)
	elif SFX_TABLE.has(sfx_id):
		var t: Array = SFX_TABLE[sfx_id]
		stream = _make_blip(float(t[0]), float(t[1]), float(t[2]))
	_cache[sfx_id] = stream
	return stream


func _make_blip(freq: float, dur: float, vol: float) -> AudioStreamWAV:
	var rate := 22050
	var n := int(rate * dur)
	var data := PackedByteArray()
	data.resize(n * 2)
	for i in n:
		var t := float(i) / rate
		var env := 1.0 - float(i) / n
		var s := sin(TAU * freq * t) * env * vol
		data.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	w.data = data
	return w
