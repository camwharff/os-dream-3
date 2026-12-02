extends Puzzle

const PUZZLE_ID := "ordering"

var num_wires: int = 8
var chosen: int = 6
var ordered: int = 4
var strikes: int = 1
var result_delay: float = 1.5

var WIRE_COLORS: Array[Color] = [
	Color("1f4e9c"),
	Color("2e7d32"),
	Color("c62828"),
	Color("58227b"),
	Color("efe31fff"),
	Color("cf631b"),
	Color("c25784"),
	Color("999999ff"),
]

@onready var wire_box: HBoxContainer = $Panel/HBox

var rng := RandomNumberGenerator.new()
var wires: Array[int] = []
var order: Array[int] = []
var finished: bool = false
var hovered: bool = false


func _ready() -> void:
	# seeded from run - same run always gives same wire configuration
	rng.seed = hash(str(GameState.game_seed) + PUZZLE_ID)

	_build_wirebox()
	print(order)
	PuzzleManager.wire_order = order


#region Build functions

func _build_wirebox():
	#_set_wire_list()
	#_set_cut_order()
	for wire in PuzzleManager.wires:
		var new_wire := ColorRect.new()
		new_wire.custom_minimum_size = Vector2(20, 300)
		new_wire.color = WIRE_COLORS[wire]
		new_wire.gui_input.connect(_on_cut.bind(wire))
		new_wire.mouse_entered.connect(_on_wire_hover.bind(wire))
		new_wire.mouse_exited.connect(_on_wire_hover.bind(wire))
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
	print(order)

#endregion


#region Logic functions

func _finish(passed: bool):
	finished = true
	wire_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for wire in wire_box.get_children():
		wire.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if passed:
		print("you passed")
	else:
		print("you failed")
	await get_tree().create_timer(result_delay).timeout
	_conclude(PUZZLE_ID, passed)
	Dialogic.start("ordering_finished")
	queue_free()


func _on_cut(event: InputEvent, wire_id: int):
	if finished:
		return
	if not (event is InputEventMouseButton and event.pressed):
		return

	if event.button_index == MOUSE_BUTTON_LEFT:
		var wire: ColorRect = wire_box.get_child(wires.find(wire_id))
		wire.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hovered = false
		wire.self_modulate = Color(0.3, 0.3, 0.3, 1)

		if order[0] == wire_id:
			AudioManager.play_sfx("res://assets/audio/success.mp3")
			order.pop_front()
			if not order:
				_finish(true)
		elif order.has(wire_id):
			AudioManager.play_sfx("res://assets/audio/error.mp3")
			if strikes == 1:
				order.pop_at(order.find(wire_id))
				if not order:
					_finish(true)
				else:
					strikes -= 1
			else:
				_finish(false)


func _on_wire_hover(wire_id: int):
	var wire: ColorRect = wire_box.get_child(wires.find(wire_id))
	if hovered:
		wire.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
		hovered = false
	else:
		wire.self_modulate = Color(2.0, 2.0, 2.0, 1.0)
		hovered = true

#endregion
