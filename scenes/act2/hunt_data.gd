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
## How far he sees it from; 0 = sight_distance (Act 3, in the dark: she sees him
## farther by his light than without it).
@export var light_sight_distance := 0.0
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

@export_group("Guarding")
## Roam markers (names) she keeps coming back to (Act 3, user 2026-12-30: the
## front door and the living room): after every `guard_every` other places,
## one of these. Empty = none.
@export var guard_points: Array[String] = []
@export var guard_every := 2
## Standing at one of them, instead of look_time.
@export var guard_time := 6.0

@export_group("Close calls")
## Act 3 (user, 2026-12-30): passing close by the spot the player hides in, she
## stops outside it, says one of these and listens; null = never.
@export var linger_lines: DialogueSequence
## How near its way out she has to come, and the chance she stops there.
@export var linger_distance := 2.0
@export var linger_chance := 0.6
## Not at the same spot again for this long.
@export var linger_cooldown := 25.0
## How long she listens, at random between these; under the player's
## breath_time.
@export var linger_min := 3.0
@export var linger_max := 4.5
## After her line, he has this long to hold his breath; breathing after it, or
## gasping, she has him.
@export var breath_grace := 1.2
## The first time (as the act opens), longer.
@export var first_breath_grace := 3.0
## Shown while she listens.
@export var breath_hint := "[Space]  Hold your breath"
## Done listening, the chance she pulls it open anyway.
@export var linger_open_chance := 0.25

@export_group("Remembering")
## Caught in a hiding spot, she remembers it (knowledge, so it outlives the
## death): from then on she always opens it when she passes near, and after
## listening there. Empty = she does not remember.
@export var remember_prefix := ""
## Said as she opens a spot she found him in before.
@export var remember_lines: DialogueSequence

@export_group("Escalation")
## By level (Hunt.escalate(); the last one for any higher): her walking speed
## (times Killer.WALK_SPEED, also times investigate_speed) and roam_open_chance.
@export var level_speed: Array[float] = [1.0]
@export var level_open_chance: Array[float] = []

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
