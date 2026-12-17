extends Node3D
## What is only in the present. Where his wife lies depends on what he did that
## night: on the sofa, or, if he locked the front door, on the floor by the
## dining table, with the balcony window open (entry_window.gd). If he locked that too, the
## killer broke it; the neighbor heard, and left a note under the front door.

@onready var _at_sofa: Node3D = $AtSofa
@onready var _at_table: Node3D = $AtTable
@onready var _note: Node3D = $NeighborNote


func _ready() -> void:
	Events.flag_changed.connect(_on_flag_changed)
	_update()


## The point on her body to look at, wherever she is now.
func body_face() -> Node3D:
	return (_at_table if _door_locked() else _at_sofa).get_node("WifeBody/Face")


func _door_locked() -> bool:
	return GameState.get_flag(Door.FRONT_LOCKED_FLAG, false)


func _update() -> void:
	var locked := _door_locked()
	for place: Node3D in [_at_sofa, _at_table]:
		var here := (place == _at_table) == locked
		_set_here(place, here)
	_set_here(_note, locked and GameState.get_flag(EntryWindow.LOCKED_FLAG, false))


func _set_here(node: Node3D, here: bool) -> void:
	node.visible = here
	node.process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED


func _on_flag_changed(flag_name: String, _value: Variant) -> void:
	if flag_name == Door.FRONT_LOCKED_FLAG or flag_name == EntryWindow.LOCKED_FLAG:
		_update()
