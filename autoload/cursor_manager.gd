extends Node

const CONFIG_PATH: String = "res://data/configs/cursors.cfg"

var _cursors: Dictionary = { }
var _custom_cursor: bool = false


func _ready() -> void:
	var config = ConfigFile.new()
	var err = config.load(CONFIG_PATH)

	if err != OK:
		push_error("Error loading %s (error %d)" % [CONFIG_PATH, err])

	for cursor_key in config.get_sections():
		var path: String = config.get_value(cursor_key, "file")
		var texture: Texture2D = load(path)

		if texture == null:
			push_error("Missing cursor image for %s" % path)
			continue

		var cursor_data: Dictionary = {
			"texture": texture,
			"hotspot": config.get_value(cursor_key, "hotspot", Vector2.ZERO),
			"shape": config.get_value(cursor_key, "shape", -1),
		}
		_cursors[cursor_key] = cursor_data
		if cursor_data.shape >= 0:
			Input.set_custom_mouse_cursor(
				texture,
				cursor_data.shape,
				cursor_data.hotspot,
			)


func _restore_default():
	if _custom_cursor and _cursors.has("default"):
		var d: Dictionary = _cursors["default"]
		Input.set_custom_mouse_cursor(d.texture, Input.CURSOR_ARROW, d.hotspot)
	_custom_cursor = false


func set_cursor(cursor_name: String):
	if not _cursors.has(cursor_name):
		push_warning("Unknown cursor: %s" % cursor_name)
		return

	var cursor_data: Dictionary = _cursors[cursor_name]
	if cursor_data.shape >= 0:
		_restore_default()
		Input.set_default_cursor_shape(cursor_data.shape)
	else:
		Input.set_custom_mouse_cursor(
			cursor_data.texture,
			Input.CURSOR_ARROW,
			cursor_data.hotspot,
		)
		Input.set_default_cursor_shape(Input.CURSOR_ARROW)
		_custom_cursor = true


func reset() -> void:
	_restore_default()
	Input.set_default_cursor_shape(Input.CURSOR_ARROW)
