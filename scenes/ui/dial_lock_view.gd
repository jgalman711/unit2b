class_name DialLockView
extends HeldView
## The box's combination lock (CultBox; user, 2026-12-28): a round dial with six
## occult signs on its rim (OccultSigns) and a pointer over it. Clicking a sign
## turns the dial until it is under the pointer, and enters it; ←/→ (or A/D) turn
## it one sign, Space enters the one under the pointer. The signs entered show in
## a row above; once there are as many as the lock wants (its `combination_size()`)
## it checks them (`fits(signs)`): right, it opens (`open()`), wrong, the row
## shows red for a moment and clears.

const DIAL_SIZE := 460.0
const SIGN_RING := 0.72
const SIGN_RADIUS := 34.0
## Of one step, in seconds.
const TURN_TIME := 0.18
const PLATE_COLOUR := Color(0.16, 0.14, 0.12)
const DIAL_COLOUR := Color(0.27, 0.22, 0.15)
const SIGN_COLOUR := Color(0.9, 0.84, 0.68)
const WRONG_COLOUR := Color(0.9, 0.25, 0.2, 0.9)
const WRONG_TIME := 0.6
## The right signs stay in view this long before the lid opens.
const OPEN_DELAY := 0.5

var entered: Array[String] = []
var _lock: Node = null
var _dial: Control
var _row: Control
## Which sign is under the pointer, and the dial's angle (radians) drawn now.
var _at := 0
var _angle := 0.0
## Whole turns added to the target, so the dial goes the short way round.
var _turns := 0
## Signs to enter once the dial has turned to them.
var _pending := -1
var _wrong_for := 0.0
var _opening := -1.0


func _init() -> void:
	super()
	name = "DialLockView"
	_row = Control.new()
	_row.custom_minimum_size = Vector2(DIAL_SIZE, 70)
	_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_row.draw.connect(_draw_row)
	column.add_child(_row)
	_dial = Control.new()
	_dial.custom_minimum_size = Vector2(DIAL_SIZE, DIAL_SIZE)
	_dial.mouse_filter = Control.MOUSE_FILTER_STOP
	_dial.draw.connect(_draw_dial)
	_dial.gui_input.connect(_dial_input)
	column.add_child(_dial)


func _ready() -> void:
	super()
	Events.dial_lock_opened.connect(_open_lock)


func _process(delta: float) -> void:
	super(delta)
	if not visible:
		return
	var target := _target_angle()
	if not is_equal_approx(_angle, target):
		var step := TAU / OccultSigns.IDS.size() / TURN_TIME * delta
		_angle = move_toward(_angle, target, step)
		_dial.queue_redraw()
	elif _pending >= 0:
		_pending = -1
		_enter()
	if _wrong_for > 0.0:
		_wrong_for -= delta
		if _wrong_for <= 0.0:
			entered.clear()
			_row.queue_redraw()
	if _opening >= 0.0:
		_opening -= delta
		if _opening < 0.0:
			close()
			_lock.open()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_LEFT, KEY_A:
				get_viewport().set_input_as_handled()
				turn(-1)
				return
			KEY_RIGHT, KEY_D:
				get_viewport().set_input_as_handled()
				turn(1)
				return
			KEY_SPACE, KEY_ENTER, KEY_KP_ENTER:
				get_viewport().set_input_as_handled()
				enter_sign(_at)
				return
	super(event)


## One sign round, -1 one way, 1 the other.
func turn(by: int) -> void:
	if _busy():
		return
	_at = posmod(_at + by, OccultSigns.IDS.size())
	_unwrap()


## Turns the dial to that sign, then enters it.
func enter_sign(index: int) -> void:
	if _busy():
		return
	_at = index
	_unwrap()
	_pending = index


## The angle that brings sign `_at` under the pointer, the nearest way round.
func _target_angle() -> float:
	return -_at * TAU / OccultSigns.IDS.size() + _turns * TAU


## Keeps the dial turning the short way.
func _unwrap() -> void:
	var base := -_at * TAU / OccultSigns.IDS.size()
	_turns = roundi((_angle - base) / TAU)


func _busy() -> bool:
	return _pending >= 0 or _wrong_for > 0.0 or _opening >= 0.0


func _enter() -> void:
	entered.append(OccultSigns.IDS[_at])
	_row.queue_redraw()
	if entered.size() < _lock.combination_size():
		return
	if _lock.fits(entered):
		_opening = OPEN_DELAY
	else:
		_wrong_for = WRONG_TIME


func _open_lock(lock: Node) -> void:
	_lock = lock
	entered.clear()
	_pending = -1
	_wrong_for = -1.0
	_opening = -1.0
	_row.queue_redraw()
	_dial.queue_redraw()
	open("[Click a sign / ← → Space]  Turn      [E]  Leave it")


func _dial_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton) or not event.pressed:
		return
	if event.button_index == MOUSE_BUTTON_WHEEL_UP:
		turn(-1)
	elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
		turn(1)
	elif event.button_index == MOUSE_BUTTON_LEFT:
		for i in OccultSigns.IDS.size():
			if event.position.distance_to(_sign_position(i)) < SIGN_RADIUS * 1.4:
				enter_sign(i)
				break
	_dial.accept_event()


## Where sign `index` is on the dial as it is turned now; sign 0 at the top at angle 0.
func _sign_position(index: int) -> Vector2:
	var a := -PI / 2.0 + index * TAU / OccultSigns.IDS.size() + _angle
	return _dial.size / 2.0 + Vector2(cos(a), sin(a)) * DIAL_SIZE / 2.0 * SIGN_RING


func _draw_dial() -> void:
	var middle := _dial.size / 2.0
	var radius := DIAL_SIZE / 2.0
	_dial.draw_circle(middle, radius, PLATE_COLOUR)
	_dial.draw_circle(middle, radius * 0.9, DIAL_COLOUR)
	_dial.draw_arc(middle, radius * 0.9, 0.0, TAU, 64, DIAL_COLOUR.darkened(0.4), 4.0, true)
	_dial.draw_circle(middle, radius * 0.32, DIAL_COLOUR.darkened(0.25))
	# Notches between the signs, turning with them.
	for i in OccultSigns.IDS.size():
		var a := -PI / 2.0 + (i + 0.5) * TAU / OccultSigns.IDS.size() + _angle
		var out := Vector2(cos(a), sin(a))
		_dial.draw_line(middle + out * radius * 0.55, middle + out * radius * 0.88, DIAL_COLOUR.darkened(0.45), 3.0)
	for i in OccultSigns.IDS.size():
		OccultSigns.draw(_dial, OccultSigns.IDS[i], _sign_position(i), SIGN_RADIUS, SIGN_COLOUR)
	# The pointer, fixed at the top.
	_dial.draw_colored_polygon(PackedVector2Array([middle + Vector2(-14, -radius - 2),
			middle + Vector2(14, -radius - 2), middle + Vector2(0, -radius * 0.9 + 6)]), SIGN_COLOUR)


func _draw_row() -> void:
	if _lock == null:
		return
	var count: int = _lock.combination_size()
	var gap := 84.0
	var left := _row.size.x / 2.0 - gap * (count - 1) / 2.0
	var colour := WRONG_COLOUR if _wrong_for > 0.0 else SIGN_COLOUR
	for i in count:
		var at := Vector2(left + gap * i, _row.size.y / 2.0)
		if i < entered.size():
			OccultSigns.draw(_row, entered[i], at, 24.0, colour, 3.0)
		else:
			_row.draw_line(at + Vector2(-20, 26), at + Vector2(20, 26), Color(colour, 0.5), 3.0)
