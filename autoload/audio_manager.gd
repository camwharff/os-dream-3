extends Node


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func play_music(path: String):
	$Music.stream = load(path)
	$Music.play()


func stop_music():
	$Music.stop()


func play_sfx(path: String):
	$SFX.stream = load(path)
	$SFX.play()


func stop_sfx():
	$SFX.stop()
