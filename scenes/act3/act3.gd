class_name Act3
extends Node
## Act 3, the conclusion (user, 2026-12-23; the lore bible's step 11). He wakes
## on the sofa in the present, light coming in, his wife in the kitchen, alive,
## watching him. He wakes without the mirror: it is on the nursery crib. Talking
## to her is plain conversations, no options (user 2026-12-24): glad she is
## alive; once he has found the front door locked, what is the code? "Not after
## what you said to me that day": he has to find the mirror (his objective). With
## it he goes to the day after that night, where he sits beside her on the sofa
## while she watches TV. Its front door is locked; before he has talked to her he
## will not leave without it. Talking to her there he learns who she is and lets
## slip that he wants to get away from her. She gets up, asks him to check the pot
## she has on, goes into the master bedroom with her phone (the locksmith: a
## keypad for the front door, and its code) and locks herself in. Once he has
## checked it she stands at the front door, blocking it; the bedroom is open
## again and her phone lies on the nightstand (user 2026-12-24). He knows its
## passcode: in her messages is the code. From then on, when he is in a room, she
## peeks in at him round the doorway, and is gone back to the door when he looks
## again. To come back he has to find the mirror there too, on the nursery crib. In the present the code opens the front door's keypad: the corridor,
## then a blow from behind (she is there), black, and the end.
##
## The present and the past here are their own overlays
## (act3_present.tscn, act3_past.tscn), which main.gd swaps in.

## Set (that day, so in both) for the whole act: the unit has power.
const ACT_FLAG := "act3"
## He has let her see he wants to get away from her.
const LEAVING_FLAG := "leaving_told"
## The game is over.
const END_FLAG := "game_ended"
const FRONT_DOOR := "front_door"
## He has tried the front door in the present: it is locked.
const DOOR_TRIED := "act3_door_tried"
## He has heard her greet him in the present.
const GREETED := "act3_greeted"
## She has told him it is what he said that day: he has thought of it.
const THAT_DAY := "act3_that_day_known"
## That day, she has left her phone on the nightstand (shows there from then on).
const PHONE_LEFT_FLAG := "act3_phone_left"
## That day, she is shut in the master bedroom (Door.past_locked_flag, and its
## balcony window's latch).
const MASTER_LOCKED := "act3_master_locked"
## The switch she turns on as she shuts herself in the bedroom.
const BEDROOM_LIGHT := "bedroom light"
const MASTER_DOOR := "master_door"
const MASTER_WINDOW := "master_slider"
## The rooms she peeks into, as condo_layout.gd names them.
const PEEK_ROOMS := ["Nursery", "Bathroom", "Master bedroom"]
## Her head, from her feet, when she stands straight.
const HEAD_HEIGHT := 1.5
## How long she takes to pull back out of sight.
const PULL_BACK_TIME := 0.25

const Layout := preload("res://scenes/condo/condo_layout.gd")

## SITTING beside him on the sofa; TO_ROOM after their talk; IN_ROOM in the
## master bedroom (locked in once he is out of it); AT_DOOR at the front door.
enum Step { SITTING, TO_ROOM, IN_ROOM, AT_DOOR }

@export var data: Act3Data

var _player: Player
var _present: Node3D
var _past: Node3D
var _been_past := false
var _step := Step.SITTING
var _shell: Node3D
## He has checked the pot since she asked.
var _pot_checked := false
## Her bedroom window was latched before she locked herself in.
var _window_was_locked := false
## Peeking: the room he is in, whether she has peeked in this visit, past seconds
## until she does, the spot she peeks from (null = at the door), how long he has
## seen her there, and her pulling back.
var _visit_room := ""
var _peeked := false
var _peek_timer := 0.0
var _peek_spot: Node3D = null
var _seen_time := 0.0
var _pulling := false
var _light: ColorRect
var _ended := false
var _black: ColorRect
var _end_label: Label


