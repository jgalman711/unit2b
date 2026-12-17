class_name FirstTripData
extends Resource
## Texts and timings of the first trip.

## Seconds before he speaks, once his eyes are open.
@export var arrive_delay := 0.2
@export var warning: DialogueSequence
## Once he has warned her.
@export var prevent_objective := ""
## Shown once he has the mirror.
@export var mirror_hint := ""
