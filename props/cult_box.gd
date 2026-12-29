class_name CultBox
extends StaticBody3D
## The box in the nursery. In the present it stands open and empty, with its
## combination scratched inside the lid, signs (`Open/Scratches`): once he has
## looked in there he knows it (`PASSWORD_KNOWN`). In the past it is locked until
## he turns its dial of signs to them in order (DialLockView; user 2026-12-28).
## Inside lies the cult's bible (`Book`; the sign on its cover is the cult's
## sign, `SIGN_KNOWN`) with her diary on it (`Diary`, user 2026-12-28: the baby,
## the loss, the cult's promise, and the day she should have been born, her
## phone's passcode). Both are `Letter`s, there only that night once it is open.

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
@onready var _book: CollisionObject3D = $Book
@onready var _diary: CollisionObject3D = $Diary
@onready var _face: Marker3D = $Face


func _ready() -> void:
	# In the editor the condo is built by a tool script, without GameState.
	if Engine.is_editor_hint():
		return
	_scratch_lid()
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
	# That night what is in it is what he looks at (Book, Diary).
	return "" if _has_book() else "Look in the box"


func interact(_player: Node) -> void:
	if not is_open():
		Events.dial_lock_opened.emit(self)
	elif not _has_book():
		Dialogue.converse(look_lines, _face)


func combination_size() -> int:
	return puzzles.box_combination.size()


func fits(signs: Array[String]) -> bool:
	return signs == puzzles.box_combination


## The combination's signs, drawn into a small viewport shown on the inside of the lid.
func _scratch_lid() -> void:
	var size := Vector2i(128 * combination_size(), 128)
	var viewport := SubViewport.new()
	viewport.size = size
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	var canvas := Control.new()
	canvas.size = size
	canvas.draw.connect(func() -> void:
		for i in combination_size():
			OccultSigns.draw(canvas, puzzles.box_combination[i], Vector2(64 + 128 * i, 64), 44.0, Color.WHITE, 7.0))
	viewport.add_child(canvas)
	add_child(viewport)
	($Open/Scratches as Sprite3D).texture = viewport.get_texture()


func open() -> void:
	GameState.set_flag(OPENED_FLAG, true)


## The killer takes it, but only after that night's murder.
func _has_book() -> bool:
	return is_open() and GameState.timeline == GameState.Timeline.PAST


func _update() -> void:
	_open.visible = is_open()
	_closed.visible = not is_open()
	for thing: CollisionObject3D in [_book, _diary]:
		thing.visible = _has_book()
		thing.collision_layer = 2 if _has_book() else 0
