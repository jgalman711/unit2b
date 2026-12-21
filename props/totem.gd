class_name Totem
extends LabelledProp
## One of the killer's four totems (user, 2026-12-21; built by condo_shell.gd
## from TOTEMS in condo_layout.gd). They hide the unit from the police.
##
## In the present they stand from the very start, and cannot be touched. That
## night they stand once his call to the police is done (he put them up unseen),
## and can only be broken once the police have called back to say they cannot
## find the unit (PoliceArrival.LOST_FLAG): holding E for EndingData.break_time,
## each moment of it a noise the killer hears. Broken (`broken_flag()`, a flag of
## that night), it is gone in the present too.

const DATA := preload("res://scenes/act2/ending_data.tres")
const HOLD_PROMPT := "Break the totem (hold)"
const BREAKING_PROMPT := "Breaking... %d%%"

@export var totem_id := ""

var _player: Player = null
var _held := 0.0
var _noise_in := 0.0


func broken_flag() -> String:
	return "%s_broken" % totem_id


static func all_broken(ids: Array) -> bool:
	for id: String in ids:
		if not GameState.get_flag("%s_broken" % id, false):
			return false
	return true


func _ready() -> void:
	gone_flag = broken_flag()
	super()
	if Engine.is_editor_hint():
		return
	add_to_group(&"totems")
	Events.timeline_changed.connect(func(_timeline: int) -> void: _update())
	Events.flag_changed.connect(func(flag_name: String, _value: Variant) -> void:
		if flag_name == WifePhone.CALLED_FLAG:
			_update())
	_update()


## That night only once the police have been called.
func _update() -> void:
	_set_gone(GameState.get_flag(broken_flag(), false) or (GameState.timeline == GameState.Timeline.PAST
			and not GameState.get_flag(WifePhone.CALLED_FLAG, false)))


func is_breakable() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and GameState.get_flag(PoliceArrival.LOST_FLAG, false) \
			and not GameState.get_flag(broken_flag(), false)


func get_prompt() -> String:
	if not is_breakable():
		return ""
	return BREAKING_PROMPT % int(100.0 * _held / DATA.break_time) if _player != null else HOLD_PROMPT


func interact(player: Node) -> void:
	if is_breakable() and player is Player:
		_player = player
		_held = 0.0
		_noise_in = 0.0


func _process(delta: float) -> void:
	if _player == null:
		return
	if not Input.is_action_pressed("interact") or _player.focused() != self or not is_breakable():
		_player = null
		return
	if get_tree().paused:
		return
	_held += delta
	_noise_in -= delta
	if _noise_in <= 0.0:
		_noise_in = DATA.break_noise_every
		Events.noise_made.emit(global_position, DATA.break_noise)
	if _held >= DATA.break_time:
		_player = null
		Dialogue.play(DATA.break_lines)
		GameState.set_flag(broken_flag(), true)
