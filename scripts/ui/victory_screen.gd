class_name VictoryScreen
extends Control
## Grand finale screen celebrating the final royal delivery to King Aurelius.

var _time: float = 0.0

@onready var summary_label: Label = $CenterContainer/Card/VBox/SummaryLabel
@onready var levels_btn: Button = $CenterContainer/Card/VBox/Buttons/LevelSelectButton
@onready var menu_btn: Button = $CenterContainer/Card/VBox/Buttons/MainMenuButton
@onready var boy_sprite: Sprite2D = $CenterContainer/Card/VBox/HeroesRow/BoyHolder/BoySprite


func _ready() -> void:
	AudioManager.play_bgm("royal")
	UIHelper.style_accent_button(levels_btn, Color("#38b865"), Color("#217e43"))
	UIHelper.wire_buttons(self)

	summary_label.text = "You delivered the Royal Crown Parcel to King Aurelius!\n\nTotal Stars Earned: %d / %d\nTotal Coins Collected: %d" % [
		GameManager.get_total_stars(),
		GameManager.get_max_stars(),
		GameManager.total_coins
	]

	levels_btn.pressed.connect(func(): SceneTransition.change_scene("res://scenes/ui/LevelSelect.tscn"))
	menu_btn.pressed.connect(func(): SceneTransition.change_scene("res://scenes/ui/MainMenu.tscn"))


func _process(delta: float) -> void:
	_time += delta
	if boy_sprite:
		boy_sprite.frame = int(_time * 4.0) % 4
