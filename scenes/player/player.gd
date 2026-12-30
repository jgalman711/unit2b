class_name Player
extends CharacterBody3D
## First-person player: walk, sprint, crouch, mouse look, flashlight, and a
## raycast that finds interactables (any node with interact() and get_prompt()).
## Once he has the mirror a key uses it anywhere; it only shows while he does.
## The same goes for his wife's phone. On a call it is at his ear, its bottom
## just in view on the right, and the same key answers (PoliceCall).
## Hidden (hide_in()), he stays put and can only look round a little, use the
## phone and the flashlight; E takes him out again. Not the mirror.

const WORLD_LAYER := 1
const GROUP := &"player"
## Where he holds the mirror to look into it, and where it comes up from, seen
## from the camera.
const MIRROR_RAISED := Vector3(0.0, -0.01, -0.32)
const MIRROR_LOWERED := Vector3(0.05, -0.5, -0.4)
## Her phone at his ear on a call with it down (only its bottom shows, bottom
## right; user 2026-12-23), seen from the camera, and where it comes up from.
const PHONE_AT_EAR := Vector3(0.36, -0.06, -0.25)
const PHONE_LOWERED := Vector3(0.45, -0.45, -0.25)
const PHONE_RAISE_TIME := 0.4
## Hidden, how far he can turn his head either way, in degrees.
const HIDDEN_LOOK := 75.0

@export var walk_speed := 2.4
@export var sprint_speed := 4.4
@export var crouch_speed := 1.3
## How fast speed changes, in m/s per second.
@export var acceleration := 20.0
@export var mouse_sensitivity := 0.0022
@export var stand_height := 1.75
@export var crouch_height := 1.05
@export var stand_eye := 1.6
@export var crouch_eye := 0.9

@export_group("Breath")
## Hidden, he can hold his breath (hold_breath, Space; Act 3: she listens
## outside his hiding place, hunt.gd): this long, then he gasps for air, a noise
## this far; he can hold it again once he has his breath back.
@export var breath_time := 6.0
@export var breath_back_time := 4.0
@export var gasp_noise := 4.0
@export var gasp_text := "You gasp for air."

@export_group("Conversation")
## How fast the camera turns to the speaker; higher is faster.
@export var talk_turn_speed := 6.0
## Field of view while talking: a little closer than the normal one.
@export var talk_fov := 58.0

## False while a scene moves him: no walking, looking round or interacting.
var controls_enabled := true
var crouching := false
## On the phone to the police (PhoneView; R takes her phone up or down).
var on_call := false
## Nothing but the mirror (Q) is left to him: the end of Act 2.
var mirror_only := false
## The dispatcher waits for his answer (R answers, that night).
var _call_waiting := false
var _at_ear := false
var _ear_tween: Tween
## Where he is hiding; null = not hiding.
var hiding: HideSpot = null
var holding_breath := false
## 1 = full, 0 = out.
var breath := 1.0
var _winded := false
var sprinting := false

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _focused: Node = null
var _prompt := ""
## What he looks at while in a conversation; null when he is not in one.
var _talk_face: Node3D = null
var _reading := false
## Her phone is up in his hand (a walkable HeldView): he walks, nothing else.
var _phone_up := false
## Runs down after a conversation, so the click that ends it, or one more, does
## not start it again.
var _interact_pause := 0.0

var _normal_fov := 75.0
## Which way he faced getting in.
var _hidden_yaw := 0.0

@onready var _head: Node3D = $Head
@onready var _camera: Camera3D = $Head/Camera3D
@onready var _ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var _flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var _mirror: Node3D = $Head/Camera3D/CarriedMirror
@onready var _ear_phone: Node3D = $Head/Camera3D/CarriedPhone
@onready var _collision: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	add_to_group(GROUP)
	_ray.add_exception(self)
	_set_capsule_height(stand_height)
	_head.position.y = stand_eye
	_normal_fov = _camera.fov
	Events.conversation_started.connect(_on_conversation_started)
	Events.conversation_ended.connect(_on_conversation_ended)
	Events.letter_opened.connect(func(_letter: LetterText) -> void: _reading = true)
	Events.letter_closed.connect(func(_id: String) -> void: _put_down())
	Events.held_view_opened.connect(_on_held_view_opened)
	Events.held_view_closed.connect(_put_down)
	Events.call_started.connect(func() -> void: _set_on_call(true))
	Events.call_ended.connect(func() -> void: _set_on_call(false))
	Events.call_prompt_changed.connect(func(text: String) -> void: _call_waiting = text != "")
	Events.player_died.connect(func() -> void: _set_on_call(false))
	Events.player_died.connect(_stop_hiding)
	_capture_mouse(true)


## False while a scene, a conversation or a letter holds him, or her phone is up.
func can_act() -> bool:
	return can_walk() and not _phone_up


## Like can_act(), but true with her phone up in his hand.
func can_walk() -> bool:
	return controls_enabled and _talk_face == null and not _reading


func get_camera() -> Camera3D:
	return _camera


