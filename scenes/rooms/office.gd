extends RoomBase

const MINESWEEPER := preload("res://scenes/puzzles/minesweeper.tscn")


func _ready() -> void:
	PuzzleManager.minesweeper_started.connect(_advance_dialogue)


func _advance_dialogue():
	$Hotspots/Boss.dialogue_index += 1
