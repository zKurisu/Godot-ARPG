class_name EnemyStateMachine
extends Node

var states: Array[EnemyState]
var prev_state: EnemyState
var current_state: EnemyState


func _ready():
	process_mode = Node.PROCESS_MODE_DISABLED
	pass


func _process(_delta):
	ChangeState(current_state.Process(_delta))
	pass


func _physics_process(_delta):
	ChangeState(current_state.Physics(_delta))
	pass


func Initialize(_enemy: Enemy) -> void:
	states = []

	for c in get_children():
		if c is EnemyState:
			states.append(c)

	for s in states:
		s.enemy = _enemy
		s.state_machine = self
		s.Initialize()

	if states.size() > 0:
		ChangeState(states[0])
		process_mode = Node.PROCESS_MODE_INHERIT
	pass


func ChangeState(new_state: EnemyState) -> void:
	if new_state == null || current_state == new_state:
		return

	if current_state:
		current_state.Exit()

	prev_state = current_state
	current_state = new_state
	print(current_state)
	current_state.Enter()
