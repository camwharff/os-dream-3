extends Puzzle

const PUZZLE_ID := "minesweeper"

@export var cols := 12
@export var rows := 10
@export var mine_count := 24
@export var max_strikes := 3
@export var time_limit := 120.0
@export var cell_size := Vector2(120, 40)
@export var row_header_width := 100.0
@export var font_size := 24
@export var result_delay := 1.5

var COLOR_GRID := Color("d4d4d4")
var COLOR_HIDDEN := Color("ffffff")
var COLOR_HOVER := Color("e8f2ec")
var COLOR_REVEALED := Color("f2f2f2")
var COLOR_HEADER := Color("e6e6e6")
var COLOR_HEADER_TEXT := Color("444444")
var COLOR_FLAG := Color("f4cccc")
var COLOR_MINE := Color("f8d7da")
var COLOR_ERROR_TEXT := Color("c00000")
var COLOR_UNHIT_MINE_TEXT := Color("9e9e9e")
var NUMBER_COLORS: Array[Color] = [
	Color("1f4e9c"),
	Color("2e7d32"),
	Color("c62828"),
	Color("283593"),
	Color("6d1b1b"),
	Color("00838f"),
	Color("212121"),
	Color("757575"),
]

@onready var sheet: GridContainer = $VBox/Sheet
@onready var cell_name_label: Label = $VBox/FormulaBar/CellName
@onready var formula_label: Label = $VBox/FormulaBar/Formula
@onready var strikes_label: Label = $VBox/StatusBar/StrikesLabel
@onready var timer_label: Label = $VBox/StatusBar/TimerLabel
@onready var puzzle_timer: Timer = $PuzzleTimer

var cells: Array = []
var mines := { }
var revealed_mines := { }
var flagged_cells := { }
var safe_revealed: int = 0
var strikes: int = 0
var mines_placed: bool = false
var finished: bool = false
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	# seeded from run - same run always gives same board
	rng.seed = hash(str(GameState.game_seed) + PUZZLE_ID)
	mine_count = mini(mine_count, (rows * cols) - mine_count + 1)

	_build_sheet()
	_update_status()
	formula_label.text = ""
	cell_name_label.text = "A1"

	puzzle_timer.wait_time = time_limit
	puzzle_timer.start()


func _process(_delta: float) -> void:
	if finished:
		return
	var time_left: int = int(ceil(puzzle_timer.time_left))
	timer_label.text = "Time: %d:%02d" % [
		floori(time_left / 60.0),
		time_left % 60,
	]


#region Build functions

func _build_sheet() -> void:
	sheet.columns = cols + 1

	# header row
	sheet.add_child(_make_header("", row_header_width))
	for x in cols:
		sheet.add_child(_make_header(_col_letter(x), cell_size.x))

	# content rows - row number cell, then clickable cells
	for y in rows:
		sheet.add_child(_make_header(str(y + 1), row_header_width))
		var row: Array = []
		for x in cols:
			var new_button: Button = _make_cell(Vector2i(x, y))
			sheet.add_child(new_button)
			row.append(new_button)
		cells.append(row)


func _make_header(text: String, width: float) -> Label:
	var header_label := Label.new()
	header_label.text = text
	header_label.custom_minimum_size = Vector2(width, cell_size.y)
	header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header_label.add_theme_stylebox_override("normal", _box(COLOR_HEADER))
	header_label.add_theme_color_override("font_color", COLOR_HEADER_TEXT)
	header_label.add_theme_font_size_override("font_size", font_size)
	return header_label


func _make_cell(cell_pos: Vector2i) -> Button:
	var cell_button := Button.new()
	cell_button.custom_minimum_size = cell_size
	cell_button.focus_mode = Control.FOCUS_NONE
	cell_button.clip_text = true
	cell_button.mouse_default_cursor_shape = Control.CURSOR_CROSS
	cell_button.add_theme_font_size_override("font_size", font_size)
	_style_cell(cell_button, COLOR_HIDDEN, COLOR_HOVER, Color.BLACK)
	cell_button.gui_input.connect(_on_cell_input.bind(cell_pos))
	cell_button.mouse_entered.connect(_on_cell_hovered.bind(cell_pos))
	return cell_button


func _box(bg: Color) -> StyleBoxFlat:
	var new_style := StyleBoxFlat.new()
	new_style.bg_color = bg
	new_style.border_color = COLOR_GRID
	new_style.border_width_right = 1
	new_style.border_width_bottom = 1
	return new_style


func _style_cell(
	button: Button,
	bg: Color,
	hover_bg: Color,
	text_color: Color,
) -> void:
	var normal := _box(bg)
	var hover := _box(hover_bg)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", hover)
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	for key in [
		"font_color",
		"font_hover_color",
		"font_pressed_color",
		"font_focus_color",
	]:
		button.add_theme_color_override(key, text_color)

#endregion


#region Input functions

# processes sheet on cell click
func _on_cell_input(event: InputEvent, cell: Vector2i) -> void:
	if finished:
		return
	if not (event is InputEventMouseButton and event.pressed):
		return

	if event.button_index == MOUSE_BUTTON_LEFT:
		_reveal_clicked(cell)
	elif event.button_index == MOUSE_BUTTON_RIGHT:
		_toggle_flag(cell)
	get_viewport().set_input_as_handled()
	_on_cell_hovered(cell)


# shows which cell is hovered in top left corner
func _on_cell_hovered(cell: Vector2i) -> void:
	cell_name_label.text = _cell_name(cell)
	formula_label.text = _formula_for(cell)

#endregion


#region Game logic

