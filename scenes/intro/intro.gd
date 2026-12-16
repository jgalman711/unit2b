class_name Intro
extends Node3D
## The intro, on the night he leaves for his trip:
##   1. Master bedroom. He is holding the mirror and puts it down. Nothing in
##      the game comments on it: no line, prompt or objective.
##   2. He talks to his wife in the kitchen.
##   3. He walks out of the front door. Black, the title card, then `finished`.
##
## While it runs, the flag "intro_playing" keeps the graybox props silent. All
## world flags are cleared at the end: the night he travels back to is fresh.

## The screen is black and the world reset: the present can be set up.
signal finished

@export var data: IntroData

var _player: Player
var _leaving := false

@onready var _start: Marker3D = $PlayerStart
@onready var _held_mirror: Node3D = $HeldMirror
@onready var _rest: Marker3D = $MirrorRest
@onready var _exit: Area3D = $ExitArea
@onready var _black: ColorRect = $Screen/Black
@onready var _card: Label = $Screen/Card


func _ready() -> void:
	_card.text = data.card_text
	_card.modulate.a = 0.0
	Events.dialogue_finished.connect(_on_dialogue_finished)
	_exit.body_entered.connect(_on_exit_entered)


func play(player: Player) -> void:
	_player = player
	GameState.set_timeline(GameState.Timeline.PAST)
	GameState.set_flag("intro_playing", true)
	GameState.set_flag("mirror_taken", true)  # it is in his hands, not on the dresser
	Objectives.clear()
	_player.controls_enabled = false
	_player.place(_start.global_position, _start.global_rotation.y, deg_to_rad(-12.0))
	_held_mirror.reparent(_player.get_camera(), false)

	var tween := create_tween()
	tween.tween_property(_black, "color:a", 0.0, data.fade_in_time)
	tween.tween_interval(data.hold_time)
	await tween.finished
	if _leaving:
		return
	await _put_mirror_down()
	if _leaving:
		return
	_player.controls_enabled = true
	Objectives.set_objective(data.talk_objective)


## Debug: jumps to the end.
func skip() -> void:
	_leave()


func _put_mirror_down() -> void:
	_held_mirror.reparent(self)
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_held_mirror, "global_transform", _rest.global_transform, data.release_time)
	await tween.finished
	_held_mirror.hide()
	GameState.set_flag("mirror_taken", false)  # the one on the dresser shows again


func _on_dialogue_finished(id: String) -> void:
	if id == data.goodbye.id and not _leaving:
		GameState.set_flag("front_door_usable", true)
		Objectives.set_objective(data.leave_objective)


func _on_exit_entered(body: Node3D) -> void:
	if body == _player:
		_leave()


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	_player.controls_enabled = false
	Dialogue.stop()
	var fade := create_tween()
	fade.tween_property(_black, "color:a", 1.0, data.fade_out_time)
	await fade.finished
	_held_mirror.hide()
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
