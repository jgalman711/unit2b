class_name HuntData
extends Resource
## Timings, sight and captions of the hunt (hunt.gd). Seconds are counted in the
## past only.

@export_group("Searching")
## Standing at a "look" point of his route.
@export var look_time := 2.5
## Opening or closing a door.
@export var door_time := 0.7
## Kneeling at the nursery door, picking its lock.
@export var pick_time := 6.0

@export_group("Sight")
## He sees in the dark; only walls and furniture hide the player (build plan:
## around 90 degrees, 12 m).
@export var sight_angle := 90.0
@export var sight_distance := 12.0
## With the flashlight on he sees it from any side.
@export var light_sight_angle := 360.0
## Closer than this he notices the player whichever way he faces.
@export var touch_distance := 1.0
## How long the player has to be in sight before he gives chase.
@export var notice_time := 0.3

@export_group("Chase")
## Slightly under the player's sprint (4.4), so chase loops work.
@export var run_speed := 4.0
## Closer than this he has caught the player.
@export var catch_distance := 0.8
## Where he last saw the player, he looks round this long before going back.
@export var look_around_time := 3.0

@export_group("The neighbor")
## From the start of the hunt to 2A knocking at the front door.
@export var knock_delay := 30.0
## He stands still, listening, this long.
@export var knock_freeze := 5.0
## From the knock to the note under the door.
@export var note_delay := 2.5

@export_group("Captions")
## Closed captions until there is sound (M8); no speaker.
@export var pick_lines: DialogueSequence
@export var knock_lines: DialogueSequence
@export var note_lines: DialogueSequence

@export_group("Death")
## Shown over black when he catches the player, before the checkpoint loads.
@export var caught_text := ""
@export var caught_time := 2.5

## Shown once he stands at the front door, until what comes after is built.
@export var next_step := ""
