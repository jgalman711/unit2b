class_name NurserySearch
extends Node3D
## Act 1, from his return on: locking the door has not saved her; she lies
## somewhere else. He goes back and asks her where the nursery key is, gets it in
## the present from the nightstand, and finds the password of the box in the
## nursery.
##
## On the side: if he locks the balcony window too, the neighbor's note tells him
## where she would be safe. He sends her there, the power goes out, and Act 1 is
## over. He can do that before or after the nursery.
##
## He can travel whenever he likes, so this part runs on in both timelines and the
## objective follows what he knows and has.

## Knowledge, in the order he gains it. `needs` and `learns` in
## dialogue/topics/wife_past.tres use the first two.
const STILL_DEAD := "still_dead_known"
const KEY_SPOT := "key_spot_known"
const PASSWORD := "box_password_known"
## He has read the neighbor's note (present_overlay.tscn).
const NEIGHBOR := "neighbor_note_known"

@export var data: NurserySearchData

var _player: Player
var _face: Node3D
var _in_nursery := false
var _wife_left := false
## Seconds in the past until the power goes out; below 0 = not counting.
var _power_cut_in := -1.0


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


## Only runs on in the past: that night stands still while he is away.
func _process(delta: float) -> void:
	if _power_cut_in < 0.0 or GameState.timeline != GameState.Timeline.PAST:
		return
	_power_cut_in -= delta
	if _power_cut_in < 0.0:
		Events.power_cut.emit()
		Events.message_shown.emit(data.act_over)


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


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == Wife.LEFT_FLAG and value == true and not _wife_left:
		_wife_left = true
		_power_cut_in = data.power_cut_delay
		_show_objective()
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
	if GameState.get_flag(Wife.LEFT_FLAG, false):
		Objectives.finish()
		return
	var objective := data.check_objective
	if GameState.knows(NEIGHBOR):
		objective = data.neighbor_objective
	elif GameState.knows(PASSWORD):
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
