class_name Act3Data
extends Resource
## Texts and distances of Act 3.

@export var check_objective := ""
## When he finds that she is still dead.
@export var body_lines: DialogueSequence
@export var key_objective := ""
## Once he has the key.
@export var nursery_objective := ""

@export_group("Seeing her")
## See Player.sees().
@export var notice_distance := 3.0
@export var notice_angle := 32.0
@export var touch_distance := 1.2
