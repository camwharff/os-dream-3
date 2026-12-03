extends RoomBase

const PHONE_POPUP := preload("res://scenes/ui/phone_screen.tscn")

@onready var courtyard_door = %Courtyard
@onready var office_door = %Office
@onready var meadow_door = %Meadow
@onready var door = %Door

var active


func _ready() -> void:
	if GameState.phase == 0:
		active = courtyard_door
	elif GameState.phase == 1:
		remove_child($OrderingClue)
		active = office_door
	else:
		active = meadow_door

	if GameState.elevator_open[GameState.phase]:
		active.show()
		door.frame = 6


func _open_door():
	active.show()
	GameState.elevator_open[GameState.phase] = true
	door.play("open")


func _on_phone_clicked() -> void:
	var popup := PHONE_POPUP.instantiate()
	add_child(popup)
	popup.sent.connect(_open_door)
