extends Hotspot

@export var dialogue_index: int = 0
var dialogues: Array


func _ready() -> void:
	super()
	single = false


func _load_data() -> void:
	super()
	dialogues = HotspotData.get_value(id, "dialogues", [])


func _on_mouse_entered() -> void:
	CursorManager.set_cursor("person_select")


func _on_mouse_exited() -> void:
	CursorManager.reset()


func _use():
	super()
	if Dialogic.current_timeline != null:
		return
	Dialogic.start(dialogues[dialogue_index])
