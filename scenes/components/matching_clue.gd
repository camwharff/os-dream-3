extends Node2D

@export var clue_name: String = ""
@onready var sprite = $Sprite2D

var clicked: bool = false


func _ready() -> void:
	sprite.modulate = PuzzleManager.COLORS[
		PuzzleManager.traits[clue_name].color
	]
	sprite.scale = sprite.scale * PuzzleManager.SIZES[
		PuzzleManager.traits[clue_name].size
	]


func _on_input_event(
	_viewport: Node,
	event: InputEvent,
	_shape_idx: int,
) -> void:
	if not (event is InputEventMouseButton and event.pressed):
		return
	if event.button_index == MOUSE_BUTTON_LEFT:
		_start_dialogue(
			str(PuzzleManager.asks[clue_name].color)
			+ str(PuzzleManager.asks[clue_name].size)
			+ str(PuzzleManager.asks[clue_name].social)
		)


func _start_dialogue(id: String):
	var clue = PuzzleManager.get_match_clue(id)
	var personality = "introverted" if PuzzleManager.traits[clue_name].social == 0 else "extroverted"
	var lines: Array[String] = []
	lines.append(personality.replace("Bach", clue_name))
	lines.append(clue.replace("Bach", clue_name))

	var timeline := DialogicTimeline.new()
	timeline.events = lines
	timeline.events_processed = false
	Dialogic.start(timeline)
	await Dialogic.timeline_ended
