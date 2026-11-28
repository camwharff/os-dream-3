extends Control


func _ready() -> void:
	$Music/MusicVol.value = GameSettings.music_vol
	$SFX/SFXVol.value = GameSettings.sfx_vol
	$Fullscreen.button_pressed = GameSettings.fullscreen


func _on_fullscreen_toggled(toggled_on: bool) -> void:
	GameSettings.set_fullscreen(toggled_on)


func _on_music_vol_value_changed(value: float) -> void:
	GameSettings.set_music_volume(value)


func _on_sfx_vol_value_changed(value: float) -> void:
	GameSettings.set_sfx_volume(value)
