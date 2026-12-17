class_name EntryWindow
extends SliderDoor
## The living-room balcony window, the killer's way in once the front door is
## locked. In the past he can lock it with its latch (window_latch.gd), but that
## does not stop the killer either. In the present it stands open:
##   not locked: he just slid it open;
##   locked: he broke the glass by the latch, reached in and opened it.

const LOCKED_FLAG := "balcony_locked"
## Set in the present: he has shut it again since.
const SHUT_SINCE_FLAG := "living_window_shut_since"

## The sliding panel's glass: whole, broken by the latch, and what fell inside.
@onready var _pane: Node3D = $Panel/Pane
@onready var _broken: Node3D = $Panel/Broken
@onready var _shards: Node3D = $Shards


func _ready() -> void:
	super()
	Events.timeline_changed.connect(func(_timeline: int) -> void: _update())
	_update()


## True in the present if the killer got in this way.
func was_entered() -> bool:
	return GameState.timeline == GameState.Timeline.PRESENT and GameState.get_flag(Door.FRONT_LOCKED_FLAG, false)


func is_broken() -> bool:
	return was_entered() and GameState.get_flag(LOCKED_FLAG, false)


func is_open() -> bool:
	return not GameState.get_flag(SHUT_SINCE_FLAG, false) if was_entered() else super()


## Only matters that night: in the present he is inside and can just open it.
func is_locked() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and GameState.get_flag(LOCKED_FLAG, false)


func get_prompt() -> String:
	return "%s (locked)" % label if is_locked() else super()


func interact(player: Node) -> void:
	if is_locked():
		Events.message_shown.emit("It's locked.")
	elif was_entered():
		GameState.set_flag(SHUT_SINCE_FLAG, is_open())
	else:
		super(player)


func _update() -> void:
	_pane.visible = not is_broken()
	_broken.visible = is_broken()
	_shards.visible = is_broken()
	if _tween:
		_tween.kill()
	_panel.position.z = _z_for(is_open())


func _on_flag_changed(flag_name: String, value: Variant) -> void:
	if flag_name == SHUT_SINCE_FLAG and was_entered():
		_slide(is_open())
	elif flag_name == Door.FRONT_LOCKED_FLAG or flag_name == LOCKED_FLAG:
		_update()
	elif not was_entered():
		super(flag_name, value)