func begin(player: Player, present: Node3D, past: Node3D, shell: Node3D) -> void:
	_player = player
	_present = present
	_past = past
	_shell = shell
	# The front door: in the present locked by its keypad until the code is in
	# (that day its own lock holds it, Door.lock_flag).
	for door in shell.get_children():
		if door is Door and door.door_id == FRONT_DOOR:
			door.unlock_flag = DoorKeypad.UNLOCKED_FLAG
			door.past_lock_unseen = true
			door.tried_locked.connect(_on_door_tried)
	var keypad: DoorKeypad = _present.get_node("Keypad")
	keypad.code = data.door_code
	keypad.used.connect(_on_door_tried)
	Events.flag_changed.connect(func(flag_name: String, value: Variant) -> void:
		if flag_name == FRONT_DOOR + "_open" and value == true and GameState.timeline == GameState.Timeline.PRESENT:
			_end()
		elif flag_name == AncientMirror.TAKEN_FLAG and value == true and Objectives.current == data.find_mirror_text:
			Objectives.finish()
		elif flag_name == PHONE_LEFT_FLAG:
			_update_phone())
	_update_phone()
	_build_end_screen()
	(_door(MASTER_DOOR) as Door).past_locked_flag = MASTER_LOCKED
	var pot: SignalProp = _past.get_node("Pot")
	pot.message = data.pot_message
	pot.used.connect(_on_pot_checked)
	var wife := _past_wife()
	wife.set_dialogues([data.day_after_lines])
	wife.arrived.connect(_on_arrived_at)
	_sit(wife)
	_present_talk()
	Events.dialogue_finished.connect(_on_dialogue_finished)
	_player.hide_in(_present.get_node("Seat"))
	_open_on_light()


## main.gd, once he has travelled: the first time in the past he is beside her
## on the sofa.
func on_arrived(timeline: GameState.Timeline) -> void:
	if timeline == GameState.Timeline.PAST and not _been_past:
		_been_past = true
		_player.hide_in(_past.get_node("Seat"))


func step() -> Step:
	return _step


func has_ended() -> bool:
	return _ended


func _process(delta: float) -> void:
	if get_tree().paused:
		return
	if _ended:
		return
	if GameState.timeline == GameState.Timeline.PRESENT:
		_watch(_present_wife(), delta)
		return
	match _step:
		Step.IN_ROOM:
			if not GameState.get_flag(MASTER_LOCKED, false):
				if _clear_of_bedroom():
					_lock_in()
			elif _pot_checked and not _seen(_past.get_node("AtDoor").global_position + Vector3.UP * HEAD_HEIGHT):
				_to_door()
		Step.AT_DOOR:
			if _peek_spot == null and not _pulling:
				_watch(_past_wife(), delta)
			_peek(delta)


## She keeps him in sight, turning where she stands (or sits).
func _watch(wife: Wife, delta: float) -> void:
	if wife.is_walking() or Dialogue.in_conversation():
		return
	var to := _player.global_position - wife.global_position
	var yaw := atan2(-to.x, -to.z)
	wife.global_rotation.y = lerp_angle(wife.global_rotation.y, yaw, 1.0 - exp(-data.watch_turn * delta))


## What she says in the present, in turn: her greeting first (until he has
## heard it), then once he has tried the front door, the code. After that
## nothing: she is not to be talked to any more (user 2026-12-24).
func _present_talk() -> void:
	var lines: Array[DialogueSequence] = []
	if GameState.knows(THAT_DAY):
		_present_wife().set_dialogues(lines)
		return
	if not GameState.knows(GREETED):
		lines.append(data.present_lines)
	lines.append(data.mirror_hint_lines if GameState.knows(DOOR_TRIED) else data.present_again_lines)
	_present_wife().set_dialogues(lines)


func _on_dialogue_finished(id: String) -> void:
	if data.present_lines != null and id == data.present_lines.id:
		GameState.learn(GREETED)
		return
	if data.mirror_hint_lines != null and id == data.mirror_hint_lines.id:
		_think_of_that_day()
		return
	if data.day_after_lines == null or id != data.day_after_lines.id or GameState.get_flag(LEAVING_FLAG, false):
		return
	GameState.set_flag(LEAVING_FLAG, true)
	# She gets up and goes to the master bedroom, her phone in her hand, asking
	# him on her way to check the pot.
	var wife := _past_wife()
	wife.set_dialogues([])  # nothing more to say to her (user 2026-12-24)
	_step = Step.TO_ROOM
	_stand(wife)
	_hand_phone(true)
	var way: Array[Node] = []
	way.assign(_past.get_node("BedroomWay").get_children())
	wife.walk(way)
	if data.pot_lines != null:
		Dialogue.play(data.pot_lines)


## What did he say that day? Said in passing, the first time only; after it the
## objective, unless he has the mirror already.
func _think_of_that_day() -> void:
	if GameState.knows(THAT_DAY):
		return
	GameState.learn(THAT_DAY)
	_present_talk()
	if data.that_day_lines != null:
		Dialogue.play(data.that_day_lines)
		var time := 0.0
		for line in data.that_day_lines.lines:
			time += Dialogue.line_time(line)
		await get_tree().create_timer(time, false).timeout
	if not GameState.get_flag(AncientMirror.TAKEN_FLAG, false):
		Objectives.set_objective(data.find_mirror_text)


