class_name SettingsMenu
extends Control
## Audio volume, fullscreen display toggle, and save-data reset screen.

var _confirm_reset: bool = false

@onready var master_slider: HSlider = $CenterContainer/Card/VBox/MasterRow/MasterSlider
@onready var master_val: Label = $CenterContainer/Card/VBox/MasterRow/MasterVal
@onready var music_slider: HSlider = $CenterContainer/Card/VBox/MusicRow/MusicSlider
@onready var music_val: Label = $CenterContainer/Card/VBox/MusicRow/MusicVal
@onready var sfx_slider: HSlider = $CenterContainer/Card/VBox/SfxRow/SfxSlider
@onready var sfx_val: Label = $CenterContainer/Card/VBox/SfxRow/SfxVal
@onready var fullscreen_check: CheckButton = $CenterContainer/Card/VBox/FullscreenCheck
@onready var reset_btn: Button = $CenterContainer/Card/VBox/ResetButton
@onready var back_btn: Button = $CenterContainer/Card/VBox/BackButton


func _ready() -> void:
	AudioManager.play_bgm("menu")
	UIHelper.style_accent_button(reset_btn, Color("#d9534f"), Color("#99302c"))
	UIHelper.wire_buttons(self)

	master_slider.value = GameManager.master_volume
	music_slider.value = GameManager.music_volume
	sfx_slider.value = GameManager.sfx_volume
	fullscreen_check.button_pressed = GameManager.fullscreen
	_update_labels()

	master_slider.value_changed.connect(_on_master_changed)
	music_slider.value_changed.connect(_on_music_changed)
	sfx_slider.value_changed.connect(_on_sfx_changed)
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	reset_btn.pressed.connect(_on_reset_pressed)
	back_btn.pressed.connect(_on_back)


func _update_labels() -> void:
	master_val.text = "%d%%" % int(roundf(master_slider.value * 100.0))
	music_val.text = "%d%%" % int(roundf(music_slider.value * 100.0))
	sfx_val.text = "%d%%" % int(roundf(sfx_slider.value * 100.0))


func _on_master_changed(val: float) -> void:
	GameManager.master_volume = val
	GameManager.apply_settings()
	GameManager.save_data()
	_update_labels()


func _on_music_changed(val: float) -> void:
	GameManager.music_volume = val
	GameManager.apply_settings()
	GameManager.save_data()
	_update_labels()


func _on_sfx_changed(val: float) -> void:
	GameManager.sfx_volume = val
	GameManager.apply_settings()
	GameManager.save_data()
	_update_labels()


func _on_fullscreen_toggled(pressed: bool) -> void:
	GameManager.fullscreen = pressed
	GameManager.apply_settings()
	GameManager.save_data()


func _on_reset_pressed() -> void:
	if not _confirm_reset:
		_confirm_reset = true
		reset_btn.text = "Click Again to Confirm Reset"
		return
	GameManager.reset_progress()
	_confirm_reset = false
	reset_btn.text = "Progress Reset!"
	reset_btn.disabled = true


func _on_back() -> void:
	SceneTransition.change_scene("res://scenes/ui/MainMenu.tscn")
