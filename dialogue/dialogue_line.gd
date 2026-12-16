class_name DialogueLine
extends Resource
## One subtitle.

@export var speaker: DialogueSpeaker
@export_multiline var text := ""
## Seconds on screen when played timed (Dialogue.play). 0 = worked out from
## the length of the text. In a conversation a line waits for a click.
@export var duration := 0.0
