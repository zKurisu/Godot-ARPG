class_name Plant
extends Node2D


func _ready():
	$HurtBox.damaged.connect(take_damage)


func take_damage(hit_box: HitBox) -> void:
	queue_free()