## True if the point is within `distance` along the floor, no more than `angle`
## degrees off the middle of the screen, and no wall is between. Closer than
## `touch` he sees it whichever way he looks.
func sees(point: Vector3, distance: float, angle: float, touch: float) -> bool:
	var to := point - _camera.global_position
	var along_floor := Vector2(to.x, to.z).length()
	if along_floor > distance:
		return false
	if along_floor > touch and rad_to_deg((-_camera.global_basis.z).angle_to(to)) > angle:
		return false
	var ray := PhysicsRayQueryParameters3D.create(_camera.global_position, point, WORLD_LAYER)
	return get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func set_flashlight(on: bool) -> void:
	_flashlight.visible = on


func is_flashlight_on() -> bool:
	return _flashlight.visible


## Brings the mirror up in front of his eyes.
func raise_mirror(seconds: float) -> void:
	_mirror.position = MIRROR_LOWERED
	_mirror.show()
	create_tween().tween_property(_mirror, "position", MIRROR_RAISED, seconds) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)


func hide_mirror() -> void:
	_mirror.hide()


func _set_on_call(on: bool) -> void:
	on_call = on
	if not on:
		_call_waiting = false


## Into a hiding place: he stays there, eyes at its height, until he leaves.
func hide_in(spot: HideSpot) -> void:
	hiding = spot
	crouching = false
	velocity = Vector3.ZERO
	_collision.disabled = true
	global_position = spot.hide_at
	var to := spot.look_at - spot.hide_at
	_hidden_yaw = atan2(-to.x, -to.z)
	rotation = Vector3(0.0, _hidden_yaw, 0.0)
	_head.rotation.x = 0.0
	_head.position.y = spot.eye
	_interact_pause = 0.3
	_prompt = spot.leave_text
	Events.interact_prompt_changed.emit(_prompt)
	Events.player_hid.emit(spot)


func leave_hiding() -> void:
	var spot := hiding
	if spot == null:
		return
	_stop_hiding()
	global_position = spot.leave_at
	Events.player_left_hiding.emit(spot)


## Out of it where he is, as when he is caught or put somewhere.
func _stop_hiding() -> void:
	if hiding == null:
		return
	hiding = null
	_collision.disabled = false
	_interact_pause = 0.3
	_prompt = ""
	Events.interact_prompt_changed.emit("")


## Puts him somewhere at once, standing still. Angles in radians.
func place(at: Vector3, yaw: float, pitch := 0.0) -> void:
	_stop_hiding()
	global_position = at
	rotation = Vector3(0.0, yaw, 0.0)
	_head.rotation.x = pitch
	velocity = Vector3.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and can_act() and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var speed := mouse_sensitivity * Settings.mouse_sensitivity
		rotate_y(-event.relative.x * speed)
		if hiding != null:
			var turned := clampf(angle_difference(_hidden_yaw, rotation.y), -deg_to_rad(HIDDEN_LOOK), deg_to_rad(HIDDEN_LOOK))
			rotation.y = _hidden_yaw + turned
		_head.rotation.x = clampf(_head.rotation.x - event.relative.y * speed,
				deg_to_rad(-85.0), deg_to_rad(85.0))
	elif event is InputEventMouseButton and event.pressed \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_capture_mouse(true)
	elif mirror_only:
		if event.is_action_pressed("use_mirror") and _has_mirror():
			Events.mirror_used.emit()
	elif _talk_face != null:
		if event.is_action_pressed("interact"):
			Dialogue.advance()
	elif on_call and can_walk() and event.is_action_pressed("use_phone"):
		# R answers when she waits for it, phone up or down; else it takes the
		# phone up or down (user 2026-12-23).
		if _call_waiting and GameState.timeline == GameState.Timeline.PAST:
			Events.call_answered.emit()
		else:
			Events.call_phone_toggled.emit()
	elif on_call and can_walk() and event.is_action_pressed("use_mirror") and _has_mirror() and hiding == null:
		# Her phone is in his right hand; the mirror does not drop the call.
		Events.mirror_used.emit()
	elif not can_act():
		return
	elif hiding != null and event.is_action_pressed("interact"):
		if _interact_pause <= 0.0:
			leave_hiding()
	elif event.is_action_pressed("interact") and _focused != null and _interact_pause <= 0.0:
		_focused.interact(self)
	elif event.is_action_pressed("use_mirror") and _has_mirror() and hiding == null:
		Events.mirror_used.emit()
	elif event.is_action_pressed("use_phone") and WifePhone.is_taken(GameState.timeline):
		Events.phone_used.emit()
	elif event.is_action_pressed("flashlight"):
		_flashlight.visible = not _flashlight.visible


func _process(delta: float) -> void:
	_interact_pause = maxf(0.0, _interact_pause - delta)
	_update_breath(delta)
	_set_ear_phone(on_call and not _phone_up)
	var weight := 1.0 - exp(-talk_turn_speed * delta)
	_camera.fov = lerpf(_camera.fov, _normal_fov if _talk_face == null else talk_fov, weight)
	if _talk_face != null:
		_turn_to(_talk_face.global_position, weight)


