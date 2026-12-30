class_name CeilingHatch
extends StaticBody3D
## The nursery's ceiling access panel, over the cabinet (user, 2026-12-28; built
## by condo_shell.gd from condo_layout.gd CEILING_HATCH).
##
## Locking the front door and both balcony windows that night does not save her:
## the killer comes in through the ceiling instead (`came_through()`). Then in
## the present the panel hangs down from its frame, with dust under it and a
## shoe print on the cabinet he stepped down on; the nursery door stands ajar
## (`NURSERY_UNLOCKED`, set in the present only), the cult's things are gone
## from the nursery and her head lies tilted differently (present_overlay.gd).
## Nothing he can do closes it.
##
## Looking at it there he understands (`LOOK_LINES`): he has to catch the
## killer. That ends Act 1 (`ACT2_KNOWN`) and adds the sub-objective "Find a way
## to catch the killer" (NurserySearch).

## Act 2 has begun: he has looked at the ceiling the killer came through.
## Knowledge, so the past knows it too.
const ACT2_KNOWN := "act2_started"
## Set in the present once the killer came through: the nursery door stands
## ajar there (condo_layout.gd PRESENT_AJAR).
const NURSERY_UNLOCKED := "nursery_unlocked"
const LOOK_LINES := preload("res://dialogue/lines/act1_ceiling.tres")
## Set that night when he comes down through it after the binding (BindingScene):
## open in the past too.
const DROPPED_FLAG := "ceiling_dropped"

@onready var _panel: Node3D = $Panel
@onready var _hole: Node3D = $Hole
@onready var _traces: Node3D = $Traces


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	Events.flag_changed.connect(func(_flag: String, _value: Variant) -> void: _update())
	Events.timeline_changed.connect(func(_timeline: int) -> void: _update())
	Events.dialogue_finished.connect(func(id: String) -> void:
		if id == LOOK_LINES.id:
			GameState.learn(ACT2_KNOWN))
	_update()


## Everything he can lock that night is locked, so the killer uses the ceiling.
static func locked_out() -> bool:
	return GameState.get_flag(Door.FRONT_LOCKED_FLAG, false) and EntryWindow.all_locked()


## True in the present once the killer came down through it.
static func came_through() -> bool:
	return GameState.timeline == GameState.Timeline.PRESENT and locked_out()


func get_prompt() -> String:
	if GameState.get_flag(LabelledProp.SILENT_FLAG, false) or not came_through():
		return ""
	return "Look at the ceiling"


func interact(_player: Node) -> void:
	if get_prompt() != "":
		Dialogue.play(LOOK_LINES)


func _update() -> void:
	var open: bool = came_through() or GameState.get_flag(DROPPED_FLAG, false)
	_panel.visible = not open
	_hole.visible = open
	_traces.visible = open
	if came_through() and not GameState.get_flag(NURSERY_UNLOCKED, false):
		GameState.set_flag(NURSERY_UNLOCKED, true)
