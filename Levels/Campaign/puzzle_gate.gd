extends Node

@export var gate_path: NodePath
@export var plate_paths: Array[NodePath]
@export var enemy_path: NodePath
@export var reward_path: NodePath
@export var statue_paths: Array[NodePath]
@export var persistence_key: String

var solved: bool = false
var plates: Array[PressurePlate] = []
var statues: Array[PushableStatue] = []
var statue_positions: Array[Vector2] = []
var enemies: EnemyCounter
var gate: BarredDoor
var reward: TreatureChest


func _ready() -> void:
	if not gate_path.is_empty():
		gate = get_node(gate_path)
	if not reward_path.is_empty():
		reward = get_node(reward_path)
	for path in plate_paths:
		var plate: PressurePlate = get_node(path)
		plates.append(plate)
		plate.activated.connect(_check_solution)
		plate.deactivated.connect(_check_solution)
	for path in statue_paths:
		var statue: PushableStatue = get_node(path)
		statues.append(statue)
		statue_positions.append(statue.global_position)
	if not enemy_path.is_empty():
		enemies = get_node(enemy_path)
		enemies.enemies_defeated.connect(_on_enemies_defeated)
	solved = SaveManager.check_persistent_value(persistence_key)
	if reward:
		reward.enabled = solved
	if solved:
		if gate:
			gate.animation_player.play("opened")
		if enemies:
			for enemy in enemies.get_children():
				if enemy is Enemy:
					enemy.queue_free()


func _on_enemies_defeated() -> void:
	_check_solution.call_deferred()


func _check_solution() -> void:
	if solved or get_parent().is_queued_for_deletion():
		return
	if enemies and enemies.enemy_count() > 0:
		return
	for plate in plates:
		if not plate.is_active:
			return
	solved = true
	SaveManager.add_persistent_value(persistence_key)
	if gate:
		gate.open_door()
	if reward:
		reward.enabled = true


func reset_statues() -> void:
	if solved:
		return
	for i in statues.size():
		statues[i].push_direction = Vector2.ZERO
		statues[i].linear_velocity = Vector2.ZERO
		statues[i].set_deferred("global_position", statue_positions[i])
		statues[i].reset_physics_interpolation()
