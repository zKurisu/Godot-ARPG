class_name EnemyState
extends Node
##

## Stores a reference to the enemy that this state belongs to
var enemy: Enemy ## Notice it's not static
var state_machine: EnemyStateMachine


## What happens when we initialize this State?
func Initialize() -> void:
	pass


## What happens when the enemy enters this State?
func Enter() -> void:
	pass


## What happens when the enemy exits this State?
func Exit() -> void:
	pass


## What happens during the _process update in this State?
func Process(_delta: float) -> EnemyState:
	return null


## What happens during the _physics_process update in this State?
func Physics(_delta: float) -> EnemyState:
	return null
## No need for input handle
