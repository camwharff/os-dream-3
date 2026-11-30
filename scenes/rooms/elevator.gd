extends RoomBase

@onready var courtyard_door = %Courtyard
@onready var office_door = %Office
@onready var meadow_door = %Meadow
@onready var door = %Door
@onready var phone_screen = %PhoneScreen

var active


func _ready() -> void:
	if GameState.phase == 0:
		active = courtyard_door
	elif GameState.phase == 1:
		active = office_door
	else:
		active = meadow_door


func _open_door():
	active.show()
	door.play("open")


func _on_message_clicked() -> void:
	phone_screen.hide()
	_open_door()


func _on_phone_clicked() -> void:
	phone_screen.show()
