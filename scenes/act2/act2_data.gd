class_name Act2Data
extends Resource
## Texts and timings of Act 2.

## Seconds before he speaks, once his eyes are open.
@export var arrive_delay := 0.2
@export var warning: DialogueSequence
## Once he has warned her.
@export var prevent_objective := ""
## Said after it, in passing: what he needs to get back.
@export var mirror_lines: DialogueSequence
