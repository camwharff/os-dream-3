extends Node

const CONFIG_PATH: String = "res://data/configs/cursors.cfg"

var _cursors: Dictionary = { }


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
