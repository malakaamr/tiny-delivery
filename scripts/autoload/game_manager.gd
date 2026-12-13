extends Node
## Global progression, save/load persistence, and settings manager.

signal coins_changed(total_coins: int)
signal progress_updated
signal settings_changed

const SAVE_PATH := "user://tiny_delivery_save.cfg"
const TOTAL_LEVELS := 5

var unlocked_level: int = 1
var level_stars: Dictionary = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
var level_best_coins: Dictionary = {1: 0, 2: 0, 3: 0, 4: 0, 5: 0}
var total_coins: int = 0
var current_level_index: int = 1

# Audio & display settings
var master_volume: float = 0.85
var music_volume: float = 0.70
var sfx_volume: float = 0.85
var fullscreen: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_input_map()
	load_data()
	apply_settings()


func _ensure_input_map() -> void:
	var bindings := {
		"move_up": [KEY_W, KEY_UP],
		"move_down": [KEY_S, KEY_DOWN],
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"pause": [KEY_ESCAPE, KEY_P],
		"interact": [KEY_E, KEY_SPACE],
	}
	for action_name in bindings:
		if not InputMap.has_action(action_name):
			InputMap.add_action(action_name)
		for key_code in bindings[action_name]:
			if not _action_has_key(action_name, key_code):
				var ev := InputEventKey.new()
				ev.keycode = key_code
				InputMap.action_add_event(action_name, ev)


func _action_has_key(action_name: String, key_code: Key) -> bool:
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventKey and ev.keycode == key_code:
			return true
	return false


func record_level_completion(level_idx: int, stars: int, coins_earned: int) -> void:
	stars = clampi(stars, 1, 3)
	if stars > int(level_stars.get(level_idx, 0)):
		level_stars[level_idx] = stars
	if coins_earned > int(level_best_coins.get(level_idx, 0)):
		level_best_coins[level_idx] = coins_earned
	total_coins += coins_earned
	if level_idx >= unlocked_level and level_idx < TOTAL_LEVELS:
		unlocked_level = level_idx + 1
	coins_changed.emit(total_coins)
	progress_updated.emit()
	save_data()


func is_level_unlocked(level_idx: int) -> bool:
	return level_idx <= unlocked_level


func get_stars(level_idx: int) -> int:
	return int(level_stars.get(level_idx, 0))


func get_total_stars() -> int:
	var total := 0
	for i in range(1, TOTAL_LEVELS + 1):
		total += get_stars(i)
	return total


func get_max_stars() -> int:
	return TOTAL_LEVELS * 3


func apply_settings() -> void:
	var master_idx := AudioServer.get_bus_index("Master")
	if master_idx >= 0:
		AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(master_volume, 0.0001)))
		AudioServer.set_bus_mute(master_idx, master_volume <= 0.001)

	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	settings_changed.emit()


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "unlocked_level", unlocked_level)
	cfg.set_value("progress", "total_coins", total_coins)
	for i in range(1, TOTAL_LEVELS + 1):
		cfg.set_value("stars", "level_%d" % i, get_stars(i))
		cfg.set_value("best_coins", "level_%d" % i, int(level_best_coins.get(i, 0)))

	cfg.set_value("settings", "master_volume", master_volume)
	cfg.set_value("settings", "music_volume", music_volume)
	cfg.set_value("settings", "sfx_volume", sfx_volume)
	cfg.set_value("settings", "fullscreen", fullscreen)
	cfg.save(SAVE_PATH)


func load_data() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SAVE_PATH)
	if err != OK:
		return

	unlocked_level = clampi(int(cfg.get_value("progress", "unlocked_level", 1)), 1, TOTAL_LEVELS)
	total_coins = maxi(0, int(cfg.get_value("progress", "total_coins", 0)))
	for i in range(1, TOTAL_LEVELS + 1):
		level_stars[i] = clampi(int(cfg.get_value("stars", "level_%d" % i, 0)), 0, 3)
		level_best_coins[i] = maxi(0, int(cfg.get_value("best_coins", "level_%d" % i, 0)))

	master_volume = clampf(float(cfg.get_value("settings", "master_volume", 0.85)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("settings", "music_volume", 0.70)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("settings", "sfx_volume", 0.85)), 0.0, 1.0)
	fullscreen = bool(cfg.get_value("settings", "fullscreen", false))


func reset_progress() -> void:
	unlocked_level = 1
	total_coins = 0
	for i in range(1, TOTAL_LEVELS + 1):
		level_stars[i] = 0
		level_best_coins[i] = 0
	coins_changed.emit(total_coins)
	progress_updated.emit()
	save_data()
