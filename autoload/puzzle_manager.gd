extends Node

signal matching_started
signal minesweeper_started
signal ordering_started

const MATCHING := preload("res://scenes/puzzles/matching.tscn")
const MINESWEEPER := preload("res://scenes/puzzles/minesweeper.tscn")
const ORDERING := preload("res://scenes/puzzles/ordering.tscn")


func _ready() -> void:
	Dialogic.signal_event.connect(_start_puzzle)


func _start_puzzle(puzzle_id: String):
	var puzzle
	match puzzle_id:
		"matching":
			puzzle = MATCHING.instantiate()
			matching_started.emit()
		"minesweeper":
			puzzle = MINESWEEPER.instantiate()
			minesweeper_started.emit()
		"ordering":
			puzzle = ORDERING.instantiate()
			ordering_started.emit()
		_:
			return
	get_tree().current_scene.add_child(puzzle)
