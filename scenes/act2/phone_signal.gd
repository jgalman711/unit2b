class_name PhoneSignal
extends Node
## Her phone's signal that night (part of the hunt): 0 to 4 bars, from how far
## the player is from the one place with signal (PoliceCallData.signal_spots, by
## index). Every so often that place moves elsewhere, at random, and the signal
## where he stands fades a bar at a time, so he has to go and find it again.
## It does not move while the dispatcher is talking (`hold`, PoliceCall).
## Hidden, he still has signal if it reaches him there. Never in the nursery.
##
## Shown on the HUD while he carries her phone there (`Events.signal_changed`;
## -1 = not shown). In the present there is none.

const GROUP := &"phone_signal"

@export var data: PoliceCallData

## True while the dispatcher talks: the signal stays where it is.
var hold := false

var _player: Player
var _spot := -1
## The place it just left, and how many bars that can still give (fading).
var _old_spot := -1
var _fade := 0.0
## Past seconds until it moves.
var _left := 0.0
var _shown := -2


static func find(tree: SceneTree) -> PhoneSignal:
	return tree.get_first_node_in_group(GROUP) as PhoneSignal


func _ready() -> void:
	add_to_group(GROUP)


func begin(player: Player) -> void:
	_player = player
	_move()


func bars() -> int:
	if _player == null or _spot < 0 or GameState.timeline != GameState.Timeline.PAST:
		return 0
	for room in data.no_signal_rooms:
		if room.has_point(Vector2(_player.global_position.x, _player.global_position.z)):
			return 0
	var at := _bars_from(_spot)
	if _old_spot >= 0:
		at = maxi(at, mini(_bars_from(_old_spot), ceili(_fade)))
	return at


func can_connect() -> bool:
	return bars() >= data.connect_bars


func is_understood() -> bool:
	return bars() >= data.understood_bars


## Where the signal is now.
func spot() -> int:
	return _spot


## Puts the signal at spot `index` at once, fully, for `seconds` (tests).
func move_to(index: int, seconds := -1.0) -> void:
	_spot = index
	_old_spot = -1
	_fade = 0.0
	_left = seconds if seconds > 0.0 else randf_range(data.spot_time_min, data.spot_time_max)


func _bars_from(index: int) -> int:
	var at: Vector3 = data.signal_spots[index]
	var distance := Vector2(_player.global_position.x - at.x, _player.global_position.z - at.z).length()
	for i in data.signal_ranges.size():
		if distance <= data.signal_ranges[i]:
			return data.signal_ranges.size() - i
	return 0


func _process(delta: float) -> void:
	if _player == null:
		return
	if GameState.timeline == GameState.Timeline.PAST and not get_tree().paused and not hold:
		_fade = maxf(0.0, _fade - delta / data.fade_time)
		_left -= delta
		if _left <= 0.0:
			_move()
	var shown := bars() if GameState.timeline == GameState.Timeline.PAST \
			and WifePhone.is_taken(GameState.Timeline.PAST) else -1
	if shown != _shown:
		_shown = shown
		Events.signal_changed.emit(shown)


## Somewhere else, at random; where it was fades.
func _move() -> void:
	var places: Array[int] = []
	for i in data.signal_spots.size():
		if i != _spot:
			places.append(i)
	_old_spot = _spot
	_fade = float(data.signal_ranges.size())
	_spot = places.pick_random()
	_left = randf_range(data.spot_time_min, data.spot_time_max)
