class_name Hunt
extends Node
## Act 2, the hunt: once in, the killer searches the unit room by room, nearest
## first: the master bedroom, the kitchen, then the locked nursery, where he
## kneels and picks the lock (`nursery_unlocked`) and looks round inside. He
## destroys nothing yet. Then he goes to the front door and stands there; what he
## does after that is not decided (user, 2026-12-18). His way is the markers under
## KillerWay/Hunt in past_overlay.tscn, each with an action in its metadata.
##
## The player has to keep out of his sight. He sees in the dark, in a cone in
## front of him; walls, closed doors and furniture hide the player, and with the
## flashlight on he notices from any side. Seen, he runs after the player; out of
## sight, he looks round where he last saw him, goes back the way he came and
## searches on. If he gets close enough, he has caught the player
## (`Events.player_died`; main.gd does the rest).
##
## Some time in, the neighbor in 2A knocks and slips the note under the front
## door (past_overlay.gd); he stands still and listens.
##
## That night stands still while he is in the present, so all this only happens
## in the past.

enum State { SEARCH, CHASE, LOOK_AROUND, RETURN, DONE, CAUGHT }

## 2A's note lies inside the front door (past_overlay.gd shows it).
const NOTE_FLAG := "note_slipped"
## Points on the player he can see, above his feet; the eyes are the camera.
const BODY_HEIGHTS: Array[float] = [0.3, 0.9]
## Breadcrumbs of a chase, to go back the way he came.
const TRAIL_STEP := 0.5
## Running this long without getting anywhere, he gives up on that spot.
const STUCK_TIME := 1.0
## How near a closed door he has to be, running, to open it.
const DOOR_REACH := 0.6

@export var data: HuntData

var _player: Player
var _killer: Killer
var _shell: Node3D
var _route: Array[Node] = []
## The route marker he is heading to, or working at.
var _next := 0
var _state := State.SEARCH
## Bumped to cut off the route coroutine when a chase starts.
var _token := 0
var _seen_for := 0.0
var _last_seen := Vector3.ZERO
var _trail: Array[Vector3] = []
var _look_left := 0.0
var _stuck_for := 0.0
var _last_at := Vector3.ZERO
## Past seconds until 2A knocks; below 0 = done.
var _knock_in := 0.0
var _note_in := -1.0
var _told_next := false


func begin(player: Player, killer: Killer, shell: Node3D, way: Node3D) -> void:
	_player = player
	_killer = killer
	_shell = shell
	_route = way.get_node("Hunt").get_children()
	_knock_in = data.knock_delay
	_search_from(0)


func state() -> State:
	return _state


## In the past, with time running.
func _running() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and not get_tree().paused


func _physics_process(delta: float) -> void:
	if _player == null or _state == State.CAUGHT or not _running():
		return
	_neighbor(delta)
	if _player_seen():
		_seen_for += delta
		_last_seen = _player.global_position
	else:
		_seen_for = 0.0
	match _state:
		State.SEARCH, State.LOOK_AROUND, State.RETURN, State.DONE:
			if _seen_for >= data.notice_time:
				_chase()
		State.CHASE:
			_keep_chasing(delta)
	if _state == State.CHASE and _killer.global_position.distance_to(_player.global_position) < data.catch_distance:
		_caught()
	elif _state == State.LOOK_AROUND:
		_look_left -= delta
		if _look_left <= 0.0:
			_go_back()


func _neighbor(delta: float) -> void:
	if _knock_in >= 0.0:
		_knock_in -= delta
		if _knock_in < 0.0:
			Dialogue.play(data.knock_lines)
			_killer.hold(data.knock_freeze)
			_note_in = data.note_delay
	elif _note_in >= 0.0:
		_note_in -= delta
		if _note_in < 0.0:
			GameState.set_flag(NOTE_FLAG, true)
			Dialogue.play(data.note_lines)


# --- Searching ----------------------------------------------------------------

## Walks the route from marker `from` on, doing what each one says.
func _search_from(from: int) -> void:
	_state = State.SEARCH
	_token += 1
	var token := _token
	for i in range(from, _route.size()):
		_next = i
		var marker := _route[i] as Node3D
		_killer.walk([marker.global_position], _player)
		await _killer.arrived
		if token != _token:
			return
		await _act(marker, token)
		if token != _token:
			return


