class_name PersistentDataHandler
extends Node

signal data_loaded

var value: bool = false


func _ready() -> void:
	get_value()


func set_value() -> void:
	SaveManager.add_persistent_value(_get_name())
	value = true


func get_value() -> void:
	value = SaveManager.check_persistent_value(_get_name())
	data_loaded.emit()


func _get_name() -> String:
	var level: Node = get_parent()
	while level != null and not level is Level:
		level = level.get_parent()
	assert(level != null, "Persistent data must belong to a level")
	return level.scene_file_path + "/" + get_parent().name + "/" + name
