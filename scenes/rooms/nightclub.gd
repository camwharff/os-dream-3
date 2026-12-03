extends RoomBase

var started = false


func _ready() -> void:
	PuzzleManager.matching_complete.connect(_conclude_matching)
	PuzzleManager.matching_started.connect(_advance_dialogue)


func _advance_dialogue():
	if not started:
		$Hotspots/Bartender.dialogue_index = 1


func _conclude_matching():
	$Hotspots/Bartender.dialogue_index = 2
	Dialogic.start("matching_finished")
