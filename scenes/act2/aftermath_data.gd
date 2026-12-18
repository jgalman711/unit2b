class_name AftermathData
extends Resource
## Lines and distances for what he finds once she has left the unit that night
## (aftermath.gd).

@export_group("Her body by the front door")
@export var body_lines: DialogueSequence
## See Player.sees().
@export var notice_distance := 2.6
@export var notice_angle := 40.0
@export var touch_distance := 0.9

@export_group("The nursery")
## Walking in that night, when it is as she kept it.
@export var nursery_past_lines: DialogueSequence
## Walking in in the present, when it is ransacked.
@export var nursery_present_lines: DialogueSequence
