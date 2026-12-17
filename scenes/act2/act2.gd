class_name Act2
extends Node
## Act 2, the first trip: he is suddenly in the kitchen on the night he left,
## in front of his wife, who is talking about his trip. He does not understand
## what has happened; once he does, he warns her. She does not believe him.
## He does not have the mirror here yet: he has to get it from the bedroom, and
## taking it sends him back, hoping that he has saved her. That leaves him in
## the bedroom holding the mirror, which is how the intro opens.

@export var data: Act2Data

var _player: Player
var _wife: Wife


func begin(player: Player, wife: Wife) -> void:
	_player = player
	_wife = wife
	_player.controls_enabled = false
	Events.dialogue_finished.connect(_on_dialogue_finished)
	get_tree().create_timer(data.arrive_delay, false).timeout.connect(_warn)


func _warn() -> void:
	_wife.converse(data.warning, _player)
	_player.controls_enabled = true  # the conversation holds him now


func _on_dialogue_finished(id: String) -> void:
	if id == data.warning.id:
		Objectives.set_objective(data.prevent_objective)
		Dialogue.play(data.mirror_lines)
