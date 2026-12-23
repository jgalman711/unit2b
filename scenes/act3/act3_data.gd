class_name Act3Data
extends Resource
## Act 3's story values (act3.gd).

@export_group("Arriving")
## In seconds: the light the present opens on, the first time after that night,
## fading.
@export var light_time := 2.5

@export_group("Her")
## What he can say to her the day after. Once he has asked everything that does
## not end the talk, the choice that needs Act3.TALKED_OUT shows: the divorce.
@export var topics: DialogueTopics
## The divorce: when it is over she goes to hide the front door key.
@export var divorce_lines: DialogueSequence
## Talking to her the day after, once he has told her.
@export var after_lines: DialogueSequence
## Talking to her in the present.
@export var present_lines: DialogueSequence
## How fast she turns to keep him in sight (higher = faster).
@export var watch_turn := 4.0

@export_group("The key")
## In seconds, that day: how long she stands at the bed (hiding the key, or
## checking it is still there), and how long she sits between checks.
@export var at_bed_time := 2.5
@export var check_every := 25.0
## How far the pillow lifts while she is at it.
@export var pillow_lift := 0.12

@export_group("The end")
## In seconds: the front door open, the corridor before him, before the blow.
@export var door_hold := 1.2
## The blow from behind: the screen cuts to black with it.
@export var hit_lines: DialogueSequence
## In seconds: black before the end text.
@export var black_hold := 2.5
## Draft (user, 2026-12-23: the end is the blow; what shows after it is open).
@export var end_text := "The End"
## How far behind him she stands when it comes, in metres.
@export var behind := 0.7
