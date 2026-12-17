class_name Homecoming
extends Node
## Act 1, his homecoming, in the present: he comes home to a dark unit, calls out, and finds his
## wife dead in the living room (flag "body_found"). The letter in her hand
## tells him about the mirror ("letter_read"). He can take it ("mirror_taken")
## before any of that, but only uses it once he has found her; that ends this part
## (main.gd).

const FOUND_FLAG := "body_found"
const LETTER_FLAG := "letter_read"

@export var data: HomecomingData

var _player: Player
var _face: Node3D


## `face` is the point on her body the camera turns to.
func begin(player: Player, face: Node3D) -> void:
	_player = player
	_face = face
	Events.letter_closed.connect(_on_letter_closed)
	Events.flag_changed.connect(_on_flag_changed)
	Events.dialogue_finished.connect(_on_dialogue_finished)
	Objectives.set_objective(data.home_objective)
	get_tree().create_timer(data.home_delay, false).timeout.connect(_call_out)


func _physics_process(_delta: float) -> void:
	if _player != null and _player.can_act() and _notices_her():
		set_physics_process(false)
		Dialogue.converse(data.body_lines, _face)


func _call_out() -> void:
	if not Dialogue.is_playing() and is_physics_processing():
		Dialogue.play(data.home_lines)


func _notices_her() -> bool:
	return _player.sees(_face.global_position, data.notice_distance, data.notice_angle, data.touch_distance)


func _on_dialogue_finished(id: String) -> void:
	if id == data.home_lines.id:
		Events.message_shown.emit(data.flashlight_hint)
	elif id == data.body_lines.id:
		GameState.set_flag(FOUND_FLAG, true)
		Objectives.set_objective(data.body_objective)
		_show_mirror_hint()


func _on_letter_closed(id: String) -> void:
	if id == data.letter.id:
		GameState.set_flag(LETTER_FLAG, true)


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == AncientMirror.TAKEN_FLAG and value == true:
		_show_mirror_hint()


func _show_mirror_hint() -> void:
	if GameState.get_flag(FOUND_FLAG, false) and GameState.get_flag(AncientMirror.TAKEN_FLAG, false):
		Events.message_shown.emit(data.mirror_hint)


## Not before he has found her: the past makes no sense without it.
func may_travel() -> bool:
	if GameState.get_flag(FOUND_FLAG, false):
		return true
	Events.message_shown.emit(data.find_her_first)
	return false
