class_name LabelledProp
extends StaticBody3D
## Graybox stand-in for an interactable. Interacting shows its message.
## Replaced by the real prop in the milestone named in the message.

@export var label := ""
@export_multiline var message := ""


func get_prompt() -> String:
	return label


func interact(_player: Node) -> void:
	Events.message_shown.emit(message if message != "" else label)
