extends Control

var setting_menu_res: PackedScene = null
var settings_menu: Control = null


func _ready() -> void:
	GameSettings.apply_settings()
	SceneManager.curr_scene = "title"
	AudioManager.play_music("res://assets/audio/Vibing Over Venus.mp3")


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if settings_menu:
		settings_menu.queue_free()
		Dimmer.dim_screen(false)
		get_viewport().set_input_as_handled()


func _on_new_game_pressed() -> void:
	GameState.new_run()


func _on_settings_pressed() -> void:
	setting_menu_res = load("res://scenes/ui/settings_menu.tscn")
	settings_menu = setting_menu_res.instantiate()
	Dimmer.dim_screen(true)
	add_child(settings_menu)
	settings_menu.tree_exited.connect(
		func():
			settings_menu = null,
	)


func _on_quit_pressed() -> void:
	get_tree().quit()
