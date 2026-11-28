extends Hotspot

var target: String = ""


func _ready() -> void:
	super()


func _on_area_2d_mouse_entered() -> void:
	CursorManager.set_cursor("location_select")


func _on_area_2d_mouse_exited() -> void:
	CursorManager.reset()


func _use():
	super()
	SceneManager.go_to(target)
