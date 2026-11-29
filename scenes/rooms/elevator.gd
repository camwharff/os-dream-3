extends RoomBase


func _ready() -> void:
	if GameState.phase == 0:
		%Courtyard.show()
		%Office.hide()
		%Meadow.hide()
	elif GameState.phase == 1:
		%Courtyard.hide()
		%Office.show()
		%Meadow.hide()
	else:
		%Courtyard.hide()
		%Office.hide()
		%Meadow.show()
