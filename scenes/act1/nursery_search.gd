class_name NurserySearch
extends Node3D
## Act 1, from his return on: locking the door has not saved her. Seeing her
## still dead on the sofa he says nothing (user, 2026-12-21). If he locks the balcony windows too, the neighbor's note tells
## him where she would be safe. He sends her there, the power goes out, and Act 1
## is over: main.gd starts Act 2 then. The nursery stays locked in this part.
##
## He can travel whenever he likes, so this part runs on in both timelines. The
## objective stays the same for as long as she is dead.

## Knowledge, in the order he gains it. `needs` and `learns` in
## dialogue/topics/wife_past.tres use the first.
const STILL_DEAD := "still_dead_known"

@export var data: NurserySearchData

var _player: Player
var _face: Node3D
var _wife_left := false
## Seconds in the past until the power goes out; below 0 = not counting.
var _power_cut_in := -1.0


## `face` is the point on her body the camera turns to.
func begin(player: Player, face: Node3D) -> void:
	_player = player
	_face = face
	Events.flag_changed.connect(_on_flag_changed)
	Events.learned.connect(_on_learned)
	Objectives.set_objective(data.objective)
	if GameState.knows(CeilingHatch.ACT2_KNOWN):
		Objectives.set_sub(data.catch_objective)


func _on_learned(key: String) -> void:
	if key == CeilingHatch.ACT2_KNOWN:
		Objectives.set_sub(data.catch_objective)


## Only runs on in the past: that night stands still while he is away.
func _process(delta: float) -> void:
	if _power_cut_in < 0.0 or GameState.timeline != GameState.Timeline.PAST:
		return
	_power_cut_in -= delta
	if _power_cut_in < 0.0:
		Events.power_cut.emit()  # Act 2: main.gd moves on to the break-in


func _physics_process(_delta: float) -> void:
	# Once she has left, she lies elsewhere in the present (Aftermath).
	if _player != null and GameState.timeline == GameState.Timeline.PRESENT and _player.can_act() \
			and _face.is_visible_in_tree() \
			and _player.sees(_face.global_position, data.notice_distance, data.notice_angle, data.touch_distance):
		set_physics_process(false)
		GameState.learn(STILL_DEAD)


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == Wife.LEFT_FLAG and value == true and not _wife_left:
		_wife_left = true
		_power_cut_in = data.power_cut_delay
