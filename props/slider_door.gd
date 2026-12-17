class_name SliderDoor
extends Node3D
## Two-panel sliding glass door. The child "Panel" (AnimatableBody3D) slides
## along local +z behind the fixed panel. Open state lives in GameState as
## "<door_id>_open".

const SLIDE_TIME := 0.6

@export var door_id := ""
@export var label := "Sliding door"
## How far the panel moves when open, in meters.
@export var slide_distance := 1.2
## No prompt, and does not open, during the intro.
@export var quiet_in_intro := false

var _panel: Node3D
var _closed_z := 0.0
var _tween: Tween


func _ready() -> void:
	_panel = get_node("Panel")
	_closed_z = _panel.position.z
	_panel.position.z = _z_for(is_open())
	Events.flag_changed.connect(_on_flag_changed)


func is_open() -> bool:
	return GameState.get_flag(_open_flag(), false)


func get_prompt() -> String:
	if _is_quiet():
		return ""
	return ("Close " if is_open() else "Open ") + label.to_lower()


func interact(_player: Node) -> void:
	if not _is_quiet():
		GameState.set_flag(_open_flag(), not is_open())


## Someone tries it while it is locked: the panel jolts on its track, and holds.
func rattle() -> void:
	if is_open():
		return
	if _tween:
		_tween.kill()
	var give := signf(slide_distance) * 0.012
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for z: float in [give, 0.0, give * 0.7, 0.0]:
		_tween.tween_property(_panel, "position:z", _closed_z + z, 0.06)


func _is_quiet() -> bool:
	return quiet_in_intro and GameState.get_flag(LabelledProp.SILENT_FLAG, false)


func _open_flag() -> String:
	return "%s_open" % door_id


func _z_for(open: bool) -> float:
	return _closed_z + (slide_distance if open else 0.0)


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == _open_flag():
		_slide(bool(value))


func _slide(open: bool) -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_property(_panel, "position:z", _z_for(open), SLIDE_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
