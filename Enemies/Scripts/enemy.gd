class_name Enemy
extends CharacterBody2D

signal direction_changed(new_dir: Vector2)
signal enemy_damaged(hit_box: HitBox)
signal enemy_destroyed(hit_box: HitBox)

const DIR_4 = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]

@export var hp: int = 3

var cardinal_direction: Vector2 = Vector2.DOWN
var direction: Vector2 = Vector2.ZERO
var player: Player
var invulnerable: bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D

@onready var hurt_box: HurtBox = $HurtBox
@onready var state_machine: EnemyStateMachine = $EnemyStateMachine


func _ready():
	state_machine.initialize(self)
	player = PlayerManager.player
	hurt_box.damaged.connect(_take_damage)
	pass


##
func _process(_delta):
	pass


func _physics_process(_delta):
	move_and_slide()


func set_direction(_new_direction: Vector2) -> bool:
	direction = _new_direction
	if direction == Vector2.ZERO:
		return false

	# angle() turn direction vector to angle, unit is radius
	# TAU = 2 PI, 1 / (TAU * 4) means (1/4) part of circle
	# cardinal_direction * 0.1 is small offset, handle bottom left/bottom right and so on
	var direction_index: int = int(
		round((direction + cardinal_direction * 0.1).angle() / TAU * DIR_4.size())
	)
	var new_dir = DIR_4[direction_index]

	if new_dir == cardinal_direction:
		return false

	cardinal_direction = new_dir
	direction_changed.emit(new_dir)
	sprite.scale.x = -1 if cardinal_direction == Vector2.LEFT else 1

	return true


func update_animation(state: String) -> void:
	animation_player.play(state + "_" + anim_direction())


func anim_direction() -> String:
	if cardinal_direction == Vector2.DOWN:
		return "down"
	elif cardinal_direction == Vector2.UP:
		return "up"
	else:
		return "side"


func _take_damage(hit_box: HitBox) -> void:
	if invulnerable == true:
		return

	hp -= hit_box.damage

	if hp > 0:
		enemy_damaged.emit(hit_box)
	else:
		enemy_destroyed.emit(hit_box)
