extends Node3D
## What is only in the present. Where his wife lies depends on what he did that
## night: on the sofa, or, if he locked the front door, on the floor by the
## dining table, with the balcony slider smashed in (slider_door.gd).

@onready var _at_sofa: Node3D = $AtSofa
@onready var _at_table: Node3D = $AtTable


func _ready() -> void:
	Events.flag_changed.connect(_on_flag_changed)
	_show_body()


## The point on her body to look at, wherever she is now.
func body_face() -> Node3D:
	return (_at_table if _door_locked() else _at_sofa).get_node("WifeBody/Face")


func _door_locked() -> bool:
	return GameState.get_flag(Door.FRONT_LOCKED_FLAG, false)


func _show_body() -> void:
	var locked := _door_locked()
	for place: Node3D in [_at_sofa, _at_table]:
		var here := (place == _at_table) == locked
		place.visible = here
		place.process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED


func _on_flag_changed(flag_name: String, _value: Variant) -> void:
	if flag_name == Door.FRONT_LOCKED_FLAG:
		_show_body()
