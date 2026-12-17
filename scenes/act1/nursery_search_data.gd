class_name NurserySearchData
extends Resource
## Texts and distances of the nursery search.

## The same as after the warning (first_trip_data.tres).
@export var objective := ""

@export_group("Her body")
## When he finds her in the new place.
@export var body_lines: DialogueSequence
## See Player.sees().
@export var notice_distance := 1.7
@export var notice_angle := 32.0
@export var touch_distance := 0.9

@export_group("The nursery")
## When he walks in.
@export var nursery_lines: DialogueSequence
## The same as look_lines in cult_box.tscn; after it he knows the password.
@export var box_lines: DialogueSequence

@export_group("The neighbor")
## Seconds from her leaving to the power cut, which starts Act 2. At least
## 15 (user, 2026-12-18).
@export var power_cut_delay := 15.0
## Shown then, until Act 2 is built.
@export var act_over := ""

## Shown when he arrives in the past with the password, until that is built.
@export var next_step := ""
