class_name Intro
extends Node3D
## The intro, on the night he leaves for his trip:
##   1. Master bedroom. He has changed and packed, and goes to his wife in the
##      kitchen.
##   2. In the middle of their talk he blacks out. This is his future self
##      taking over his body (Act 2 starts here, on the same line); the game
##      does not say so.
##   3. He wakes up in the bedroom wardrobe, a mirror in his hands and a secret
##      compartment open in front of him. The player puts the mirror back.
##   4. He says goodbye to his wife and walks out of the front door. Black, the
##      title card, then `finished`.
##
## While it runs, the flag "intro_playing" keeps the graybox props silent. All
## world flags are cleared at the end: the night he travels back to is fresh.

## The screen is black and the world reset: the present can be set up.
signal finished

const PANEL_FLAG := "wardrobe_panel_open"

@export var data: IntroData

var _player: Player
var _leaving := false

@onready var _start: Marker3D = $PlayerStart
@onready var _held_mirror: Node3D = $HeldMirror
@onready var _wake_spot: Marker3D = $WakeSpot
@onready var _rest: Marker3D = $MirrorRest
@onready var _hook: InteractSpot = $MirrorRest/Hook
@onready var _exit: Area3D = $ExitArea
@onready var _eyes: Eyelids = $Screen/Eyes
@onready var _black: ColorRect = $Screen/Black
@onready var _card: Label = $Screen/Card


func _ready() -> void:
	_card.text = data.card_text
	_card.modulate.a = 0.0
	Events.dialogue_finished.connect(_on_dialogue_finished)
	_hook.used.connect(_put_mirror_back)
	_exit.body_entered.connect(_on_exit_entered)


func play(player: Player) -> void:
	_player = player
	GameState.set_timeline(GameState.Timeline.PAST)
	GameState.set_flag("intro_playing", true)
	Objectives.clear()
	_player.controls_enabled = false
	_player.place(_start.global_position, _start.global_rotation.y)

	var tween := create_tween()
	tween.tween_property(_black, "color:a", 0.0, data.fade_in_time)
	await tween.finished
	if _leaving:
		return
	_player.controls_enabled = true
	Objectives.set_objective(data.talk_objective)
	Dialogue.play(data.ready_lines)


## Debug: jumps to the end.
func skip() -> void:
	_leave()


func _on_dialogue_finished(id: String) -> void:
	if _leaving:
		return
	match id:
		data.packed.id:
			_black_out()
		data.wake_lines.id:
			_hook.enabled = true
			_player.only_use = _hook
			_player.controls_enabled = true
		data.compartment_lines.id:
			GameState.set_flag(PANEL_FLAG, false)
			_player.only_use = null
			_player.controls_enabled = true
			Objectives.set_objective(data.goodbye_objective)
		data.goodbye.id:
			GameState.set_flag("front_door_usable", true)
			Objectives.set_objective(data.leave_objective)


## He passes out in front of his wife and comes to in the wardrobe.
func _black_out() -> void:
	_player.controls_enabled = false
	Objectives.clear()
	await _eyes.pass_out(data.pass_out_time)
	if _leaving:
		return
	GameState.set_flag("wardrobe_door_open", true)
	GameState.set_flag(PANEL_FLAG, true)
	GameState.set_flag(AncientMirror.TAKEN_FLAG, true)  # it is in his hands
	# The wardrobe door swings inwards: he is put there once it has.
	await get_tree().create_timer(data.black_time, false).timeout
	if _leaving:
		return
	_player.place(_wake_spot.global_position, _wake_spot.global_rotation.y, deg_to_rad(-12.0))
	_player.set_flashlight(false)
	_held_mirror.reparent(_player.get_camera(), false)
	_held_mirror.show()
	await _eyes.wake(data.wake_time)
	if not _leaving:
		Dialogue.converse(data.wake_lines, _rest)


func _put_mirror_back() -> void:
	_hook.enabled = false
	_player.controls_enabled = false
	_held_mirror.reparent(self)
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_held_mirror, "global_transform", _rest.global_transform, data.return_time)
	await tween.finished
	if _leaving:
		return
	_held_mirror.hide()
	GameState.set_flag(AncientMirror.TAKEN_FLAG, false)  # the one hanging there
	Dialogue.converse(data.compartment_lines, _rest)


func _on_exit_entered(body: Node3D) -> void:
	if body == _player:
		_leave()


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	_player.controls_enabled = false
	_player.only_use = null
	Dialogue.stop()
	var fade := create_tween()
	fade.tween_property(_black, "color:a", 1.0, data.fade_out_time)
	await fade.finished
	_held_mirror.queue_free()  # may still be in his hands
	Objectives.clear()
	# Doors swing shut behind the black screen, while he is still outside.
	GameState.clear_flags()
	var card := create_tween()
	card.tween_property(_card, "modulate:a", 1.0, 0.8)
	card.tween_interval(data.card_time)
	card.tween_property(_card, "modulate:a", 0.0, 0.8)
	await card.finished
	$Wife.queue_free()
	finished.emit()
	var clear := create_tween()
	clear.tween_property(_black, "color:a", 0.0, data.fade_in_time)
	await clear.finished
	queue_free()
