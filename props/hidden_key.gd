class_name HiddenKey
extends LabelledProp
## The pillow on the master bed, in Act 3 (user, 2026-12-23). Once she has hidden
## the front door key under it, the day after that night (HIDDEN_FLAG, set in the
## past, so it shows in the present), he can take it there, in the present only.
## Before that it is only a pillow.

const HIDDEN_FLAG := "front_key_hidden"
const TAKEN_FLAG := "front_key_taken"

@export var take_prompt := "Look under the pillow"
@export var taken_message := "The front door key."


func get_prompt() -> String:
	if _is_silent() or not can_take():
		return ""
	return take_prompt


func can_take() -> bool:
	return GameState.timeline == GameState.Timeline.PRESENT \
			and GameState.get_flag(HIDDEN_FLAG, false) \
			and not GameState.get_flag(TAKEN_FLAG, false)


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	GameState.set_flag(TAKEN_FLAG, true)
	Events.message_shown.emit(taken_message)
