extends Node

const PATH := "res://data/configs/hotspots.cfg"
var _config := ConfigFile.new()


func _ready() -> void:
	var err := _config.load(PATH)
	if err != OK:
		push_error("error loading %s (error %d)" % [PATH, err])


func has_hotspot(id: String) -> bool:
	return _config.has_section(id)


func get_value(id: String, key: String, default = null):
	return _config.get_value(id, key, default)
