class_name Level
extends Node2D


func _ready() -> void:
	self.y_sort_enabled = true
	PlayerManager.set_player_parent(self)
