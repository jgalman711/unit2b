class_name Act3Data
extends Resource
## Act 3's story values (act3.gd).

@export_group("Arriving")
## In seconds: the light the present opens on, the first time after that night,
## fading.
@export var light_time := 2.5

@export_group("Her")
## Talking to her the day after: one conversation (no options, user 2026-12-24)
## in which he learns who she is, and lets slip that he wants to get away from
## her (never said outright). When it is over she gets up and goes to the master
## bedroom (pot_lines).
@export var day_after_lines: DialogueSequence
## Talking to her in the present: the first time he is glad she is alive; after
## that, `present_again_lines`.
@export var present_lines: DialogueSequence
@export var present_again_lines: DialogueSequence
## Once he has tried the front door, talking to her in the present he asks for
## the code: the day after is in the past. Then his thought, said in passing, and
## after it, unless he has the mirror already, his objective is to find it
## (user 2026-12-24).
@export var mirror_hint_lines: DialogueSequence
@export var that_day_lines: DialogueSequence
@export var find_mirror_text := "Find the mirror"
## How fast she turns to keep him in sight (higher = faster).
@export var watch_turn := 4.0

@export_group("The day after")
## Trying the front door that day before he has talked to her: he will not go
## without that (said in passing; he never finds it locked that day, though it is).
@export var leave_first_lines: DialogueSequence
## The same, after she has asked him to check the pot, until he has.
@export var watch_pot_lines: DialogueSequence
## As she gets up after their talk, on her way to the master bedroom (said in
## passing): would he check the pot.
@export var pot_lines: DialogueSequence
## The pot on the kitchen counter, looked at.
@export var pot_message := "It's simmering."

@export_group("Peeking")
## Once she is at the front door, he in a room with its door open: in seconds,
## how long before she peeks in at him round the doorway (once a visit, only
## while he is not looking there); how long he sees her before she pulls back;
## how long she peeks unseen at most.
@export var peek_delay := 2.5
@export var peek_hold := 0.5
@export var peek_max := 8.0
## How far she leans to show her head in the doorway, in degrees.
@export var peek_lean := 28.0

@export_group("The code")
## The front door's code in the present. Draft (user, 2026-12-24: placeholder);
## it is also in her messages, dialogue/letters/wife_phone_day_after.tres: change
## both together.
@export var door_code := "0917"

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
