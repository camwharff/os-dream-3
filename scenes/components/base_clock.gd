@abstract class_name BaseClock
extends Node


func _ready() -> void:
	GameState.time_changed.connect(_update_time)


@abstract func _update_time()
