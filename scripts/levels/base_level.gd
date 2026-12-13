@tool
class_name BaseLevel
extends Node2D
## Reusable level controller managing TileMapLayer generation, missions, timer, coins, and UI overlays.

@export var level_index: int = 1:
	set(value):
		level_index = value
		if Engine.is_editor_hint() and is_inside_tree():
			_build_tilemaps()

var _missions: Array = []
var _mission_index: int = 0
var _carrying_package: bool = false
var _coins_collected: int = 0
var _bumps_taken: int = 0
var _time_remaining: float = 120.0
var _elapsed_time: float = 0.0
var _is_timed: bool = false
var _level_ended: bool = false
var _level_meta: Dictionary = {}

@onready var ground_layer: TileMapLayer = $GroundLayer
@onready var obstacle_layer: TileMapLayer = $ObstacleLayer
@onready var player: Player = $Entities/Player
@onready var station: DeliveryStation = $Entities/DeliveryStation
@onready var zones_root: Node2D = $Entities/DeliveryZones
@onready var coins_root: Node2D = $Entities/Coins
@onready var cars_root: Node2D = $Entities/Cars
@onready var hud: HUD = $HUD
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var level_complete_ui: LevelCompleteUI = $LevelComplete
@onready var game_over_ui: GameOverUI = $GameOver

var _zones_by_id: Dictionary = {}


func _ready() -> void:
	_build_tilemaps()
	if Engine.is_editor_hint():
		return

	GameManager.current_level_index = level_index
	_level_meta = LevelData.get_level(level_index)
	_is_timed = bool(_level_meta.get("timed", false))
	_time_remaining = float(_level_meta.get("time_limit", 120.0))

	AudioManager.play_bgm(String(_level_meta.get("bgm", "village")))

	var cfg := LevelMaps.get_level_config(level_index)
	_missions = cfg.get("missions", [])
	var ground_rows: Array = cfg.get("ground", [])
	var map_h := ground_rows.size()
	var map_w := String(ground_rows[0]).length() if map_h > 0 else 40
	if player:
		player.set_camera_limits(Vector2i(map_w * 16, map_h * 16))

	_wire_entities()
	_hide_overlays()
	_refresh_mission_state()


func _build_tilemaps() -> void:
	if not ground_layer or not obstacle_layer:
		return
	ground_layer.clear()
	obstacle_layer.clear()

	var cfg := LevelMaps.get_level_config(level_index)
	var ground_rows: Array = cfg.get("ground", [])
	var prop_rows: Array = cfg.get("props", [])

	for y in range(ground_rows.size()):
		var row_str := String(ground_rows[y])
		for x in range(row_str.length()):
			var ch := row_str.substr(x, 1)
			if LevelMaps.GROUND_LEGEND.has(ch):
				ground_layer.set_cell(Vector2i(x, y), 0, LevelMaps.GROUND_LEGEND[ch])

	for y in range(prop_rows.size()):
		var row_str := String(prop_rows[y])
		for x in range(row_str.length()):
			var ch := row_str.substr(x, 1)
			if ch != "." and LevelMaps.PROP_LEGEND.has(ch):
				obstacle_layer.set_cell(Vector2i(x, y), 0, LevelMaps.PROP_LEGEND[ch])


func _wire_entities() -> void:
	if station:
		station.package_picked_up.connect(_on_package_picked_up)

	_zones_by_id.clear()
	if zones_root:
		for child in zones_root.get_children():
			if child is DeliveryZone:
				_zones_by_id[child.zone_id] = child
				child.package_delivered.connect(_on_package_delivered)

	if coins_root:
		for child in coins_root.get_children():
			if child is Coin:
				child.collected.connect(_on_coin_collected)

	if cars_root:
		for child in cars_root.get_children():
			if child is ObstacleCar:
				child.player_bumped.connect(_on_player_bumped)

	if hud:
		hud.pause_requested.connect(_toggle_pause)
		hud.set_level_title("Level %d: %s" % [level_index, String(_level_meta.get("name", ""))])
		hud.set_coins(0)


func _hide_overlays() -> void:
	if pause_menu:
		pause_menu.visible = false
	if level_complete_ui:
		level_complete_ui.visible = false
	if game_over_ui:
		game_over_ui.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint() or _level_ended:
		return
	if event.is_action_pressed("pause"):
		_toggle_pause()
		get_viewport().set_input_as_handled()


func _toggle_pause() -> void:
	if _level_ended or not pause_menu:
		return
	var will_pause := not get_tree().paused
	get_tree().paused = will_pause
	pause_menu.visible = will_pause
	AudioManager.play_sfx("button")


