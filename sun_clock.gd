extends BaseClock


func _ready() -> void:
	super()
	$Clock.frame = 12 - GameState.time_left


func _update_time():
	$Clock.frame = 12 - GameState.time_left
