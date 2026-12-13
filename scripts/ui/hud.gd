class_name HUD
extends CanvasLayer
## In-game HUD displaying deliveries, package status, coins, timer, and mission banner.

signal pause_requested

@onready var level_pill: PanelContainer = $MarginContainer/RootVBox/TopBar/LeftGroup/LevelPill
@onready var level_label: Label = $MarginContainer/RootVBox/TopBar/LeftGroup/LevelPill/LevelLabel
@onready var delivery_pill: PanelContainer = $MarginContainer/RootVBox/TopBar/LeftGroup/DeliveryPill
@onready var delivery_label: Label = $MarginContainer/RootVBox/TopBar/LeftGroup/DeliveryPill/HBox/DeliveryLabel
@onready var package_pill: PanelContainer = $MarginContainer/RootVBox/TopBar/LeftGroup/PackagePill
@onready var package_icon: TextureRect = $MarginContainer/RootVBox/TopBar/LeftGroup/PackagePill/HBox/PackageIcon
@onready var package_label: Label = $MarginContainer/RootVBox/TopBar/LeftGroup/PackagePill/HBox/PackageLabel

@onready var coin_pill: PanelContainer = $MarginContainer/RootVBox/TopBar/RightGroup/CoinPill
@onready var coin_label: Label = $MarginContainer/RootVBox/TopBar/RightGroup/CoinPill/HBox/CoinLabel
@onready var timer_pill: PanelContainer = $MarginContainer/RootVBox/TopBar/RightGroup/TimerPill
@onready var timer_label: Label = $MarginContainer/RootVBox/TopBar/RightGroup/TimerPill/HBox/TimerLabel
@onready var pause_btn: Button = $MarginContainer/RootVBox/TopBar/RightGroup/PauseButton

@onready var instruction_pill: PanelContainer = $MarginContainer/RootVBox/BottomCenter/InstructionPill
@onready var instruction_label: Label = $MarginContainer/RootVBox/BottomCenter/InstructionPill/InstructionLabel


func _ready() -> void:
	UIHelper.style_pill(level_pill, Color(0.14, 0.22, 0.38, 0.90), Color(0.42, 0.72, 0.98, 0.9))
	UIHelper.style_pill(delivery_pill)
	UIHelper.style_pill(package_pill, Color(0.16, 0.24, 0.36, 0.90), Color(0.95, 0.75, 0.35, 0.9))
	UIHelper.style_pill(coin_pill)
	UIHelper.style_pill(timer_pill)
	UIHelper.style_pill(instruction_pill, Color(0.11, 0.15, 0.24, 0.90), Color(0.45, 0.85, 0.58, 0.92))
	UIHelper.wire_buttons(self)

	pause_btn.pressed.connect(func(): pause_requested.emit())


func set_level_title(text: String) -> void:
	if level_label:
		level_label.text = text


func set_delivery_progress(done: int, total: int) -> void:
	if delivery_label:
		delivery_label.text = "Deliveries: %d / %d" % [done, total]


func set_package_state(carrying: bool, customer_name: String) -> void:
	if package_icon:
		package_icon.modulate = Color.WHITE if carrying else Color(0.65, 0.68, 0.76, 0.55)
	if package_label:
		if carrying:
			package_label.text = "Carrying -> %s" % customer_name
			package_label.modulate = Color(0.45, 0.98, 0.62)
		else:
			package_label.text = "No Parcel (Visit Depot)"
			package_label.modulate = Color(0.96, 0.84, 0.48)


func set_coins(amount: int) -> void:
	if coin_label:
		coin_label.text = str(amount)


func set_timer(seconds: float, is_countdown: bool) -> void:
	if not timer_label:
		return
	var s := maxi(0, int(ceilf(seconds)))
	var mins := s / 60
	var secs := s % 60
	if is_countdown:
		timer_label.text = "%02d:%02d" % [mins, secs]
		if seconds <= 20.0:
			timer_label.modulate = Color(1.0, 0.42, 0.42)
		elif seconds <= 40.0:
			timer_label.modulate = Color(1.0, 0.84, 0.35)
		else:
			timer_label.modulate = Color.WHITE
	else:
		timer_label.text = "Relaxed %02d:%02d" % [mins, secs]
		timer_label.modulate = Color(0.75, 0.96, 0.82)


func set_instruction(text: String) -> void:
	if instruction_label:
		instruction_label.text = text
