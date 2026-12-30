class_name BindingData
extends Resource
## The binding's end (binding_scene.gd; user, 2026-12-30): once he has altered
## her circle the killer comes down through the nursery ceiling, the circle does
## nothing, he comes at the player, and the wife kills him (no police; the
## player is not hurt). Seconds are counted in
## the past only. Places are in the nursery (x 0 to 3.4, z 0 to 3.6). Lines
## are drafts.

## Her stab, her stare, "go back" and the fades: the same as the old end of
## Act 2 (ending_data.tres; its police lines are not used here).
@export var ending: EndingData

@export_group("He comes")
## After the altering lines, before it starts.
@export var wait_after_lines := 0.8
## The player, by the west wall, the circle in front of him.
@export var stand_at := Vector3(0.75, 0.0, 1.6)
## Sounds in the ceiling, before the panel drops.
@export var ceiling_lines: DialogueSequence
@export var panel_time := 0.5
## He drops from the hole onto the cabinet under it, crouches, steps down.
@export var drop_from := Vector3(1.72, 1.9, 3.2)
@export var cabinet_at := Vector3(1.72, 0.85, 3.25)
@export var drop_time := 0.35
@export var crouch_time := 0.8
@export var floor_at := Vector3(1.7, 0.0, 2.6)
@export var step_time := 0.4
@export var walk_speed := 1.0

@export_group("The circle does nothing")
## In its middle (condo_layout.gd RITUAL_CIRCLE).
@export var circle_at := Vector3(1.7, 0.0, 1.4)
## He stands in it, still; the player looks at the circle.
@export var held_time := 2.0
@export var nothing_lines: DialogueSequence

@export_group("He comes at him")
## Where he stops, his blade up, in front of the player.
@export var strike_at := Vector3(1.55, 0.0, 1.6)

@export_group("She saves him")
## Behind the killer; she came in by the nursery door, unseen.
@export var wife_at := Vector3(1.95, 0.0, 2.3)
## His blade up, before she stabs him.
@export var threat_time := 1.0
