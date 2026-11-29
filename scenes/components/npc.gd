extends Hotspot

var dialogues: Dictionary = { "title": 'gogi_title', "secret": 'secret' }


func _ready() -> void:
	super()


func _on_mouse_entered() -> void:
	CursorManager.set_cursor("person_select")


func _on_mouse_exited() -> void:
	CursorManager.reset()


func _use():
	super()
	if Dialogic.current_timeline != null:
		return
	Dialogic.start(dialogues[SceneManager.curr_scene])
