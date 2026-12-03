extends Puzzle

const PUZZLE_ID := "matching"

@onready var s1x1 = $PanelContainer/VBox/P1/S1x1
@onready var s1x2 = $PanelContainer/VBox/P1/S1x2
@onready var s2x1 = $PanelContainer/VBox/P2/S2x1
@onready var s2x2 = $PanelContainer/VBox/P2/S2x2
@onready var s3x1 = $PanelContainer/VBox/P3/S3x1
@onready var s3x2 = $PanelContainer/VBox/P3/S3x2
@onready var option_buttons := [s1x1, s1x2, s2x1, s2x2, s3x1, s3x2]

@onready var result_delay: float = PuzzleManager.result_delay
@onready var compatability: Dictionary = PuzzleManager.compatability
@onready var cyborg_list: Array[String] = PuzzleManager.CYBORGS
@onready var match_selections: Dictionary = PuzzleManager.match_selections

var finished: bool = false


func _ready() -> void:
	_setup_options()


#region Build functions

func _setup_options():
	for i in range(len(option_buttons)):
		var button = option_buttons[i]
		button.get_popup().add_theme_constant_override("icon_max_width", 128)
		button.add_theme_constant_override("icon_max_width", 128)
		for j in range(len(cyborg_list)):
			var portrait := load(
				"res://assets/art/portraits/bachelors/%s.png" % cyborg_list[j]
			)
			button.add_icon_item(portrait, cyborg_list[j], j)
		button.select(cyborg_list.find(match_selections[i]))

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
	PuzzleManager.matching_complete.emit()
	Dialogic.start("matching_finished")
	Dimmer.dim_screen(false)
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


#region Signal functions

func _on_exit_pressed() -> void:
	Dimmer.dim_screen(false)
	queue_free()


func _on_s_1x_1_item_selected(index: int) -> void:
	PuzzleManager.match_selections[0] = s1x1.get_item_text(index)


func _on_s_1x_2_item_selected(index: int) -> void:
	PuzzleManager.match_selections[1] = s1x2.get_item_text(index)


func _on_s_2x_1_item_selected(index: int) -> void:
	PuzzleManager.match_selections[2] = s2x1.get_item_text(index)


func _on_s_2x_2_item_selected(index: int) -> void:
	PuzzleManager.match_selections[3] = s2x2.get_item_text(index)


func _on_s_3x_1_item_selected(index: int) -> void:
	PuzzleManager.match_selections[4] = s3x1.get_item_text(index)


func _on_s_3x_2_item_selected(index: int) -> void:
	PuzzleManager.match_selections[5] = s3x2.get_item_text(index)

#endregion
