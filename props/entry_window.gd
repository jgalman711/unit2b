class_name EntryWindow
extends SliderDoor
## A balcony window, the killer's way in once the front door is locked. In the
## past he can lock each with its latch (window_latch.gd). In the present the one
## he came by stands open: one not locked, he just slid that one open, the
## living-room one if both are. With both locked he did not come by either:
## nothing is forced (user, 2026-12-28), he came through the bathroom ceiling
## (CeilingHatch).
## In the past he still breaks the living-room glass in Act 2
## (scenes/act2/break_in.gd, to be reworked), which sets broken_flag(): from then
## on the latch no longer holds it.

const LIVING := "living_slider"
const BEDROOM := "master_slider"

## The glass broken by the latch, and what fell inside. Only the living-room
## window has these.
@onready var _pane: Node3D = $Panel/Pane
@onready var _broken: Node3D = get_node_or_null("Panel/Broken")
@onready var _shards: Node3D = get_node_or_null("Shards")


func _ready() -> void:
	super()
	Events.timeline_changed.connect(func(_timeline: int) -> void: _update())
	_update()


static func is_window_locked(window_id: String) -> bool:
	return GameState.get_flag("%s_locked" % window_id, false)


static func all_locked() -> bool:
	return is_window_locked(LIVING) and is_window_locked(BEDROOM)


## The window the killer comes by if the front door is locked.
static func way_in() -> String:
	return BEDROOM if is_window_locked(LIVING) and not is_window_locked(BEDROOM) else LIVING


func lock_flag() -> String:
	return "%s_locked" % door_id


## Set in the past when the killer breaks the glass by the latch.
func broken_flag() -> String:
	return "%s_broken" % door_id


## Set in the present: he has shut it again since.
func shut_since_flag() -> String:
	return "%s_shut_since" % door_id


## True in the present if the killer got in this way: the front door locked
## that night, and this window not (or the bedroom one locked and this one not).
func was_entered() -> bool:
	return GameState.timeline == GameState.Timeline.PRESENT and GameState.get_flag(Door.FRONT_LOCKED_FLAG, false) \
			and not all_locked() and way_in() == door_id


func is_broken() -> bool:
	return GameState.get_flag(broken_flag(), false)


func is_open() -> bool:
	return not GameState.get_flag(shut_since_flag(), false) if was_entered() else super()


## Only matters that night, until the glass is broken: in the present he is
## inside and can just open it.
func is_locked() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and is_window_locked(door_id) and not is_broken()


func get_prompt() -> String:
	return "%s (locked)" % label if is_locked() else super()


func interact(player: Node) -> void:
	if is_locked():
		Events.message_shown.emit("It's locked.")
	elif was_entered():
		GameState.set_flag(shut_since_flag(), is_open())
	else:
		super(player)


func _update() -> void:
	if _broken != null:
		_pane.visible = not is_broken()
		_broken.visible = is_broken()
		_shards.visible = is_broken()
	if _tween:
		_tween.kill()
	_panel.position.z = _z_for(is_open())


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == shut_since_flag() and was_entered():
		_slide(is_open())
	elif flag_name in [Door.FRONT_LOCKED_FLAG, LIVING + "_locked", BEDROOM + "_locked", broken_flag()]:
		_update()
	elif not was_entered():
		super(flag_name, value)
