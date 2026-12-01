@abstract class_name Puzzle
extends CanvasLayer


func _conclude(puzzle_id: String, result: bool):
	GameState.puzzle_results[puzzle_id].result = result
	GameState.puzzle_results[puzzle_id].complete = true
