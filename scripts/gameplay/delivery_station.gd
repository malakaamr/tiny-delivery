class_name DeliveryStation
extends Node2D
## Delivery depot where the player picks up packages for active missions.

signal package_picked_up

var is_active: bool = false
var _bob_time: float = 0.0

@onready var pickup_area: Area2D = $PickupArea
@onready var floating_package: Sprite2D = $FloatingPackage
@onready var target_arrow: Sprite2D = $TargetArrow


func _ready() -> void:
	add_to_group("delivery_station")
	pickup_area.body_entered.connect(_on_body_entered)
	set_active(false)


func set_active(active: bool) -> void:
	is_active = active
	if floating_package:
		floating_package.visible = active
	if target_arrow:
		target_arrow.visible = active


func _process(delta: float) -> void:
	if not is_active:
		return
	_bob_time += delta
	if floating_package:
		floating_package.position.y = -18.0 + sin(_bob_time * 4.5) * 2.5
	if target_arrow:
		target_arrow.position.y = -32.0 + sin(_bob_time * 6.0) * 2.5


func _on_body_entered(body: Node2D) -> void:
	if is_active and body.is_in_group("player"):
		package_picked_up.emit()
