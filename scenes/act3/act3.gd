class_name Act3
extends Node
## Act 3, the conclusion (user, 2026-12-23; the lore bible's step 11). Its first
## part: he wakes on the sofa in the present, light coming in, his wife in the
## kitchen, alive, watching him. With the mirror he goes to the day after that
## night, where he sits beside her on the sofa while she watches TV. Once he has
## talked with her until nothing is left he can tell her he wants a divorce:
## she goes to the master bedroom and hides the front door key under the pillow
## (HiddenKey), then keeps going back to check it. To come back he has to find
## the mirror there: she hid it in the nursery. In the present he can take the
## key from under the pillow, and with it the front door opens: the corridor,
## then a blow from behind (she is there), black, and the end.
##
## The present and the past here are their own overlays
## (act3_present.tscn, act3_past.tscn), which main.gd swaps in.

## Set (that day, so in both) for the whole act: the unit has power.
const ACT_FLAG := "act3"
## He has told her he wants a divorce.
const DIVORCE_FLAG := "divorce_told"
## He has asked her everything: the divorce can be said.
const TALKED_OUT := "act3_talked_out"
## The game is over.
const END_FLAG := "game_ended"
const FRONT_DOOR := "front_door"

enum Step { SITTING, TO_BED, AT_BED, BACK }

@export var data: Act3Data

var _player: Player
var _present: Node3D
var _past: Node3D
var _been_past := false
var _step := Step.SITTING
## Past seconds until her next move; below 0 = nothing timed.
var _timer := -1.0
var _light: ColorRect
var _ended := false
var _black: ColorRect
var _end_label: Label


func begin(player: Player, present: Node3D, past: Node3D, shell: Node3D) -> void:
	_player = player
	_present = present
	_past = past
	# The front door: locked in the present until he has the key (that day
	# its own lock holds it, Door.lock_flag).
	for door in shell.get_children():
		if door is Door and door.door_id == FRONT_DOOR:
			door.unlock_flag = HiddenKey.TAKEN_FLAG
	Events.flag_changed.connect(func(flag_name: String, value: Variant) -> void:
		if flag_name == FRONT_DOOR + "_open" and value == true and GameState.timeline == GameState.Timeline.PRESENT:
			_end())
	_build_end_screen()
	var wife := _past_wife()
	wife.topics = data.topics
	wife.arrived.connect(_on_arrived_at)
	_sit(wife)
	_present_wife().dialogues = [data.present_lines]
	_present_wife().repeat_last = true
	Events.learned.connect(func(_key: String) -> void: _check_talked_out())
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
	if GameState.get_flag(DIVORCE_FLAG, false) and _step == Step.SITTING:
		_watch(_past_wife(), delta)
	if _timer < 0.0:
		return
	_timer -= delta
	if _timer >= 0.0:
		return
	_timer = -1.0
	match _step:
		Step.SITTING:
			_go_to_bed()
		Step.AT_BED:
			_lift_pillow(false)
			_step = Step.BACK
			var way: Array[Node] = []
			way.assign(_past.get_node("KeyWay").get_children())
			way.reverse()
			way.append(_past.get_node("WifeSeat"))
			_past_wife().walk(way)


## She keeps him in sight, turning where she stands (or sits).
func _watch(wife: Wife, delta: float) -> void:
	if wife.is_walking() or Dialogue.in_conversation():
		return
	var to := _player.global_position - wife.global_position
	var yaw := atan2(-to.x, -to.z)
	wife.global_rotation.y = lerp_angle(wife.global_rotation.y, yaw, 1.0 - exp(-data.watch_turn * delta))


func _check_talked_out() -> void:
	if GameState.knows(TALKED_OUT):
		return
	for choice in data.topics.choices:
		if choice.answer != null and not choice.ends and choice.needs == "" and not choice.is_asked():
			return
	GameState.learn(TALKED_OUT)


func _on_dialogue_finished(id: String) -> void:
	if data.divorce_lines == null or id != data.divorce_lines.id or GameState.get_flag(DIVORCE_FLAG, false):
		return
	GameState.set_flag(DIVORCE_FLAG, true)
	var wife := _past_wife()
	wife.topics = null
	wife.dialogues = [data.after_lines]
	wife.repeat_last = true
	_go_to_bed()


func _go_to_bed() -> void:
	_step = Step.TO_BED
	var wife := _past_wife()
	_stand(wife)
	var way: Array[Node] = []
	way.assign(_past.get_node("KeyWay").get_children())
	wife.walk(way)


func _on_arrived_at() -> void:
	var wife := _past_wife()
	match _step:
		Step.TO_BED:
			_step = Step.AT_BED
			wife.face(_past.get_node("Pillow"))
			_lift_pillow(true)
			GameState.set_flag(HiddenKey.HIDDEN_FLAG, true)
			_timer = data.at_bed_time
		Step.BACK:
			_step = Step.SITTING
			_sit(wife)
			_timer = data.check_every


## On the sofa, facing the TV.
func _sit(wife: Wife) -> void:
	var seat: Node3D = _past.get_node("WifeSeat")
	wife.global_position = seat.global_position
	wife.global_rotation.y = seat.global_rotation.y


func _stand(wife: Wife) -> void:
	wife.global_position.y = 0.0


func _lift_pillow(up: bool) -> void:
	var pillow: Node3D = _past.get_node("Pillow")
	var rest: float = pillow.get_meta("rest_y", pillow.position.y)
	pillow.set_meta("rest_y", rest)
	create_tween().tween_property(pillow, "position:y", rest + (data.pillow_lift if up else 0.0), 0.4)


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
