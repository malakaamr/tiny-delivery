class_name GameOverUI
extends CanvasLayer
## Game Over overlay when a timed delivery mission runs out of time.

@onready var info_label: Label = $CenterContainer/Card/VBox/InfoLabel
@onready var retry_btn: Button = $CenterContainer/Card/VBox/RetryButton
@onready var levels_btn: Button = $CenterContainer/Card/VBox/LevelSelectButton
@onready var menu_btn: Button = $CenterContainer/Card/VBox/MainMenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	UIHelper.style_accent_button(retry_btn, Color("#38b865"), Color("#217e43"))
	UIHelper.style_accent_button(menu_btn, Color("#d9534f"), Color("#99302c"))
	UIHelper.wire_buttons(self)

	retry_btn.pressed.connect(_on_retry)
	levels_btn.pressed.connect(_on_levels)
	menu_btn.pressed.connect(_on_menu)


func show_game_over(done: int, total: int) -> void:
	visible = true
	info_label.text = "Time ran out before all parcels were delivered!\nCompleted: %d / %d deliveries" % [done, total]


func _on_retry() -> void:
	var meta := LevelData.get_level(GameManager.current_level_index)
	SceneTransition.change_scene(String(meta["scene_path"]))


func _on_levels() -> void:
	SceneTransition.change_scene("res://scenes/ui/LevelSelect.tscn")


func _on_menu() -> void:
	SceneTransition.change_scene("res://scenes/ui/MainMenu.tscn")
