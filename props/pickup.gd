class_name Pickup
extends StaticBody3D
## Something he takes that night and keeps on him there (only in the past
## overlay): `taken_flag` is set and it is gone. Takeable only once he knows
## `needs_knowledge`; hidden till then. In Act 2 (user, 2026-12-30): the nursery
## key she left on the kitchen counter (Door.key_flag) and the salt for the
## binding (RitualCircle).

@export var taken_flag := ""
@export var prompt := "Take it"
@export var message := ""
## Knowledge he needs before it is there. Empty = always.
@export var needs_knowledge := "act2_started"


func _ready() -> void:
	Events.flag_changed.connect(func(_flag: String, _value: Variant) -> void: _update())
	Events.learned.connect(func(_key: String) -> void: _update())
	_update()


func get_prompt() -> String:
	return prompt if _here() else ""


func interact(_player: Node) -> void:
	if not _here():
		return
	GameState.set_flag(taken_flag, true)
	if message != "":
		Events.message_shown.emit(message)


func _here() -> bool:
	return (needs_knowledge == "" or GameState.knows(needs_knowledge)) and not GameState.get_flag(taken_flag, false)


func _update() -> void:
	visible = _here()
	collision_layer = 2 if _here() else 0
