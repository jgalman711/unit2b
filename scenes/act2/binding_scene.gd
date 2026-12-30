class_name BindingScene
extends Node
## The binding's end, a cutscene (user, 2026-12-30; values in
## binding_data.tres). Once he has altered her ritual circle that night
## (RitualCircle) and said his lines: something moves in the nursery ceiling,
## the panel drops (CeilingHatch.DROPPED_FLAG), the killer drops onto the
## cabinet and walks into the circle. It does nothing: the binding is useless.
## He comes at the player, his blade raised; before he strikes, the wife, come
## in behind him, stabs him in the neck. She looks at the player and tells him
## to go back, and only the mirror is left (PoliceArrival.ACT_DONE_FLAG; main.gd
## takes him to Act 3). No police, and the player is not hurt (user,
## 2026-12-30: Act 3 starts from here, a chase).
##
## Started by main.gd beside the parts; it finds the overlays and the shell
## by name when it plays.

@export var data: BindingData

var _player: Player
var _started := false
var _black: ColorRect


func begin(player: Player) -> void:
	_player = player
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_black = _screen(layer, Color(0, 0, 0, 0))
	Events.flag_changed.connect(func(flag: String, value: Variant) -> void:
		if flag == RitualCircle.ALTERED_FLAG and value == true and not _started \
				and GameState.timeline == GameState.Timeline.PAST:
			_started = true
			_play())


func is_playing() -> bool:
	return _started


func _play() -> void:
	await _wait(_lines_time(RitualCircle.ALTER_LINES) + data.wait_after_lines)
	var main := get_parent()
	var past := main.get_node("PastOverlay") as Node3D
	var hatch := main.get_node("CondoShell/Ceiling hatch") as Node3D
	var circle := past.get_node("Nursery/Circle") as Node3D
	var killer := past.get_node("Killer") as Killer
	if _player.hiding != null:
		_player.leave_hiding()
	_player.controls_enabled = false
	await _fade(1.0)
	var to := data.circle_at - data.stand_at
	_player.place(data.stand_at, atan2(-to.x, -to.z))
	_player.watch(hatch)
	await _fade(0.0)

	# Something in the ceiling, then the panel drops.
	Dialogue.play(data.ceiling_lines)
	await _wait(_lines_time(data.ceiling_lines))
	GameState.set_flag(CeilingHatch.DROPPED_FLAG, true)
	var hanging := hatch.get_node("Hole/Hanging") as Node3D
	hanging.rotation.x = 0.0
	await _tween(hanging, "rotation:x", deg_to_rad(80.0), data.panel_time, Tween.TRANS_BOUNCE, Tween.EASE_OUT)
	await _wait(0.5)

	# He drops onto the cabinet, crouches, steps down, walks into the circle.
	killer.appear(data.drop_from)
	killer.face(data.stand_at)
	_player.watch(killer.get_node("Figure/Head"))
	await _tween(killer, "global_position", data.cabinet_at, data.drop_time, Tween.TRANS_QUAD, Tween.EASE_IN)
	killer.kneel(true)
	await _wait(data.crouch_time)
	killer.kneel(false)
	await _tween(killer, "global_position", data.floor_at, data.step_time, Tween.TRANS_SINE, Tween.EASE_IN_OUT)
	killer.walk([data.circle_at] as Array[Vector3], null, data.walk_speed)
	await killer.arrived
	killer.face(data.stand_at)

	# The circle does nothing.
	_player.watch(circle)
	await _wait(data.held_time)
	Dialogue.play(data.nothing_lines)
	await _wait(_lines_time(data.nothing_lines))

	# He comes on, his blade up.
	_player.watch(killer.get_node("Figure/Head"))
	killer.raise_blade(true)
	killer.walk([data.strike_at] as Array[Vector3], null, data.walk_speed)
	await killer.arrived
	killer.face(data.stand_at)

	# Before he strikes, she kills him.
	var ending := data.ending
	var wife := PoliceArrival.with_knife(past.get_node("WifeReturns") as Node3D)
	_send_away(past.get_node("Wife") as Node3D)
	wife.global_position = data.wife_at
	wife.rotation = Vector3.ZERO
	wife.look_at(Vector3(data.strike_at.x, data.wife_at.y, data.strike_at.z), Vector3.UP)
	PoliceArrival.set_arm(wife, 0.0)
	wife.visible = true
	await _wait(data.threat_time)
	await _swing(wife, 0.0, 160.0, ending.raise_time)
	await _swing(wife, 160.0, 95.0, 0.12)
	Dialogue.play(ending.stab_lines)
	await _wait(0.4)
	PoliceArrival.set_arm(wife, 20.0)
	await killer.fall(ending.fall_time)
	_player.watch(wife.get_node("Head"))
	await _wait(ending.stare_time)

	# She tells him to go back.
	var head := wife.get_node("Head") as Node3D
	_player.watch(head)
	Dialogue.converse(ending.go_back_lines, head)
	while await Events.dialogue_finished != ending.go_back_lines.id:
		pass
	_player.watch(head)
	_player.mirror_only = true
	Events.key_hint_changed.emit(ending.go_back_hint)
	GameState.set_flag(PoliceArrival.ACT_DONE_FLAG, true)


## The wife standing in the living room is the one who comes in: that one goes.
func _send_away(wife: Node3D) -> void:
	wife.visible = false
	wife.process_mode = Node.PROCESS_MODE_DISABLED
	var shape := wife.get_node_or_null("CollisionShape3D") as CollisionShape3D
	if shape != null:
		shape.disabled = true


func _screen(layer: CanvasLayer, colour: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.color = colour
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(rect)
	return rect


func _tween(node: Node, property: String, to: Variant, time: float, trans: Tween.TransitionType,
		ease_type: Tween.EaseType) -> void:
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(node, property, to, time).set_trans(trans).set_ease(ease_type)
	await tween.finished


func _swing(wife: Node3D, from: float, to: float, time: float) -> void:
	var tween := create_tween()
	tween.tween_method(func(degrees: float) -> void: PoliceArrival.set_arm(wife, degrees), from, to, time)
	await tween.finished


func _fade(to: float) -> void:
	var tween := create_tween()
	tween.tween_property(_black, "color:a", to, data.ending.fade_time)
	await tween.finished


func _lines_time(sequence: DialogueSequence) -> float:
	var total := 0.0
	for line in sequence.lines:
		total += Dialogue.line_time(line)
	return total


## Past seconds.
func _wait(seconds: float) -> void:
	while seconds > 0.0:
		await get_tree().process_frame
		if GameState.timeline == GameState.Timeline.PAST and not get_tree().paused:
			seconds -= get_process_delta_time()
