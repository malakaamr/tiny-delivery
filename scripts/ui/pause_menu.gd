class_name PauseMenu
extends CanvasLayer
## Pause overlay with Resume, Restart, Level Select, and Main Menu options.

@onready var resume_btn: Button = $CenterContainer/Card/VBox/ResumeButton
@onready var restart_btn: Button = $CenterContainer/Card/VBox/RestartButton
@onready var levels_btn: Button = $CenterContainer/Card/VBox/LevelSelectButton
@onready var menu_btn: Button = $CenterContainer/Card/VBox/MainMenuButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	UIHelper.style_accent_button(resume_btn, Color("#38b865"), Color("#217e43"))
	UIHelper.style_accent_button(restart_btn, Color("#e89a2c"), Color("#a66712"))
	UIHelper.style_accent_button(menu_btn, Color("#d9534f"), Color("#99302c"))
	UIHelper.wire_buttons(self)

	resume_btn.pressed.connect(_on_resume)
	restart_btn.pressed.connect(_on_restart)
	levels_btn.pressed.connect(_on_level_select)
	menu_btn.pressed.connect(_on_main_menu)


func _on_resume() -> void:
	get_tree().paused = false
	visible = false


func _on_restart() -> void:
	get_tree().paused = false
	var current := get_tree().current_scene
	if current and not current.scene_file_path.is_empty():
		SceneTransition.change_scene(current.scene_file_path)


func _on_level_select() -> void:
	SceneTransition.change_scene("res://scenes/ui/LevelSelect.tscn")


func _on_main_menu() -> void:
	SceneTransition.change_scene("res://scenes/ui/MainMenu.tscn")
