class_name PhoneText
extends LetterText
## Her phone: `text` is its lock screen, the rest is what is on it once it is
## unlocked. Each is in blocks with a blank line between. With two lines, the
## first is who and when.

@export_multiline var messages := ""
@export_multiline var missed_calls := ""
## Why a call does not go through. Empty = it does.
@export var no_service := ""
## Emergency without full signal (that night).
@export var weak_signal := ""
## Pressing Emergency again after the police have been called.
@export var called_text := ""
