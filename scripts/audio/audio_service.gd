extends Node
## AudioService: pooled AudioStreamPlayers, music + sfx buses, persisted volumes.
## Audio files in assets/audio/*.wav are procedurally generated (no copyright).

var _music: AudioStreamPlayer
var _sfx_pool: Array = []
const POOL_SIZE := 6

func _ready() -> void:
	_music = AudioStreamPlayer.new()
	_music.bus = "Master"
	add_child(_music)
	for i in POOL_SIZE:
		var p := AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		_sfx_pool.append(p)
	apply_settings()

func apply_settings() -> void:
	var s: Dictionary = SaveSystem.get_player_value("settings", {"music": 0.8, "sfx": 0.9, "muted": false})
	var muted := bool(s.get("muted", false))
	_music.volume_db = -80.0 if muted else linear_to_db(maxf(0.001, float(s.get("music", 0.8))))
	for p in _sfx_pool:
		(p as AudioStreamPlayer).volume_db = -80.0 if muted else linear_to_db(maxf(0.001, float(s.get("sfx", 0.9))))
	EventBus.audio_setting_changed.emit()

func set_music(v: float) -> void:
	var s: Dictionary = SaveSystem.get_player_value("settings", {})
	s["music"] = clampf(v, 0.0, 1.0)
	SaveSystem.set_player_value("settings", s)
	SaveSystem.autosave()
	apply_settings()

func set_sfx(v: float) -> void:
	var s: Dictionary = SaveSystem.get_player_value("settings", {})
	s["sfx"] = clampf(v, 0.0, 1.0)
	SaveSystem.set_player_value("settings", s)
	SaveSystem.autosave()
	apply_settings()

func set_muted(m: bool) -> void:
	var s: Dictionary = SaveSystem.get_player_value("settings", {})
	s["muted"] = m
	SaveSystem.set_player_value("settings", s)
	SaveSystem.autosave()
	apply_settings()

func play_music(path: String) -> void:
	if not FileAccess.file_exists(path):
		return
	_music.stream = load(path)
	_music.play()

func play_sfx(path: String) -> void:
	if not ResourceLoader.exists(path):
		return
	for p in _sfx_pool:
		if not (p as AudioStreamPlayer).playing:
			(p as AudioStreamPlayer).stream = load(path)
			(p as AudioStreamPlayer).play()
			return
	(_sfx_pool[0] as AudioStreamPlayer).stream = load(path)
	(_sfx_pool[0] as AudioStreamPlayer).play()

func sfx(name: String) -> void:
	play_sfx("res://assets/audio/%s.wav" % name)
