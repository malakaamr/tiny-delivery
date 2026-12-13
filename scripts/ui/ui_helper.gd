class_name UIHelper
extends RefCounted
## Shared UI polish helpers for button sound effects and accent styling.


static func wire_buttons(root: Node) -> void:
	for child in root.get_children():
		if child is BaseButton:
			var btn := child as BaseButton
			if not btn.pressed.is_connected(_on_any_button_pressed):
				btn.pressed.connect(_on_any_button_pressed)
		if child.get_child_count() > 0:
			wire_buttons(child)


static func _on_any_button_pressed() -> void:
	if AudioManager:
		AudioManager.play_sfx("button")


static func style_pill(panel: PanelContainer, bg: Color = Color(0.125, 0.169, 0.271, 0.88), border: Color = Color(0.945, 0.808, 0.345, 0.85)) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(12)
	sb.content_margin_left = 12
	sb.content_margin_right = 12
	sb.content_margin_top = 6
	sb.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", sb)


static func style_accent_button(btn: Button, bg: Color, border: Color) -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = bg
	normal.border_color = border
	normal.border_width_left = 2
	normal.border_width_top = 2
	normal.border_width_right = 2
	normal.border_width_bottom = 5
	normal.set_corner_radius_all(12)
	normal.content_margin_left = 16
	normal.content_margin_right = 16
	normal.content_margin_top = 9
	normal.content_margin_bottom = 11

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = bg.lightened(0.12)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = bg.darkened(0.12)
	pressed.border_width_top = 4
	pressed.border_width_bottom = 3

	btn.add_theme_stylebox_override("normal", normal)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_stylebox_override("pressed", pressed)
