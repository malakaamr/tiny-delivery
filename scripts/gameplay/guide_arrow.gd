class_name GuideArrow
extends Sprite2D
## Subtle floating compass arrow around the player pointing to the current pickup or drop-off.

var target_position: Vector2 = Vector2.ZERO
var has_target: bool = false
var _player_ref: Node2D


func _ready() -> void:
	visible = false


func set_target(pos: Vector2, active: bool) -> void:
	target_position = pos
	has_target = active


func _process(_delta: float) -> void:
	if not has_target:
		visible = false
		return
	if not _player_ref:
		_player_ref = get_parent() as Node2D
		if not _player_ref:
			return

	var diff := target_position - _player_ref.global_position
	var dist := diff.length()
	if dist < 42.0:
		visible = false
		return

	visible = true
	var dir := diff / dist
	position = dir * 20.0
	rotation = dir.angle()