## He tried to get out: in the present the door or its keypad; that day the door,
## which he does not find locked but will not leave by: not before he has talked
## to her, then not before he has checked the pot for her; once she is at the
## door she is in his way.
func _on_door_tried() -> void:
	if GameState.timeline == GameState.Timeline.PAST:
		var lines: DialogueSequence = data.leave_first_lines
		if GameState.get_flag(LEAVING_FLAG, false):
			lines = data.watch_pot_lines if not _pot_checked else null
		if lines != null:
			Dialogue.play(lines)
		return
	if not GameState.knows(DOOR_TRIED):
		GameState.learn(DOOR_TRIED)
		_present_talk()


func _on_arrived_at() -> void:
	if _step == Step.TO_ROOM:
		_step = Step.IN_ROOM


## The pot, once she has asked him to check it.
func _on_pot_checked() -> void:
	if GameState.get_flag(LEAVING_FLAG, false):
		_pot_checked = true


## Not in the master bedroom, nor in its doorway or by its balcony window: she
## can shut herself in.
func _clear_of_bedroom() -> bool:
	var at := _player.global_position
	if _room_of(at) == "Master bedroom":
		return false
	if at.distance_to((_door(MASTER_DOOR) as Door).centre()) < 1.2:
		return false
	return Vector2(at.x, at.z).distance_to(Vector2(12.0, 2.3)) > 1.8


## She shuts the bedroom door and its window and locks both, and is at the
## nightstand with her phone.
func _lock_in() -> void:
	_window_was_locked = EntryWindow.is_window_locked(MASTER_WINDOW)
	GameState.set_flag(MASTER_LOCKED, true)
	GameState.set_flag(MASTER_DOOR + "_open", false)
	GameState.set_flag(MASTER_WINDOW + "_open", false)
	GameState.set_flag(MASTER_WINDOW + "_locked", true)
	var light := LightSwitch.named(get_tree(), BEDROOM_LIGHT)
	if light != null:
		light.set_on(GameState.Timeline.PAST, true)
	var wife := _past_wife()
	wife.global_position = _past.get_node("InBedroom").global_position
	wife.face(_past.get_node("Phone"))


## He has checked the pot: she is at the front door, blocking it; the bedroom is
## open again, her phone left on the nightstand.
func _to_door() -> void:
	_step = Step.AT_DOOR
	_hand_phone(false)
	GameState.set_flag(PHONE_LEFT_FLAG, true)
	GameState.set_flag(MASTER_LOCKED, false)
	GameState.set_flag(MASTER_WINDOW + "_locked", _window_was_locked)
	_place_at_door()


func _place_at_door() -> void:
	var wife := _past_wife()
	wife.global_position = _past.get_node("AtDoor").global_position
	wife.global_rotation.y = 0.0  # facing into the unit
	_lean(0.0)
	wife.get_node("Label").visible = true
	wife.get_node("CollisionShape3D").set_deferred("disabled", false)


## In a room with its door open, she peeks in at him round the doorway once a
## visit, when he is not looking that way; seen for a moment, she pulls back, and
## is at the front door again.
func _peek(delta: float) -> void:
	if _pulling:
		return
	var room := _room_of(_player.global_position)
	if _peek_spot != null:
		var head := _head_of(_peek_spot)
		var near := Vector2(head.x - _player.global_position.x, head.z - _player.global_position.z).length() < 1.5
		if room != _visit_room or near:
			_pull_back()
			return
		if _seen(head):
			_seen_time += delta
		_peek_timer += delta
		if _seen_time >= data.peek_hold or _peek_timer >= data.peek_max:
			_pull_back()
		return
	if room != _visit_room:
		_visit_room = room
		_peeked = false
		_peek_timer = data.peek_delay
	if room == "" or _peeked or Dialogue.in_conversation():
		return
	_peek_timer -= delta
	if _peek_timer > 0.0:
		return
	var spot: Node3D = _past.get_node("Peeks/" + room.replace(" ", ""))
	if not (_door(spot.get_meta("door")) as Door).is_open() or _seen(_head_of(spot)):
		return
	_peeked = true
	_peek_spot = spot
	_seen_time = 0.0
	_peek_timer = 0.0
	var wife := _past_wife()
	wife.global_position = spot.global_position
	wife.global_rotation.y = spot.global_rotation.y
	_lean(data.peek_lean)
	wife.get_node("Label").visible = false
	wife.get_node("CollisionShape3D").set_deferred("disabled", true)


