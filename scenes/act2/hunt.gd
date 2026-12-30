class_name Hunt
extends Node
## Act 2, the hunt: once in, the killer searches the unit room by room, nearest
## first: the master bedroom, the kitchen, then the locked nursery, where he
## kneels and picks the lock. His way is the markers under KillerWay/Hunt in
## past_overlay.tscn, each with an action in its metadata.
##
## While he picks it, the neighbor in 2A knocks. Startled, he goes to the front
## door (KillerWay/ToFrontDoor), looks through the peephole and gets ready to
## kill whoever is there; but the neighbor leaves, and he goes back to the lock.
## While he is at it again, a note comes under the front door (past_overlay.gd),
## which he does not notice. Then the lock gives (`nursery_unlocked`): he looks
## round inside, destroying nothing yet, and leaves. From then on he roams the
## unit, looking for the wife: at random between the "look" points under
## KillerWay/Roam, along their links (user, 2026-12-18).
##
## Once he has looked round the nursery he does not search it again, so the player
## is safe in there as long as he is not seen. Seen in there, or going in, he is
## chased like anywhere else (user, 2026-12-19).
##
## The player has to keep out of his sight. He sees in the dark, in a cone in
## front of him; walls, closed doors and furniture hide the player, and with the
## flashlight on he notices from any side. Seen, he runs after the player; out of
## sight, he looks round where he last saw him, goes back the way he came and
## searches on. If he gets close enough, he has caught the player
## (`Events.player_died`; main.gd does the rest).
##
## He hears what the player does near enough (`Events.noise_made`, e.g. answering
## the police, PoliceCall): he goes to look, blade raised, along his roam points,
## looks round there, then opens the hiding spots near it, and goes on with what
## he was doing. Roaming, he now and then opens one near where he looks.
##
## Hidden (HideSpot), the player is out of his sight, unless the flashlight is on
## or he saw him get in; then he goes and pulls him out. He also finds him if he
## walks right into his spot, or opens it with him inside.
##
## When the police are almost there (PoliceArrival), the final chase
## (`final_chase()`, user 2026-12-23): he knows where the player is and comes
## straight for him, along his roam points where a wall is in the way, walking
## (`final_walk_speed`) unless the player runs, then running
## (`final_run_speed`, faster than a sprint). Hiding does not help: he goes to
## the spot. Reaching him ends the hunt (`reached_player`; PoliceArrival plays
## the cutscene); it is not a death, and the chase setting does not stop it.
##
## For testing, the chase can be switched off (`chase` in game_config.cfg): he
## then searches as usual but never notices the player.
##
## That night stands still while he is in the present, so all this only happens
## in the past (`timeline`). Act 3 uses it too, in the present, for her
## (act3.gd; user, 2026-12-30): there it has no police children, and what
## Act 3 adds (user, 2026-12-30), each off unless its HuntData says so:
## - Guarding (`guard_points`): she keeps coming back to the front door and the
##   living room, and stands there longer.
## - Close calls (`linger_lines`, state LINGER): passing close by the spot the
##   player hides in, she may stop outside it, say something and listen. He has
##   to hold his breath (Player.holding_breath) until she goes; breathing, or
##   gasping for air, she has him. Done listening, she may pull it open anyway.
## - Remembering (`remember_prefix`): caught in a hiding spot, she remembers it
##   (knowledge, so it outlives the death) and always opens it when she passes.
## - Escalation (`escalate()`, called by act3.gd): faster, opening more spots.
## - Noise makers (props/noise_maker.gd): what she goes to look at she turns off.

## He reached the player in the final chase (state DOWN from then on).
signal reached_player

enum State { SEARCH, ROAM, CHASE, LOOK_AROUND, RETURN, CAUGHT, INVESTIGATE, DOWN, FINAL, LINGER }

