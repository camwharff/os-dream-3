extends Puzzle

const PUZZLE_ID := "ordering"

var num_wires: int = 8
var chosen: int = 6
var ordered: int = 4
var strikes: int = 1

var NUMBER_COLORS: Array[Color] = [
	Color("1f4e9c"),
	Color("2e7d32"),
	Color("c62828"),
	Color("58227b"),
	Color("cccc1f"),
	Color("cf631b"),
	Color("c25784"),
	Color("ffffff"),
]

@onready var wire_box: HBoxContainer = $HBox

var rng := RandomNumberGenerator.new()
var wires: Array[int] = []
var order: Array[int] = []
var finished: bool = false
var hovered: bool = false


func _ready() -> void:
	# seeded from run - same run always gives same wire configuration
	rng.seed = hash(str(GameState.game_seed) + PUZZLE_ID)

	_build_wirebox()


#region Build functions

func _build_wirebox():
	_set_wire_list()
	_set_cut_order()

	for wire in wires:
		var new_wire := ColorRect.new()
		new_wire.custom_minimum_size = Vector2(20, 300)
		new_wire.color = NUMBER_COLORS[wire]
		new_wire.gui_input.connect(_on_cut.bind(wire))
		new_wire.mouse_entered.connect(_on_wire_hover)
		new_wire.mouse_exited.connect(_on_wire_hover)
		wire_box.add_child(new_wire)


func _set_wire_list():
	var wire_set := range(num_wires)
	for i in range(num_wires, num_wires - chosen, -1):
		wires.append(wire_set[rng.seed % i])
		wire_set.remove_at(rng.seed % i)


func _set_cut_order():
	var order_set := range(chosen)
	for i in range(chosen, chosen - ordered, -1):
		order.append(wires[order_set[rng.seed % i]])
		order_set.remove_at(rng.seed % i)
	if order[0] == wires[0]:
		order.push_front(order.pop_back())

#endregion


#region Logic functions

func _on_cut(event: InputEvent, wire: int):
	if finished:
		return
	if not (event is InputEventMouseButton and event.pressed):
		return

	if event.button_index == MOUSE_BUTTON_LEFT:
		print("cut")


func _on_wire_hover():
	if hovered:
		hovered = false
	else:
		hovered = true

#endregion
