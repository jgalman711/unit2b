class_name LetterText
extends Resource
## Something written that he can read, e.g. the letter in his wife's hand.

## Sent with Events.letter_closed, so story beats can wait for it.
@export var id := ""
## True while the wording is a placeholder the lore bible has not settled.
@export var is_draft := true
@export_multiline var text := ""
## Scrawled in blood: large, red, crooked. Keep the text to a few words.
@export var in_blood := false
