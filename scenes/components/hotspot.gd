class_name Hotspot
extends Area2D

signal clicked

@export var id: String = "gogi"
var time_cost: int = 0
var stat_changes: Dictionary = { }
var type: String = "hotspot"
var single: bool = true

@onready var sprite: CanvasItem = get_node_or_null("Sprite2D")


func _ready() -> void:
	if not HotspotData.has_hotspot(id):
		push_warning(
			"No config entry for hotspot '%s' in %s"
			% [id, owner.name if owner else name]
		)
	_load_data()


func _load_data() -> void:
	time_cost = HotspotData.get_value(id, "time_cost", 0)
	stat_changes = HotspotData.get_value(id, "stat_changes", { })
	type = HotspotData.get_value(id, "type", "hotspot")
	single = HotspotData.get_value(id, "single", true)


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
	if time_cost != 0:
		GameState.tick_time(time_cost)
	if single:
		hide()
	clicked.emit()


func _disable():
	input_pickable = false
	CursorManager.reset()
	if sprite:
		sprite.hide()
