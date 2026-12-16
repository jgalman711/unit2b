class_name DialogueTopics
extends Resource
## The options he has when he talks to someone, for Dialogue.talk().

## True while the wording is a placeholder the lore bible has not settled.
@export var is_draft := true
@export var choices: Array[DialogueChoice] = []


func available() -> Array[DialogueChoice]:
	return choices.filter(func(c: DialogueChoice) -> bool: return c.needs == "" or GameState.knows(c.needs))
