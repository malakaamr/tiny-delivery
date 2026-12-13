class_name MainMenu
extends Control
## Main Menu with animated pixel-art courier preview, Play, Level Select, Settings, and Quit.

var _anim_time: float = 0.0

@onready var play_btn: Button = $CenterContainer/Card/VBox/Buttons/PlayButton
@onready var levels_btn: Button = $CenterContainer/Card/VBox/Buttons/LevelSelectButton
@onready var settings_btn: Button = $CenterContainer/Card/VBox/Buttons/SettingsButton
@onready var quit_btn: Button = $CenterContainer/Card/VBox/Buttons/QuitButton
@onready var stats_label: Label = $CenterContainer/Card/VBox/StatsPill/StatsLabel
@onready var boy_preview: Sprite2D = $CenterContainer/Card/VBox/PreviewRow/BoyHolder/BoySprite
@onready var coin_preview: Sprite2D = $CenterContainer/Card/VBox/PreviewRow/CoinHolder/CoinSprite


func _ready() -> void:
	AudioManager.play_bgm("menu")
	UIHelper.style_accent_button(play_btn, Color("#38b865"), Color("#217e43"))
	UIHelper.style_accent_button(settings_btn, Color("#e89a2c"), Color("#a66712"))
	UIHelper.style_accent_button(quit_btn, Color("#d9534f"), Color("#99302c"))
	UIHelper.wire_buttons(self)

	play_btn.pressed.connect(_on_play)
	levels_btn.pressed.connect(_on_level_select)
	settings_btn.pressed.connect(_on_settings)
	quit_btn.pressed.connect(_on_quit)

	stats_label.text = "Stars: %d / %d    |    Coins: %d" % [
		GameManager.get_total_stars(),
		GameManager.get_max_stars(),
		GameManager.total_coins
	]

	if OS.has_feature("web"):
		quit_btn.visible = false


func _process(delta: float) -> void:
	_anim_time += delta
	if boy_preview:
		# Walk right animation row (row 3)
		var step := int(_anim_time * 6.0) % 4
		boy_preview.frame = 12 + step
	if coin_preview:
		coin_preview.frame = int(_anim_time * 8.0) % 4


func _on_play() -> void:
	var target_lvl := clampi(GameManager.unlocked_level, 1, GameManager.TOTAL_LEVELS)
	var meta := LevelData.get_level(target_lvl)
	SceneTransition.change_scene(String(meta["scene_path"]))


func _on_level_select() -> void:
	SceneTransition.change_scene("res://scenes/ui/LevelSelect.tscn")


func _on_settings() -> void:
	SceneTransition.change_scene("res://scenes/ui/SettingsMenu.tscn")


func _on_quit() -> void:
	get_tree().quit()
