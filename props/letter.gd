class_name Letter
extends StaticBody3D
## A letter he can read, as often as he likes.

@export var letter: LetterText
## Cannot be read while this GameState flag is false. Empty = always readable.
@export var needs_flag := ""


func get_prompt() -> String:
	return "Read the letter" if needs_flag == "" or GameState.get_flag(needs_flag, false) else ""


func interact(_player: Node) -> void:
	if get_prompt() != "":
		Events.letter_opened.emit(letter)
