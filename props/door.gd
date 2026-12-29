class_name Door
extends Node3D
## Hinged door. This node sits on the hinge; its first child is the door slab,
## an AnimatableBody3D with its origin on the hinge. The slab itself is
## rotated, because an AnimatableBody3D only syncs its collision when its own
## transform changes, not its parent's. Open state lives in GameState as
## "<door_id>_open".
##
## With `present_ajar_flag` set, the door in the present is unlocked and stands
## slightly open while that flag is true, until he moves it there. How it stands
## that night does not matter then.

const SWING_TIME := 0.45
## He locked the front door that night. The killer then comes in by the balcony.
const FRONT_LOCKED_FLAG := "front_locked"

## He tried it and it would not open: it is locked.
signal tried_locked

@export var door_id := ""
@export var label := "Door"
## Rotation around the hinge when fully open, in degrees.
@export var open_angle_deg := 90.0
## Locked while this GameState flag is false. Empty = never locked.
@export var unlock_flag := ""
## Locked in the past while this GameState flag is true (and only there: the
## present is not touched). Empty = never.
@export var past_locked_flag := ""
## Shows refuse_message instead of opening while this GameState flag is false.
## Empty = always usable.
@export var usable_flag := ""
@export var refuse_message := ""
## In the past, after the intro, he can lock the door instead of opening it; this
## GameState flag is then true. Empty = no lock.
@export var lock_flag := ""
## With lock_flag set in the past: he does not find it locked there. The prompt
## is a plain "Open", and trying it shows nothing but tried_locked (a story script
## has him say why he stays instead; Act 3, user 2026-12-24).
@export var past_lock_unseen := false
## In the present, while this GameState flag is true: unlocked, and ajar until he
## moves it. Empty = never.
@export var present_ajar_flag := ""
## In the past, once this is known (GameState.knows): unlocked, and standing open
## until he moves it there (Act 2: she has left the nursery open, user
## 2026-12-28). The present is not touched. Empty = never.
@export var past_open_known := ""
## In the present, while this GameState flag is true he has its key (the
## nursery's, NurseryKey): locked, he can unlock it with it (`<id>_key_unlocked`,
## set in the present). Empty = no key.
@export var key_flag := ""
@export var ajar_angle_deg := 25.0
## Along the wall from the hinge, in metres.
@export var width := 0.8

var _slab: Node3D
var _tween: Tween


func _ready() -> void:
	_slab = get_child(0)
	_slab.rotation.y = _target_angle()
	Events.flag_changed.connect(_on_flag_changed)
	Events.timeline_changed.connect(func(_timeline: int) -> void: _swing())
	Events.learned.connect(func(key: String) -> void:
		if key == past_open_known:
			_swing())


func is_open() -> bool:
	if _open_in_present():
		return GameState.get_flag(_moved_flag(), false)
	if _open_in_past():
		return GameState.get_flag(_past_open_flag(), true)
	return GameState.get_flag(_open_flag(), false)


func is_locked() -> bool:
	if past_locked_flag != "" and GameState.timeline == GameState.Timeline.PAST \
			and GameState.get_flag(past_locked_flag, false):
		return true
	return unlock_flag != "" and not GameState.get_flag(unlock_flag, false) and not _open_in_present() \
			and not _open_in_past() and not GameState.get_flag(_key_unlocked_flag(), false)


## The middle of the doorway, on the floor.
func centre() -> Vector3:
	return global_transform * Vector3(width / 2.0, 0.0, 0.0)


func is_usable() -> bool:
	return usable_flag == "" or GameState.get_flag(usable_flag, false)


## The lock is what matters about this door now, not opening it.
func _has_lock() -> bool:
	return lock_flag != "" and GameState.timeline == GameState.Timeline.PAST \
			and not GameState.get_flag(LabelledProp.SILENT_FLAG, false)


func get_prompt() -> String:
	if _has_lock():
		if GameState.get_flag(lock_flag, false):
			return "Open " + label.to_lower() if past_lock_unseen else "%s (locked)" % label
		return "Lock the %s" % label.to_lower()
	if not is_usable():
		return label
	if is_locked():
		return "Unlock the " + label.to_lower() if _can_unlock() else "%s (locked)" % label
	return ("Close " if is_open() else "Open ") + label.to_lower()


func interact(_player: Node) -> void:
	if _has_lock():
		if GameState.get_flag(lock_flag, false):
			if not past_lock_unseen:
				Events.message_shown.emit("It's locked.")
			tried_locked.emit()
		else:
			GameState.set_flag(_open_flag(), false)
			GameState.set_flag(lock_flag, true)
		return
	if not is_usable():
		Events.message_shown.emit(refuse_message)
		return
	if is_locked():
		if _can_unlock():
			GameState.set_flag(_key_unlocked_flag(), true)
			return
		Events.message_shown.emit("It's locked.")
		tried_locked.emit()
		return
	if _open_in_present():
		GameState.set_flag(_moved_flag(), not is_open())
		return
	if _open_in_past():
		GameState.set_flag(_past_open_flag(), not is_open())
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


## Set in the present only, once he has moved it there: true = open, false = shut.
func _moved_flag() -> String:
	return "%s_moved" % door_id


func _key_unlocked_flag() -> String:
	return "%s_key_unlocked" % door_id


## He has its key here, in the present.
func _can_unlock() -> bool:
	return key_flag != "" and GameState.timeline == GameState.Timeline.PRESENT \
			and GameState.get_flag(key_flag, false)


## Whether it stands open in the past once it was left open (past_open_known; open until he moves it).
func _past_open_flag() -> String:
	return "%s_open_past" % door_id


func _open_in_past() -> bool:
	return past_open_known != "" and GameState.timeline == GameState.Timeline.PAST \
			and GameState.knows(past_open_known)


func _open_in_present() -> bool:
	return present_ajar_flag != "" and GameState.timeline == GameState.Timeline.PRESENT \
			and GameState.get_flag(present_ajar_flag, false)


func _target_angle() -> float:
	if is_open():
		return deg_to_rad(open_angle_deg)
	if _open_in_present() and GameState.get_flag(_moved_flag(), null) == null:
		return deg_to_rad(ajar_angle_deg * signf(open_angle_deg))
	return 0.0


func _on_flag_changed(flag_name: String, _value: Variant) -> void:
	if flag_name in [_open_flag(), _moved_flag(), _past_open_flag(), present_ajar_flag, _key_unlocked_flag()]:
		_swing()


func _swing() -> void:
	if _tween:
		_tween.kill()
	_tween = create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_tween.tween_property(_slab, "rotation:y", _target_angle(), SWING_TIME) \
			.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
