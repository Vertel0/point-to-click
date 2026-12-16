extends Node

var _ambient_player: AudioStreamPlayer
var _vo_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _ambient_looping: bool = false
var _current_ambient_file: String = ""
var _fade_tween: Tween


func _ready() -> void:
	_ambient_player = AudioStreamPlayer.new()
	_ambient_player.bus = _safe_bus("Ambient")
	_ambient_player.finished.connect(_on_ambient_finished)
	add_child(_ambient_player)

	_vo_player = AudioStreamPlayer.new()
	_vo_player.bus = _safe_bus("VO_Clean")
	add_child(_vo_player)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.bus = _safe_bus("SFX")
		add_child(p)
		_sfx_players.append(p)


func _safe_bus(bus_name: String) -> StringName:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return StringName(bus_name)
	return &"Master"


func _resolve_audio_path(folder: String, file_or_path: String) -> String:
	if file_or_path.is_empty():
		return ""
	var candidate := file_or_path
	if not candidate.begins_with("res://"):
		candidate = folder + candidate
	if ResourceLoader.exists(candidate):
		return candidate
	if candidate.ends_with(".ogg"):
		var wav_alt := candidate.substr(0, candidate.length() - 4) + ".wav"
		if ResourceLoader.exists(wav_alt):
			return wav_alt
	return ""


func play_ambient(file: String, fade_sec: float = 0.8) -> void:
	var path := _resolve_audio_path("res://assets/audio/ambient/", file)
	if path.is_empty():
		push_warning("AudioManager: missing ambient " + file)
		return
	if _current_ambient_file == path and _ambient_player.playing:
		return
	var stream := ResourceLoader.load(path) as AudioStream
	if stream == null:
		return
	_current_ambient_file = path
	_ambient_looping = true
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_ambient_player.stream = stream
	_ambient_player.volume_db = -30.0 if fade_sec > 0.0 else 0.0
	_ambient_player.play()
	if fade_sec > 0.0:
		_fade_tween = create_tween()
		_fade_tween.tween_property(_ambient_player, "volume_db", 0.0, fade_sec)


func fade_out_ambient(sec: float = 0.6) -> void:
	_ambient_looping = false
	_current_ambient_file = ""
	if not _ambient_player.playing:
		return
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	if sec <= 0.0:
		_ambient_player.stop()
		return
	_fade_tween = create_tween()
	_fade_tween.tween_property(_ambient_player, "volume_db", -45.0, sec)
	_fade_tween.tween_callback(_ambient_player.stop)


func play_sfx(file: String, db: float = 0.0) -> void:
	var path := _resolve_audio_path("res://assets/audio/sfx/", file)
	if path.is_empty():
		push_warning("AudioManager: missing sfx " + file)
		return
	var stream := ResourceLoader.load(path) as AudioStream
	if stream == null:
		return
	var player := _acquire_sfx_player()
	player.stream = stream
	player.volume_db = db
	player.play()


func play_vo(vo_id: String) -> void:
	if vo_id.is_empty():
		return
	# Строгое правило контракта: play_vo ВСЕГДА вызывает SubtitleManager.show_line
	SubtitleManager.show_line(vo_id)
	var entry := SubtitleManager.get_vo_entry(vo_id)
	if entry.is_empty():
		return
	var file_path := _resolve_audio_path("res://assets/audio/vo/", str(entry.get("file", "")))
	if file_path.is_empty():
		return
	var stream := ResourceLoader.load(file_path) as AudioStream
	if stream == null:
		return
	_vo_player.bus = _safe_bus(str(entry.get("bus", "VO_Clean")))
	_vo_player.stream = stream
	_vo_player.play()


func _acquire_sfx_player() -> AudioStreamPlayer:
	for p in _sfx_players:
		if not p.playing:
			return p
	return _sfx_players[0]


func _on_ambient_finished() -> void:
	if _ambient_looping and _ambient_player.stream != null:
		_ambient_player.play()
