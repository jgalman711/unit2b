extends Node3D
## What is only in the past, that night. Her phone lies on the kitchen counter
## once she has gone down to the delivery lounge without it. During the hunt the
## neighbor in 2A knocks and slips a note under the front door (`Hunt.NOTE_FLAG`).
## The nursery is intact here (`CultShelf`); in the present it is ransacked.

@onready var _phone: Node3D = $Phone
@onready var _note: Node3D = $NeighborNote


func _ready() -> void:
	Events.flag_changed.connect(func(flag_name: String, _value: Variant) -> void:
		if flag_name in [Wife.LEFT_FLAG, Hunt.NOTE_FLAG]:
			_update())
	_update()


func _update() -> void:
	_set_here(_phone, GameState.get_flag(Wife.LEFT_FLAG, false))
	_set_here(_note, GameState.get_flag(Hunt.NOTE_FLAG, false))


func _set_here(node: Node3D, here: bool) -> void:
	node.visible = here
	node.process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED
