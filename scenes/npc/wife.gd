class_name Wife
extends CharacterBody3D
## Placeholder for the wife: a standing figure. Talking to her plays her
## dialogues in turn, so the subtitles can be read in the game. Her routine,
## and what triggers each line, come in M4.

## Played one per interaction, in order.
@export var dialogues: Array[DialogueSequence] = []
## After the last one: true repeats it, false starts again from the first.
@export var repeat_last := false

var _next := 0


func get_prompt() -> String:
	return "" if Dialogue.is_playing() else "Talk"


func interact(_player: Node) -> void:
	if Dialogue.is_playing() or dialogues.is_empty():
		return
	Dialogue.play(dialogues[_next])
	if _next + 1 < dialogues.size():
		_next += 1
	elif not repeat_last:
		_next = 0
