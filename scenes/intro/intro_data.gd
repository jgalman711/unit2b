class_name IntroData
extends Resource
## Timings, texts and dialogue of the intro.

@export_group("Getting ready")
## Black screen clearing at the start, in seconds.
@export var fade_in_time := 2.5
@export var ready_lines: DialogueSequence
@export var talk_objective := ""

@export_group("Blackout")
## The conversation he passes out in.
@export var packed: DialogueSequence
@export var pass_out_time := 1.8
## How long it stays black.
@export var black_time := 2.5
@export var wake_time := 1.6
@export var wake_lines: DialogueSequence
## How long he takes to put the mirror back.
@export var return_time := 1.6
@export var compartment_lines: DialogueSequence

@export_group("Goodbye")
@export var goodbye_objective := ""
@export var goodbye: DialogueSequence
@export var leave_objective := ""

@export_group("Leaving")
@export var fade_out_time := 1.2
@export var card_text := ""
@export var card_time := 3.0
