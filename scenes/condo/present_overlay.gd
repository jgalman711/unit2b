extends Node3D
## What is only in the present. His wife sits dead on the sofa, also once he has
## locked the front door that night (the dining-room place was dropped, user
## 2026-12-21: her body is to change pose with his progress instead, not decided
## yet); then a balcony window stands open (entry_window.gd). If he locked both
## of those too, nothing is forced: the killer came down through the nursery
## ceiling (ceiling_hatch.gd; the window glass and the neighbor's note were
## dropped, user 2026-12-28). Then her head lies tilted differently
## (`HEAD_TILT`), the first change in her body, and the cult's things are gone
## from the nursery (`OCCULT`: he took them; the shelf and the box stay).
##
## Once she has left the unit that night (`Wife.LEFT_FLAG`), she lies by the
## front door instead, the torn-open package beside her, and her phone lies where
## she left it, on the nightstand, until he picks it up here (whether or not he did that night). The nursery is always ransacked here (`Ransacked`); its door is
## Door.present_ajar_flag.

@onready var _at_sofa: Node3D = $AtSofa
@onready var _at_door: Node3D = $AtDoor
@onready var _phone: WifePhone = $Phone

## What the killer takes from the nursery when he comes through the ceiling.
const OCCULT := ["Page1", "Page2", "Page3", "Page4", "Symbol", "Candle1", "Candle2", "Candle3", "Candle4",
		"Candle5", "Candle6", "Dress", "Bowl"]

## Her head on the sofa once the killer came through the ceiling (user, 2026-12-28): turned
## about her neck (in the body's own space, degrees about x, y, z), the other way
## from before. Head, hair and the point looked at turn together.
const NECK := Vector3(-0.1, 0.58, 0.03)
const HEAD_TILT := Vector3(-25.0, 20.0, 50.0)
const HEAD_PARTS := ["WifeBody/Figure/Head", "WifeBody/Figure/Hair", "WifeBody/Face"]
var _head_rest := {}


func _ready() -> void:
	# She did not take it to the delivery lounge: it lies elsewhere, not in her hand.
	$AtDoor/WifeBody/Phone.free()
	for path: String in HEAD_PARTS:
		_head_rest[path] = (_at_sofa.get_node(path) as Node3D).transform
	Events.flag_changed.connect(_on_flag_changed)
	Events.phone_used.connect(func() -> void:
		if GameState.timeline == GameState.Timeline.PRESENT:
			_phone.use())
	_update()


## The point on her body to look at, wherever she is now.
func body_face() -> Node3D:
	return _place().get_node("WifeBody/Face")


func _wife_left() -> bool:
	return GameState.get_flag(Wife.LEFT_FLAG, false)


func _place() -> Node3D:
	return _at_door if _wife_left() else _at_sofa


func _update() -> void:
	var place := _place()
	for each: Node3D in [_at_sofa, _at_door]:
		_set_here(each, each == place)
	var through := CeilingHatch.locked_out()
	_tilt_head(through)
	for item: String in OCCULT:
		_set_here(get_node("Ransacked/" + item), not through)
	_set_here(_phone, _wife_left() and not WifePhone.is_taken(GameState.Timeline.PRESENT))


func _tilt_head(tilted: bool) -> void:
	var turn := Transform3D.IDENTITY
	if tilted:
		var angles := HEAD_TILT * (PI / 180.0)
		turn = Transform3D(Basis.IDENTITY, NECK) * Transform3D(Basis.from_euler(angles), Vector3.ZERO) \
				* Transform3D(Basis.IDENTITY, -NECK)
	for path: String in HEAD_PARTS:
		(_at_sofa.get_node(path) as Node3D).transform = turn * (_head_rest[path] as Transform3D)


func _set_here(node: Node3D, here: bool) -> void:
	node.visible = here
	node.process_mode = Node.PROCESS_MODE_INHERIT if here else Node.PROCESS_MODE_DISABLED


func _on_flag_changed(flag_name: String, _value: Variant) -> void:
	if flag_name.ends_with("_locked") or flag_name in [Wife.LEFT_FLAG, WifePhone.TAKEN_FLAGS[GameState.Timeline.PRESENT]]:
		_update()
