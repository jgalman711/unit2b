class_name Killer
extends CharacterBody3D
## Placeholder for the killer: a standing figure. He shows up and walks where he
## is sent (Act 2: the break-in, scenes/act2/break_in.gd; the hunt,
## scenes/act2/hunt.gd), kneels, stands still for a while, and runs after
## someone. What he does and when is up to those scripts.
##
## Walking goes straight from point to point through anything, so the points
## must leave him a clear way. Running collides with the walls and slides along
## them.

## He has reached the last point he was sent to.
signal arrived

const WALK_SPEED := 1.3
## Above his feet.
const EYE_HEIGHT := 1.7
const KNEEL_DROP := 0.5

## Off = not there yet: not drawn, not solid.
@export var present_at_start := true

## The points he still has to pass.
var _way: Array[Vector3] = []
var _player: Node3D = null
## Running: where to, and how fast; below 0 = not running.
var _run_to := Vector3.ZERO
var _run_speed := -1.0
## Seconds left standing still.
var _hold := 0.0

@onready var _figure: Node3D = $Figure


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	_set_there(present_at_start)


## He is there now, standing at `at`.
func appear(at: Vector3) -> void:
	global_position = at
	_set_there(true)


## Walks to each point in turn, waiting if the player is in his way.
func walk(points: Array[Vector3], player: Node3D = null) -> void:
	_run_speed = -1.0
	_way = points.duplicate()
	_player = player


## Runs towards `point` until sent elsewhere; call again to change where.
func run_to(point: Vector3, speed: float) -> void:
	_way.clear()
	_run_to = point
	_run_speed = speed


func stop() -> void:
	_way.clear()
	_run_speed = -1.0
	velocity = Vector3.ZERO


## Stands still for `seconds`, then goes on with what he was doing.
func hold(seconds: float) -> void:
	_hold = maxf(_hold, seconds)


func is_walking() -> bool:
	return not _way.is_empty()


func is_running() -> bool:
	return _run_speed >= 0.0


func eyes() -> Vector3:
	return global_position + Vector3.UP * (EYE_HEIGHT - (KNEEL_DROP if is_kneeling() else 0.0))


func kneel(down: bool) -> void:
	_figure.position.y = -KNEEL_DROP if down else 0.0


func is_kneeling() -> bool:
	return _figure.position.y < 0.0


func face(point: Vector3) -> void:
	var to := point - global_position
	global_rotation.y = atan2(-to.x, -to.z)


func _physics_process(delta: float) -> void:
	if _hold > 0.0:
		_hold -= delta
		return
	if is_running():
		_run(delta)
		return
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
	_turn(direction, delta)
	if to.length() > 0.05:
		return
	_way.pop_front()
	if _way.is_empty():
		arrived.emit()


func _run(delta: float) -> void:
	var to := _run_to - global_position
	to.y = 0.0
	if to.length() < 0.1:
		velocity = Vector3.ZERO
		return
	var direction := to.normalized()
	velocity = direction * minf(_run_speed, to.length() / delta)
	move_and_slide()
	global_position.y = 0.0
	_turn(direction, delta)


func _turn(direction: Vector3, delta: float) -> void:
	global_rotation.y = lerp_angle(global_rotation.y, atan2(-direction.x, -direction.z), 1.0 - exp(-8.0 * delta))


func _set_there(there: bool) -> void:
	visible = there
	$CollisionShape3D.disabled = not there
