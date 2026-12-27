class_name CeilingHatch
extends StaticBody3D
## The bathroom's ceiling access panel (user, 2026-12-28; built by
## condo_shell.gd from condo_layout.gd CEILING_HATCH). Its screws are loose.
##
## Once the front door and both balcony windows are locked that night, the
## killer comes in through the ceiling instead: in the present the panel is
## pushed up out of its frame, with dust on the floor under it and a shoe print
## on the toilet lid where he stepped down (`came_through()`). Nothing is forced.
##
## In the past, with the screwdriver from a kitchen cabinet (KitchenCabinet), he can tighten
## its screws: `SHUT_FLAG`. Then in the present it is shut, and she lies a little
## differently (present_overlay.gd). Only that night: in the present nothing he
## does to it changes anything.

const SHUT_FLAG := "ceiling_hatch_shut"
## Act 1 is over (user, 2026-12-28): he has screwed the panel shut that night and
## come back to the present (her head tilted differently). From then on she is in
## the nursery that night, at the crib, its door open (past_overlay.gd,
## condo_layout.gd PAST_OPEN). Knowledge, so the past knows it too.
const ACT2_KNOWN := "act2_started"

## The screws: how far they hang below the panel, loose and tightened.
const SCREW_LOOSE_Y := -0.031
const SCREW_TIGHT_Y := -0.024

@onready var _panel: Node3D = $Panel
@onready var _hole: Node3D = $Hole
@onready var _screws: Node3D = $Screws
@onready var _traces: Node3D = $Traces


func _ready() -> void:
	if Engine.is_editor_hint():
		return
	Events.flag_changed.connect(func(_flag: String, _value: Variant) -> void: _update())
	Events.timeline_changed.connect(func(timeline: int) -> void:
		_update()
		if timeline == GameState.Timeline.PRESENT and is_shut():
			GameState.learn(ACT2_KNOWN))
	_update()


static func is_shut() -> bool:
	return GameState.get_flag(SHUT_FLAG, false)


## True in the present if the killer came down through it: everything else was
## locked that night, and it was not screwed shut.
static func came_through() -> bool:
	return GameState.timeline == GameState.Timeline.PRESENT and GameState.get_flag(Door.FRONT_LOCKED_FLAG, false) \
			and EntryWindow.all_locked() and not is_shut()


func _can_tighten() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and not is_shut() and KitchenCabinet.has_screwdriver()


func get_prompt() -> String:
	if GameState.get_flag(LabelledProp.SILENT_FLAG, false) or came_through():
		return ""
	return "Tighten the screws" if _can_tighten() else "Ceiling panel"


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	if _can_tighten():
		GameState.set_flag(SHUT_FLAG, true)
		return
	Events.message_shown.emit("Screwed tight." if is_shut() else "The screws are loose.")


func _update() -> void:
	var open := came_through()
	_panel.visible = not open
	_screws.visible = not open
	_hole.visible = open
	_traces.visible = open
	for screw: Node3D in _screws.get_children():
		screw.position.y = SCREW_TIGHT_Y if is_shut() else SCREW_LOOSE_Y