## For begin(): he is roaming from the start (testing).
const ROAM_FROM_START := &"_roam"
## For begin(): she starts outside the spot the player hides in, listening, and
## does not open it (Act 3's opening); then roams.
const LINGER_FIRST := &"_linger"
## Found by the debug view of what he sees and hears (KillerSenses).
const GROUP := &"hunt"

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
## Walking, a closed door this near his line is in his way.
const DOOR_IN_WAY := 0.5
## Roaming, he does not go back to the last few places he looked at.
const ROAM_MEMORY := 3
## The final chase: how often he works out his way to the player again.
const REPLAN_TIME := 0.5
## Heights above the floor that must be clear for him to run straight at the
## player (low furniture and walls).
const WAY_HEIGHTS: Array[float] = [0.4, 1.5]

@export var data: HuntData
## Where it happens; time runs only there.
@export var timeline := GameState.Timeline.PAST

## Off = he does not notice the player, so he never chases or catches him.
var _chase_on := true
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
## Where he has to go back through before his route goes on: he left it to
## answer the knock.
var _detour: Array[Vector3] = []
var _knocked := false
## Past seconds until the note comes under the door; below 0 = not coming, or there.
var _note_in := -1.0
var _note_sent := false
## The Roam markers, linked; ids are their indices.
var _roam_points: Array[Node] = []
var _roam_map := AStar3D.new()
## The roam marker he is at or heading to; below 0 = not roaming yet.
var _roam_at := -1
var _looked_at: Array[int] = []
var _to_front_door: Array[Vector3] = []
## The hiding spot he saw the player get into.
var _found: HideSpot = null
## The final chase: the roam points still between him and the player.
var _final_path: Array[Vector3] = []
var _replan_in := 0.0
## escalate() raises it.
var _level := 0
## Places looked at since the last guard point.
var _since_guard := 0
## Seconds of hunting (its timeline's), for the linger cooldowns.
var _clock := 0.0
## Hiding spot name: _clock when she last came near it with him inside.
var _near_since := {}
## The hiding spot she is on her way to open, or opening.
var _opening: HideSpot = null
## Listening outside his spot: he has to hold his breath from `_hold_from` on.
var _listening := false
## Where she is going to look, investigating; repeats of a noise there do not
## send her again.
var _investigating_at := Vector3.INF


## `from` is the Hunt marker he starts at, for testing; empty = the first;
## ROAM_FROM_START = roaming already.
func begin(player: Player, killer: Killer, shell: Node3D, way: Node3D, chase_on := true, from: StringName = &"") -> void:
	_chase_on = chase_on
	_player = player
	_killer = killer
	_shell = shell
	_route = way.get_node("Hunt").get_children()
	for marker: Node3D in way.get_node("ToFrontDoor").get_children():
		_to_front_door.append(marker.global_position)
	_map_roam(way.get_node("Roam"))
	Events.noise_made.connect(_on_noise)
	Events.player_hid.connect(_on_player_hid)
	Events.player_left_hiding.connect(func(_spot: HideSpot) -> void: _found = null)
	if has_node("PoliceCall"):
		($PoliceCall as PoliceCall).begin(player)
	if has_node("PoliceArrival"):
		($PoliceArrival as PoliceArrival).begin(player, self)
	if from == ROAM_FROM_START:
		_roam(_nearest_roam_point())
	elif from == LINGER_FIRST and player.hiding != null:
		_linger(player.hiding, true)
	else:
		_search_from(way.get_node("Hunt/%s" % from).get_index() if from != &"" else 0)


func _ready() -> void:
	add_to_group(GROUP)


func state() -> State:
	return _state


func killer() -> Killer:
	return _killer


func player() -> Player:
	return _player


## Act 3: she hunts harder (act3.gd decides when).
func escalate() -> void:
	_level += 1


func level() -> int:
	return _level


## She is outside his hiding spot, listening.
func is_listening() -> bool:
	return _listening