func _act(marker: Node3D, token: int) -> void:
	var action: String = marker.get_meta("action", "")
	if action == "":
		return
	if marker.has_meta("face"):
		_killer.face(marker.get_meta("face"))
	var door: Door = null
	if ":" in action:
		door = _shell.get_node(action.get_slice(":", 1))
		action = action.get_slice(":", 0)
	match action:
		"look":
			await _wait(data.look_time, token)
		"open":
			GameState.set_flag("%s_open" % door.door_id, true)
			await _wait(data.door_time, token)
		"pick":
			if door.is_locked():
				_killer.kneel(true)
				Dialogue.play(data.pick_lines)
				await _wait(data.pick_time, token)
				_killer.kneel(false)
				if token != _token:
					return
				GameState.set_flag(door.unlock_flag, true)
			GameState.set_flag("%s_open" % door.door_id, true)
			await _wait(data.door_time, token)
		"close":
			GameState.set_flag("%s_open" % door.door_id, false)
			await _wait(data.door_time, token)
		"end":
			_state = State.DONE
			if not _told_next:
				_told_next = true
				Events.message_shown.emit(data.next_step)


## Past seconds; returns early once `token` is old.
func _wait(seconds: float, token: int) -> void:
	while seconds > 0.0 and token == _token:
		await get_tree().physics_frame
		if _running():
			seconds -= get_physics_process_delta_time()


# --- Seeing and chasing -------------------------------------------------------

func _player_seen() -> bool:
	var eyes := _killer.eyes()
	var forward := -_killer.global_basis.z
	var angle := data.light_sight_angle if _player.is_flashlight_on() else data.sight_angle
	var space := _killer.get_world_3d().direct_space_state
	var points: Array[Vector3] = [_player.get_camera().global_position]
	for height in BODY_HEIGHTS:
		points.append(_player.global_position + Vector3.UP * height)
	for point in points:
		var to := point - eyes
		var along_floor := Vector2(to.x, to.z)
		if along_floor.length() > data.sight_distance:
			continue
		if along_floor.length() > data.touch_distance \
				and absf(rad_to_deg(Vector2(forward.x, forward.z).angle_to(along_floor))) > angle / 2.0:
			continue
		var ray := PhysicsRayQueryParameters3D.create(eyes, point, Player.WORLD_LAYER)
		if space.intersect_ray(ray).is_empty():
			return true
	return false


func _chase() -> void:
	if _state != State.CHASE and _state != State.LOOK_AROUND:
		_trail = [_killer.global_position]
	_state = State.CHASE
	_token += 1  # cuts off the route
	_killer.kneel(false)
	_stuck_for = 0.0
	_last_at = _killer.global_position


func _keep_chasing(delta: float) -> void:
	_killer.run_to(_last_seen, data.run_speed)
	_open_doors()
	var at := _killer.global_position
	if at.distance_to(_trail.back()) >= TRAIL_STEP:
		_trail.append(at)
	if _seen_for > 0.0:
		_stuck_for = 0.0
	elif at.distance_to(_last_at) < 0.02:
		_stuck_for += delta
	else:
		_stuck_for = 0.0
	_last_at = at
	var there := Vector2(at.x - _last_seen.x, at.z - _last_seen.z).length() < 0.3
	if _seen_for <= 0.0 and (there or _stuck_for > STUCK_TIME):
		_killer.stop()
		_state = State.LOOK_AROUND
		_look_left = data.look_around_time


## Back along the trail to where the chase began, then on with the search.
func _go_back() -> void:
	_state = State.RETURN
	_token += 1
	var token := _token
	var back: Array[Vector3] = _trail.duplicate()
	back.reverse()
	_trail.clear()
	_killer.walk(back, _player)
	await _killer.arrived
	if token == _token:
		_search_from(_next)


## Running, he opens the doors in his way (not the front door).
func _open_doors() -> void:
	for child in _shell.get_children():
		var door := child as Door
		if door == null or door.door_id == "front_door" or door.is_open() or door.is_locked():
			continue
		if door.centre().distance_to(_killer.global_position) < DOOR_REACH:
			GameState.set_flag("%s_open" % door.door_id, true)


func _caught() -> void:
	_state = State.CAUGHT
	_token += 1
	_killer.stop()
	_killer.face(_player.global_position)
	Events.player_died.emit()
