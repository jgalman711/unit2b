class_name NurseryKey
extends StaticBody3D
## The nursery's key (user, 2026-12-28). Once Act 2 has begun she has opened the
## nursery that night and left the key inside, on the cabinet by the door
## (`Cabinet` in condo_layout.gd FURNITURE): he can take it
## there (`TAKEN_FLAG`). To have it in the present he must hide it that night
## where it will still be three days later: the tin box in the hidden space
## behind the wardrobe (KeyBox, `HIDDEN_FLAG`). In the present he takes it from
## there (`PRESENT_TAKEN_FLAG`) and unlocks the nursery with it (Door.key_flag).
## Only in the past overlay.

const TAKEN_FLAG := "nursery_key_taken"
## In the tin box (set that night, so it shows in the present).
const HIDDEN_FLAG := "nursery_key_hidden"
const PRESENT_TAKEN_FLAG := "nursery_key_taken_present"


## Whether he has the key on him in the timeline he is in.
static func held() -> bool:
	if GameState.timeline == GameState.Timeline.PRESENT:
		return GameState.get_flag(PRESENT_TAKEN_FLAG, false)
	return GameState.get_flag(TAKEN_FLAG, false) and not GameState.get_flag(HIDDEN_FLAG, false)


func _ready() -> void:
	Events.flag_changed.connect(func(_flag: String, _value: Variant) -> void: _update())
	Events.learned.connect(func(_key: String) -> void: _update())
	_update()


func get_prompt() -> String:
	return "Take the key" if _here() else ""


func interact(_player: Node) -> void:
	if not _here():
		return
	GameState.set_flag(TAKEN_FLAG, true)
	Events.message_shown.emit("A key.")


func _here() -> bool:
	return GameState.knows(CeilingHatch.ACT2_KNOWN) and not GameState.get_flag(TAKEN_FLAG, false)


func _update() -> void:
	visible = _here()
	collision_layer = 2 if _here() else 0
