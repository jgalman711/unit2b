class_name DialogueSequence
extends Resource
## Lines played one after the other, e.g. the goodbye in the intro.

## Sent with Events.dialogue_finished, so story beats can wait for it.
@export var id := ""
## True while the wording is a placeholder the lore bible has not settled.
@export var is_draft := true
@export var lines: Array[DialogueLine] = []
