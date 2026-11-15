extends Node

signal game_loaded
signal game_saved

const SAVE_PATH = "user://"

var current_save: Dictionary = {
	scene_path = "",
	player = { hp = 1, max_hp = 1, pos_x = 0, pos_y = 0 },
	items = [],
	persistence = [],
	quests = [],
}


func save_game() -> void:
	print("save_game")
	pass


func load_game() -> void:
	print("load_game")
	pass
