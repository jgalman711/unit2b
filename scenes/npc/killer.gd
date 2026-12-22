class_name Killer
extends CharacterBody3D
## Placeholder for the killer: a standing figure. He shows up and walks where he
## is sent (Act 2: the break-in, scenes/act2/break_in.gd; the hunt,
## scenes/act2/hunt.gd), kneels, raises his blade, and runs after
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
## His right arm, hanging from the shoulder; degrees raised forward with the blade.
const SHOULDER := Vector3(0.33, 1.613, 0.0)
const ARM_LENGTH := 0.768
const RAISED_DEG := 160.0
const RAISE_TIME := 0.5

## Off = not there yet: not drawn, not solid.
@export var present_at_start := true

## The points he still has to pass.
var _way: Array[Vector3] = []
var _player: Node3D = null
var _walk_speed := WALK_SPEED
var _blade_raised := false
## Running: where to, and how fast; below 0 = not running.
var _run_to := Vector3.ZERO
var _run_speed := -1.0
var _arm_deg := 0.0
var _arm_tween: Tween

@onready var _figure: Node3D = $Figure
@onready var _arm: Node3D = $Figure/ArmR
@onready var _blade: Node3D = $Figure/ArmR/Blade


func _ready() -> void:
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	_set_there(present_at_start)


## He is there now, standing at `at`.
func appear(at: Vector3) -> void:
	global_position = at
	_set_there(true)


## Walks to each point in turn, waiting if the player is in his way. Faster
## than WALK_SPEED he hurries, still straight through anything.
func walk(points: Array[Vector3], player: Node3D = null, speed := WALK_SPEED) -> void:
	_run_speed = -1.0
	_walk_speed = speed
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


## Ready to strike, or the arm down again and the blade put away.
func raise_blade(up: bool) -> void:
	if up == is_blade_raised():
		return
	if _arm_tween:
		_arm_tween.kill()
	_blade.visible = true
	_arm_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_arm_tween.tween_method(_set_arm, _arm_deg, RAISED_DEG if up else 0.0, RAISE_TIME)
	if not up:
		_arm_tween.tween_callback(_blade.hide)
	_blade_raised = up


func is_blade_raised() -> bool:
	return _blade_raised


func _set_arm(degrees: float) -> void:
	_arm_deg = degrees
	var angle := deg_to_rad(degrees)
	_arm.rotation.x = angle
	_arm.position = SHOULDER + Vector3(0.0, -cos(angle), -sin(angle)) * ARM_LENGTH / 2.0


## Dead: he drops to the floor on his side (end of Act 2), no longer solid.
func fall(time := 0.6) -> void:
	stop()
	kneel(false)
	raise_blade(false)
	$CollisionShape3D.disabled = true
	$Label.visible = false
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).set_parallel()
	tween.tween_property(_figure, "rotation:z", PI / 2.0, time).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tween.tween_property(_figure, "position:y", 0.2, time)
	await tween.finished


func face(point: Vector3) -> void:
	var to := point - global_position
	global_rotation.y = atan2(-to.x, -to.z)


func _physics_process(delta: float) -> void:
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
	global_position += direction * minf(_walk_speed * delta, to.length())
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
