class_name CultBox
extends StaticBody3D
## The box in the nursery. In the present it stands open and empty, with its
## password scratched inside the lid: once he has looked in there he knows it
## (`PASSWORD_KNOWN`). In the past it is locked until he turns its four wheels to
## the password (CodeLockView). Inside lies the cult's bible; the sign on its
## cover is her phone's pattern (`SIGN_KNOWN`).

const OPENED_FLAG := "box_opened"
const PASSWORD_KNOWN := "box_password_known"
const SIGN_KNOWN := "cult_sign_known"

@export var puzzles: PuzzleData
## What he says when he looks into it in the present.
@export var look_lines: DialogueSequence
## The cover of the cult's bible, in it in the past.
@export var book: LetterText

@onready var _open: Node3D = $Open
@onready var _closed: Node3D = $Closed
@onready var _book: Node3D = $Book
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
	Events.letter_closed.connect(func(id: String) -> void:
		if id == book.id:
			GameState.learn(SIGN_KNOWN))
	_update()


func is_open() -> bool:
	return GameState.timeline == GameState.Timeline.PRESENT or GameState.get_flag(OPENED_FLAG, false)


func get_prompt() -> String:
	if Dialogue.in_conversation():
		return ""
	if not is_open():
		return "Box (locked)"
	return "Look at the book" if _has_book() else "Look in the box"


func interact(_player: Node) -> void:
	if not is_open():
		Events.code_lock_opened.emit(self)
	elif _has_book():
		Events.letter_opened.emit(book)
	else:
		Dialogue.converse(look_lines, _face)


func fits(code: String) -> bool:
	return code == puzzles.box_password


func open() -> void:
	GameState.set_flag(OPENED_FLAG, true)


## The killer takes it, but only after that night's murder.
func _has_book() -> bool:
	return is_open() and GameState.timeline == GameState.Timeline.PAST


func _update() -> void:
	_open.visible = is_open()
	_closed.visible = not is_open()
	_book.visible = _has_book()
