extends Control

const SETTINGS_MENU: PackedScene = preload("res://scenes/ui/settings_menu.tscn")
var settings_menu: Control = null

@onready var music_player: AudioStreamPlayer = $BGMusic


func _ready() -> void:
	GameSettings.apply_settings()
	SceneManager.curr_scene = "title"


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):
		return
	if settings_menu:
		settings_menu.queue_free()
		get_viewport().set_input_as_handled()


func _on_new_game_pressed() -> void:
	GameState.new_run()
	# replace string with courtyard location (res://scenes/rooms/courtyard.tscn) when implemented
	SceneManager.go_to("")


func _on_settings_pressed() -> void:
	settings_menu = SETTINGS_MENU.instantiate()
	add_child(settings_menu)
	settings_menu.tree_exited.connect(
		func():
			settings_menu = null,
	)


func _on_quit_pressed() -> void:
	get_tree().quit()
