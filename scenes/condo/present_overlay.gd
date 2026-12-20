extends Node3D
## What is only in the present. Where his wife lies depends on what he did that
## night: on the sofa, or, if he locked the front door, on the floor by the
## dining table, with a balcony window open (entry_window.gd). If he locked both of those too,
## the killer broke one; the neighbor heard, and left a note under the front door.
##
## Once she has left the unit that night (`Wife.LEFT_FLAG`), she lies by the
## front door instead, the torn-open package beside her, and her phone lies where
## she left it, on the nightstand, until he picks it up here (whether or not he did that night). The nursery is always ransacked here (`Ransacked`); its door is
## Door.present_ajar_flag.

@onready var _at_sofa: Node3D = $AtSofa
@onready var _at_table: Node3D = $AtTable
@onready var _at_door: Node3D = $AtDoor
@onready var _note: Node3D = $NeighborNote
@onready var _phone: WifePhone = $Phone


func _ready() -> void:
	# She did not take it to the delivery lounge: it lies elsewhere, not in her hand.
	$AtDoor/WifeBody/Phone.free()
	Events.flag_changed.connect(_on_flag_changed)
	Events.phone_used.connect(func() -> void:
		if GameState.timeline == GameState.Timeline.PRESENT:
			_phone.use())
	_update()


## The point on her body to look at, wherever she is now.
func body_face() -> Node3D:
	return _place().get_node("WifeBody/Face")


func _door_locked() -> bool:
	return GameState.get_flag(Door.FRONT_LOCKED_FLAG, false)


func _wife_left() -> bool:
	return GameState.get_flag(Wife.LEFT_FLAG, false)


func _place() -> Node3D:
	if _wife_left():
		return _at_door
	return _at_table if _door_locked() else _at_sofa


func _update() -> void:
	var place := _place()
	for each: Node3D in [_at_sofa, _at_table, _at_door]:
		_set_here(each, each == place)
	_set_here(_note, _door_locked() and EntryWindow.all_locked())
	_set_here(_phone, _wife_left() and not WifePhone.is_taken(GameState.Timeline.PRESENT))


func _set_here(node: Node3D, here: bool) -> void:
	node.visible = here
	node.process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED


func _on_flag_changed(flag_name: String, _value: Variant) -> void:
	if flag_name.ends_with("_locked") or flag_name in [Wife.LEFT_FLAG, WifePhone.TAKEN_FLAGS[GameState.Timeline.PRESENT]]:
		_update()
