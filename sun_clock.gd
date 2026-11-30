extends BaseClock

@onready var clock_sprite: AnimatedSprite2D = $Clock


func _ready() -> void:
	super()
	clock_sprite.frame = 12 - GameState.time_left


func _time_out(phase: int):
	if phase == 0:
		AudioManager.play_sfx("res://assets/audio/clock_alarm.mp3")
	clock_sprite.play("alarm")


func _update_time():
	clock_sprite.frame = 12 - GameState.time_left
