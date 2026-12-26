extends NPC

@export_multiline var return_greeting: String
@export_multiline var return_reply: String
@export_multiline var return_question: String


func _ready() -> void:
	super()
	if Engine.is_editor_hint():
		return
	if SaveManager.check_persistent_value("windward/relic_recovered"):
		$DialogInteraction/Greeting.text = return_greeting
		$DialogInteraction/PlayerGreeting.text = return_reply
		$DialogInteraction/Invitation.text = return_question
