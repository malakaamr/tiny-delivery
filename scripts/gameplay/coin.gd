class_name Coin
extends Area2D
## Collectible spinning coin with sparkle pickup.

signal collected

var _time: float = 0.0
var _taken: bool = false

@onready var sprite: Sprite2D = $Sprite2D


func _ready() -> void:
	_time = randf() * 3.0
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _taken:
		return
	_time += delta
	sprite.frame = int(_time * 8.0) % 4
	sprite.position.y = sin(_time * 4.0) * 2.0


func _on_body_entered(body: Node2D) -> void:
	if _taken or not body.is_in_group("player"):
		return
	_taken = true
	AudioManager.play_sfx("coin", 0.08)
	collected.emit()
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(sprite, "position:y", -14.0, 0.18).set_trans(Tween.TRANS_QUAD)
	tw.tween_property(sprite, "modulate:a", 0.0, 0.18)
	await tw.finished
	queue_free()
