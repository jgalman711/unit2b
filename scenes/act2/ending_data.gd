class_name EndingData
extends Resource
## The end of Act 2 (police_arrival.gd): the police calling back, the totems,
## the killer's collapse and the police coming in (user, 2026-12-21).
## Seconds are counted in the past only. Lines are drafts.

@export_group("The police call back")
## From the end of his call until the police call back: their drive.
@export var drive_time := 45.0
## It rings once, a noise the killer hears this far; then it connects by itself.
@export var ring_noise := 11.0
@export var ring_lines: DialogueSequence
## The officers are at the building, but there is no unit 2B.
@export var missing_lines: DialogueSequence

@export_group("The totems")
## Holding E this long breaks one; while held, a noise this often.
@export var break_time := 2.0
@export var break_noise := 9.0
@export var break_noise_every := 0.7
@export var break_lines: DialogueSequence

@export_group("The killer collapses")
## Fades in the cutscene.
@export var fade_time := 0.6
@export var pain_lines: DialogueSequence
@export var pain_time := 3.0
@export var collapse_lines: DialogueSequence
@export var collapse_time := 2.5
## Where the player watches from: on the floor, x and z; he looks at the sofa.
@export var watch_from := Vector3(4.0, 0.0, 5.7)

@export_group("The police come in")
## From his collapse until they call one last time (at least 30 s, user
## 2026-12-21/22): her phone rings and connects by itself, as before.
@export var arrival_after := 30.0
## They found the unit: hold on tight.
@export var found_lines: DialogueSequence
## From the end of that call until they knock.
@export var knock_after := 5.0
## They knock until he opens the front door himself (user 2026-12-22), again
## this often.
@export var knock_lines: DialogueSequence
@export var knock_again := 12.0
@export var inside_lines: DialogueSequence
## Where the player stands when they come in, facing the front door.
@export var meet_at := Vector3(1.4, 0.0, 7.2)
## Over black at the end.
@export var end_text := "End of Act 2"