## The final chase: he knows where the player is, and comes for him.
func final_chase() -> void:
	if _state in [State.FINAL, State.DOWN]:
		return
	_state = State.FINAL
	_token += 1
	_found = null
	_final_path.clear()
	_replan_in = 0.0
	_stuck_for = 0.0
	_last_at = _killer.global_position
	# He opens the doors as he comes, but a door swinging open onto him must
	# not shove him into the corner behind it, where he would stay.
	for child in _shell.get_children():
		if child is Door and child.get_child_count() > 0 and child.get_child(0) is PhysicsBody3D:
			_killer.add_collision_exception_with(child.get_child(0))
	_killer.stop()
	_killer.kneel(false)
	_killer.raise_blade(true)


## He is done hunting (PoliceArrival takes him).
func end() -> void:
	_state = State.DOWN
	_token += 1
	_found = null
	_listen(false)
	_killer.stop()
	_killer.kneel(false)
	_killer.raise_blade(false)


## The player is in his sight right now (even with the chase off, for testing).
func is_seeing() -> bool:
	return _player != null and _killer != null and _player_seen()


## In its timeline, with time running.
func _running() -> bool:
	return GameState.timeline == timeline and not get_tree().paused


func _physics_process(delta: float) -> void:
	if _player == null or _state in [State.CAUGHT, State.DOWN] or not _running():
		return
	_neighbor(delta)
	_clock += delta
	if _state == State.FINAL:
		_keep_coming(delta)
		return
	if _chase_on and _player_seen():
		_seen_for += delta
		_last_seen = _target()
	else:
		_seen_for = 0.0
	if _chase_on and _player.hiding != null and _state != State.CHASE and _bumped():
		_caught()
		return
	if _state in [State.SEARCH, State.ROAM, State.RETURN, State.INVESTIGATE] and _comes_near():
		_linger(_player.hiding, false)
		return
	match _state:
		State.SEARCH, State.ROAM, State.LOOK_AROUND, State.RETURN, State.INVESTIGATE, State.LINGER:
			if _seen_for >= data.notice_time:
				_chase()
		State.CHASE:
			_keep_chasing(delta)
	if _state == State.CHASE and _flat(_killer.global_position, _target()) < data.catch_distance:
		_caught()
	elif _state == State.LOOK_AROUND:
		_look_left -= delta
		if _look_left <= 0.0:
			_go_back()


## The note comes whether he is still at the lock or not.
func _neighbor(delta: float) -> void:
	if _note_in < 0.0:
		return
	_note_in -= delta
	if _note_in < 0.0:
		GameState.set_flag(NOTE_FLAG, true)
		Dialogue.play(data.note_lines)


# --- Searching ----------------------------------------------------------------

## Walks the route from marker `from` on, doing what each one says. At its end
## he starts roaming.
func _search_from(from: int) -> void:
	_state = State.SEARCH
	_token += 1
	var token := _token
	while not _detour.is_empty():
		await _go(_detour[0], token)
		if token != _token:
			return
		_detour.pop_front()
	for i in range(from, _route.size()):
		_next = i
		var marker := _route[i] as Node3D
		await _go(marker.global_position, token)
		if token != _token:
			return
		await _act(marker, token)
		if token != _token:
			return
	_roam(_nearest_roam_point())


# --- Hearing ------------------------------------------------------------------

func _on_noise(at: Vector3, radius: float) -> void:
	if _player == null or not _running() or _state in [State.CHASE, State.CAUGHT, State.DOWN, State.FINAL, State.LINGER]:
		return
	# The same noise again (a tap running, an alarm ringing): she is on her way.
	if _state == State.INVESTIGATE and _flat(at, _investigating_at) < 1.5:
		return
	if _killer.global_position.distance_to(at) <= radius:
		_investigate(at)


