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

@export_group("The neighbor")
## Seconds from her leaving to the power cut, which starts Act 2. At least
## 15 (user, 2026-12-18).
@export var power_cut_delay := 15.0
