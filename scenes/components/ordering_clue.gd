extends Node2D

@export var room_num: int


func _ready() -> void:
	$Star.modulate = PuzzleManager.COLORS[PuzzleManager.order[room_num]]
