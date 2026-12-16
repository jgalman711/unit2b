class_name Drawer
extends AnimatableBody3D
## A drawer that pulls out along its local -x. Open state lives in GameState as
## "<drawer_id>_open".
##
## With needs_knowledge set it is a hidden one: it has no prompt and does not
## open until GameState.knows() that.
##
## With guard_line set his wife stops him: in the past, until she has left the
## unit (flag "wife_left"), she says that line and it stays shut.

const SLIDE_TIME := 0.35

@export var drawer_id := ""
@export var label := "Drawer"
@export var pull_distance := 0.22
@export var needs_knowledge := ""
@export var guard_line: DialogueSequence

var _closed_x := 0.0
var _tween: Tween


func _ready() -> void:
	_closed_x = position.x
	# In the editor the condo is built by a tool script, without GameState.
	if Engine.is_editor_hint():
		return
	position.x = _x_for(is_open())
	Events.flag_changed.connect(_on_flag_changed)


func is_open() -> bool:
	return GameState.get_flag(_open_flag(), false)


func get_prompt() -> String:
	if GameState.get_flag(LabelledProp.SILENT_FLAG, false):
		return ""
	if needs_knowledge != "" and not GameState.knows(needs_knowledge):
		return ""
	return ("Close " if is_open() else "Open ") + label.to_lower()


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	if _is_guarded():
		Dialogue.play(guard_line)
		return
	GameState.set_flag(_open_flag(), not is_open())


func _is_guarded() -> bool:
	return guard_line != null and GameState.timeline == GameState.Timeline.PAST \
			and not GameState.get_flag("wife_left", false)


func _open_flag() -> String:
	return "%s_open" % drawer_id


func _x_for(open: bool) -> float:
	return _closed_x - (pull_distance if open else 0.0)


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name != _open_flag():
		return
	if _tween:
		_tween.kill()
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_property(self, "position:x", _x_for(bool(value)), SLIDE_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
