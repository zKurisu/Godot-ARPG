class_name EnemyStateDestroy
extends EnemyState
##

const PICKUP = preload("res://Items/item_pickup/item_pickup.tscn")

@export var anim_name: String = "destroy"
@export var knockback_speed: float = 200.0
@export var decelerate_speed: float = 10.0

@export_category("AI")
@export_category("Item Drops")
@export var drops: Array[DropData]

var _damage_position: Vector2
var _direction: Vector2


## What happens when we initialize this state?
func init() -> void:
	enemy.enemy_destroyed.connect(_on_enemy_destroyed)
	pass


## What happens when the enemy enters this State?
func enter() -> void:
	enemy.invulnerable = true

	_direction = enemy.global_position.direction_to(_damage_position)

	enemy.set_direction(_direction)
	enemy.velocity = _direction * -knockback_speed

	enemy.update_animation(anim_name)
	enemy.animation_player.animation_finished.connect(_on_animation_finished)
	disable_hit_box()
	drop_items()
	pass


## What happens when the enemy exits this State?
func exit() -> void:
	pass


## What happens during the _process update in this State?
func process(_delta: float) -> EnemyState:
	enemy.velocity -= enemy.velocity * decelerate_speed * _delta
	return null


## What happens during the _physics_process update in this State?
func physics(_delta: float) -> EnemyState:
	return null


func disable_hit_box() -> void:
	var hit_box: HitBox = enemy.get_node_or_null("HitBox")
	if hit_box:
		hit_box.set_deferred("monitoring", false)


func drop_items() -> void:
	if drops.size() == 0:
		return
	for i in drops.size():
		if drops[i] != null && drops[i].item != null:
			var drop_count = drops[i].get_drop_count()
			for j in drop_count:
				var drop_item: ItemPickup = PICKUP.instantiate()
				drop_item.item_data = drops[i].item
				enemy.get_parent().call_deferred("add_child", drop_item)
				drop_item.global_position = enemy.global_position
				drop_item.velocity = enemy.velocity.rotated(randf_range(-1.5, 1.5)) * randf_range(
					0.9,
					1.5,
				)


## No need for input handle
func _on_enemy_destroyed(hit_box: HitBox) -> void:
	_damage_position = hit_box.global_position
	state_machine.change_state(self)
	pass


func _on_animation_finished(_a: String) -> void:
	enemy.queue_free()
