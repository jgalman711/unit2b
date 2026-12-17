class_name Letter
extends StaticBody3D
## A letter he can read, as often as he likes.

@export var letter: LetterText
@export var prompt := "Read the letter"
## Cannot be read while this GameState flag is false. Empty = always readable.
@export var needs_flag := ""
## What he knows once he has read it, for GameState.learn(). Empty = nothing.
@export var learns := ""


func _ready() -> void:
	Events.letter_closed.connect(_on_letter_closed)


func get_prompt() -> String:
	return prompt if needs_flag == "" or GameState.get_flag(needs_flag, false) else ""


func interact(_player: Node) -> void:
	if get_prompt() != "":
		Events.letter_opened.emit(letter)


func _on_letter_closed(id: String) -> void:
	if learns != "" and id == letter.id:
		GameState.learn(learns)
