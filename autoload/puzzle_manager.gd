extends Node

signal matching_started
signal minesweeper_started
signal ordering_started

@warning_ignore("unused_signal")
signal matching_complete
@warning_ignore("unused_signal")
signal minesweeper_complete
@warning_ignore("unused_signal")
signal ordering_complete

var result_delay: float = .5

var num_wires: int = 8
var chosen: int = 6
var ordered: int = 4
var strikes: int = 1

var num_colors: int = 6
var num_size: int = 3
var num_social: int = 2

const MATCHING := preload("res://scenes/puzzles/matching.tscn")
const MINESWEEPER := preload("res://scenes/puzzles/minesweeper.tscn")
const ORDERING := preload("res://scenes/puzzles/ordering.tscn")

const CYBORGS: Array[String] = [
	"first",
	"second",
	"third",
	"fourth",
	"fifth",
	"sixth",
]

var COLORS: Array[Color] = [
	Color("c62828"),
	Color("cf631b"),
	Color("efe31fff"),
	Color("2e7d32"),
	Color("1f4e9c"),
	Color("58227b"),
	Color("c25784"),
	Color("999999ff"),
]

var SIZES: Array[Vector2] = [Vector2(.5, .5), Vector2(.75, .75), Vector2(1, 1)]

var asks: Dictionary = { }
var traits: Dictionary = { }
var compatability: Dictionary = { }
var pairs: Array = []
var match_selections: Dictionary = { }

var rng := RandomNumberGenerator.new()
var wires: Array[int] = []
var cut_wires: Array[int] = []
var wire_order: Array[int] = []
var order: Array[int] = []

const PATH := "res://data/configs/bachelor_dialogue.cfg"
var _config := ConfigFile.new()


func _ready() -> void:
	Dialogic.signal_event.connect(_start_puzzle)
	_ordering_setup()
	_matching_setup()
	var err := _config.load(PATH)
	if err != OK:
		push_error("error loading %s (error %d)" % [PATH, err])


func _start_puzzle(puzzle_id: String):
	var puzzle
	match puzzle_id:
		"matching":
			puzzle = MATCHING.instantiate()
			Dimmer.dim_screen(true)
			matching_started.emit()
		"minesweeper":
			puzzle = MINESWEEPER.instantiate()
			minesweeper_started.emit()
		"ordering":
			ordering_started.emit()
			Dimmer.dim_screen(true)
			puzzle = ORDERING.instantiate()
		_:
			return
	get_tree().current_scene.add_child(puzzle)


func get_match_clue(id: String):
	return _config.get_value(id, "val", "i want plonk")


#region Ordering setup functions

func _ordering_setup():
	rng.seed = hash(str(GameState.game_seed) + "ordering")
	_set_wire_list()
	_set_cut_order()
	order = wire_order.duplicate()


func _set_wire_list():
	var wire_set := range(num_wires)
	for i in range(num_wires, num_wires - chosen, -1):
		wires.append(wire_set[rng.seed % i])
		wire_set.remove_at(rng.seed % i)


func _set_cut_order():
	var order_set := range(chosen)
	for i in range(chosen, chosen - ordered, -1):
		wire_order.append(wires[order_set[rng.seed % i]])
		order_set.remove_at(rng.seed % i)
	if wire_order[0] == wires[0]:
		wire_order.push_front(wire_order.pop_back())

#endregion


#region Matching setup functions

func _matching_setup():
	rng.seed = hash(str(GameState.game_seed) + "matching")
	_make_pairs()
	_assign_traits()
	_assign_compatability()

	match_selections = {
		0: CYBORGS[0],
		1: CYBORGS[1],
		2: CYBORGS[2],
		3: CYBORGS[3],
		4: CYBORGS[4],
		5: CYBORGS[5],
	}


func _make_pairs():
	var cyborgs = CYBORGS.duplicate()
	var temp_order = []
	for i in range(6, 0, -1):
		temp_order.append(cyborgs[rng.seed % i])
		cyborgs.remove_at(rng.seed % i)
	pairs.append([temp_order[0], temp_order[1]])
	pairs.append([temp_order[2], temp_order[3]])
	pairs.append([temp_order[4], temp_order[5]])


func _assign_traits():
	for cyborg in CYBORGS:
		rng.seed = hash(str(GameState.game_seed) + cyborg)
		asks[cyborg] = {
			"color": rng.seed % num_colors,
			"size": rng.seed % num_size,
			"social": rng.seed % num_social,
		}
	for pair in pairs:
		traits[pair[0]] = asks[pair[1]]
		traits[pair[1]] = asks[pair[0]]
	for cyborg in CYBORGS:
		_randomize_trait(cyborg)


func _randomize_trait(cyborg: String):
	rng.seed = hash(str(GameState.game_seed) + cyborg + "matching")
	match rng.seed % 3:
		0:
			rng.seed = hash(
				str(GameState.game_seed) + cyborg + "matching" + "color"
			)
			traits[cyborg].color = rng.seed % num_colors
		1:
			rng.seed = hash(
				str(GameState.game_seed) + cyborg + "matching" + "size"
			)
			traits[cyborg].size = rng.seed % num_size
		2:
			rng.seed = hash(
				str(GameState.game_seed) + cyborg + "matching" + "social"
			)
			traits[cyborg].social = rng.seed % num_social


func _assign_compatability():
	for i in range(6):
		var cyborg: String = CYBORGS[i]
		var compatible: Array = []
		for j in range(6):
			if i == j:
				continue
			var partner: String = CYBORGS[j]
			var matching: int = 0

			if asks[cyborg].color == traits[partner].color:
				matching += 1
			if asks[cyborg].size == traits[partner].size:
				matching += 1
			if asks[cyborg].social == traits[partner].social:
				matching += 1

			if matching >= 2:
				compatible.append(partner)
		compatability[cyborg] = compatible

#endregion