func _process(delta: float) -> void:
	if Engine.is_editor_hint() or _level_ended or get_tree().paused:
		return

	_elapsed_time += delta
	if _is_timed:
		_time_remaining = maxf(0.0, _time_remaining - delta)
		if hud:
			hud.set_timer(_time_remaining, true)
		if _time_remaining <= 0.0:
			_trigger_game_over()
	else:
		if hud:
			hud.set_timer(_elapsed_time, false)


func _refresh_mission_state() -> void:
	var total := _missions.size()
	if _mission_index >= total:
		_trigger_level_complete()
		return

	var current: Dictionary = _missions[_mission_index]
	var target_id := String(current.get("zone_id", ""))
	var customer := String(current.get("customer", "Customer"))
	var instruction := String(current.get("instruction", "Deliver the parcel!"))

	for zid in _zones_by_id:
		var z: DeliveryZone = _zones_by_id[zid]
		z.set_target(_carrying_package and zid == target_id)

	if station:
		station.set_active(not _carrying_package)

	if player:
		player.set_carrying_package(_carrying_package)
		if not _carrying_package and station:
			player.set_guide_target(station.global_position, true)
		elif _carrying_package and _zones_by_id.has(target_id):
			var target_zone: DeliveryZone = _zones_by_id[target_id]
			player.set_guide_target(target_zone.global_position, true)
		else:
			player.set_guide_target(Vector2.ZERO, false)

	if hud:
		hud.set_delivery_progress(_mission_index, total)
		hud.set_package_state(_carrying_package, customer)
		if not _carrying_package:
			hud.set_instruction("Step 1: Pick up parcel at the Delivery Depot! (Next: %s)" % customer)
		else:
			hud.set_instruction(instruction)


func _on_package_picked_up() -> void:
	if _carrying_package or _level_ended:
		return
	_carrying_package = true
	AudioManager.play_sfx("pickup")
	_refresh_mission_state()


func _on_package_delivered(zone_id: String) -> void:
	if not _carrying_package or _level_ended:
		return
	if _mission_index >= _missions.size():
		return
	var current: Dictionary = _missions[_mission_index]
	if String(current.get("zone_id", "")) != zone_id:
		return

	_carrying_package = false
	if _zones_by_id.has(zone_id):
		(_zones_by_id[zone_id] as DeliveryZone).play_celebration()

	AudioManager.play_sfx("deliver")
	_coins_collected += 5
	if hud:
		hud.set_coins(_coins_collected)

	_mission_index += 1
	_refresh_mission_state()


func _on_coin_collected() -> void:
	_coins_collected += 1
	if hud:
		hud.set_coins(_coins_collected)


func _on_player_bumped() -> void:
	_bumps_taken += 1


func _calculate_stars() -> int:
	var stars := 1
	if _is_timed:
		var t2 := float(_level_meta.get("star_2_time", 40.0))
		var t3 := float(_level_meta.get("star_3_time", 70.0))
		if _time_remaining >= t3 and _bumps_taken <= 2:
			stars = 3
		elif _time_remaining >= t2:
			stars = 2
	else:
		var t2 := float(_level_meta.get("star_2_time", 100.0))
		var t3 := float(_level_meta.get("star_3_time", 60.0))
		if _elapsed_time <= t3:
			stars = 3
		elif _elapsed_time <= t2:
			stars = 2
	return stars


func _trigger_level_complete() -> void:
	if _level_ended:
		return
	_level_ended = true
	if player:
		player.can_move = false
		player.set_guide_target(Vector2.ZERO, false)

	var stars := _calculate_stars()
	GameManager.record_level_completion(level_index, stars, _coins_collected)
	AudioManager.play_sfx("win")

	if level_index >= GameManager.TOTAL_LEVELS:
		# Brief celebratory delay so the King's delivery particles shine before VictoryScreen!
		await get_tree().create_timer(1.1).timeout
		SceneTransition.change_scene("res://scenes/ui/VictoryScreen.tscn")
		return

	if level_complete_ui:
		level_complete_ui.show_results(
			level_index,
			String(_level_meta.get("name", "")),
			stars,
			_missions.size(),
			_coins_collected,
			_time_remaining if _is_timed else _elapsed_time,
			_is_timed
		)


func _trigger_game_over() -> void:
	if _level_ended:
		return
	_level_ended = true
	if player:
		player.can_move = false
		player.set_guide_target(Vector2.ZERO, false)
	AudioManager.play_sfx("gameover")
	if game_over_ui:
		game_over_ui.show_game_over(_mission_index, _missions.size())
