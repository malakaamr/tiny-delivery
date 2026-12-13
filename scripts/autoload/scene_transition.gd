extends CanvasLayer
## Smooth fade transition overlay between scenes.

var _rect: ColorRect
var _is_transitioning: bool = false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS

	_rect = ColorRect.new()
	_rect.color = Color(0.08, 0.10, 0.16, 0.0)
	_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)


func change_scene(scene_path: String) -> void:
	if _is_transitioning:
		return
	_is_transitioning = true
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP

	var tween_out := create_tween()
	tween_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_out.tween_property(_rect, "color:a", 1.0, 0.22).set_trans(Tween.TRANS_SINE)
	await tween_out.finished

	get_tree().paused = false
	get_tree().change_scene_to_file(scene_path)

	var tween_in := create_tween()
	tween_in.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_in.tween_property(_rect, "color:a", 0.0, 0.24).set_trans(Tween.TRANS_SINE)
	await tween_in.finished

	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_is_transitioning = false
