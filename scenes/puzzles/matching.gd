extends Puzzle

const PUZZLE_ID := "matching"

var result_delay: float = 1.5
var num_colors: int = 6
var num_size: int = 3
var num_social: int = 2

const CYBORGS: Array[String] = [
	"gogi",
	"pepper",
	"ruki",
	"bruce",
	"waffles",
	"gladys",
]
const COLORS: Array[Color] = [
	Color("1f4e9c"),
	Color("2e7d32"),
	Color("c62828"),
	Color("58227b"),
	Color("efe31fff"),
	Color("cf631b"),
]

@onready var s1x1 = $PanelContainer/VBox/P1/S1x1
@onready var s1x2 = $PanelContainer/VBox/P1/S1x2
@onready var s2x1 = $PanelContainer/VBox/P2/S2x1
@onready var s2x2 = $PanelContainer/VBox/P2/S2x2
@onready var s3x1 = $PanelContainer/VBox/P3/S3x1
@onready var s3x2 = $PanelContainer/VBox/P3/S3x2
@onready var option_buttons := [s1x1, s1x2, s2x1, s2x2, s3x1, s3x2]

var rng := RandomNumberGenerator.new()
var pairs: Array = []
var compatability: Dictionary = { }
var asks: Dictionary = { }
var traits: Dictionary = { }
var finished: bool = false


func _ready() -> void:
	# seeded from run - same run always gives same pairings
	rng.seed = hash(str(GameState.game_seed) + PUZZLE_ID)

	_build_puzzle()
	_setup_options()
	PuzzleManager.asks = asks
	PuzzleManager.traits = traits


#region Build functions

func _build_puzzle():
	_make_pairs()
	_assign_traits()
	_assign_compatability()


func _make_pairs():
	var cyborgs = CYBORGS.duplicate()
	var order = []
	for i in range(6, 0, -1):
		order.append(cyborgs[rng.seed % i])
		cyborgs.remove_at(rng.seed % i)
	pairs.append([order[0], order[1]])
	pairs.append([order[2], order[3]])
	pairs.append([order[4], order[5]])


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
	rng.seed = hash(str(GameState.game_seed) + cyborg + PUZZLE_ID)
	match rng.seed % 3:
		0:
			rng.seed = hash(
				str(GameState.game_seed) + cyborg + PUZZLE_ID + "color"
			)
			traits[cyborg].color = rng.seed % num_colors
		1:
			rng.seed = hash(
				str(GameState.game_seed) + cyborg + PUZZLE_ID + "size"
			)
			traits[cyborg].size = rng.seed % num_size
		2:
			rng.seed = hash(
				str(GameState.game_seed) + cyborg + PUZZLE_ID + "social"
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


func _setup_options():
	for i in range(len(option_buttons)):
		var button = option_buttons[i]
		button.get_popup().add_theme_constant_override("icon_max_width", 128)
		button.add_theme_constant_override("icon_max_width", 128)
		for j in range(len(CYBORGS)):
			var portrait := load(
				"res://assets/art/portraits/%s_square.jpg" % CYBORGS[j]
			)
			button.add_icon_item(portrait, CYBORGS[j], j)
		button.select(i)

#endregion


#region Logic functions

func _finish(passed: bool):
	finished = true
	if passed:
		print("you passed")
	else:
		print("you failed")
	await get_tree().create_timer(result_delay).timeout
	_conclude(PUZZLE_ID, passed)
	Dialogic.start("matching_finished")
	queue_free()


func _submit_matches():
	var matches = [
		[s1x1.get_item_text(s1x1.selected), s1x2.get_item_text(s1x2.selected)],
		[s2x1.get_item_text(s2x1.selected), s2x2.get_item_text(s2x2.selected)],
		[s3x1.get_item_text(s3x1.selected), s3x2.get_item_text(s3x2.selected)],
	]
	for pair in matches:
		if (
			not compatability[pair[0]].has(pair[1])
			or not compatability[pair[1]].has(pair[0])
		):
			_finish(false)
			return
	_finish(true)

#endregion
