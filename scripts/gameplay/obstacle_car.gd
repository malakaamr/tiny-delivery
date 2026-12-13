class_name ObstacleCar
extends Area2D
## Moving vehicle obstacle that patrols a road segment and bumps the player safely.

signal player_bumped

@export var patrol_offset: Vector2 = Vector2(96, 0)
@export var speed: float = 52.0
@export var car_texture: Texture2D
@export var start_progress: float = 0.0

var _origin: Vector2
var _t: float = 0.0
var _dir: float = 1.0

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_origin = position
	_t = clampf(start_progress, 0.0, 1.0)
	if car_texture and sprite:
		sprite.texture = car_texture
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	var dist := patrol_offset.length()
	if dist < 1.0:
		return
	var step := (speed * delta) / dist
	_t += step * _dir
	if _t >= 1.0:
		_t = 1.0
		_dir = -1.0
	elif _t <= 0.0:
		_t = 0.0
		_dir = 1.0

	var prev_pos := position
	position = _origin + patrol_offset * _t
	var move_dx := position.x - prev_pos.x
	if absf(move_dx) > 0.05 and sprite:
		sprite.flip_h = move_dx < 0.0


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and body.has_method("apply_bump"):
		body.apply_bump(global_position)
		player_bumped.emit()
