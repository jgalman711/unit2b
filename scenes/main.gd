extends Node3D
## Game entry point. Plays the game in parts: 0 is the intro, on the night he
## leaves. Act 1 runs until his wife leaves the unit: 1 he comes home in the
## present, 2 the first trip to the past, 3 finding out why, from his return on.
## Act 2 starts with the power cut once she is gone: 4 the killer breaks in; the
## hunt is not built yet. Where to start is set in res://game_config.cfg.
##
## Also does the travelling: the mirror swaps the timelines whenever he uses it,
## and he arrives where he last was on the other side. Both overlays stay
## loaded; the one he is not in is hidden and paused.

const CONFIG_PATH := "res://game_config.cfg"
## Act 1's last part; the ones before it end when he uses the mirror.
const LAST_PART := 3
## Act 2's first part, started by the power cut.
const BREAK_IN_PART := 4
const POWER_CUT_FLAG := "power_cut"

const IntroScene := preload("res://scenes/intro/intro.tscn")
const HomecomingScene := preload("res://scenes/act1/homecoming.tscn")
const FirstTripScene := preload("res://scenes/act1/first_trip.tscn")
const NurserySearchScene := preload("res://scenes/act1/nursery_search.tscn")
const BreakInScene := preload("res://scenes/act2/break_in.tscn")
const PastOverlay := preload("res://scenes/condo/past_overlay.tscn")
const PresentOverlay := preload("res://scenes/condo/present_overlay.tscn")
const PowerOnEnvironment := preload("res://scenes/condo/env_power_on.tres")
const PowerOffEnvironment := preload("res://scenes/condo/env_power_off.tres")

## The part to start with; -1 = the one in game_config.cfg. Tests set it.
@export var start_part := -1
## Off = the unit without its story, for walking round and for tests.
@export var play_story := true
@export_group("Travelling")
## In seconds: the mirror comes up, he looks into it, it goes black, and he
## opens his eyes on the other side.
@export var mirror_raise_time := 0.6
@export var mirror_look_time := 0.7
@export var travel_fade_time := 0.8
@export var eyes_open_time := 1.3
@export_group("Moonlight")
## Moonlight with the power out; fainter beside the lamps.
@export var moon_energy_dark := 1.8
@export var moon_energy_lit := 0.4

var _intro: Intro = null
## The part being played, and its node.
var _part := 0
var _part_node: Node = null
var _travelling := false
## Whether his flashlight was on when he left each timeline.
var _flashlights := {}
## What is only in one of the timelines.
var _overlays := {}

@onready var _player: Player = $Player
@onready var _world: WorldEnvironment = $WorldEnvironment
@onready var _moon: DirectionalLight3D = $Moon
@onready var _present_start: Marker3D = $PresentStart
@onready var _past_start: Marker3D = $PastStart
@onready var _mirror_start: Marker3D = $MirrorStart
@onready var _eyes: Eyelids = $Travel/Eyes
## The wife and killer placeholders, off until F11 (debug) or their milestones.
@onready var _previews: Node3D = $Previews


func _ready() -> void:
	_show_previews(false)
	Events.mirror_used.connect(_travel)
	Events.power_cut.connect(_cut_power)
	for timeline: int in [GameState.Timeline.PAST, GameState.Timeline.PRESENT]:
		var scene := PastOverlay if timeline == GameState.Timeline.PAST else PresentOverlay
		_overlays[timeline] = scene.instantiate()
		add_child(_overlays[timeline])
		_set_active(_overlays[timeline], false)
	match start_part if start_part >= 0 else _configured_part():
		0:
			_start_intro()
		1:
			_start_home()
		2:
			_set_homecoming_done()
			_enter(GameState.Timeline.PAST, _past_start)
			_start_part(2)
		3:
			_set_homecoming_done()
			_set_first_trip_done()
			_enter(GameState.Timeline.PRESENT, _mirror_start)
			_start_part(3)
		_:
			_set_homecoming_done()
			_set_first_trip_done()
			_set_act1_done()
			_enter(GameState.Timeline.PAST, _mirror_start)
			_start_part(BREAK_IN_PART)


static func _configured_part() -> int:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return 0  # an exported game without the file plays from the beginning
	var act := int(config.get_value("start", "act", 0))
	if act <= 0:
		return 0
	if act >= 2:
		if act > 2:
			push_warning("game_config.cfg: act %d is not built yet, starting Act 2" % act)
		return BREAK_IN_PART
	return clampi(int(config.get_value("start", "part", 1)), 1, LAST_PART)


func _start_intro() -> void:
	_set_power(true)
	_intro = IntroScene.instantiate()
	add_child(_intro)
	_intro.finished.connect(_start_home)
	_intro.play(_player)


func _start_home() -> void:
	_intro = null
	_enter(GameState.Timeline.PRESENT, _present_start)
	_start_part(1)


func _start_part(part: int) -> void:
	_part = part
	if _part_node != null:
		_part_node.queue_free()
		_part_node = null
	if not play_story:
		return
	var body_face: Node3D = _overlays[GameState.Timeline.PRESENT].body_face()
	match part:
		1:
			_part_node = HomecomingScene.instantiate()
			add_child(_part_node)
			(_part_node as Homecoming).begin(_player, body_face)
		2:
			_part_node = FirstTripScene.instantiate()
			add_child(_part_node)
			(_part_node as FirstTrip).begin(_player, _overlays[GameState.Timeline.PAST].get_node("Wife"))
		3:
			_part_node = NurserySearchScene.instantiate()
			add_child(_part_node)
			(_part_node as NurserySearch).begin(_player, body_face)
		BREAK_IN_PART:
			_part_node = BreakInScene.instantiate()
			add_child(_part_node)
			var past: Node3D = _overlays[GameState.Timeline.PAST]
			(_part_node as BreakIn).begin(_player, past.get_node("Killer"), $CondoShell, past.get_node("KillerWay"))