## To the roam point nearest the noise, by his roam points, blade raised; he
## turns off what made it, looks round there, then goes back to what he was
## doing.
func _investigate(at: Vector3) -> void:
	var searching := _roam_at < 0
	_state = State.INVESTIGATE
	_token += 1
	var token := _token
	_investigating_at = at
	_opening = null
	_killer.kneel(false)
	_killer.raise_blade(true)
	var start := _killer.global_position
	var path: Array[Vector3] = []
	var ids := _roam_map.get_id_path(_nearest_roam_point(), _roam_map.get_closest_point(at))
	if ids.is_empty():
		ids = PackedInt64Array([_nearest_roam_point()])
	for i in ids:
		path.append(_roam_map.get_point_position(i))
	for point in path:
		await _go(point, token, data.investigate_speed * _speed_factor())
		if token != _token:
			return
	_killer.face(at)
	await _silence(at, path[-1], token)
	if token != _token:
		return
	await _wait(data.investigate_time, token)
	if token != _token:
		return
	for spot in _spots_near(at, path[-1], data.spots_per_noise):
		await _open(spot, path[-1], token)
		if token != _token:
			return
	_killer.raise_blade(false)
	_investigating_at = Vector3.INF
	if not searching:
		_roam(ids[-1])
		return
	# Back the way he came, to where he left his search.
	path.reverse()
	path.append(start)
	for point in path:
		await _go(point, token)
		if token != _token:
			return
	_search_from(_next)


## Something still making the noise at `at` (NoiseMaker): to it, and off.
func _silence(at: Vector3, back: Vector3, token: int) -> void:
	for node in get_tree().get_nodes_in_group(NoiseMaker.GROUP):
		var maker := node as NoiseMaker
		if not maker.is_sounding() or _flat(maker.global_position, at) > data.search_radius:
			continue
		await _go(maker.stand_at(), token)
		if token != _token:
			return
		_killer.face(maker.global_position)
		await _wait(data.door_time, token)
		if token != _token:
			return
		maker.silence()
		await _go(back, token)
		return


## Straight to `point`, opening a door in his way first. Returns once he is
## there, or once `token` is old. Faster than walking he hurries, and does not
## wait for the player in his way; nor for a hidden one. Below 0 = walking
## (_walk_speed()).
func _go(point: Vector3, token: int, speed := -1.0) -> void:
	if speed < 0.0:
		speed = _walk_speed()
	var door := _door_in_way(point)
	if door != null:
		_killer.face(door.centre())
		GameState.set_flag("%s_open" % door.door_id, true)
		await _wait(data.door_time, token)
		if token != _token:
			return
	var in_way := _player if speed <= _walk_speed() and _player.hiding == null else null
	_killer.walk([point], in_way, speed)
	await _killer.arrived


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
			await _wait(data.guard_time if String(marker.name) in data.guard_points else data.look_time, token)
		"pick":
			if door.is_locked():
				await _pick(marker, door, token)
				if token != _token:
					return
			GameState.set_flag("%s_open" % door.door_id, true)
			await _wait(data.door_time, token)
		"close":
			GameState.set_flag("%s_open" % door.door_id, false)
			await _wait(data.door_time, token)


## Picks the lock of `door`, kneeling at `marker`. The first time, the knock
## comes before he is done.
func _pick(marker: Node3D, door: Door, token: int) -> void:
	_killer.kneel(true)
	Dialogue.play(data.pick_lines)
	if not _knocked:
		await _wait(data.knock_after, token)
		if token != _token:
			return
		await _answer_knock(marker.global_position, token)
		if token != _token:
			return
		_killer.face(marker.get_meta("face"))
		_killer.kneel(true)
		Dialogue.play(data.pick_lines)
	if not _note_sent:
		_note_sent = true
		_note_in = data.note_delay
	await _wait(data.pick_time, token)
	if token != _token:
		return
	_killer.kneel(false)
	GameState.set_flag(door.unlock_flag, true)


## Startled by the knock: up, to the front door, and an eye to the peephole with
## his blade ready. The neighbor leaves, and he goes back to `from`.
func _answer_knock(from: Vector3, token: int) -> void:
	_knocked = true
	Dialogue.play(data.knock_lines)
	_killer.kneel(false)
	_killer.face(_front_door().centre())
	await _wait(data.startle_time, token)
	if token != _token:
		return
	_detour = [from]
	for point in _to_front_door:
		await _go(point, token)
		if token != _token:
			return
		_detour.push_front(point)
	_killer.face(_front_door().centre())
	_killer.raise_blade(true)
	await _wait(data.peep_time, token)
	if token != _token:
		return
	Dialogue.play(data.leave_lines)
	await _wait(data.listen_time, token)
	if token != _token:
		return
	_killer.raise_blade(false)
	while not _detour.is_empty():
		await _go(_detour[0], token)
		if token != _token:
			return
		_detour.pop_front()


