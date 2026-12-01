extends Node

@onready var dim: ColorRect = $Dim


func _ready() -> void:
	dim.hide()


func dim_screen(on: bool):
	if on:
		dim.show()
	else:
		dim.hide()
