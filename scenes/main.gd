extends Node3D
## Game entry point: the intro on the night he leaves, then the present, where
## he comes home at the front door.

const IntroScene := preload("res://scenes/intro/intro.tscn")

## Off = start straight in the present.
@export var play_intro := true

var _intro: Intro = null

@onready var _player: Player = $Player
@onready var _present_start: Marker3D = $PresentStart
## The wife and killer placeholders, off until F11 (debug) or their milestones.
@onready var _previews: Node3D = $Previews


func _ready() -> void:
	_show_previews(false)
	if not play_intro:
		_start_present()
		return
	_intro = IntroScene.instantiate()
	add_child(_intro)
	_intro.finished.connect(_start_present)
	_intro.play(_player)


func _start_present() -> void:
	_intro = null
	GameState.set_timeline(GameState.Timeline.PRESENT)
	_player.place(_present_start.global_position, _present_start.global_rotation.y)
	_player.controls_enabled = true
	Objectives.set_objective("Find out what happened")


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
