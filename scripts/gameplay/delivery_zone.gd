class_name DeliveryZone
extends Area2D
## Customer drop-off zone with NPC visual, pulsing highlight, and particle celebration.

signal package_delivered(zone_id: String)

@export var zone_id: String = "house_1"
@export var customer_name: String = "Villager"
@export var npc_texture: Texture2D

var is_target: bool = false
var _bob_time: float = 0.0

@onready var npc_sprite: Sprite2D = $NPCSprite
@onready var target_arrow: Sprite2D = $TargetArrow
@onready var highlight_ring: ColorRect = $HighlightMat
@onready var particles: CPUParticles2D = $DeliveryParticles


func _ready() -> void:
	add_to_group("delivery_zones")
	body_entered.connect(_on_body_entered)
	if npc_texture and npc_sprite:
		npc_sprite.texture = npc_texture
	set_target(false)


func set_target(active: bool) -> void:
	is_target = active
	if target_arrow:
		target_arrow.visible = active
	if highlight_ring:
		highlight_ring.visible = active


func play_celebration() -> void:
	if particles:
		particles.restart()
		particles.emitting = true


func _process(delta: float) -> void:
	_bob_time += delta
	if npc_sprite:
		npc_sprite.offset.y = -7.0 if int(_bob_time * 2.2) % 2 == 0 else -6.0
	if is_target:
		if target_arrow:
			target_arrow.position.y = -24.0 + sin(_bob_time * 6.0) * 2.5
		if highlight_ring:
			var pulse := 0.35 + 0.25 * sin(_bob_time * 5.0)
			highlight_ring.color = Color(0.32, 0.92, 0.50, pulse)


func _on_body_entered(body: Node2D) -> void:
	if is_target and body.is_in_group("player"):
		package_delivered.emit(zone_id)
