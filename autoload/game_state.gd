extends Node

signal phase_end(ph: int)
signal time_changed

const END_PHASE = 2

var phase: int
var game_seed: int
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var stats: Dictionary[String, int] = {
	"energy": 1,
	"happiness": 0,
	"sanity": 0,
	"stress": 0,
}
var time_left: int
var puzzle_results: Dictionary = {
	"matching": { "result": false, "complete": false },
	"minesweeper": { "result": false, "complete": false },
	"ordering": { "result": false, "complete": false },
}
var code_digits: Array[int]
var lock_tries_left: int = 3

var phase_data: Dictionary[int, Dictionary] = {
	0: { "entry": "courtyard", "time": 4 },
	1: { "entry": "bedroom", "time": 4 },
	2: { "entry": "meadow", "time": 4 },
}

var elevator_open: Array[bool] = [false, false, false]


func _ready():
	game_seed = randi()


func new_run(custom_seed: int = 0):
	phase = 0
	if custom_seed == 0:
		game_seed = randi()
	else:
		game_seed = custom_seed
	rng.seed = game_seed
	stats = { "energy": 0, "happiness": 0, "sanity": 0, "stress": 0 }
	time_left = phase_data[phase].time
	puzzle_results = {
		"matching": { "result": false, "complete": false },
		"minesweeper": { "result": false, "complete": false },
		"ordering": { "result": false, "complete": false },
	}
	code_digits = [
		rng.randi_range(1, 9),
		rng.randi_range(1, 9),
		rng.randi_range(1, 9),
	]
	lock_tries_left = 3
	SceneManager.go_to(phase_data[phase].entry)


func change_stat(stat: String, amount: int):
	stats[stat] += amount


func tick_time(amount: int):
	time_left -= amount
	time_changed.emit()
	if time_left <= 0:
		phase_end.emit(phase)
		_advance_phase()


func _advance_phase():
	if phase == END_PHASE:
		SceneManager.go_to("secret")
		return
	phase += 1
	SceneManager.go_to(phase_data[phase].entry, 3)
	time_left = phase_data[phase].time
