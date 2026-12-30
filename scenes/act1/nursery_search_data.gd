class_name NurserySearchData
extends Resource
## Texts and distances of the nursery search.

## The same as after the warning (first_trip_data.tres).
@export var objective := ""
## Under it once he has looked at the ceiling the killer came through
## (CeilingHatch.ACT2_KNOWN; user, 2026-12-28).
@export var catch_objective := ""

@export_group("Her body")
## When he has seen her still dead (no line, user 2026-12-21); see Player.sees().
@export var notice_distance := 1.7
@export var notice_angle := 32.0
@export var touch_distance := 0.9

@export_group("The neighbor")
## Seconds from her leaving to the power cut, which starts Act 2. At least
## 15 (user, 2026-12-18).
@export var power_cut_delay := 15.0
