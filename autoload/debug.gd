extends PanelContainer


func _ready():
	if not OS.is_debug_build():
		queue_free()

	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()


func _process(_float):
	if visible:
		_update_data()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_debug"):
		if visible:
			hide()
		else:
			_update_data()
			show()
		get_viewport().set_input_as_handled()


func _update_data():
	%Time/Metric.text = str(GameState.time_left)

	%Energy/Metric.text = str(GameState.stats["energy"])
	%Happiness/Metric.text = str(GameState.stats["happiness"])
	%Sanity/Metric.text = str(GameState.stats["sanity"])
	%Stress/Metric.text = str(GameState.stats["stress"])

	%Matching/Metric.button_pressed = GameState \
			.puzzle_results["matching"] \
			.result
	%Minesweeper/Metric.button_pressed = GameState \
			.puzzle_results["minesweeper"] \
			.result
	%Ordering/Metric.button_pressed = GameState \
			.puzzle_results["ordering"] \
			.result

	%Jump/OptionButton.selected = _get_option_ind(SceneManager.curr_scene)


func _get_option_ind(scene_name: String) -> int:
	var opt = %Jump/OptionButton
	for i in range(opt.item_count):
		if opt.get_item_text(i) == scene_name:
			return i
	return -1


func printy(text: String):
	print(text)


func _on_submit_time() -> void:
	GameState.time_left = int(%Time/Metric.text)
	print("time changed to %s" % %Time/Metric.text)


func _on_submit_energy() -> void:
	GameState.stats["energy"] = int(%Energy/Metric.text)
	print("energy changed to %s" % %Energy/Metric.text)


func _on_submit_happiness() -> void:
	GameState.stats["happiness"] = int(%Happiness/Metric.text)
	print("happiness changed to %s" % %Happiness/Metric.text)


func _on_submit_sanity() -> void:
	GameState.stats["sanity"] = int(%Sanity/Metric.text)
	print("sanity changed to %s" % %Sanity/Metric.text)


func _on_submit_stress() -> void:
	GameState.stats["stress"] = int(%Stress/Metric.text)
	print("stress changed to %s" % %Stress/Metric.text)


func _on_submit_matching() -> void:
	GameState.puzzle_results["matching"] = %Matching/Metric.button_pressed
	print("matching changed to %s" % %Matching/Metric.button_pressed)


func _on_submit_minesweeper() -> void:
	GameState.puzzle_results["minesweeper"] = %Minesweeper/Metric.button_pressed
	print("minesweeper changed to %s" % %Minesweeper/Metric.button_pressed)


func _on_submit_ordering() -> void:
	GameState.puzzle_results["ordering"] = %Ordering/Metric.button_pressed
	print("ordering changed to %s" % %Ordering/Metric.button_pressed)


func _on_jump_pressed() -> void:
	var room: String = %Jump/OptionButton.get_item_text(
		%Jump/OptionButton.selected
	)
	SceneManager.go_to(room)
