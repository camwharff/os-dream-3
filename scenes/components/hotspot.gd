class_name Hotspot
extends Area2D

signal clicked

var id: String = "gogi"
var time_cost: int = 1
var stat_changes: Dictionary[String, int] = {
	"energy": 1,
	"happiness": 1,
	"sanity": 1,
	"stress": 1,
}
var type: String = "npc"

@onready var sprite: CanvasItem = get_node_or_null("Sprite2D")


func _ready() -> void:
	pass


func _on_mouse_entered() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND)


func _on_mouse_exited() -> void:
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)


func _on_input_event(
	_viewport: Node,
	event: InputEvent,
	_shape_idx: int,
) -> void:
	if (
		event is InputEventMouseButton
		and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	):
		_use()


func _use():
	for stat in stat_changes:
		GameState.change_stat(stat, stat_changes[stat])
	GameState.tick_time(time_cost)
	clicked.emit()


func _disable():
	input_pickable = false
	CursorManager.reset()
	if sprite:
		sprite.hide()
