class_name LetterText
extends Resource
## Something written that he can read, e.g. the neighbor's note.

## Sent with Events.letter_closed, so story beats can wait for it.
@export var id := ""
## True while the wording is a placeholder the lore bible has not settled.
@export var is_draft := true
@export_multiline var text := ""
## More than one page (her diary in the box): read in turn in place of `text`.
@export_multiline var pages: PackedStringArray = []
## Shown instead of writing on paper, e.g. the cover of a book. With `pages`
## too, it is the first page (the cult's book, user 2026-12-30).
@export var picture: Texture2D
## What he knows once he has turned to a page: page number as shown (1 = the
## first) to the key for GameState.learn().
@export var page_learns: Dictionary[int, String] = {}
