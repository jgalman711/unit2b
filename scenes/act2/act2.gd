class_name Act2
extends Node
## Act 2, the first trip: he is suddenly in the kitchen on the night he left,
## in front of his wife, and warns her in a panic. She does not believe him, but
## tells him where the nursery key is. He goes back through the mirror on the
## bedroom dresser, hoping that he has saved her: that is where the intro opens.

signal finished

## Knowledge: where the nursery key is hidden.
const KEY_SPOT := "key_spot_known"

@export var data: Act2Data

var _player: Player
var _wife: Wife


func begin(player: Player, wife: Wife) -> void:
	_player = player
	_wife = wife
	_player.controls_enabled = false
	Objectives.clear()
	Events.dialogue_finished.connect(_on_dialogue_finished)
	Events.mirror_used.connect(_on_mirror_used)
	get_tree().create_timer(data.arrive_delay, false).timeout.connect(_warn)


func _warn() -> void:
	_wife.interact(_player)
	_player.controls_enabled = true  # the conversation holds him now


func _on_dialogue_finished(id: String) -> void:
	if id == data.warning.id:
		GameState.learn(KEY_SPOT)
		Objectives.set_objective(data.return_objective)


func _on_mirror_used() -> void:
	finished.emit()
	queue_free()
