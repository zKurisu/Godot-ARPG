class_name Player
extends CharacterBody2D

signal direction_changed(new_direction: Vector2)
signal player_damaged(hurt_box: HurtBox)

const DIR_4 = [Vector2.RIGHT, Vector2.DOWN, Vector2.LEFT, Vector2.UP]

var cardinal_direction: Vector2 = Vector2.DOWN
var direction: Vector2 = Vector2.ZERO

var invulnerable: bool = false
var hp: int = 6
var max_hp: int = 6

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var effect_animation_player: AnimationPlayer = $EffectAnimationPlayer
@onready var sprite: Sprite2D = $Sprite2D
@onready var state_machine: PlayerStateMachine = $StateMachine
@onready var hurt_box: HurtBox = $HurtBox
@onready var audio: AudioStreamPlayer2D = $Audio/AudioStreamPlayer2D


func _ready():
	PlayerManager.player = self
	state_machine.initialize(self)
	hurt_box.damaged.connect(_take_damage)
	update_hp(99)
	pass


func _process(delta):
	# direction.x = Input.get_action_strength("right") - Input.get_action_strength("left")
	# direction.y = Input.get_action_strength("down") - Input.get_action_strength("up")
	direction = Vector2(Input.get_axis("left", "right"), Input.get_axis("up", "down")).normalized()
	pass


func _physics_process(delta):
	move_and_slide()


func set_direction() -> bool:
	if direction == Vector2.ZERO:
		return false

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
	pass


func anim_direction() -> String:
	if cardinal_direction == Vector2.DOWN:
		return "down"
	elif cardinal_direction == Vector2.UP:
		return "up"
	else:
		return "side"


# could be negative
func update_hp(delta: int) -> void:
	hp = clampi(hp + delta, 0, max_hp)
	PlayerHud.update_hp(hp, max_hp)


func make_invulnerable(_duration: float) -> void:
	invulnerable = true
	hurt_box.set_deferred("monitorable", false)

	await get_tree().create_timer(_duration).timeout

	invulnerable = false
	hurt_box.set_deferred("monitorable", true)


func _take_damage(hit_box: HitBox) -> void:
	if invulnerable == true:
		return

	update_hp(-hit_box.damage)
	if hp > 0:
		player_damaged.emit(hit_box)
	else:
		update_hp(99)
