class_name Player
extends CharacterBody2D
## Top-down 4-direction delivery boy controller with idle/walk animations and ice physics.

@export var move_speed: float = 98.0
@export var ground_accel: float = 1200.0
@export var ground_friction: float = 1200.0
@export var ice_accel: float = 220.0
@export var ice_friction: float = 95.0

enum Facing { DOWN = 0, UP = 1, LEFT = 2, RIGHT = 3 }

var facing: Facing = Facing.DOWN
var is_carrying_package: bool = false
var can_move: bool = true

var _anim_timer: float = 0.0
var _anim_step: int = 0
var _step_sfx_timer: float = 0.0
var _bump_velocity: Vector2 = Vector2.ZERO
var _invuln_timer: float = 0.0
var _ground_layers: Array[TileMapLayer] = []

@onready var sprite: Sprite2D = $Sprite2D
@onready var carry_badge: Sprite2D = $CarryBadge
@onready var camera: Camera2D = $Camera2D
@onready var guide_arrow: GuideArrow = $GuideArrow


func _ready() -> void:
	add_to_group("player")
	_refresh_ground_layers()
	set_carrying_package(false)


func set_guide_target(pos: Vector2, active: bool) -> void:
	if guide_arrow:
		guide_arrow.set_target(pos, active)


func _refresh_ground_layers() -> void:
	_ground_layers.clear()
	for node in get_tree().get_nodes_in_group("ground_layer"):
		if node is TileMapLayer:
			_ground_layers.append(node)


func set_carrying_package(carrying: bool) -> void:
	is_carrying_package = carrying
	if carry_badge:
		carry_badge.visible = carrying


func set_camera_limits(map_pixel_size: Vector2i) -> void:
	if not camera:
		return
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = map_pixel_size.x
	camera.limit_bottom = map_pixel_size.y


func apply_bump(source_pos: Vector2) -> void:
	if _invuln_timer > 0.0:
		return
	_invuln_timer = 0.85
	var dir := (global_position - source_pos).normalized()
	if dir.length_squared() < 0.01:
		dir = Vector2.DOWN
	_bump_velocity = dir * 185.0
	AudioManager.play_sfx("bump", 0.08)


func _physics_process(delta: float) -> void:
	if _invuln_timer > 0.0:
		_invuln_timer -= delta
		sprite.modulate.a = 0.45 if int(_invuln_timer * 14.0) % 2 == 0 else 1.0
	else:
		sprite.modulate.a = 1.0

	if _bump_velocity.length() > 4.0:
		_bump_velocity = _bump_velocity.move_toward(Vector2.ZERO, 620.0 * delta)
		velocity = _bump_velocity
		move_and_slide()
		_update_animation(Vector2.ZERO, delta)
		return

	if not can_move:
		velocity = Vector2.ZERO
		_update_animation(Vector2.ZERO, delta)
		return

	var input_vec := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var on_ice := _is_on_slippery_tile()
	var accel := ice_accel if on_ice else ground_accel
	var friction := ice_friction if on_ice else ground_friction

	if input_vec.length() > 0.01:
		var target_vel := input_vec.normalized() * move_speed
		velocity = velocity.move_toward(target_vel, accel * delta)
		_update_facing(input_vec)
		_step_sfx_timer -= delta
		if _step_sfx_timer <= 0.0:
			_step_sfx_timer = 0.25
			AudioManager.play_sfx("step", 0.12)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		_step_sfx_timer = 0.05

	move_and_slide()
	_update_animation(input_vec, delta)


func _update_facing(dir: Vector2) -> void:
	if absf(dir.x) > absf(dir.y):
		facing = Facing.RIGHT if dir.x > 0.0 else Facing.LEFT
	else:
		facing = Facing.DOWN if dir.y > 0.0 else Facing.UP


func _update_animation(input_vec: Vector2, delta: float) -> void:
	var is_moving := input_vec.length() > 0.05 or velocity.length() > 14.0
	if is_moving:
		_anim_timer += delta
		if _anim_timer >= 0.14:
			_anim_timer = 0.0
			_anim_step = (_anim_step + 1) % 4
		sprite.frame = int(facing) * 4 + _anim_step
	else:
		_anim_timer += delta
		# Subtle idle breathing motion via vertical micro-offset
		sprite.frame = int(facing) * 4
		sprite.offset.y = -7.0 if int(_anim_timer * 2.0) % 2 == 0 else -6.0
		if carry_badge:
			carry_badge.position.y = -21.0 + (sin(_anim_timer * 4.5) * 1.2)
		return

	sprite.offset.y = -6.0
	if carry_badge:
		carry_badge.position.y = -21.0 + (sin(_anim_timer * 10.0) * 1.0)


func _is_on_slippery_tile() -> bool:
	if _ground_layers.is_empty():
		_refresh_ground_layers()
	for layer in _ground_layers:
		if not is_instance_valid(layer):
			continue
		var local_pos := layer.to_local(global_position)
		var cell := layer.local_to_map(local_pos)
		var data := layer.get_cell_tile_data(cell)
		if data and bool(data.get_custom_data("slippery")):
			return true
	return false
