class_name KeyBox
extends StaticBody3D
## The small box in the false drawer, with the nursery key in it. Having the key
## is the flag "nursery_unlocked".

const KEY_FLAG := "nursery_unlocked"

@export var taken_message := ""


func get_prompt() -> String:
	return "" if GameState.get_flag(KEY_FLAG, false) else "Open the small box"


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	GameState.set_flag(KEY_FLAG, true)
	Events.message_shown.emit(taken_message)
