class_name Act3
extends Node
## Act 3, back in the present: the warning has not saved her. He gets the
## nursery key from the false drawer. Built up to there; the nursery comes next.

@export var data: Act3Data

var _player: Player
var _face: Node3D


## `face` is the point on her body the camera turns to.
func begin(player: Player, face: Node3D) -> void:
	_player = player
	_face = face
	Events.dialogue_finished.connect(_on_dialogue_finished)
	Events.flag_changed.connect(_on_flag_changed)
	Objectives.set_objective(data.check_objective)


func _physics_process(_delta: float) -> void:
	if _player != null and _player.can_act() and _player.sees(_face.global_position,
			data.notice_distance, data.notice_angle, data.touch_distance):
		set_physics_process(false)
		Dialogue.converse(data.body_lines, _face)


func _on_dialogue_finished(id: String) -> void:
	if id == data.body_lines.id:
		_show_next_objective()


func _on_flag_changed(flag_name: String, _value: Variant) -> void:
	# He may take the key before he has looked for her.
	if flag_name == KeyBox.KEY_FLAG and not is_physics_processing():
		_show_next_objective()


func _show_next_objective() -> void:
	var has_key: bool = GameState.get_flag(KeyBox.KEY_FLAG, false)
	Objectives.set_objective(data.nursery_objective if has_key else data.key_objective)
