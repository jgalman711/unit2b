class_name Aftermath
extends Node3D
## Once she has left the unit that night (`Wife.LEFT_FLAG`), the present is a
## different one (present_overlay.gd): she lies dead by the front door, and the
## nursery stands open, ransacked. main.gd starts this then, beside the parts of
## Act 2, and it runs to the end.
##
## Seeing her there, he says a line. Walking into the nursery he says one in
## each timeline: as she kept it that night, ransacked in the present. Which he
## sees first is up to the player.

@export var data: AftermathData

var _player: Player
var _face: Node3D
## Timelines whose nursery he has walked into.
var _nursery_seen := {}


## `face` is the point on her body by the front door.
func begin(player: Player, face: Node3D) -> void:
	_player = player
	_face = face
	$NurseryArea.body_entered.connect(func(_body: Node3D) -> void: _on_nursery_entered())
	Events.timeline_changed.connect(func(_timeline: int) -> void:
		if $NurseryArea.overlaps_body(_player):
			_on_nursery_entered())


func _physics_process(_delta: float) -> void:
	if _player != null and GameState.timeline == GameState.Timeline.PRESENT and _player.can_act() \
			and _player.sees(_face.global_position, data.notice_distance, data.notice_angle, data.touch_distance):
		set_physics_process(false)
		Dialogue.converse(data.body_lines, _face)


func _on_nursery_entered() -> void:
	if _nursery_seen.has(GameState.timeline):
		return
	_nursery_seen[GameState.timeline] = true
	var present := GameState.timeline == GameState.Timeline.PRESENT
	Dialogue.play(data.nursery_present_lines if present else data.nursery_past_lines)
