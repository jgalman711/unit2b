class_name Plant
extends StaticBody3D
## Her plant. She means to water it on the night she dies, so in the present it
## has dried up, unless he watered it that night (flag "plant_watered").

const WATERED_FLAG := "plant_watered"
## He has looked at it: he can ask her about it.
const SEEN := "plant_seen_known"
## She has told him that it needs water.
const THIRSTY := "plant_thirsty_known"

@export var past_message := ""
@export var dry_message := ""
@export var alive_message := ""
@export var watered_message := ""

@onready var _fresh: Node3D = $Fresh
@onready var _dry: Node3D = $Dry
@onready var _label: Label3D = $Label


func _ready() -> void:
	# In the editor the condo is built by a tool script, without GameState.
	if Engine.is_editor_hint():
		return
	_update()
	Events.timeline_changed.connect(func(_timeline: int) -> void: _update())
	Events.flag_changed.connect(func(_flag_name: String, _value: Variant) -> void: _update())


func is_dry() -> bool:
	return GameState.timeline == GameState.Timeline.PRESENT and not GameState.get_flag(WATERED_FLAG, false)


func get_prompt() -> String:
	if GameState.get_flag(LabelledProp.SILENT_FLAG, false):
		return ""
	return "Water the plant" if _can_water() else "Look at the plant"


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	if _can_water():
		GameState.set_flag(WATERED_FLAG, true)
		Events.message_shown.emit(watered_message)
		return
	GameState.learn(SEEN)
	if is_dry():
		Events.message_shown.emit(dry_message)
	else:
		Events.message_shown.emit(alive_message if GameState.get_flag(WATERED_FLAG, false) else past_message)


func _can_water() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and GameState.knows(THIRSTY) \
			and not GameState.get_flag(WATERED_FLAG, false)


func _update() -> void:
	_fresh.visible = not is_dry()
	_dry.visible = is_dry()
	_label.visible = not GameState.get_flag(LabelledProp.SILENT_FLAG, false)
