extends CanvasLayer

signal sent


func _on_dimming_gui_input(event: InputEvent) -> void:
	if (
		event is InputEventMouseButton and event.pressed
		and event.button_index == MOUSE_BUTTON_LEFT
	):
		queue_free()


func _on_submit_pressed() -> void:
	sent.emit()
	queue_free()
