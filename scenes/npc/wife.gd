class_name Wife
extends CharacterBody3D
## Placeholder for the wife: a standing figure. Talking to her has her
## conversations in turn. Her routine, and what triggers each line, come in M4.

const TURN_TIME := 0.5

## Played one per interaction, in order.
@export var dialogues: Array[DialogueSequence] = []
## After the last one: true repeats it, false starts again from the first.
@export var repeat_last := false

var _next := 0

## Where the player looks while they talk.
@onready var _face: Marker3D = $Face


func get_prompt() -> String:
	return "" if Dialogue.in_conversation() else "Talk"


func interact(player: Node) -> void:
	if Dialogue.in_conversation() or dialogues.is_empty():
		return
	_turn_to(player as Node3D)
	Dialogue.converse(dialogues[_next], _face)
	if _next + 1 < dialogues.size():
		_next += 1
	elif not repeat_last:
		_next = 0


func _turn_to(target: Node3D) -> void:
	var to := target.global_position - global_position
	var yaw := rotation.y + angle_difference(global_rotation.y, atan2(-to.x, -to.z))
	create_tween().tween_property(self, "rotation:y", yaw, TURN_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