func _physics_process(delta: float) -> void:
	if hiding != null:
		return
	if not is_on_floor():
		velocity.y -= _gravity * delta
	_update_crouch(delta)

	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back") \
			if can_walk() else Vector2.ZERO
	var direction := (transform.basis * Vector3(input.x, 0.0, input.y)).normalized()
	sprinting = Input.is_action_pressed("sprint") and not crouching and input.y < 0.0
	var speed := crouch_speed if crouching else (sprint_speed if sprinting else walk_speed)
	velocity.x = move_toward(velocity.x, direction.x * speed, acceleration * delta)
	velocity.z = move_toward(velocity.z, direction.z * speed, acceleration * delta)
	move_and_slide()

	_update_focus()


func _update_breath(delta: float) -> void:
	var was := breath
	var was_holding := holding_breath
	holding_breath = hiding != null and can_act() and not _winded and Input.is_action_pressed("hold_breath")
	if holding_breath:
		breath = maxf(0.0, breath - delta / breath_time)
		if breath <= 0.0:
			holding_breath = false
			_winded = true
			Events.noise_made.emit(global_position, gasp_noise)
			Events.message_shown.emit(gasp_text)
	else:
		breath = minf(1.0, breath + delta / breath_back_time)
		if breath >= 1.0:
			_winded = false
	if breath != was or holding_breath != was_holding:
		Events.breath_changed.emit(breath, holding_breath)


## In the intro he has it too, but that one is the intro's own.
func _has_mirror() -> bool:
	return GameState.get_flag(AncientMirror.TAKEN_FLAG, false) \
			and not GameState.get_flag(LabelledProp.SILENT_FLAG, false)


func _update_crouch(delta: float) -> void:
	if Input.is_action_pressed("crouch") and can_walk():
		crouching = true
	elif crouching and _can_stand():
		crouching = false
	var shape := _collision.shape as CapsuleShape3D
	var target_height := crouch_height if crouching else stand_height
	if not is_equal_approx(shape.height, target_height):
		_set_capsule_height(move_toward(shape.height, target_height, delta * 4.0))
	var target_eye := crouch_eye if crouching else stand_eye
	_head.position.y = lerpf(_head.position.y, target_eye, 1.0 - exp(-12.0 * delta))


func _can_stand() -> bool:
	var shape := _collision.shape as CapsuleShape3D
	var rise := stand_height - shape.height + 0.05
	return not test_move(global_transform, Vector3.UP * rise)


func _set_capsule_height(h: float) -> void:
	var shape := _collision.shape as CapsuleShape3D
	shape.height = h
	_collision.position.y = h / 2.0


func _update_focus() -> void:
	_focused = _find_interactable(_ray.get_collider() if can_act() and _ray.is_colliding() else null)
	var prompt: String = _focused.get_prompt() if _focused != null else ""
	if prompt != _prompt:
		_prompt = prompt
		Events.interact_prompt_changed.emit(prompt)


## The collider, or one of its parents, that can be interacted with.
static func _find_interactable(node: Object) -> Node:
	var n := node as Node
	for i in 3:
		if n == null:
			return null
		if n.has_method("interact") and n.has_method("get_prompt"):
			return n
		n = n.get_parent()
	return null


## Turns his view part of the way (0 to 1) toward a point.
func _turn_to(point: Vector3, weight: float) -> void:
	var to := point - _camera.global_position
	rotation.y = lerp_angle(rotation.y, atan2(-to.x, -to.z), weight)
	_head.rotation.x = lerpf(_head.rotation.x, atan2(to.y, Vector2(to.x, to.z).length()), weight)


## What he is looking at and could use; null = nothing.
func focused() -> Node:
	return _focused


## Held, his view turned toward `target`, as in a conversation (cutscenes).
## null lets him go.
func watch(target: Node3D) -> void:
	_talk_face = target
	if target == null:
		_interact_pause = 0.4


func _on_conversation_started(face: Node3D) -> void:
	_talk_face = face


func _on_conversation_ended() -> void:
	_talk_face = null
	_interact_pause = 0.4


func _on_held_view_opened(walkable: bool) -> void:
	if walkable:
		_phone_up = true
	else:
		_reading = true


## On the call with her phone down, it is at his ear (it comes up there from
## below); when the call ends or he looks at it, it goes.
func _set_ear_phone(at_ear: bool) -> void:
	if at_ear == _at_ear:
		return
	_at_ear = at_ear
	if _ear_tween != null:
		_ear_tween.kill()
	if at_ear:
		_ear_phone.position = PHONE_LOWERED
		_ear_phone.show()
		_ear_tween = create_tween()
		_ear_tween.tween_property(_ear_phone, "position", PHONE_AT_EAR, PHONE_RAISE_TIME) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	else:
		# Up in his hand it shows at once; down, it drops out of view.
		if _phone_up:
			_ear_phone.hide()
			return
		_ear_tween = create_tween()
		_ear_tween.tween_property(_ear_phone, "position", PHONE_LOWERED, PHONE_RAISE_TIME) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
		_ear_tween.tween_callback(_ear_phone.hide)


func _put_down() -> void:
	_reading = false
	_phone_up = false
	_interact_pause = 0.4


func _capture_mouse(capture: bool) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if capture else Input.MOUSE_MODE_VISIBLE
