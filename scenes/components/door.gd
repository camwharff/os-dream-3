extends Hotspot

@onready var target: String = name.to_lower()


func _ready() -> void:
	super()
	single = false


func _load_data() -> void:
	target = HotspotData.get_value(id, "target", "secret")


func _on_mouse_entered() -> void:
	CursorManager.set_cursor("location_select")


func _on_mouse_exited() -> void:
	CursorManager.reset()


func _use():
	super()
	print(target)
	SceneManager.go_to(target)
