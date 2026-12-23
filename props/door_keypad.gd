class_name DoorKeypad
extends LabelledProp
## The front door's keypad, in Act 3's present (user, 2026-12-24): she had it put
## in after the day after that night, and the code is in her messages that day.
## Four numbers (CodeLockView); the right ones unlock the front door
## (UNLOCKED_FLAG, its Door.unlock_flag), in the present only.

const UNLOCKED_FLAG := "front_door_code_entered"

## Set by act3.gd from Act3Data.door_code.
@export var code := ""
@export var open_prompt := "Enter the code"
@export var unlocked_message := "The lock clicks."

## He has gone to it (tried to get out).
signal used


func get_prompt() -> String:
	if _is_silent() or GameState.get_flag(UNLOCKED_FLAG, false):
		return ""
	return open_prompt


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	used.emit()
	Events.code_lock_opened.emit(self)


func fits(entered: String) -> bool:
	return code != "" and entered == code


func open() -> void:
	GameState.set_flag(UNLOCKED_FLAG, true)
	Events.message_shown.emit(unlocked_message)
