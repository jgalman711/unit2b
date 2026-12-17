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
## In the present the sliding panel is smashed in if this GameState flag is true:
## its child "Smashed" shows instead. Empty = never.
@export var smashed_flag := ""

var _panel: Node3D
var _closed_z := 0.0
var _tween: Tween


func _ready() -> void:
	_panel = get_node("Panel")
	_closed_z = _panel.position.z
	_panel.position.z = _z_for(is_open())
	Events.flag_changed.connect(_on_flag_changed)
	if smashed_flag != "":
		Events.timeline_changed.connect(func(_timeline: int) -> void: _show_smashed())
		_show_smashed()


func is_open() -> bool:
	return GameState.get_flag(_open_flag(), false)


func is_smashed() -> bool:
	return smashed_flag != "" and GameState.timeline == GameState.Timeline.PRESENT \
			and GameState.get_flag(smashed_flag, false)


func get_prompt() -> String:
	if _is_quiet() or is_smashed():
		return ""
	return ("Close " if is_open() else "Open ") + label.to_lower()


func interact(_player: Node) -> void:
	if not _is_quiet() and not is_smashed():
		GameState.set_flag(_open_flag(), not is_open())


func _is_quiet() -> bool:
	return quiet_in_intro and GameState.get_flag(LabelledProp.SILENT_FLAG, false)


func _show_smashed() -> void:
	var smashed := is_smashed()
	_panel.visible = not smashed
	_panel.process_mode = Node.PROCESS_MODE_DISABLED if smashed else Node.PROCESS_MODE_INHERIT
	get_node("Smashed").visible = smashed


func _open_flag() -> String:
	return "%s_open" % door_id


func _z_for(open: bool) -> float:
	return _closed_z + (slide_distance if open else 0.0)


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == smashed_flag:
		_show_smashed()
	if flag_name != _open_flag():
		return
	if _tween:
		_tween.kill()
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_property(_panel, "position:z", _z_for(bool(value)), SLIDE_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
