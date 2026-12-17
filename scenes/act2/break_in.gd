class_name BreakIn
extends Node
## Act 2 begins with the power cut, after his wife has gone to 2A. A while later
## someone tries the front door, which he locked. Later still the killer is on
## the balcony at the window he comes by (EntryWindow.way_in()): he tries it,
## breaks the glass by the latch if it is locked, reaches in, opens it and steps
## in. The hunt (M5) starts from there.
##
## That night stands still while he is in the present, so time here is only
## counted in the past.

## The killer is inside the unit.
const KILLER_IN_FLAG := "killer_in"

@export var data: BreakInData

var _player: Player
var _killer: Killer
var _front_door: Door
var _shell: Node3D
## Where the killer comes from and goes, in the past overlay (KillerWay).
var _way: Node3D


func begin(player: Player, killer: Killer, shell: Node3D, way: Node3D) -> void:
	_player = player
	_killer = killer
	_shell = shell
	_front_door = shell.get_node("front_door")
	_way = way
	_run()


func _run() -> void:
	await _wait(data.door_delay)
	Dialogue.play(data.door_lines)
	for i in data.door_tries:
		_front_door.rattle()
		await _wait(data.door_try_gap)

	await _wait(data.window_delay)
	var window: EntryWindow = _shell.get_node(EntryWindow.way_in())
	var outside: Vector3 = _way.get_node("%s_outside" % window.door_id).global_position
	_killer.appear(_way.get_node("Start").global_position)
	_killer.walk([outside], _player)
	await _killer.arrived
	_killer.face(outside + Vector3.LEFT)
	Dialogue.play(data.window_lines)
	for i in data.window_tries:
		window.rattle()
		await _wait(data.window_try_gap)
	if window.is_locked():
		await _wait(data.break_pause)
		GameState.set_flag(window.broken_flag(), true)
		Dialogue.play(data.glass_lines)
		await _wait(data.reach_time)
		Dialogue.play(data.latch_lines)
	GameState.set_flag("%s_open" % window.door_id, true)
	await _wait(SliderDoor.SLIDE_TIME + data.open_wait)

	var inside: Node3D = _way.get_node("%s_inside" % window.door_id)
	var points: Array[Vector3] = []
	for point in inside.get_children():
		points.append((point as Node3D).global_position)
	_killer.walk(points, _player)
	await _killer.arrived
	GameState.set_flag(KILLER_IN_FLAG, true)
	Events.killer_entered.emit(StringName(window.door_id))
	Events.message_shown.emit(data.next_step)


## Seconds in the past; the present, pausing and travelling do not count.
func _wait(seconds: float) -> void:
	while seconds > 0.0:
		await get_tree().physics_frame
		if GameState.timeline == GameState.Timeline.PAST and not get_tree().paused:
			seconds -= get_physics_process_delta_time()
