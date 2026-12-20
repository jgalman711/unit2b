class_name PatternPad
extends Control
## The nine dots of a phone's pattern lock, numbered 1 to 9 from the top left.
## He draws over them with the left button held down; letting go
## sends what he drew.

signal drawn(pattern: PackedInt32Array)

const DOT_GAP := 92.0
const DOT_RADIUS := 7.0
## How near a dot the mouse has to come.
const REACH := 32.0
const LINE_WIDTH := 8.0
const LINE_COLOUR := Color(1, 1, 1, 0.7)
const WRONG_COLOUR := Color(0.9, 0.25, 0.2, 0.9)
## A wrong pattern stays in view this long.
const WRONG_TIME := 0.6

var _pattern := PackedInt32Array()
var _drawing := false
var _mouse := Vector2.ZERO
var _wrong_for := 0.0


func _init() -> void:
	custom_minimum_size.y = DOT_GAP * 2.0 + DOT_RADIUS * 4.0
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	mouse_filter = Control.MOUSE_FILTER_STOP


func _process(delta: float) -> void:
	if _wrong_for > 0.0:
		_wrong_for -= delta
		if _wrong_for <= 0.0:
			clear()


func clear() -> void:
	_pattern.clear()
	_drawing = false
	_wrong_for = 0.0
	queue_redraw()


## Shows it in red for a moment, then clears it.
func refuse() -> void:
	_wrong_for = WRONG_TIME
	queue_redraw()


## The middle of dot 1 to 9.
func dot(number: int) -> Vector2:
	return size / 2.0 + Vector2((number - 1) % 3 - 1, (number - 1) / 3 - 1) * DOT_GAP


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if event.pressed:
			clear()
			_drawing = true
			_mouse = event.position
			_touch(_mouse)
		elif _drawing:
			_drawing = false
			queue_redraw()
			if not _pattern.is_empty():
				drawn.emit(_pattern.duplicate())
	elif event is InputEventMouseMotion and _drawing:
		# The mouse can jump past a dot between two events.
		var steps := maxi(1, ceili(_mouse.distance_to(event.position) / (REACH / 2.0)))
		for i in range(1, steps + 1):
			_touch(_mouse.lerp(event.position, float(i) / steps))
		_mouse = event.position
		queue_redraw()


func _touch(at: Vector2) -> void:
	for number in range(1, 10):
		if number not in _pattern and at.distance_to(dot(number)) < REACH:
			# Straight over a dot takes that one along, as on a real phone.
			if not _pattern.is_empty():
				var middle := (dot(number) + dot(_pattern[-1])) / 2.0
				for between in range(1, 10):
					if between not in _pattern and dot(between).distance_to(middle) < 1.0:
						_pattern.append(between)
			_pattern.append(number)
			queue_redraw()
			return


func _draw() -> void:
	var colour := WRONG_COLOUR if _wrong_for > 0.0 else LINE_COLOUR
	for i in range(1, _pattern.size()):
		draw_line(dot(_pattern[i - 1]), dot(_pattern[i]), colour, LINE_WIDTH, true)
	if _drawing and not _pattern.is_empty():
		draw_line(dot(_pattern[-1]), _mouse, colour, LINE_WIDTH, true)
	for number in range(1, 10):
		var on := number in _pattern
		draw_circle(dot(number), DOT_RADIUS * (1.7 if on else 1.0), colour if on else Color(1, 1, 1, 0.85))