func _front_door() -> Door:
	return _shell.get_node("front_door")


## A closed door between him and `point` that he can open.
func _door_in_way(point: Vector3) -> Door:
	var from := Vector2(_killer.global_position.x, _killer.global_position.z)
	var to := Vector2(point.x, point.z)
	for child in _shell.get_children():
		var door := child as Door
		if door == null or door.door_id == "front_door" or door.is_open() or door.is_locked():
			continue
		var centre := Vector2(door.centre().x, door.centre().z)
		# Only if he goes through it: it is not at either end of his way.
		if Geometry2D.get_closest_point_to_segment(centre, from, to).distance_to(centre) < DOOR_IN_WAY \
				and centre.distance_to(from) > 0.1 and (from.y - centre.y) * (to.y - centre.y) < 0.0:
			return door
	return null


# --- Roaming ------------------------------------------------------------------

## Each marker's metadata/links names the ones he can walk straight to.
func _map_roam(roam: Node3D) -> void:
	_roam_points = roam.get_children()
	for i in _roam_points.size():
		_roam_map.add_point(i, (_roam_points[i] as Node3D).global_position)
	for i in _roam_points.size():
		for link: String in _roam_points[i].get_meta("links", []):
			_roam_map.connect_points(i, roam.get_node(link).get_index())


func _nearest_roam_point() -> int:
	return _roam_map.get_closest_point(_killer.global_position)


## Looking for the wife: to one place after the other, without end. Starts by
## walking to marker `from`.
func _roam(from: int) -> void:
	_state = State.ROAM
	_token += 1
	var token := _token
	_roam_at = from
	_opening = null
	_investigating_at = Vector3.INF
	await _go(_roam_map.get_point_position(from), token)
	while token == _token:
		var target := _pick_place()
		for i in _roam_map.get_id_path(_roam_at, target):
			_roam_at = i
			await _go(_roam_map.get_point_position(i), token)
			if token != _token:
				return
		_looked_at.append(target)
		if _looked_at.size() > ROAM_MEMORY:
			_looked_at.pop_front()
		await _act(_roam_points[target], token)
		if token != _token:
			return
		var at := _roam_map.get_point_position(target)
		for spot in _remembered_near(at):
			await _open(spot, at, token)
			if token != _token:
				return
		if randf() < _open_chance():
			for spot in _spots_near(at, at, 1):
				await _open(spot, at, token)


## A place to look at she has not looked at lately; every `guard_every` places,
## one she guards.
func _pick_place() -> int:
	var places: Array[int] = []
	var guarded: Array[int] = []
	for i in _roam_points.size():
		if _roam_points[i].get_meta("action", "") != "look" or i == _roam_at:
			continue
		if i not in _looked_at:
			places.append(i)
		if String(_roam_points[i].name) in data.guard_points and (_looked_at.is_empty() or i != _looked_at.back()):
			guarded.append(i)
	if not guarded.is_empty() and _since_guard >= data.guard_every:
		_since_guard = 0
		return guarded.pick_random()
	var place: int = places.pick_random()
	_since_guard = 0 if place in guarded else _since_guard + 1
	return place


func _walk_speed() -> float:
	return Killer.WALK_SPEED * _speed_factor()


func _speed_factor() -> float:
	return _by_level(data.level_speed, 1.0)


func _open_chance() -> float:
	return _by_level(data.level_open_chance, data.roam_open_chance)


## This level's value; the last for any higher; `otherwise` if there are none.
func _by_level(values: Array[float], otherwise: float) -> float:
	return values[mini(_level, values.size() - 1)] if not values.is_empty() else otherwise


