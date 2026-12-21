class_name PoliceArrival
extends Node
## The end of Act 2 (user, 2026-12-21; a child of the hunt; timings and lines in
## ending_data.tres). Seconds are counted in the past only.
##
## Once his call (PoliceCall) is done, the killer's four totems stand (Totem),
## hiding the unit from the police. After their drive (`drive_time`) the police
## call back, once: her phone rings (a noise the killer hears) and connects by
## itself, the phone at his ear: the officers are at the building but cannot find
## unit 2B (LOST_FLAG). Only from then on can the totems be broken, while he
## hunts. With the last one gone, a cutscene: the killer screams in pain and
## collapses on the sofa, slumped as she sits there in the present. The player is
## free again; `arrival_after` later the police call one last time, the same way:
## they found the unit, hold on tight. `knock_after` later they knock, and knock
## again every `knock_again` until he opens the front door himself (AT_DOOR_FLAG;
## user 2026-12-22); then they come in with the wife.
## He turns to the sofa: nobody is there. Black, "End of Act 2" (ACT_DONE_FLAG).

const Layout := preload("res://scenes/condo/condo_layout.gd")

const LOST_FLAG := "police_lost_unit"
const ACT_DONE_FLAG := "act2_done"
## The police are knocking: the front door opens for them (Door.answer_flag).
const AT_DOOR_FLAG := "police_at_door"
const FRONT_OPEN_FLAG := "front_door_open"

enum Step { NONE, DRIVING, RINGING, TALKING, TOTEMS, COLLAPSING, WAITING, ARRIVING, AT_DOOR, DONE }

@export var data: EndingData

var _player: Player
var _hunt: Hunt
var _step := Step.NONE
var _timer := -1.0
var _black: ColorRect
var _end_text: Label


func begin(player: Player, hunt: Hunt) -> void:
	_player = player
	_hunt = hunt
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_black = ColorRect.new()
	_black.color = Color(0, 0, 0, 0)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(_black)
	_end_text = Label.new()
	_end_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_end_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_end_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_end_text.add_theme_font_size_override("font_size", 40)
	_end_text.visible = false
	layer.add_child(_end_text)
	Events.police_called.connect(_on_police_called)
	Events.flag_changed.connect(_on_flag_changed)
	if GameState.get_flag(LOST_FLAG, false):
		_step = Step.TOTEMS
		_check_totems()
	elif GameState.get_flag(WifePhone.CALLED_FLAG, false):
		_on_police_called()


func step() -> Step:
	return _step


func _process(delta: float) -> void:
	if _timer < 0.0 or GameState.timeline != GameState.Timeline.PAST or get_tree().paused:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	match _step:
		Step.DRIVING:
			_step = Step.RINGING
			Dialogue.play(data.ring_lines)
			Events.noise_made.emit(_player.global_position, data.ring_noise)
			_timer = _lines_time(data.ring_lines)
		Step.RINGING:
			_step = Step.TALKING
			Events.call_started.emit()
			Dialogue.play(data.missing_lines)
			_timer = _lines_time(data.missing_lines)
		Step.TALKING:
			_timer = -1.0
			Events.call_ended.emit()
			GameState.set_flag(LOST_FLAG, true)
			_step = Step.TOTEMS
			_check_totems()
		Step.WAITING:
			_timer = -1.0
			_arrive()
		Step.AT_DOOR:
			Dialogue.play(data.knock_lines)
			_timer = data.knock_again


func _on_police_called() -> void:
	if _step != Step.NONE:
		return
	_step = Step.DRIVING
	_timer = data.drive_time


func _lines_time(sequence: DialogueSequence) -> float:
	var total := 0.0
	for line in sequence.lines:
		total += Dialogue.line_time(line)
	return total


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if value == true and flag_name.begins_with("totem_") and flag_name.ends_with("_broken"):
		_check_totems()
	elif value == true and flag_name == FRONT_OPEN_FLAG and _step == Step.AT_DOOR:
		_come_in()


func _check_totems() -> void:
	if _step != Step.TOTEMS:
		return
	var ids: Array = []
	for t: Array in Layout.TOTEMS:
		ids.append(t[0])
	if Totem.all_broken(ids):
		_collapse()


## The last totem is gone: he screams, and collapses on the sofa.
func _collapse() -> void:
	_step = Step.COLLAPSING
	_hunt.end()
	var killer := _hunt.killer()
	if _player.hiding != null:
		_player.leave_hiding()
	_player.controls_enabled = false
	await _fade(1.0)
	var sofa := _slumped().global_position
	killer.global_position = Vector3(sofa.x, 0.0, sofa.z - 0.7)
	_player.place(data.watch_from, 0.0)
	_player.watch(killer.get_node("Figure/Head"))
	killer.face(data.watch_from)
	await _fade(0.0)
	Dialogue.play(data.pain_lines)
	killer.kneel(true)
	await _wait(data.pain_time)
	await _fade(1.0)
	killer.visible = false
	killer.process_mode = Node.PROCESS_MODE_DISABLED
	_slumped().visible = true
	_player.watch(_slumped().get_node("Face"))
	await _fade(0.0)
	Dialogue.play(data.collapse_lines)
	await _wait(data.collapse_time)
	_player.watch(null)
	_player.controls_enabled = true
	_step = Step.WAITING
	_timer = data.arrival_after


## They call one last time: they found the unit. Then they knock, and come in
## with her. The sofa is empty.
func _arrive() -> void:
	_step = Step.ARRIVING
	Dialogue.play(data.ring_lines)
	await _wait(_lines_time(data.ring_lines))
	Events.call_started.emit()
	Dialogue.play(data.found_lines)
	await _wait(_lines_time(data.found_lines))
	Events.call_ended.emit()
	await _wait(data.knock_after)
	Dialogue.play(data.knock_lines)
	GameState.set_flag(AT_DOOR_FLAG, true)
	_step = Step.AT_DOOR
	_timer = data.knock_again


## He opened the front door: they come in with her.
func _come_in() -> void:
	_step = Step.ARRIVING
	_timer = -1.0
	GameState.set_flag(AT_DOOR_FLAG, false)
	_player.controls_enabled = false
	await _fade(1.0)
	var past := _hunt.killer().get_parent()
	_slumped().visible = false
	(past.get_node("Arrival") as Node3D).visible = true
	_player.place(data.meet_at, 0.0)
	_player.watch(past.get_node("Arrival/Officer/Head"))
	await _fade(0.0)
	# She asks where he is, and he turns to the sofa: nobody.
	Dialogue.play(data.inside_lines)
	var lines := data.inside_lines.lines
	await _wait(Dialogue.line_time(lines[0]))
	_player.watch(_slumped().get_node("Face"))
	await _wait(Dialogue.line_time(lines[-1]) if lines.size() > 1 else 2.0)
	await _fade(1.0)
	GameState.set_flag(ACT_DONE_FLAG, true)
	_step = Step.DONE
	_end_text.text = data.end_text
	_end_text.visible = true


func _slumped() -> Node3D:
	return _hunt.killer().get_parent().get_node("KillerSlumped")


func _fade(to: float) -> void:
	var tween := create_tween()
	tween.tween_property(_black, "color:a", to, data.fade_time)
	await tween.finished


## Past seconds.
func _wait(seconds: float) -> void:
	while seconds > 0.0:
		await get_tree().process_frame
		if GameState.timeline == GameState.Timeline.PAST and not get_tree().paused:
			seconds -= get_process_delta_time()
