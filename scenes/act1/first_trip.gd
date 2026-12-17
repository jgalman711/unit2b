class_name FirstTrip
extends Node
## Act 1, the first trip: he is suddenly in the kitchen on the night he left,
## in front of his wife, who is talking about his trip. He does not understand
## what has happened; once he does, he warns her. She does not believe him.
## He does not have the mirror here yet, and nothing tells the player so: he has to take it from its hiding
## place in this timeline too, and can stay as long as he likes before using it.

@export var data: FirstTripData

var _player: Player
var _wife: Wife


func begin(player: Player, wife: Wife) -> void:
	_player = player
	_wife = wife
	_player.controls_enabled = false
	Events.dialogue_finished.connect(_on_dialogue_finished)
	Events.flag_changed.connect(_on_flag_changed)
	get_tree().create_timer(data.arrive_delay, false).timeout.connect(_warn)


func _warn() -> void:
	_wife.converse(data.warning, _player)
	_player.controls_enabled = true  # the conversation holds him now


func _on_dialogue_finished(id: String) -> void:
	if id == data.warning.id:
		Objectives.set_objective(data.prevent_objective)


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == AncientMirror.TAKEN_FLAG and value == true:
		Events.message_shown.emit(data.mirror_hint)
