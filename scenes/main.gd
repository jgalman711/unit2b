extends Node3D
## Game entry point. Plays the acts in order: 0 the intro on the night he
## leaves, 1 he comes home in the present, 2 the first trip to the past, 3 from
## his return on. Which one to start with is set in res://game_config.cfg.
##
## Also does the travelling: the mirror swaps the timelines whenever he uses it,
## and he arrives where he last was on the other side. Both overlays stay
## loaded; the one he is not in is hidden and paused.

const CONFIG_PATH := "res://game_config.cfg"
const LAST_ACT := 3

const IntroScene := preload("res://scenes/intro/intro.tscn")
const Act1Scene := preload("res://scenes/act1/act1.tscn")
const Act2Scene := preload("res://scenes/act2/act2.tscn")
const Act3Scene := preload("res://scenes/act3/act3.tscn")
const PastOverlay := preload("res://scenes/condo/past_overlay.tscn")
const PresentOverlay := preload("res://scenes/condo/present_overlay.tscn")
const PowerOnEnvironment := preload("res://scenes/condo/env_power_on.tres")
const PowerOffEnvironment := preload("res://scenes/condo/env_power_off.tres")

## The act to start with; -1 = the one in game_config.cfg. Tests set it.
@export var start_act := -1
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
## The act being played, and its node.
var _act := 0
var _act_node: Node = null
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
@onready var _black: ColorRect = $Travel/Black
## The wife and killer placeholders, off until F11 (debug) or their milestones.
@onready var _previews: Node3D = $Previews


func _ready() -> void:
	_show_previews(false)
	Events.mirror_used.connect(_travel)
	for timeline: int in [GameState.Timeline.PAST, GameState.Timeline.PRESENT]:
		var scene := PastOverlay if timeline == GameState.Timeline.PAST else PresentOverlay
		_overlays[timeline] = scene.instantiate()
		add_child(_overlays[timeline])
		_set_active(_overlays[timeline], false)
	match start_act if start_act >= 0 else _configured_act():
		0:
			_start_intro()
		1:
			_start_home()
		2:
			_set_act1_done()
			_enter(GameState.Timeline.PAST, _past_start)
			_start_act(2)
		_:
			_set_act1_done()
			_set_act2_done()
			_enter(GameState.Timeline.PRESENT, _mirror_start)
			_start_act(3)


static func _configured_act() -> int:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return 0  # an exported game without the file plays from the beginning
	var act := int(config.get_value("start", "act", 0))
	if act < 0 or act > LAST_ACT:
		push_warning("game_config.cfg: there is no act %d yet (0 to %d)" % [act, LAST_ACT])
	return clampi(act, 0, LAST_ACT)


func _start_intro() -> void:
	_set_power(true)
	_intro = IntroScene.instantiate()
	add_child(_intro)
	_intro.finished.connect(_start_home)
	_intro.play(_player)


func _start_home() -> void:
	_intro = null
	_enter(GameState.Timeline.PRESENT, _present_start)
	_start_act(1)


func _start_act(act: int) -> void:
	_act = act
	if _act_node != null:
		_act_node.queue_free()
		_act_node = null
	if not play_story:
		return
	var body_face: Node3D = _overlays[GameState.Timeline.PRESENT].get_node("WifeBody/Face")
	match act:
		1:
			_act_node = Act1Scene.instantiate()
			add_child(_act_node)
			(_act_node as Act1).begin(_player, body_face)
		2:
			_act_node = Act2Scene.instantiate()
			add_child(_act_node)
			(_act_node as Act2).begin(_player, _overlays[GameState.Timeline.PAST].get_node("Wife"))
		3:
			_act_node = Act3Scene.instantiate()
			add_child(_act_node)
			(_act_node as Act3).begin(_player, body_face)


## What Act 1 leaves behind, for starting after it.
func _set_act1_done() -> void:
	GameState.set_timeline(GameState.Timeline.PRESENT)
	GameState.set_flag(Act1.FOUND_FLAG, true)
	GameState.set_flag(AncientMirror.LETTER_FLAG, true)
	GameState.set_flag(AncientMirror.TAKEN_FLAG, true)


func _set_act2_done() -> void:
	GameState.set_timeline(GameState.Timeline.PAST)
	GameState.set_flag(AncientMirror.TAKEN_FLAG, true)
	GameState.store_player_position(GameState.Timeline.PAST, _mirror_start.global_position, _mirror_start.global_rotation.y)


## Through the mirror: he looks into it, black, and he opens his eyes on the
## other side with empty hands.
func _travel() -> void:
	if _travelling:
		return
	_travelling = true
	_player.controls_enabled = false
	Dialogue.stop()
	_player.raise_mirror(mirror_raise_time)
	var out := create_tween()
	out.tween_interval(mirror_raise_time + mirror_look_time)
	out.tween_property(_black.material, "shader_parameter/dark", 1.0, travel_fade_time)
	await out.finished

	GameState.store_player_position(GameState.timeline, _player.global_position, _player.rotation.y)
	_flashlights[GameState.timeline] = _player.is_flashlight_on()
	if GameState.timeline == GameState.Timeline.PRESENT:
		_enter(GameState.Timeline.PAST, _past_start)
	else:
		_enter(GameState.Timeline.PRESENT, _mirror_start)
	_player.hide_mirror()
	_player.controls_enabled = false
	# Acts 1 and 2 end when he uses the mirror.
	var act_over := _act < LAST_ACT
	if act_over:
		Objectives.finish()

	await _open_eyes()
	_player.controls_enabled = true
	_travelling = false
	if act_over:
		_start_act(_act + 1)


## From black: a first blink, then wide open.
func _open_eyes() -> void:
	_set_eyes(0.0)
	_black.material.set_shader_parameter("dark", 0.0)
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(_set_eyes, 0.0, 0.3, eyes_open_time * 0.3)
	tween.tween_method(_set_eyes, 0.3, 0.06, eyes_open_time * 0.2)
	tween.tween_method(_set_eyes, 0.06, 1.0, eyes_open_time * 0.5)
	await tween.finished


func _set_eyes(open: float) -> void:
	_black.material.set_shader_parameter("open", open)


## Switches the unit to a timeline. He stands where he last was in it, or at
## `first` if he has not been there yet.
func _enter(timeline: GameState.Timeline, first: Marker3D) -> void:
	GameState.set_timeline(timeline)
	for t: int in _overlays:
		_set_active(_overlays[t], t == timeline)
	_set_power(timeline == GameState.Timeline.PAST)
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
