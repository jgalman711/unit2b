class_name NoiseMaker
extends StaticBody3D
## Something he can set off to draw her away (Act 3, user 2026-12-30: she guards
## the front door; he lures her off with noise): the alarm clock in the
## bedroom, the kitchen tap. Used, it starts after `delay` seconds and makes a
## noise she hears (Events.noise_made, `radius` metres, through walls) every
## `interval` seconds, for `duration` seconds or, with 0, until it is turned
## off. She goes to look and turns it off (hunt.gd `_silence()`, from
## `stand_at()`); he can turn it off too. Not lasting state: a checkpoint loads
## it quiet. Graybox: a box of `size`, its mesh made here.

const GROUP := &"noise_makers"

@export var label := "Alarm clock"
@export var start_prompt := "Set the alarm"
@export var stop_prompt := "Turn it off"
## Said as it starts making its noise (a caption, sound speaker).
@export var caption: DialogueSequence
@export var delay := 5.0
@export var duration := 10.0
@export var interval := 1.0
@export var radius := 9.0
## Where she stands to turn it off, from its position (no turn).
@export var stand_offset := Vector3(-0.5, 0.0, 0.0)
@export var size := Vector3(0.12, 0.1, 0.06)
@export var colour := Color(0.25, 0.45, 0.9)

## Below 0 = not set.
var _starts_in := -1.0
var _sounding := false
var _left := 0.0
var _next_noise := 0.0


func _ready() -> void:
	add_to_group(GROUP)
	collision_layer = 2
	collision_mask = 0
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = colour
	box.material = material
	mesh.mesh = box
	mesh.position.y = size.y / 2.0
	add_child(mesh)
	var shape := CollisionShape3D.new()
	var collider := BoxShape3D.new()
	collider.size = size + Vector3(0.1, 0.1, 0.1)
	shape.shape = collider
	shape.position.y = size.y / 2.0
	add_child(shape)


func get_prompt() -> String:
	return stop_prompt if is_set() else start_prompt


func interact(_player: Node) -> void:
	if is_set():
		silence()
	else:
		_starts_in = delay


## Set off, waiting to start, or making its noise.
func is_set() -> bool:
	return _starts_in >= 0.0 or _sounding


func is_sounding() -> bool:
	return _sounding


func silence() -> void:
	_starts_in = -1.0
	_sounding = false


func stand_at() -> Vector3:
	return Vector3(global_position.x, 0.0, global_position.z) + stand_offset


func _physics_process(delta: float) -> void:
	if _starts_in >= 0.0:
		_starts_in -= delta
		if _starts_in < 0.0:
			_starts_in = -1.0
			_sounding = true
			_left = duration
			_next_noise = 0.0
			if caption != null:
				Dialogue.play(caption)
	if not _sounding:
		return
	_next_noise -= delta
	if _next_noise <= 0.0:
		_next_noise = interval
		Events.noise_made.emit(global_position, radius)
	if duration > 0.0:
		_left -= delta
		if _left <= 0.0:
			_sounding = false
