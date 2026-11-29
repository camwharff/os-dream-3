extends PanelContainer


func _ready():
	if not OS.is_debug_build():
		queue_free()

	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

	var time_label := Label.new()
	time_label.text = "time left: %d" % GameState.time_left
	%Data.add_child(time_label)
	%Data.move_child(time_label, 0)

	var stat_title := Label.new()
	stat_title.text = "Stats"
	%Data.add_child(stat_title)
	%Data.move_child(stat_title, 1)

	for stat in GameState.stats:
		var new_stat := HBoxContainer.new()
		var stat_label := Label.new()
		var stat_setter := TextEdit.new()

		stat_label.text = "%s: " % stat
		stat_setter.text = str(GameState.stats[stat])
		stat_setter.scroll_fit_content_width = true
		stat_setter.scroll_fit_content_height = true

		new_stat.add_child(stat_label)
		new_stat.add_child(stat_setter)
		%Data/Stats/Items.add_child(new_stat)

	var flags_title := Label.new()
	flags_title.text = "Flags"
	%Data.add_child(flags_title)
	%Data.move_child(flags_title, 3)

	for flag in GameState.puzzle_results:
		var new_flag := HBoxContainer.new()
		var flag_label := Label.new()
		var flag_setter := CheckBox.new()

		flag_label.text = "%s: " % flag
		flag_setter.toggle_mode = GameState.puzzle_results[flag]

		new_flag.add_child(flag_label)
		new_flag.add_child(flag_setter)
		%Data/Flags/Items.add_child(new_flag)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("toggle_debug"):
		if visible:
			hide()
		else:
			show()
		get_viewport().set_input_as_handled()


func printy(text: String):
	print(text)