func _pull_back() -> void:
	var spot := _peek_spot
	_peek_spot = null
	_pulling = true
	var wife := _past_wife()
	var tween := create_tween().set_parallel()
	tween.tween_property(wife, "global_position", wife.global_position + spot.global_basis.x * 0.5, PULL_BACK_TIME)
	tween.tween_property(wife.get_node("Figure"), "rotation:z", 0.0, PULL_BACK_TIME)
	await tween.finished
	_pulling = false
	_place_at_door()


## Her figure leaning to her left (west from the peek spots), from her feet.
func _lean(degrees: float) -> void:
	(_past_wife().get_node("Figure") as Node3D).rotation.z = deg_to_rad(degrees)


## Where her head is when she peeks from `spot`.
func _head_of(spot: Node3D) -> Vector3:
	var lean := deg_to_rad(data.peek_lean)
	return spot.global_transform * Vector3(-sin(lean) * HEAD_HEIGHT, cos(lean) * HEAD_HEIGHT, 0.0)


## He would see `point`: on screen, and no wall or shut door between.
func _seen(point: Vector3) -> bool:
	var camera := _player.get_viewport().get_camera_3d()
	if camera == null or not camera.is_position_in_frustum(point):
		return false
	var query := PhysicsRayQueryParameters3D.create(camera.global_position, point, 1)
	return _player.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Which of PEEK_ROOMS `at` is in, or "".
func _room_of(at: Vector3) -> String:
	for r: Array in Layout.ROOMS:
		if r[0] in PEEK_ROOMS and at.x > r[1] and at.x < r[1] + r[3] and at.z > r[2] and at.z < r[2] + r[4]:
			return r[0]
	return ""


func _door(door_id: String) -> Node:
	for door in _shell.get_children():
		if door is Door and door.door_id == door_id:
			return door
	return null


## On the sofa, facing the TV.
func _sit(wife: Wife) -> void:
	var seat: Node3D = _past.get_node("WifeSeat")
	wife.global_position = seat.global_position
	wife.global_rotation.y = seat.global_rotation.y


func _stand(wife: Wife) -> void:
	wife.global_position.y = 0.0


## Her phone in her hand on her way to the bedroom (a placeholder, made here).
func _hand_phone(shown: bool) -> void:
	var arm := _past_wife().get_node("Figure/ArmR") as Node3D
	if not arm.has_node("HandPhone"):
		var phone := MeshInstance3D.new()
		phone.name = "HandPhone"
		var box := BoxMesh.new()
		box.size = Vector3(0.08, 0.16, 0.01)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.05, 0.06, 0.09)
		material.emission_enabled = true
		material.emission = Color(0.45, 0.6, 0.9)
		box.material = material
		phone.mesh = box
		phone.position = Vector3(0.0, -0.42, -0.06)
		arm.add_child(phone)
	arm.get_node("HandPhone").visible = shown


## On the nightstand once she has left it there (that day, so in the past only:
## the present overlay has none).
func _update_phone() -> void:
	var phone := _past.get_node("Phone") as Node3D
	phone.visible = GameState.get_flag(PHONE_LEFT_FLAG, false)


func _past_wife() -> Wife:
	return _past.get_node("Wife")


func _present_wife() -> Wife:
	return _present.get_node("Wife")


## He opens the front door with the key: the corridor, and she is behind him.
## A blow to the back of his head; black; the end.
func _end() -> void:
	if _ended:
		return
	_ended = true
	_player.controls_enabled = false
	_player.leave_hiding()
	Dialogue.stop()
	var wife := _present_wife()
	var back: Vector3 = _player.global_basis.z
	back.y = 0.0
	wife.global_position = _player.global_position + back.normalized() * data.behind
	wife.face(_player)
	await get_tree().create_timer(data.door_hold, false).timeout
	_black.visible = true
	Dialogue.play(data.hit_lines)
	GameState.set_flag(END_FLAG, true)
	await get_tree().create_timer(data.black_hold, false).timeout
	_end_label.text = data.end_text
	_end_label.visible = true


## Black under the HUD (its caption shows over it), and the end text.
func _build_end_screen() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 0
	add_child(layer)
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.visible = false
	layer.add_child(_black)
	_end_label = Label.new()
	_end_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_end_label.add_theme_font_size_override("font_size", 40)
	_end_label.visible = false
	_black.add_child(_end_label)


## The present opens on light, the first time after that night.
func _open_on_light() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_light = ColorRect.new()
	_light.color = Color(1.0, 0.98, 0.92, 1.0)
	_light.set_anchors_preset(Control.PRESET_FULL_RECT)
	_light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_light)
	var tween := create_tween()
	tween.tween_property(_light, "color:a", 0.0, data.light_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(layer.queue_free)
