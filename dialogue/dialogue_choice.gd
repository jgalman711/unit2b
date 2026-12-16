class_name DialogueChoice
extends Resource
## One thing he can say when talking to someone (see DialogueTopics).

## What he says: the option as it is shown.
@export var text := ""
## The answer. Empty = none.
@export var answer: DialogueSequence
## Only offered once GameState.knows() this. Empty = always.
@export var needs := ""
## What he knows after the answer, for GameState.learn(). Empty = nothing.
@export var learns := ""
## Ends the talk instead of going back to the options.
@export var ends := false


func is_asked() -> bool:
	return GameState.knows(_asked_key())


func mark_asked() -> void:
	if not ends:
		GameState.learn(_asked_key())
	if learns != "":
		GameState.learn(learns)


func _asked_key() -> String:
	return "asked_" + (answer.id if answer != null else text)
