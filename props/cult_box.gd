class_name CultBox
extends StaticBody3D
## The box in the nursery. In the present it stands open and empty, with its
## password scratched inside the lid: once he has looked in there he knows it
## (`PASSWORD_KNOWN`). In the past it is locked until the flag "box_opened" (opening it
## comes later in Act 2).

const OPENED_FLAG := "box_opened"
const PASSWORD_KNOWN := "box_password_known"

@export var puzzles: PuzzleData
## What he says when he looks into it in the present.
@export var look_lines: DialogueSequence
@export var locked_message := ""

@onready var _open: Node3D = $Open
@onready var _closed: Node3D = $Closed
@onready var _face: Marker3D = $Face


func _ready() -> void:
	# In the editor the condo is built by a tool script, without GameState.
	if Engine.is_editor_hint():
		return
	$Open/Password.text = puzzles.box_password
	Events.timeline_changed.connect(func(_timeline: int) -> void: _update())
	Events.flag_changed.connect(func(_flag_name: String, _value: Variant) -> void: _update())
	Events.dialogue_finished.connect(func(id: String) -> void:
		if id == look_lines.id and GameState.timeline == GameState.Timeline.PRESENT:
			GameState.learn(PASSWORD_KNOWN))
	_update()


func is_open() -> bool:
	return GameState.timeline == GameState.Timeline.PRESENT or GameState.get_flag(OPENED_FLAG, false)


func get_prompt() -> String:
	if Dialogue.in_conversation():
		return ""
	return "Look in the box" if is_open() else "Box (locked)"


func interact(_player: Node) -> void:
	if is_open():
		Dialogue.converse(look_lines, _face)
	else:
		Events.message_shown.emit(locked_message)


func _update() -> void:
	_open.visible = is_open()
	_closed.visible = not is_open()
