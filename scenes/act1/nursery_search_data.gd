class_name NurserySearchData
extends Resource
## Texts and distances of the nursery search.

@export_group("Her body")
@export var check_objective := ""
## When he finds her in the new place.
@export var body_lines: DialogueSequence
## See Player.sees().
@export var notice_distance := 1.7
@export var notice_angle := 32.0
@export var touch_distance := 0.9

@export_group("The key")
## Go back and talk to his wife.
@export var ask_objective := ""
## Once she has told him where it is.
@export var key_objective := ""

@export_group("The nursery")
@export var nursery_objective := ""
## When he walks in.
@export var nursery_lines: DialogueSequence
@export var search_objective := ""
## The same as look_lines in cult_box.tscn; after it he knows the password.
@export var box_lines: DialogueSequence
@export var return_objective := ""

## Shown when he arrives in the past with the password, until that is built.
@export var next_step := ""