# --- Hiding spots -------------------------------------------------------------

## The hiding spots he opens within search_radius of `at`, nearest first, that he
## can walk straight to from `from` (no wall between), at most `most`.
func _spots_near(at: Vector3, from: Vector3, most: int) -> Array[HideSpot]:
	var near: Array[HideSpot] = []
	for node in get_tree().get_nodes_in_group(&"hide_spots"):
		var spot := node as HideSpot
		if spot.killer_opens and spot.needs_flag == "" and _flat(spot.leave_at, at) <= data.search_radius \
				and _clear(from, spot.leave_at):
			near.append(spot)
	near.sort_custom(func(a: HideSpot, b: HideSpot) -> bool: return _flat(a.leave_at, at) < _flat(b.leave_at, at))
	return near.slice(0, most)


## Nothing on the world layer between them, above the furniture.
func _clear(from: Vector3, to: Vector3) -> bool:
	var space := _killer.get_world_3d().direct_space_state
	var ray := PhysicsRayQueryParameters3D.create(from + Vector3.UP * 1.6, to + Vector3.UP * 1.6, Player.WORLD_LAYER)
	return space.intersect_ray(ray).is_empty()


## To the spot, pulls it open and looks in; with the player there, he has him.
## Then back to `back`.
func _open(spot: HideSpot, back: Vector3, token: int) -> void:
	_opening = spot
	await _go(spot.leave_at, token)
	if token != _token:
		if _opening == spot:
			_opening = null
		return
	await _pull_open(spot, token)
	if token != _token:
		return
	await _go(back, token)


## Facing it at its way out: pulls it open and looks in.
func _pull_open(spot: HideSpot, token: int) -> void:
	_opening = spot
	_killer.face(spot.hide_at)
	var lines := data.remember_lines if _remembers(spot) and data.remember_lines != null else data.open_lines
	Dialogue.play(lines)
	await _wait(data.open_time, token)
	_opening = null
	if token != _token:
		return
	if _chase_on and _player.hiding == spot:
		_caught()


# --- Close calls and remembering ----------------------------------------------

## Hidden in a spot she could open, she has just come near its way out (in
## sight of it), and not lately: she may stop there.
func _comes_near() -> bool:
	if data.linger_lines == null or not _chase_on or _player.hiding == null:
		return false
	var spot := _player.hiding
	if not _can_open(spot) or spot == _opening or _flat(spot.leave_at, spot.hide_at) < 0.4:
		return false
	if _flat(_killer.global_position, spot.leave_at) > data.linger_distance or not _clear(_killer.global_position, spot.leave_at):
		return false
	var key := String(spot.name)
	if _near_since.has(key) and _clock - float(_near_since[key]) < data.linger_cooldown:
		return false
	_near_since[key] = _clock
	return _remembers(spot) or randf() < data.linger_chance


## Outside his spot: she says something and listens; he has to hold his breath.
## Then she may pull it open (always if she remembers it; never if `first`),
## and goes on.
func _linger(spot: HideSpot, first: bool) -> void:
	_state = State.LINGER
	_token += 1
	var token := _token
	_near_since[String(spot.name)] = _clock
	_killer.kneel(false)
	_killer.raise_blade(false)
	await _go(spot.leave_at, token)
	if token != _token:
		return
	_killer.face(spot.hide_at)
	var line := DialogueSequence.new()
	line.id = data.linger_lines.id
	line.is_draft = data.linger_lines.is_draft
	line.lines = [data.linger_lines.lines.pick_random()]
	Dialogue.play(line)
	_listen(true)
	var grace := data.first_breath_grace if first else data.breath_grace
	# Never longer than he can hold his breath (Player.breath_time).
	var left := minf(randf_range(data.linger_min, data.linger_max) + (grace - data.breath_grace), data.linger_max)
	var heard := 0.0
	while left > 0.0:
		await get_tree().physics_frame
		if token != _token:
			return
		if not _running():
			continue
		var delta := get_physics_process_delta_time()
		left -= delta
		heard += delta
		if _player.hiding != spot:
			break  # out, in front of her: she sees him
		if _chase_on and heard > grace and not _player.holding_breath:
			_listen(false)
			_killer.face(spot.hide_at)
			_caught()
			return
	_listen(false)
	if _player.hiding == spot and not first and (_remembers(spot) or randf() < data.linger_open_chance):
		await _pull_open(spot, token)
		if token != _token:
			return
	_state = State.ROAM
	if _roam_at >= 0 or first:
		_roam(_nearest_roam_point())
	else:
		_search_from(_next)


