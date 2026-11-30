extends Hotspot

var dialogues: Dictionary = { }


func _ready() -> void:
	super()
	single = false


func _load_data() -> void:
	dialogues = HotspotData.get_value(id, "dialogues", { })


func _on_mouse_entered() -> void:
	CursorManager.set_cursor("person_select")


func _on_mouse_exited() -> void:
	CursorManager.reset()


func _use():
	super()
	if Dialogic.current_timeline != null:
		return
	Dialogic.start(dialogues[SceneManager.curr_scene])
