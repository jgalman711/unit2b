class_name HuntData
extends Resource
## Timings, sight and captions of the hunt (hunt.gd). Seconds are counted in the
## past only.

@export_group("Searching")
## Standing at a "look" point of his route.
@export var look_time := 2.5
## Opening or closing a door.
@export var door_time := 0.7
## Kneeling at the nursery door the second time, until its lock gives.
@export var pick_time := 8.0

@export_group("Hearing")
## Going to look where he heard a noise.
@export var investigate_speed := 2.2
## Looking round there.
@export var investigate_time := 3.0

@export_group("Hiding spots")
## Pulling a hiding spot open and looking in.
@export var open_time := 1.5
## After looking where he heard a noise, he opens the hiding spots this near it,
## nearest first, at most `spots_per_noise`.
@export var search_radius := 3.0
@export var spots_per_noise := 2
## At each place he looks at, roaming, the chance he opens one near it.
@export var roam_open_chance := 0.3
## Walking this close to where the player hides, he finds him.
@export var bump_distance := 0.6
## Caption as he pulls one open.
@export var open_lines: DialogueSequence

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
## The final chase (user 2026-12-23): walking a little faster than the player
## walks (2.4), and if the player runs, faster than his sprint (4.4).
@export var final_walk_speed := 2.6
@export var final_run_speed := 5.0

@export_group("The neighbor")
## Picking the lock the first time, until 2A knocks at the front door.
@export var knock_after := 4.0
## Startled, he stands there this long before he goes to look.
@export var startle_time := 1.2
## At the peephole, ready, until the neighbor leaves.
@export var peep_time := 4.0
## Then he listens a little longer.
@export var listen_time := 2.0
## From picking the lock again to the note under the front door. Less than
## pick_time: he is busy and does not notice.
@export var note_delay := 3.5

@export_group("Captions")
## Closed captions until there is sound (M8); no speaker.
@export var pick_lines: DialogueSequence
@export var knock_lines: DialogueSequence
@export var leave_lines: DialogueSequence
@export var note_lines: DialogueSequence

@export_group("Death")
## Shown over black when he catches the player, before the checkpoint loads.
@export var caught_text := ""
@export var caught_time := 2.5
