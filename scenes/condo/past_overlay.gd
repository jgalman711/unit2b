extends Node3D
## What is only in the past, that night. Her phone is charging on
## the nightstand, until he picks it up once she has gone out without it. During the hunt the
## neighbor in 2A knocks and slips a note under the front door (`Hunt.NOTE_FLAG`).
## The nursery is intact here (`CultShelf`); in the present it is ransacked.
## Once Act 2 has begun she stands still in the living room (`InLivingRoom`);
## she has the nursery key, and the nursery stays locked.

@onready var _phone: WifePhone = $Phone
@onready var _note: Node3D = $NeighborNote
@onready var _wife: Wife = $Wife


func _ready() -> void:
	Events.flag_changed.connect(func(flag_name: String, _value: Variant) -> void:
		if flag_name in [WifePhone.TAKEN_FLAGS[GameState.Timeline.PAST], Hunt.NOTE_FLAG]:
			_update())
	Events.learned.connect(func(key: String) -> void:
		if key == CeilingHatch.ACT2_KNOWN:
			_update())
	Events.phone_used.connect(func() -> void:
		if GameState.timeline == GameState.Timeline.PAST:
			_phone.use())
	_update()


func _update() -> void:
	_set_here(_phone, not WifePhone.is_taken(GameState.Timeline.PAST))
	_set_here(_note, GameState.get_flag(Hunt.NOTE_FLAG, false))
	if GameState.knows(CeilingHatch.ACT2_KNOWN):
		_to_living_room()


## Act 2 begins (user, 2026-12-28): she has gone from the kitchen to the living
## room and stands there still. She says nothing.
func _to_living_room() -> void:
	_wife.global_transform = ($InLivingRoom as Node3D).global_transform
	_wife.topics = null
	_wife.set_dialogues([])


func _set_here(node: Node3D, here: bool) -> void:
	node.visible = here
	node.process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED
