class_name Letter
extends StaticBody3D
## A letter he can read, as often as he likes.

@export var letter: LetterText


func get_prompt() -> String:
	return "Read the letter"


func interact(_player: Node) -> void:
	Events.letter_opened.emit(letter)
