class_name IntroData
extends Resource
## Timings, texts and dialogue of the intro.

@export_group("Mirror")
## Black screen clearing at the start, in seconds.
@export var fade_in_time := 2.5
## How long he stands holding the mirror once the picture is clear.
@export var hold_time := 2.0
## How long he takes to put it down.
@export var release_time := 1.6

@export_group("Wife")
@export var goodbye: DialogueSequence
@export var talk_objective := ""
@export var leave_objective := ""

@export_group("Leaving")
@export var fade_out_time := 1.2
@export var card_text := ""
@export var card_time := 3.0
