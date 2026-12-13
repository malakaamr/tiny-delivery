class_name LevelCompleteUI
extends CanvasLayer
## Level completion summary overlay displaying stars, deliveries, coins, and next-level actions.

var _level_index: int = 1

@onready var title_label: Label = $CenterContainer/Card/VBox/Title
@onready var subtitle_label: Label = $CenterContainer/Card/VBox/Subtitle
@onready var stars_box: HBoxContainer = $CenterContainer/Card/VBox/StarsBox
@onready var stats_label: Label = $CenterContainer/Card/VBox/StatsLabel
@onready var next_btn: Button = $CenterContainer/Card/VBox/NextButton
@onready var replay_btn: Button = $CenterContainer/Card/VBox/ReplayButton
@onready var levels_btn: Button = $CenterContainer/Card/VBox/LevelSelectButton

const TEX_STAR_ON := preload("res://assets/sprites/ui_star_on.png")
const TEX_STAR_OFF := preload("res://assets/sprites/ui_star_off.png")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	UIHelper.style_accent_button(next_btn, Color("#38b865"), Color("#217e43"))
	UIHelper.wire_buttons(self)

	next_btn.pressed.connect(_on_next)
	replay_btn.pressed.connect(_on_replay)
	levels_btn.pressed.connect(_on_levels)


func show_results(level_idx: int, level_name: String, stars: int, deliveries: int, coins: int, time_val: float, is_timed: bool) -> void:
	_level_index = level_idx
	visible = true

	title_label.text = "Level Complete!"
	subtitle_label.text = "World %d: %s" % [level_idx, level_name]

	var star_nodes := stars_box.get_children()
	for i in range(star_nodes.size()):
		var icon := star_nodes[i] as TextureRect
		if icon:
			icon.texture = TEX_STAR_ON if i < stars else TEX_STAR_OFF
			icon.scale = Vector2(0.2, 0.2)
			var tw := create_tween()
			tw.tween_interval(0.12 * i)
			tw.tween_property(icon, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var secs := maxi(0, int(roundf(time_val)))
	var time_str := "%02d:%02d" % [secs / 60, secs % 60]
	var time_caption := "Time Left" if is_timed else "Time Taken"
	stats_label.text = "Deliveries: %d / %d\nCoins Earned: +%d\n%s: %s" % [deliveries, deliveries, coins, time_caption, time_str]

	next_btn.visible = level_idx < GameManager.TOTAL_LEVELS


func _on_next() -> void:
	var next_idx := _level_index + 1
	if next_idx <= GameManager.TOTAL_LEVELS:
		var meta := LevelData.get_level(next_idx)
		SceneTransition.change_scene(String(meta["scene_path"]))


func _on_replay() -> void:
	var meta := LevelData.get_level(_level_index)
	SceneTransition.change_scene(String(meta["scene_path"]))


func _on_levels() -> void:
	SceneTransition.change_scene("res://scenes/ui/LevelSelect.tscn")
