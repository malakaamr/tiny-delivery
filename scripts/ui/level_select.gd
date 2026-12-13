class_name LevelSelect
extends Control
## World selection grid displaying all 5 environments, stars, best coins, and unlock state.

const TEX_STAR_ON := preload("res://assets/sprites/ui_star_on.png")
const TEX_STAR_OFF := preload("res://assets/sprites/ui_star_off.png")

@onready var cards_grid: GridContainer = $MarginContainer/RootVBox/CardsCenter/CardsGrid
@onready var summary_label: Label = $MarginContainer/RootVBox/Header/SummaryLabel
@onready var back_btn: Button = $MarginContainer/RootVBox/Header/BackButton


func _ready() -> void:
	AudioManager.play_bgm("menu")
	back_btn.pressed.connect(func(): SceneTransition.change_scene("res://scenes/ui/MainMenu.tscn"))

	summary_label.text = "Total Stars: %d / %d   |   Coins: %d" % [
		GameManager.get_total_stars(),
		GameManager.get_max_stars(),
		GameManager.total_coins
	]

	_build_cards()
	UIHelper.wire_buttons(self)


func _build_cards() -> void:
	for c in cards_grid.get_children():
		c.queue_free()

	for meta in LevelData.LEVELS:
		var idx: int = int(meta["index"])
		var unlocked := GameManager.is_level_unlocked(idx)
		var stars := GameManager.get_stars(idx)
		var best_coins := int(GameManager.level_best_coins.get(idx, 0))
		var accent: Color = meta["accent_color"]

		var card := PanelContainer.new()
		card.custom_minimum_size = Vector2(276, 174)
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color("#fdf8ef") if unlocked else Color("#e6e8ee")
		sb.border_color = accent if unlocked else Color("#959eb0")
		sb.set_border_width_all(3)
		sb.border_width_bottom = 6
		sb.set_corner_radius_all(16)
		sb.content_margin_left = 14
		sb.content_margin_right = 14
		sb.content_margin_top = 12
		sb.content_margin_bottom = 12
		card.add_theme_stylebox_override("panel", sb)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 6)
		card.add_child(vbox)

		var title := Label.new()
		title.text = "%d. %s" % [idx, String(meta["name"])]
		title.add_theme_font_size_override("font_size", 17)
		title.add_theme_color_override("font_color", accent.darkened(0.2) if unlocked else Color("#6d7485"))
		vbox.add_child(title)

		var desc := Label.new()
		desc.text = String(meta["description"])
		desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc.add_theme_font_size_override("font_size", 12)
		desc.add_theme_color_override("font_color", Color("#4a5264"))
		desc.custom_minimum_size = Vector2(0, 42)
		vbox.add_child(desc)

		var meta_row := HBoxContainer.new()
		meta_row.add_theme_constant_override("separation", 8)
		vbox.add_child(meta_row)

		var stars_box := HBoxContainer.new()
		stars_box.add_theme_constant_override("separation", 3)
		for s in range(3):
			var icon := TextureRect.new()
			icon.custom_minimum_size = Vector2(20, 20)
			icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon.texture = TEX_STAR_ON if s < stars else TEX_STAR_OFF
			stars_box.add_child(icon)
		meta_row.add_child(stars_box)

		var coins_lbl := Label.new()
		coins_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		coins_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		coins_lbl.add_theme_font_size_override("font_size", 13)
		coins_lbl.text = "Best: %d coins" % best_coins
		meta_row.add_child(coins_lbl)

		var play_btn := Button.new()
		play_btn.disabled = not unlocked
		if unlocked:
			play_btn.text = "Play World %d" % idx
			UIHelper.style_accent_button(play_btn, accent, accent.darkened(0.28))
			var scene_path := String(meta["scene_path"])
			play_btn.pressed.connect(func(): SceneTransition.change_scene(scene_path))
		else:
			play_btn.text = "Locked (Beat World %d)" % (idx - 1)
		vbox.add_child(play_btn)

		cards_grid.add_child(card)
