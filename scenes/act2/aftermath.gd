class_name Aftermath
extends Node3D
## Once she has left the unit that night (`Wife.LEFT_FLAG`), the present is a
## different one (present_overlay.gd): she lies dead by the front door, and the
## nursery opens once the killer has picked its lock, ransacked. main.gd starts this then, beside the parts of
## Act 2, and it runs to the end.
##
## Seeing her there, he says nothing: the player works out for themselves that
## she came back (user, 2026-12-18). Walking into the nursery he says a line in
## each timeline: as she kept it that night, ransacked in the present. Which he
## sees first is up to the player.

@export var data: AftermathData

var _player: Player
## Timelines whose nursery he has walked into.
var _nursery_seen := {}


func begin(player: Player) -> void:
	_player = player
	$NurseryArea.body_entered.connect(func(_body: Node3D) -> void: _on_nursery_entered())
	Events.timeline_changed.connect(func(_timeline: int) -> void:
		if $NurseryArea.overlaps_body(_player):
			_on_nursery_entered())


func _on_nursery_entered() -> void:
	if _nursery_seen.has(GameState.timeline):
		return
	_nursery_seen[GameState.timeline] = true
	var present := GameState.timeline == GameState.Timeline.PRESENT
	Dialogue.play(data.nursery_present_lines if present else data.nursery_past_lines)
