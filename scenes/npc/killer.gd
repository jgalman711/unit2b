class_name Killer
extends CharacterBody3D
## Placeholder for the killer: a standing figure. For now he only shows up and
## walks where he is sent (Act 2's break-in, scenes/act2/break_in.gd);
## searching, chasing and killing come with M5.

## He has reached the last point he was sent to.
signal arrived

const WALK_SPEED := 1.3

## Off = not there yet: not drawn, not solid.
@export var present_at_start := true

## The points he still has to pass.
var _way: Array[Vector3] = []
var _player: Node3D = null


func _ready() -> void:
	_set_there(present_at_start)


## He is there now, standing at `at`.
func appear(at: Vector3) -> void:
	global_position = at
	_set_there(true)


## Walks to each point in turn, waiting if the player is in his way.
func walk(points: Array[Vector3], player: Node3D = null) -> void:
	_way = points.duplicate()
	_player = player


func is_walking() -> bool:
	return not _way.is_empty()


func face(point: Vector3) -> void:
	var to := point - global_position
	global_rotation.y = atan2(-to.x, -to.z)


func _physics_process(delta: float) -> void:
	if _way.is_empty():
		return
	var to: Vector3 = _way[0] - global_position
	to.y = 0.0
	var direction := to.normalized()
	if _player != null:
		var player_at := _player.global_position - global_position
		player_at.y = 0.0
		if player_at.length() < 0.7 and direction.dot(player_at.normalized()) > 0.85:
			return
	global_position += direction * minf(WALK_SPEED * delta, to.length())
	if to.length() > 0.01:
		global_rotation.y = lerp_angle(global_rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-8.0 * delta))
	if to.length() > 0.05:
		return
	_way.pop_front()
	if _way.is_empty():
		arrived.emit()


func _set_there(there: bool) -> void:
	visible = there
	$CollisionShape3D.disabled = not there
