class_name NurserySearch
extends Node3D
## Act 1, from his return on: locking the door has not saved her; she lies
## somewhere else. He goes back and asks her where the nursery key is, gets it in
## the present from the nightstand, and finds the password of the box in the
## nursery. Built up to there. Act 1 ends when she leaves the unit in the past.
##
## He can travel whenever he likes, so this part runs on in both timelines and the
## objective follows what he knows and has.

## Knowledge, in the order he gains it. `needs` and `learns` in
## dialogue/topics/wife_past.tres use the first two.
const STILL_DEAD := "still_dead_known"
const KEY_SPOT := "key_spot_known"
const PASSWORD := "box_password_known"

@export var data: NurserySearchData

var _player: Player
var _face: Node3D
var _in_nursery := false


## `face` is the point on her body the camera turns to.
func begin(player: Player, face: Node3D) -> void:
	_player = player
	_face = face
	Events.dialogue_finished.connect(_on_dialogue_finished)
	Events.learned.connect(func(_key: String) -> void: _show_objective())
	Events.flag_changed.connect(_on_flag_changed)
	Events.timeline_changed.connect(_on_timeline_changed)
	$NurseryArea.body_entered.connect(_on_nursery_entered)
	_show_objective()


func _physics_process(_delta: float) -> void:
	if _player != null and GameState.timeline == GameState.Timeline.PRESENT and _player.can_act() \
			and _player.sees(_face.global_position, data.notice_distance, data.notice_angle, data.touch_distance):
		set_physics_process(false)
		Dialogue.converse(data.body_lines, _face)


func _on_dialogue_finished(id: String) -> void:
	if id == data.body_lines.id:
		GameState.learn(STILL_DEAD)
	elif id == data.box_lines.id:
		GameState.learn(PASSWORD)


func _on_flag_changed(flag_name: String, _value: Variant) -> void:
	if flag_name == NurseryKey.KEY_FLAG:
		_show_objective()


func _on_timeline_changed(timeline: int) -> void:
	if timeline == GameState.Timeline.PAST and GameState.knows(PASSWORD):
		Events.message_shown.emit(data.next_step)


func _on_nursery_entered(_body: Node3D) -> void:
	if _in_nursery:
		return
	_in_nursery = true
	Dialogue.play(data.nursery_lines)
	_show_objective()


func _show_objective() -> void:
	var objective := data.check_objective
	if GameState.knows(PASSWORD):
		objective = data.return_objective
	elif _in_nursery:
		objective = data.search_objective
	elif GameState.get_flag(NurseryKey.KEY_FLAG, false):
		objective = data.nursery_objective
	elif GameState.knows(KEY_SPOT):
		objective = data.key_objective
	elif GameState.knows(STILL_DEAD):
		objective = data.ask_objective
	Objectives.set_objective(objective)
