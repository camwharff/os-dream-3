@abstract class_name BaseClock
extends Node


func _ready() -> void:
	GameState.time_changed.connect(_update_time)
	GameState.phase_end.connect(_time_out)


@abstract func _time_out(phase: int)


@abstract func _update_time()
