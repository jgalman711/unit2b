class_name KitchenCabinet
extends LabelledProp
## One of the kitchen cabinets, under the counter (user, 2026-12-28): a
## screwdriver in it, taken once in each timeline (`TAKEN_FLAG`; taken that
## night, it is gone from it in the present too). Nothing says what it is for:
## the bathroom's ceiling panel (CeilingHatch).

const TAKEN_FLAG := "screwdriver_taken"


static func has_screwdriver() -> bool:
	return GameState.get_flag(TAKEN_FLAG, false)


func get_prompt() -> String:
	if _is_silent():
		return ""
	return label if has_screwdriver() else "Open the cabinet"


func interact(_player: Node) -> void:
	if _is_silent() or has_screwdriver():
		return
	GameState.set_flag(TAKEN_FLAG, true)
	Events.message_shown.emit("A screwdriver.")
