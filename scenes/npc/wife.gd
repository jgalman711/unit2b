class_name Wife
extends CharacterBody3D
## Placeholder for the wife: a standing figure. Talking to her gives him options
## to pick from (`topics`) or, without those, has her conversations in turn. Her
## routine comes in M4.

const TURN_TIME := 0.5
const WALK_SPEED := 1.5
const DOOR_TIME := 0.6
## She has left the unit that night, for good.
const LEFT_FLAG := "wife_left"
const FRONT_DOOR_FLAG := "front_door_open"

## Reached the last marker given to walk().
signal arrived

## What he can ask her. Used instead of `dialogues`.
@export var topics: DialogueTopics
## Played one per interaction, in order.
@export var dialogues: Array[DialogueSequence] = []
## After the last one: true repeats it, false starts again from the first.
@export var repeat_last := false
@export_group("Leaving")
## The conversation that makes her go, and the way: a node with a marker for each
## corner. She opens the front door at the one called "Door".
@export var leaving_lines: DialogueSequence
@export var way_out: Node3D

var _next := 0
var _player: Node3D = null
## The markers she still has to pass, and how long she waits first.
var _way: Array[Node] = []
var _wait := 0.0
## Walking out of the unit (leaving_lines), rather than somewhere in it.
var _leaving := false

## Where the player looks while they talk.
@onready var _face: Marker3D = $Face


func _ready() -> void:
	_update_left()
	Events.flag_changed.connect(func(flag_name: String, _value: Variant) -> void:
		if flag_name == LEFT_FLAG:
			_update_left())
	Events.dialogue_finished.connect(_on_dialogue_finished)


## Walks out, waiting for the player if he is in her way.
func _physics_process(delta: float) -> void:
	_wait = maxf(0.0, _wait - delta)
	if _way.is_empty() or _wait > 0.0:
		return
	var to: Vector3 = _way[0].global_position - global_position
	to.y = 0.0
	var direction := to.normalized()
	if _player != null:
		var player_at := _player.global_position - global_position
		if player_at.length() < 0.7 and direction.dot(player_at.normalized()) > 0.85:
			return
	global_position += direction * minf(WALK_SPEED * delta, to.length())
	global_rotation.y = lerp_angle(global_rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-8.0 * delta))
	if to.length() > 0.05:
		return
	var passed: Node = _way.pop_front()
	if passed.name == "Door":
		GameState.set_flag(FRONT_DOOR_FLAG, true)
		_wait = DOOR_TIME
	elif _way.is_empty() and _leaving:
		GameState.set_flag(FRONT_DOOR_FLAG, false)
		GameState.set_flag(LEFT_FLAG, true)
	elif _way.is_empty():
		arrived.emit()


func get_prompt() -> String:
	if topics == null and dialogues.is_empty():
		return ""  # nothing more to say to her
	return "" if Dialogue.in_conversation() or not _way.is_empty() else "Talk"


func interact(player: Node) -> void:
	if get_prompt() == "":
		return
	if topics != null:
		_turn_to(player as Node3D)
		Dialogue.talk(topics, _face)
		return
	if dialogues.is_empty():
		return
	_turn_to(player as Node3D)
	Dialogue.converse(dialogues[_next], _face)
	if _next + 1 < dialogues.size():
		_next += 1
	elif not repeat_last:
		_next = 0


## Her conversations from now on, from the first, the last one repeated.
func set_dialogues(list: Array[DialogueSequence]) -> void:
	topics = null
	dialogues = list
	repeat_last = true
	_next = 0


## Walks past `markers` in order, straight through anything, then `arrived`.
func walk(markers: Array[Node]) -> void:
	_leaving = false
	_way = markers.duplicate()
	_wait = 0.0


func is_walking() -> bool:
	return not _way.is_empty()


## Turns to face `target` (or the way of a point when it is a Vector3).
func face(target: Variant) -> void:
	var at: Vector3 = target if target is Vector3 else (target as Node3D).global_position
	var to := at - global_position
	if Vector2(to.x, to.z).length() < 0.01:
		return
	global_rotation.y = atan2(-to.x, -to.z)


## Has one particular conversation with her, for a story beat.
func converse(sequence: DialogueSequence, player: Node3D) -> void:
	_turn_to(player)
	Dialogue.converse(sequence, _face)


func _on_dialogue_finished(id: String) -> void:
	if leaving_lines != null and id == leaving_lines.id and not GameState.get_flag(LEFT_FLAG, false):
		_leaving = true
		_way = way_out.get_children()
		_wait = TURN_TIME


func _update_left() -> void:
	var left: bool = GameState.get_flag(LEFT_FLAG, false)
	visible = not left
	$CollisionShape3D.set_deferred("disabled", left)


func _turn_to(target: Node3D) -> void:
	_player = target
	var to := target.global_position - global_position
	var yaw := rotation.y + angle_difference(global_rotation.y, atan2(-to.x, -to.z))
	create_tween().tween_property(self, "rotation:y", yaw, TURN_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
