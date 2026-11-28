extends CanvasLayer

const SETTINGS_MENU: PackedScene = preload("res://scenes/ui/settings_menu.tscn")
const TITLE: String = "res://scenes/ui/title.tscn"

@onready var panel: Panel = $Panel
var settings_menu: Control = null


func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	panel.hide()


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if get_tree().current_scene.scene_file_path == TITLE:
		return

	if settings_menu:
		settings_menu.queue_free()
	elif panel.visible:
		_close()
	else:
		_open()
	get_viewport().set_input_as_handled()


func _open():
	panel.show()
	get_tree().paused = true


func _close():
	panel.hide()
	get_tree().paused = false


func _on_settings_pressed() -> void:
	settings_menu = SETTINGS_MENU.instantiate()
	add_child(settings_menu)
	settings_menu.tree_exited.connect(
		func():
			settings_menu = null,
	)


func _on_quit_title_pressed() -> void:
	_close()
	SceneManager.go_to(TITLE)


func _on_exit_pressed() -> void:
	get_tree().quit()
