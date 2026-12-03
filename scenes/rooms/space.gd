extends RoomBase

var started = false


func _ready() -> void:
	PuzzleManager.ordering_complete.connect(_conclude_ordering)
	PuzzleManager.ordering_started.connect(_advance_dialogue)


func _advance_dialogue():
	if not started:
		$Hotspots/Cat.dialogue_index = 1


func _conclude_ordering():
	$Hotspots/Cat.dialogue_index = 2
	Dialogic.start("ordering_finished")
