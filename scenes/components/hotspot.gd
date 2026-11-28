class_name Hotspot
extends Node2D

signal clicked

var id: String = "none"
var time_cost: int = 0
var stat_changes: Dictionary[String, int] = {
	"energy": 0,
	"happiness": 0,
	"sanity": 0,
	"stress": 0,
}
var type: String = "task"


func _on_area_2d_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


func _on_area_2d_mouse_exited() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _on_area_2d_input_event(
	_viewport: Node,
	event: InputEvent,
	_shape_idx: int,
) -> void:
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	):
		for stat in stat_changes:
			GameState.change_stat(stat, stat_changes[stat])
		GameState.tick_time(time_cost)
		clicked.emit()
