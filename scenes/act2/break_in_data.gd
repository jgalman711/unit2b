class_name BreakInData
extends Resource
## Timings and captions of the break-in (break_in.gd). Seconds are counted in
## the past only.

## From the power cut to someone trying the front door.
@export var door_delay := 20.0
## How often the handle is tried, and the time between.
@export var door_tries := 3
@export var door_try_gap := 1.3
## From the last try at the door to the killer on the balcony.
@export var window_delay := 20.0
## How often he tries the window before doing something about it.
@export var window_tries := 2
@export var window_try_gap := 1.1
## The pause before he breaks the glass, and reaching in for the latch.
@export var break_pause := 1.5
@export var reach_time := 1.6
## Once he has slid it open, before he steps in.
@export var open_wait := 0.8

@export_group("Captions")
## Closed captions until there is sound (M8); no speaker.
@export var door_lines: DialogueSequence
@export var window_lines: DialogueSequence
@export var glass_lines: DialogueSequence
@export var latch_lines: DialogueSequence

## Shown once he is in, until the hunt is built.
@export var next_step := ""
