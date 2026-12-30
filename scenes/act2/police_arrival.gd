class_name PoliceArrival
extends Node
## The end of Act 2 (user, 2026-12-23; a child of the hunt; timings and lines in
## ending_data.tres). Seconds are counted in the past only.
##
## Once his call (PoliceCall) is done, the police are on their way: a wait the
## player is never shown (`drive_time`; user: unease, no countdown), with the
## killer hunting as before. When it is over the police call one last time: her
## phone rings, and from that moment the killer knows where he is (the final
## chase, Hunt.final_chase()); it connects by itself: they are almost there.
## When the killer reaches him, wherever, hidden or not, a cutscene: by the sofa,
## the killer raises his blade to stab him, and the wife, come in quietly behind
## him, stabs him in the neck; he drops to the floor in front of the sofa. She
## looks at the player. Then the police come in by themselves. She tells him to
## go back now, it is all right; he does not understand. Nothing is left to him
## but the mirror (Player.mirror_only, ACT_DONE_FLAG): with it, white light, and
## Act 3 (main.gd). That is the end of Act 2 (user, 2026-12-23).

const ACT_DONE_FLAG := "act2_done"
## Her shoulder and arm on the placeholder (wife_figure.tscn).
const SHOULDER := Vector3(0.26, 1.361, 0.0)
const ARM_LENGTH := 0.648

enum Step { NONE, DRIVING, RINGING, CALLING, CHASE, ENDING, DONE }

@export var data: EndingData

var _player: Player
var _hunt: Hunt
var _step := Step.NONE
var _timer := -1.0
var _black: ColorRect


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
	Events.police_called.connect(_on_police_called)
	hunt.reached_player.connect(_ending)
	if GameState.get_flag(WifePhone.CALLED_FLAG, false):
		_on_police_called()


func step() -> Step:
	return _step


func _process(delta: float) -> void:
	if _timer < 0.0 or GameState.timeline != GameState.Timeline.PAST or get_tree().paused:
		return
	_timer -= delta
	if _timer > 0.0:
		return
	_timer = -1.0
	match _step:
		Step.DRIVING:
			# The ring gives him away.
			_step = Step.RINGING
			Dialogue.play(data.ring_lines)
			Events.noise_made.emit(_player.global_position, data.ring_noise)
			_hunt.final_chase()
			_timer = _lines_time(data.ring_lines)
		Step.RINGING:
			_step = Step.CALLING
			Events.call_started.emit()
			Dialogue.play(data.almost_lines)
			_timer = _lines_time(data.almost_lines)
		Step.CALLING:
			_step = Step.CHASE
			Events.call_ended.emit()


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


## He reached the player: she kills him, and the police come in.
func _ending() -> void:
	if _step == Step.CALLING:
		Dialogue.stop()
		Events.call_ended.emit()
	_step = Step.ENDING
	_timer = -1.0
	if _player.hiding != null:
		_player.leave_hiding()
	_player.controls_enabled = false
	var killer := _hunt.killer()
	var wife := _wife()
	await _fade(1.0)
	_player.place(data.stand_at, 0.0)
	killer.global_position = data.killer_at
	killer.face(data.stand_at)
	killer.raise_blade(true)
	wife.global_position = data.wife_at
	wife.rotation = Vector3.ZERO
	wife.look_at(Vector3(data.stand_at.x, data.wife_at.y, data.stand_at.z), Vector3.UP)
	set_arm(wife, 0.0)
	wife.visible = true
	_player.watch(killer.get_node("Figure/Head"))
	await _fade(0.0)
	await _wait(data.threat_time)
	# Her arm up, the knife, and down into his neck.
	await _swing(wife, 0.0, 160.0, data.raise_time)
	await _swing(wife, 160.0, 95.0, 0.12)
	Dialogue.play(data.stab_lines)
	await _wait(0.4)
	set_arm(wife, 20.0)
	await killer.fall(data.fall_time)
	_player.watch(wife.get_node("Head"))
	await _wait(data.stare_time)
	await _fade(1.0)
	var past := killer.get_parent()
	var arrival := past.get_node("Arrival") as Node3D
	arrival.visible = true
	for officer: Node3D in arrival.get_children():
		officer.look_at(Vector3(data.stand_at.x, officer.global_position.y, data.stand_at.z), Vector3.UP)
	_player.watch(arrival.get_child(0).get_node("Head"))
	await _fade(0.0)
	Dialogue.play(data.inside_lines)
	var lines := data.inside_lines.lines
	for i in lines.size():
		if lines[i].speaker != null and lines[i].speaker == data.wife_speaker:
			_player.watch(wife.get_node("Head"))
		await _wait(Dialogue.line_time(lines[i]))
	# She tells him to go back (user, 2026-12-23); he does not understand.
	var head := wife.get_node("Head") as Node3D
	_player.watch(head)
	Dialogue.converse(data.go_back_lines, head)
	while await Events.dialogue_finished != data.go_back_lines.id:
		pass
	_player.watch(head)
	_player.mirror_only = true
	Events.key_hint_changed.emit(data.go_back_hint)
	GameState.set_flag(ACT_DONE_FLAG, true)
	_step = Step.DONE


## The wife in the cutscene (past_overlay.tscn), with a knife in her right hand.
func _wife() -> Node3D:
	return with_knife(_hunt.killer().get_parent().get_node("WifeReturns") as Node3D)


## The placeholder wife (wife_figure.tscn) with a knife in her right hand; also
## the binding's end (BindingScene).
static func with_knife(wife: Node3D) -> Node3D:
	var arm := wife.get_node("ArmR") as Node3D
	if not arm.has_node("Knife"):
		var knife := MeshInstance3D.new()
		knife.name = "Knife"
		var box := BoxMesh.new()
		box.size = Vector3(0.025, 0.24, 0.035)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.75, 0.76, 0.78)
		material.metallic = 0.8
		box.material = material
		knife.mesh = box
		knife.position = Vector3(0.0, -ARM_LENGTH / 2.0 - 0.1, -0.03)
		arm.add_child(knife)
	return wife


## Her right arm, raised forward this many degrees.
static func set_arm(wife: Node3D, degrees: float) -> void:
	var arm := wife.get_node("ArmR") as Node3D
	var angle := deg_to_rad(degrees)
	arm.rotation.x = angle
	arm.position = SHOULDER + Vector3(0.0, -cos(angle), -sin(angle)) * ARM_LENGTH / 2.0


func _swing(wife: Node3D, from: float, to: float, time: float) -> void:
	var tween := create_tween()
	tween.tween_method(func(degrees: float) -> void: set_arm(wife, degrees), from, to, time)
	await tween.finished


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