func _listen(on: bool) -> void:
	if on == _listening:
		return
	_listening = on
	Events.key_hint_changed.emit(data.breath_hint if on else "")


func _can_open(spot: HideSpot) -> bool:
	return spot.killer_opens and spot.needs_flag == ""


func _remembers(spot: HideSpot) -> bool:
	return data.remember_prefix != "" and GameState.knows(data.remember_prefix + String(spot.name))


## The spots she remembers, near enough `at` to open from there.
func _remembered_near(at: Vector3) -> Array[HideSpot]:
	var near: Array[HideSpot] = []
	if data.remember_prefix == "":
		return near
	for spot in _spots_near(at, at, 99):
		if _remembers(spot):
			near.append(spot)
	return near


## Seen getting in, he goes after him there.
func _on_player_hid(spot: HideSpot) -> void:
	if _player != null and _chase_on and _seen_for > 0.0:
		_found = spot


## Walked into him where he hides.
func _bumped() -> bool:
	return _flat(_killer.global_position, _player.hiding.hide_at) < data.bump_distance


## Where he goes for the player: hidden, the spot's way out, where he pulls him from.
func _target() -> Vector3:
	return _player.hiding.leave_at if _player.hiding != null else _player.global_position


func _flat(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Past seconds; returns early once `token` is old.
func _wait(seconds: float, token: int) -> void:
	while seconds > 0.0 and token == _token:
		await get_tree().physics_frame
		if _running():
			seconds -= get_physics_process_delta_time()


# --- Seeing and chasing -------------------------------------------------------

func _player_seen() -> bool:
	if _player.hiding != null:
		return _player.hiding == _found or (_player.is_flashlight_on() and _light_seen())
	var eyes := _killer.eyes()
	var forward := -_killer.global_basis.z
	var angle := data.light_sight_angle if _player.is_flashlight_on() else data.sight_angle
	var distance := _sight_distance()
	var space := _killer.get_world_3d().direct_space_state
	var points: Array[Vector3] = [_player.get_camera().global_position]
	for height in BODY_HEIGHTS:
		points.append(_player.global_position + Vector3.UP * height)
	for point in points:
		var to := point - eyes
		var along_floor := Vector2(to.x, to.z)
		if along_floor.length() > distance:
			continue
		if along_floor.length() > data.touch_distance \
				and absf(rad_to_deg(Vector2(forward.x, forward.z).angle_to(along_floor))) > angle / 2.0:
			continue
		var ray := PhysicsRayQueryParameters3D.create(eyes, point, Player.WORLD_LAYER)
		if space.intersect_ray(ray).is_empty():
			return true
	return false


## Hidden with the flashlight on: he sees its glow from the spot's way out.
func _light_seen() -> bool:
	var to := _player.hiding.leave_at + Vector3.UP * 0.5
	if _flat(_killer.global_position, to) > _sight_distance():
		return false
	var ray := PhysicsRayQueryParameters3D.create(_killer.eyes(), to, Player.WORLD_LAYER)
	return _killer.get_world_3d().direct_space_state.intersect_ray(ray).is_empty()


func _sight_distance() -> float:
	if _player.is_flashlight_on() and data.light_sight_distance > 0.0:
		return data.light_sight_distance
	return data.sight_distance


func _chase() -> void:
	_listen(false)
	_opening = null
	_investigating_at = Vector3.INF
	if _state != State.CHASE and _state != State.LOOK_AROUND:
		_trail = [_killer.global_position]
	_state = State.CHASE
	_token += 1  # cuts off the route
	_killer.kneel(false)
	_killer.raise_blade(false)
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


## Back along the trail to where the chase began, then on with what he was doing.
func _go_back() -> void:
	_state = State.RETURN
	_token += 1
	var token := _token
	var back: Array[Vector3] = _trail.duplicate()
	back.reverse()
	_trail.clear()
	_killer.walk(back, _player, _walk_speed())
	await _killer.arrived
	if token != _token:
		return
	if _roam_at >= 0:
		_roam(_roam_at)
	else:
		_search_from(_next)


## Running, he opens the doors in his way (not the front door).
func _open_doors() -> void:
	for child in _shell.get_children():
		var door := child as Door
		if door == null or door.door_id == "front_door" or door.is_open() or door.is_locked():
			continue
		if door.centre().distance_to(_killer.global_position) < DOOR_REACH:
			GameState.set_flag("%s_open" % door.door_id, true)


# --- The final chase ---------------------------------------------------------

func _keep_coming(delta: float) -> void:
	var target := _target()
	var at := _killer.global_position
	var near := _flat(at, target)
	if at.distance_to(_last_at) < 0.02:
		_stuck_for += delta
	else:
		_stuck_for = 0.0
	_last_at = at
	# Stuck right by him (a corner of a hiding spot), he has him all the same.
	if near < data.catch_distance or (_stuck_for > STUCK_TIME and near < 1.5):
		_reached()
		return
	var speed := data.final_run_speed if _player.sprinting else data.final_walk_speed
	if _way_clear(at, target):
		_final_path.clear()
		_killer.run_to(target, speed)
	else:
		_replan_in -= delta
		if _final_path.is_empty() or _replan_in <= 0.0 or _stuck_for > STUCK_TIME:
			_final_path = _way_to(target)
			_replan_in = REPLAN_TIME
			_stuck_for = 0.0
		while not _final_path.is_empty() and _flat(at, _final_path[0]) < 0.3:
			_final_path.pop_front()
		_killer.run_to(target if _final_path.is_empty() else _final_path[0], speed)
	_open_doors()


## Along his roam points to the one nearest `target` he can run straight from,
## skipping those he can already run past.
func _way_to(target: Vector3) -> Array[Vector3]:
	var at := _killer.global_position
	var last := _roam_map.get_closest_point(target)
	var best := INF
	for i in _roam_points.size():
		var point := _roam_map.get_point_position(i)
		if _flat(point, target) < best and _way_clear(point, target):
			best = _flat(point, target)
			last = i
	var path: Array[Vector3] = []
	for i in _roam_map.get_id_path(_nearest_roam_point(), last):
		path.append(_roam_map.get_point_position(i))
	while path.size() > 1 and _way_clear(at, path[1]):
		path.pop_front()
	return path


## Nothing on the world layer between them, low and high (closed doors too).
func _way_clear(from: Vector3, to: Vector3) -> bool:
	var space := _killer.get_world_3d().direct_space_state
	for height in WAY_HEIGHTS:
		var up := Vector3.UP * height
		var ray := PhysicsRayQueryParameters3D.create(Vector3(from.x, 0.0, from.z) + up, Vector3(to.x, 0.0, to.z) + up, Player.WORLD_LAYER)
		ray.exclude = [_killer.get_rid()]
		if not space.intersect_ray(ray).is_empty():
			return false
	return true


func _reached() -> void:
	end()
	_killer.face(_player.global_position)
	reached_player.emit()


func _caught() -> void:
	if _player.hiding != null and data.remember_prefix != "" and _can_open(_player.hiding):
		GameState.learn(data.remember_prefix + String(_player.hiding.name))
	_listen(false)
	_state = State.CAUGHT
	_token += 1
	_found = null
	_killer.stop()
	_killer.face(_player.global_position)
	Events.player_died.emit()