## What his homecoming leaves behind, for starting after it.
func _set_homecoming_done() -> void:
	GameState.set_timeline(GameState.Timeline.PRESENT)
	GameState.set_flag(Homecoming.FOUND_FLAG, true)
	GameState.learn("phone_locked_known")
	GameState.set_flag(AncientMirror.TAKEN_FLAG, true)


func _set_first_trip_done() -> void:
	GameState.set_timeline(GameState.Timeline.PAST)
	GameState.set_flag(AncientMirror.TAKEN_FLAG, true)
	GameState.learn(AncientMirror.FOUND)
	GameState.set_flag(Door.FRONT_LOCKED_FLAG, true)
	GameState.store_player_position(GameState.Timeline.PAST, _mirror_start.global_position, _mirror_start.global_rotation.y)


## What Act 1 leaves behind: everything locked, she has gone to 2A, and the
## power is out.
func _set_act1_done() -> void:
	GameState.set_timeline(GameState.Timeline.PAST)
	GameState.learn(NurserySearch.STILL_DEAD)
	GameState.learn("neighbor_note_known")
	for window: String in [EntryWindow.LIVING, EntryWindow.BEDROOM]:
		GameState.set_flag("%s_locked" % window, true)
	GameState.set_flag(Wife.LEFT_FLAG, true)
	GameState.set_flag(POWER_CUT_FLAG, true)


## Through the mirror: he looks into it, black, and he opens his eyes on the
## other side with empty hands.
func _travel() -> void:
	if _travelling or (_part_node is Homecoming and not (_part_node as Homecoming).may_travel()):
		return
	_travelling = true
	_player.controls_enabled = false
	Dialogue.stop()
	_player.raise_mirror(mirror_raise_time)
	await get_tree().create_timer(mirror_raise_time + mirror_look_time, false).timeout
	await _eyes.darken(travel_fade_time)

	GameState.store_player_position(GameState.timeline, _player.global_position, _player.rotation.y)
	_flashlights[GameState.timeline] = _player.is_flashlight_on()
	if GameState.timeline == GameState.Timeline.PRESENT:
		_enter(GameState.Timeline.PAST, _past_start)
	else:
		_enter(GameState.Timeline.PRESENT, _mirror_start)
	_player.hide_mirror()
	_player.controls_enabled = false
	# The first two parts end when he uses the mirror, the trip only once he has changed
	# something that night.
	var part_over: bool = _part < LAST_PART and not (_part_node is FirstTrip and not GameState.get_flag(Door.FRONT_LOCKED_FLAG, false))
	if _part_node is Homecoming:
		Objectives.finish()

	await _eyes.wake(eyes_open_time)
	_player.controls_enabled = true
	_travelling = false
	if _part_node is FirstTrip:
		Events.objective_changed.emit()  # shows it again: she is still dead
	if part_over:
		_start_part(_part + 1)


func _cut_power() -> void:
	GameState.set_flag(POWER_CUT_FLAG, true)
	_update_power()
	if play_story and _part == LAST_PART:
		_start_part(BREAK_IN_PART)


## Switches the unit to a timeline. He stands where he last was in it, or at
## `first` if he has not been there yet.
func _enter(timeline: GameState.Timeline, first: Marker3D) -> void:
	GameState.set_timeline(timeline)
	for t: int in _overlays:
		_set_active(_overlays[t], t == timeline)
	_update_power()
	var last := GameState.get_player_position(timeline)
	if last.is_empty():
		last = [first.global_position, first.global_rotation.y]
	_player.place(last[0], last[1])
	_player.set_flashlight(_flashlights.get(timeline, false))
	_player.controls_enabled = true


## Hidden and paused when not active; disabled bodies also leave the physics world.
func _set_active(node: Node3D, active: bool) -> void:
	node.visible = active
	node.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED


## On that night, until the killer cuts it.
func _update_power() -> void:
	_set_power(GameState.timeline == GameState.Timeline.PAST and not GameState.get_flag(POWER_CUT_FLAG, false))


## The unit's own lights; the building's corridor stays on.
func _set_power(on: bool) -> void:
	for light: Light3D in get_tree().get_nodes_in_group("house_lights"):
		light.visible = on
	_moon.light_energy = moon_energy_lit if on else moon_energy_dark
	_world.environment = PowerOnEnvironment if on else PowerOffEnvironment


func _show_previews(on: bool) -> void:
	_set_active(_previews, on)


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	# Graybox debug: F9 unlocks the nursery, F10 skips the intro, F11 shows the
	# wife and killer placeholders in the present.
	if event.is_action_pressed("debug_unlock"):
		GameState.set_flag("nursery_unlocked", true)
		Events.message_shown.emit("Debug: nursery unlocked")
	elif event.is_action_pressed("debug_skip_intro") and _intro != null:
		_intro.skip()
	elif event.is_action_pressed("debug_previews") and _intro == null:
		_show_previews(not _previews.visible)