func _reveal_clicked(cell: Vector2i) -> void:
	if revealed_mines.has(cell) or flagged_cells.has(cell):
		return
	if not mines_placed:
		_place_mines(cell)
	if mines.has(cell):
		_hit_mine(cell)
	else:
		_flood_reveal(cell)
		_check_win()


func _place_mines(first: Vector2i) -> void:
	# so the first click opens an area
	var candidates: Array[Vector2i] = []
	for y in rows:
		for x in cols:
			var cell := Vector2i(x, y)
			# exclude cells adjacent to first click
			if absi(cell.x - first.x) <= 1 and absi(cell.y - first.y) <= 1:
				continue
			candidates.append(cell)

	# shuffle with seeded rng
	for i in range(candidates.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var temp := candidates[i]
		candidates[i] = candidates[j]
		candidates[j] = temp

	for i in mini(mine_count, candidates.size()):
		mines[candidates[i]] = true
	mines_placed = true


func _flood_reveal(start_cell: Vector2i) -> void:
	var stack: Array[Vector2i] = [start_cell]
	while not stack.is_empty():
		var cell: Vector2i = stack.pop_back()
		if (
			revealed_mines.has(cell)
			or flagged_cells.has(cell) or mines.has(cell)
		):
			continue
		revealed_mines[cell] = true
		safe_revealed += 1
		var num_adj := _count_adjacent_mines(cell)
		_show_revealed(cell, num_adj)
		if num_adj == 0:
			for neighbor in _neighbors(cell):
				if not revealed_mines.has(neighbor):
					stack.append(neighbor)


func _hit_mine(cell: Vector2i) -> void:
	revealed_mines[cell] = true
	strikes += 1
	var cell_button: Button = cells[cell.y][cell.x]
	cell_button.text = "#REF!"
	_style_cell(cell_button, COLOR_MINE, COLOR_MINE, COLOR_ERROR_TEXT)
	_update_status()
	if strikes >= max_strikes:
		_finish(false)


# toggles mine flag for cell
func _toggle_flag(cell: Vector2i) -> void:
	if revealed_mines.has(cell):
		return
	var cell_button: Button = cells[cell.y][cell.x]
	if flagged_cells.has(cell):
		flagged_cells.erase(cell)
		_style_cell(cell_button, COLOR_HIDDEN, COLOR_HOVER, Color.BLACK)
	else:
		flagged_cells[cell] = true
		_style_cell(cell_button, COLOR_FLAG, COLOR_FLAG, Color.BLACK)
	_update_status()


# checks win condition
func _check_win() -> void:
	if safe_revealed >= rows * cols - mines.size():
		_finish(true)


func _on_time_up() -> void:
	if not finished:
		_finish(false)


func _finish(passed: bool) -> void:
	finished = true
	puzzle_timer.stop()
	_reveal_all_mines()
	_update_status()
	var verdict := "\"Approved\"" if passed else "\"See me in my office\""
	cell_name_label.text = "Z99"
	formula_label.text = "=BOSS_REVIEW()   →   " + verdict
	await get_tree().create_timer(result_delay).timeout
	_conclude(PUZZLE_ID, passed)
	queue_free()
	Dialogic.start("boss_finished")

#endregion


#region Display helper functions

func _show_revealed(cell: Vector2i, num_adj: int) -> void:
	var cell_button: Button = cells[cell.y][cell.x]
	cell_button.text = str(num_adj) if num_adj > 0 else ""
	var text_color: Color = NUMBER_COLORS[num_adj - 1] if num_adj > 0 else Color.BLACK
	_style_cell(cell_button, COLOR_REVEALED, COLOR_REVEALED, text_color)


func _reveal_all_mines() -> void:
	for mine_cell in mines:
		if revealed_mines.has(mine_cell):
			continue
		var cell: Button = cells[mine_cell.y][mine_cell.x]
		cell.text = "#REF!"
		_style_cell(cell, COLOR_REVEALED, COLOR_REVEALED, COLOR_UNHIT_MINE_TEXT)


func _update_status() -> void:
	var flags_left: int = mine_count - flagged_cells.size()
	strikes_label.text = "Errors: %d/%d     Flags left: %d" % [
		strikes,
		max_strikes,
		flags_left,
	]


func _formula_for(cell: Vector2i) -> String:
	if flagged_cells.has(cell):
		return "=FLAG()"
	if not revealed_mines.has(cell):
		return ""
	if mines.has(cell):
		return "#REF!"
	var top_left := Vector2i(maxi(cell.x - 1, 0), maxi(cell.y - 1, 0))
	var bottom_right := Vector2i(
		mini(cell.x + 1, cols - 1),
		mini(cell.y + 1, rows - 1),
	)
	return "=ADJACENT(%s:%s)" % [_cell_name(top_left), _cell_name(bottom_right)]


func _neighbors(cell: Vector2i) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			if dx == 0 and dy == 0:
				continue
			var neighbor := Vector2i(cell.x + dx, cell.y + dy)
			if (
				neighbor.x >= 0 and neighbor.x < cols
				and neighbor.y >= 0 and neighbor.y < rows
			):
				result.append(neighbor)
	return result


func _count_adjacent_mines(cell: Vector2i) -> int:
	var adjacent_count := 0
	for neighbor in _neighbors(cell):
		if mines.has(neighbor):
			adjacent_count += 1
	return adjacent_count


# only works up to 26 cols
func _col_letter(col: int) -> String:
	return String.chr(65 + col)


func _cell_name(cell: Vector2i) -> String:
	return _col_letter(cell.x) + str(cell.y + 1)
