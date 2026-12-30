class_name Act3
extends Node
## Act 3, the finale (user, 2026-12-30): the result of Act 2's build-up. Only
## the present, no mirror, no trips: a hide-and-seek with her.
##
## The unit is dark: the wire the killer cut that night was never fixed
## (user, 2026-12-30; main.gd keeps the power off). He wakes hidden in the coat
## closet (`start_spot`), and she is right outside, calling him
## (`opening_lines`); then she steps up to its door and listens, and he has to
## hold his breath (Hunt.LINGER_FIRST), before she goes off and searches the
## unit for him with the hunt of Act 2 (Hunt, in the present: sight, noises,
## hiding spots she opens, close calls, the spots she found him in, always back
## to the front door and the living room; caught, black, back to the
## checkpoint). Now and then she calls to him as she searches (`calls`), until
## she goes silent. She hunts harder as he gets closer to getting out
## (`escalate_*`). To get out he has to open the front door: its keypad wants a
## code, which is on a purchase order she made two days ago, hidden in the TV
## console's drawer (`Drawer` in act3_present.tscn); its keys beep, which she
## hears, so he lures her away first (NoiseMaker: the alarm clock, the kitchen
## tap). The door open: the corridor, black, the end.
##
## The present here is its own overlay (act3_present.tscn), which main.gd swaps
## in. Why she hunts him, the lore, comes later in her words or letters.

## Set for the whole act (in both timelines).
const ACT_FLAG := "act3"
## The game is over.
const END_FLAG := "game_ended"
const FRONT_DOOR := "front_door"
const HuntScene := preload("res://scenes/act3/wife_hunt.tscn")

@export var data: Act3Data

var _player: Player
var _present: Node3D
var _shell: Node3D
var _hunt: Hunt
var _her: Killer
var _searching := false
var _call_in := -1.0
var _ended := false
var _black: ColorRect
## What has already made her hunt harder.
var _escalated := {}
var _end_label: Label


func begin(player: Player, present: Node3D, shell: Node3D, chase_on := true) -> void:
	_player = player
	_present = present
	_shell = shell
	for door in shell.get_children():
		if door is Door and door.door_id == FRONT_DOOR:
			door.unlock_flag = DoorKeypad.UNLOCKED_FLAG
	var keypad: DoorKeypad = present.get_node("Keypad")
	keypad.code = data.door_code
	keypad.beep_noise = data.keypad_noise
	if data.escalate_on_keypad:
		keypad.used.connect(func() -> void: _escalate("keypad"))
	Events.flag_changed.connect(func(flag_name: String, value: Variant) -> void:
		if flag_name in data.escalate_flags and value == true:
			_escalate(flag_name))
	Events.flag_changed.connect(func(flag_name: String, value: Variant) -> void:
		if flag_name == FRONT_DOOR + "_open" and value == true and GameState.timeline == GameState.Timeline.PRESENT:
			_end())
	_build_end_screen()
	Objectives.set_objective(data.objective)
	_her = present.get_node("Her")
	_dress(_her)
	_hunt = HuntScene.instantiate()
	_hunt.timeline = GameState.Timeline.PRESENT
	add_child(_hunt)
	_player.hide_in(shell.get_node(data.start_spot))
	_open_on_light()
	_opening(chase_on)


func hunt() -> Hunt:
	return _hunt


## She stands outside his hiding place and calls him; then she steps up to it
## and listens (he holds his breath), and goes off and searches.
func _opening(chase_on: bool) -> void:
	_her.appear(data.start_at)
	_her.face(data.start_face)
	await get_tree().create_timer(data.light_time * 0.6, false).timeout
	Dialogue.play(data.opening_lines)
	await get_tree().create_timer(_lines_time(data.opening_lines), false).timeout
	if _ended:
		return
	_hunt.begin(_player, _her, _shell, _present.get_node("Way"), chase_on, Hunt.LINGER_FIRST)
	_searching = true
	_call_in = randf_range(data.call_every_min, data.call_every_max)


## Now and then she calls to him, while she searches (not while she runs).
func _process(delta: float) -> void:
	if not _searching or _ended or get_tree().paused or data.calls == null or data.calls.lines.is_empty():
		return
	if data.escalate_on_chase and _hunt.state() == Hunt.State.CHASE:
		_escalate("chase")
	if _hunt.level() >= data.silent_from:
		return
	if _hunt.state() in [Hunt.State.CHASE, Hunt.State.CAUGHT, Hunt.State.LINGER] or Dialogue.is_playing():
		return
	_call_in -= delta
	if _call_in > 0.0:
		return
	_call_in = randf_range(data.call_every_min, data.call_every_max)
	var call := DialogueSequence.new()
	call.id = "act3_call"
	call.is_draft = data.calls.is_draft
	call.lines = [data.calls.lines.pick_random()]
	Dialogue.play(call)


## Once for each `why`.
func _escalate(why: String) -> void:
	if _escalated.has(why) or _hunt == null or _ended:
		return
	_escalated[why] = true
	_hunt.escalate()


## Her placeholder: the killer's figure in her colour, his blade her knife.
func _dress(her: Killer) -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = data.colour
	for part in ["LegL", "LegR", "Torso", "ArmL", "ArmR", "Hood"]:
		(her.get_node("Figure/" + part) as MeshInstance3D).material_override = material
	(her.get_node("Label") as Label3D).text = "Wife (placeholder)"


## He opens the front door: the corridor before him, black, the end.
func _end() -> void:
	if _ended:
		return
	_ended = true
	_searching = false
	_hunt.end()
	_player.controls_enabled = false
	_player.leave_hiding()
	Dialogue.stop()
	await get_tree().create_timer(data.door_hold, false).timeout
	_black.visible = true
	GameState.set_flag(END_FLAG, true)
	await get_tree().create_timer(data.black_hold, false).timeout
	_end_label.text = data.end_text
	_end_label.visible = true


func _lines_time(sequence: DialogueSequence) -> float:
	var total := 0.0
	for line in sequence.lines:
		total += Dialogue.line_time(line)
	return total


## Black under the HUD, and the end text.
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


## The present opens on light, as he arrives.
func _open_on_light() -> void:
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	var light := ColorRect.new()
	light.color = Color(1.0, 0.98, 0.92, 1.0)
	light.set_anchors_preset(Control.PRESET_FULL_RECT)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(light)
	var tween := create_tween()
	tween.tween_property(light, "color:a", 0.0, data.light_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tween.tween_callback(layer.queue_free)
