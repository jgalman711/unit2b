class_name Door
extends Node3D
## Hinged door. This node sits on the hinge; its first child is the door slab,
## an AnimatableBody3D with its origin on the hinge. The slab itself is
## rotated, because an AnimatableBody3D only syncs its collision when its own
## transform changes, not its parent's. Open state lives in GameState as
## "<door_id>_open".

const SWING_TIME := 0.45
## He locked the front door that night. The killer then comes in by the balcony.
const FRONT_LOCKED_FLAG := "front_locked"

@export var door_id := ""
@export var label := "Door"
## Rotation around the hinge when fully open, in degrees.
@export var open_angle_deg := 90.0
## Locked while this GameState flag is false. Empty = never locked.
@export var unlock_flag := ""
## Shows refuse_message instead of opening while this GameState flag is false.
## Empty = always usable.
@export var usable_flag := ""
@export var refuse_message := ""
## In the past, after the intro, he can lock the door instead of opening it; this
## GameState flag is then true. Empty = no lock.
@export var lock_flag := ""

var _slab: Node3D
var _tween: Tween


func _ready() -> void:
	_slab = get_child(0)
	_slab.rotation.y = _angle_for(is_open())
	Events.flag_changed.connect(_on_flag_changed)


func is_open() -> bool:
	return GameState.get_flag(_open_flag(), false)


func is_locked() -> bool:
	return unlock_flag != "" and not GameState.get_flag(unlock_flag, false)


func is_usable() -> bool:
	return usable_flag == "" or GameState.get_flag(usable_flag, false)


## The lock is what matters about this door now, not opening it.
func _has_lock() -> bool:
	return lock_flag != "" and GameState.timeline == GameState.Timeline.PAST \
			and not GameState.get_flag(LabelledProp.SILENT_FLAG, false)


func get_prompt() -> String:
	if _has_lock():
		return "%s (locked)" % label if GameState.get_flag(lock_flag, false) else "Lock the %s" % label.to_lower()
	if not is_usable():
		return label
	if is_locked():
		return "%s (locked)" % label
	return ("Close " if is_open() else "Open ") + label.to_lower()


func interact(_player: Node) -> void:
	if _has_lock():
		if GameState.get_flag(lock_flag, false):
			Events.message_shown.emit("It's locked.")
		else:
			GameState.set_flag(_open_flag(), false)
			GameState.set_flag(lock_flag, true)
		return
	if not is_usable():
		Events.message_shown.emit(refuse_message)
		return
	if is_locked():
		Events.message_shown.emit("It's locked.")
		return
	GameState.set_flag(_open_flag(), not is_open())


## Someone tries it from the other side: the slab jolts a little, and holds.
func rattle() -> void:
	if is_open():
		return
	if _tween:
		_tween.kill()
	var give := deg_to_rad(signf(open_angle_deg) * 1.2)
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	for angle: float in [give, give * 0.3, give * 0.8, 0.0]:
		_tween.tween_property(_slab, "rotation:y", angle, 0.07)


func _open_flag() -> String:
	return "%s_open" % door_id


func _angle_for(open: bool) -> float:
	return deg_to_rad(open_angle_deg) if open else 0.0


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name != _open_flag():
		return
	if _tween:
		_tween.kill()
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_property(_slab, "rotation:y", _angle_for(bool(value)), SWING_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
