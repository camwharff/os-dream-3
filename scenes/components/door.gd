extends Hotspot

var target: String = ""


func _on_area_2d_input_event(
	viewport: Node,
	event: InputEvent,
	shape_idx: int,
) -> void:
	super(viewport, event, shape_idx)
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	):
		SceneManager.go_to(target)
