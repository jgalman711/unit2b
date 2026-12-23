class_name HideSpot
extends LabelledProp
## A place to hide in (built by condo_shell.gd from condo_layout.gd's HIDING).
## Hidden, the player stands at `hide_at` with his eyes at `eye`, looking towards
## `look_at`, and cannot move; E takes him out to `leave_at` (player.gd). He can
## still use her phone in there, signal allowing.
##
## The killer does not see him there, unless the flashlight is on, he saw him get
## in, or he walks right into him. But he opens hiding spots: near a noise he
## heard, and now and then as he roams (hunt.gd). Opened with the player inside,
## he is found. He does not open the nursery's (he does not search it again once
## he has looked round it) nor the hidden space (he does not know it is there):
## `killer_opens` (HIDING's "safe" in condo_layout.gd).

@export var hide_at := Vector3.ZERO
@export var eye := 1.5
@export var look_at := Vector3.ZERO
@export var leave_at := Vector3.ZERO
@export var hide_prompt := "Hide"
## What E does while he is in it.
@export var leave_text := "Stop hiding"
## Cannot be used while this GameState flag is false. Empty = always.
@export var needs_flag := ""
@export var killer_opens := true


func _ready() -> void:
	super()
	add_to_group(&"hide_spots")


func get_prompt() -> String:
	if _is_silent() or (needs_flag != "" and not GameState.get_flag(needs_flag, false)):
		return ""
	return hide_prompt


func interact(player: Node) -> void:
	if get_prompt() != "" and player is Player:
		(player as Player).hide_in(self)
