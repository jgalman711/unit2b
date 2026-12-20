class_name LetterText
extends Resource
## Something written that he can read, e.g. the neighbor's note.

## Sent with Events.letter_closed, so story beats can wait for it.
@export var id := ""
## True while the wording is a placeholder the lore bible has not settled.
@export var is_draft := true
@export_multiline var text := ""
## Shown instead of writing on paper, e.g. the cover of a book.
@export var picture: Texture2D
