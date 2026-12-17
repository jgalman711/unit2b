class_name LetterText
extends Resource
## Something written that he can read, e.g. the neighbor's note.

## Sent with Events.letter_closed, so story beats can wait for it.
@export var id := ""
## True while the wording is a placeholder the lore bible has not settled.
@export var is_draft := true
@export_multiline var text := ""
## Notifications on a locked phone, not writing on paper. Each is a block in
## `text`, with a blank line between. With two lines, the first is who and when.
@export var on_phone := false
