class_name EndingData
extends Resource
## The end of Act 2 (police_arrival.gd): the wait for the police, their last
## call, and the wife killing the killer (user, 2026-12-23). Seconds are counted
## in the past only. Lines are drafts.

@export_group("The wait")
## From the end of his call until the police call one last time: their drive,
## never shown (2 to 3 minutes, user 2026-12-23).
@export var drive_time := 150.0
## It rings, a noise the killer hears this far (he knows where the player is
## from then on anyway); then it connects by itself.
@export var ring_noise := 11.0
@export var ring_lines: DialogueSequence
## They are almost there.
@export var almost_lines: DialogueSequence

@export_group("She kills him")
## Fades in the cutscene.
@export var fade_time := 0.6
## In front of the sofa, on the floor, along it: the player (east of it, facing
## west), the killer between them, and the wife behind him, a little to one side.
@export var stand_at := Vector3(7.5, 0.0, 6.3)
@export var killer_at := Vector3(6.2, 0.0, 6.3)
@export var wife_at := Vector3(5.4, 0.0, 5.85)
## His blade up, about to stab, before she does.
@export var threat_time := 1.2
@export var raise_time := 0.35
@export var stab_lines: DialogueSequence
@export var fall_time := 0.6
## She looks at the player, before the police come in.
@export var stare_time := 3.0

@export_group("The police come in")
## The police and her; while she speaks, the player looks at her.
@export var inside_lines: DialogueSequence
@export var wife_speaker: DialogueSpeaker
## Then she tells him to go back (a conversation); after it only the mirror is
## left to him.
@export var go_back_lines: DialogueSequence
## Shown once it is over, until he uses the mirror (user 2026-12-23).
@export var go_back_hint := "[Q]  Go back"
