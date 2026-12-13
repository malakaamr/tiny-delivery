extends Node
## Centralized music and sound-effect player with pooled SFX channels.

const BGM_TRACKS := {
	"menu": "res://assets/audio/bgm_menu.wav",
	"village": "res://assets/audio/bgm_village.wav",
	"forest": "res://assets/audio/bgm_forest.wav",
	"snow": "res://assets/audio/bgm_snow.wav",
	"desert": "res://assets/audio/bgm_desert.wav",
	"royal": "res://assets/audio/bgm_royal.wav",
}

const SFX_FILES := {
	"step": "res://assets/audio/sfx_step.wav",
	"pickup": "res://assets/audio/sfx_pickup.wav",
	"deliver": "res://assets/audio/sfx_deliver.wav",
	"coin": "res://assets/audio/sfx_coin.wav",
	"button": "res://assets/audio/sfx_button.wav",
	"bump": "res://assets/audio/sfx_bump.wav",
	"win": "res://assets/audio/sfx_win.wav",
	"gameover": "res://assets/audio/sfx_gameover.wav",
}

const SFX_POOL_SIZE := 8

var _bgm_player: AudioStreamPlayer
var _sfx_players: Array[AudioStreamPlayer] = []
var _sfx_cache: Dictionary = {}
var _current_track_key: String = ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BGMPlayer"
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)

	for i in range(SFX_POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SFXPlayer_%d" % i
		add_child(p)
		_sfx_players.append(p)

	for key in SFX_FILES:
		var path: String = SFX_FILES[key]
		if ResourceLoader.exists(path):
			_sfx_cache[key] = load(path)

	if GameManager:
		GameManager.settings_changed.connect(_apply_volumes)
	_apply_volumes()


func _apply_volumes() -> void:
	if not GameManager:
		return
	var m_vol: float = GameManager.music_volume
	var s_vol: float = GameManager.sfx_volume
	_bgm_player.volume_db = linear_to_db(maxf(m_vol, 0.0001)) if m_vol > 0.001 else -80.0
	var sfx_db := linear_to_db(maxf(s_vol, 0.0001)) if s_vol > 0.001 else -80.0
	for p in _sfx_players:
		p.volume_db = sfx_db


func play_bgm(track_key: String) -> void:
	if track_key == _current_track_key and _bgm_player.playing:
		return
	var path: String = BGM_TRACKS.get(track_key, "")
	if path.is_empty() or not ResourceLoader.exists(path):
		return
	_current_track_key = track_key
	_bgm_player.stream = load(path)
	_apply_volumes()
	_bgm_player.play()


func stop_bgm() -> void:
	_current_track_key = ""
	_bgm_player.stop()


func _on_bgm_finished() -> void:
	if not _current_track_key.is_empty():
		_bgm_player.play()


func play_sfx(sfx_key: String, pitch_variance: float = 0.0) -> void:
	if not _sfx_cache.has(sfx_key):
		return
	if GameManager and GameManager.sfx_volume <= 0.001:
		return

	for p in _sfx_players:
		if not p.playing:
			p.stream = _sfx_cache[sfx_key]
			p.pitch_scale = 1.0 + randf_range(-pitch_variance, pitch_variance) if pitch_variance > 0.0 else 1.0
			p.play()
			return

	# Fallback if pool is busy: reuse oldest channel
	_sfx_players[0].stream = _sfx_cache[sfx_key]
	_sfx_players[0].pitch_scale = 1.0
	_sfx_players[0].play()
