class_name Act1Data
extends Resource
## Texts, timings and distances of Act 1.

@export_group("Coming home")
@export var home_objective := ""
## Seconds before he calls out.
@export var home_delay := 3.0
@export var home_lines: DialogueSequence
## Shown after he has called out.
@export var flashlight_hint := ""

@export_group("Her body")
@export var body_lines: DialogueSequence
@export var body_objective := ""
@export var letter: LetterText
## If he has not found the mirror this long after the letter, in seconds, he
## thinks of where to look.
@export var search_time := 75.0
@export var search_lines: DialogueSequence
## Shown once he has the mirror.
@export var mirror_hint := ""
## He notices her from this far, if she is in view with nothing between.
@export var notice_distance := 1.7
## How far off the middle of the screen she can be, in degrees.
@export var notice_angle := 32.0
## This close he notices her whichever way he looks.
@export var touch_distance := 0.9
