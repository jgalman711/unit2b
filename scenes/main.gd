extends Node3D
## Game entry point. Plays the acts in order: 0 the intro on the night he
## leaves, 1 he comes home in the present, 2 the first trip to the past, 3 back
## in the present. Which one to start with is set in res://game_config.cfg.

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
## Each half of the black between the timelines, in seconds.
@export var travel_fade_time := 1.2
## Moonlight with the power out; fainter beside the lamps.
@export var moon_energy_dark := 1.8
@export var moon_energy_lit := 0.4

var _intro: Intro = null
## What is only in the current timeline.
var _overlay: Node3D = null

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
	match start_act if start_act >= 0 else _configured_act():
		0:
			_start_intro()
		1:
			_start_act1()
		2:
			_set_act1_done()
			_start_act2()
		_:
			_set_act1_done()
			_set_act2_done()
			_start_act3()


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
	_intro.finished.connect(_start_act1)
	_intro.play(_player)


func _start_act1() -> void:
	_intro = null
	_enter(GameState.Timeline.PRESENT, PresentOverlay, _present_start)
	if play_story:
		var act1: Act1 = Act1Scene.instantiate()
		add_child(act1)
		act1.finished.connect(_travel.bind(_start_act2))
		act1.begin(_player, _overlay.get_node("WifeBody/Face"))


func _start_act2() -> void:
	_enter(GameState.Timeline.PAST, PastOverlay, _past_start)
	if play_story:
		var act2: Act2 = Act2Scene.instantiate()
		add_child(act2)
		act2.finished.connect(_travel.bind(_start_act3))
		act2.begin(_player, _overlay.get_node("Wife"))


func _start_act3() -> void:
	_enter(GameState.Timeline.PRESENT, PresentOverlay, _mirror_start)
	if play_story:
		var act3: Act3 = Act3Scene.instantiate()
		add_child(act3)
		act3.begin(_player, _overlay.get_node("WifeBody/Face"))


## What Act 1 leaves behind, for starting after it.
func _set_act1_done() -> void:
	GameState.set_timeline(GameState.Timeline.PRESENT)
	GameState.set_flag(Act1.FOUND_FLAG, true)
	GameState.set_flag(AncientMirror.LETTER_FLAG, true)


func _set_act2_done() -> void:
	GameState.learn(Act2.KEY_SPOT)


## Through the mirror: fades to black, sets up the other side, and back.
func _travel(arrive: Callable) -> void:
	_player.controls_enabled = false
	Dialogue.stop()
	var out := create_tween()
	out.tween_property(_black, "color:a", 1.0, travel_fade_time)
	await out.finished
	arrive.call()
	create_tween().tween_property(_black, "color:a", 0.0, travel_fade_time)


## Switches the unit to a timeline and stands the player at `start`.
func _enter(timeline: GameState.Timeline, overlay: PackedScene, start: Marker3D) -> void:
	if _overlay != null:
		_overlay.queue_free()
	GameState.set_timeline(timeline)
	_set_power(timeline == GameState.Timeline.PAST)
	_overlay = overlay.instantiate()
	add_child(_overlay)
	_player.place(start.global_position, start.global_rotation.y)
	_player.set_flashlight(false)  # only his mind travels
	_player.controls_enabled = true


## The unit's own lights; the building's corridor stays on.
func _set_power(on: bool) -> void:
	for light: Light3D in get_tree().get_nodes_in_group("house_lights"):
		light.visible = on
	_moon.light_energy = moon_energy_lit if on else moon_energy_dark
	_world.environment = PowerOnEnvironment if on else PowerOffEnvironment


func _show_previews(on: bool) -> void:
	_previews.visible = on
	# Disabled bodies also leave the physics world.
	_previews.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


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
