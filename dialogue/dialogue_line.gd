class_name DialogueLine
extends Resource
## One subtitle.

@export var speaker: DialogueSpeaker
@export_multiline var text := ""
## Seconds on screen. 0 = worked out from the length of the text.
@export var duration := 0.0
