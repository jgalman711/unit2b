class_name PasscodePad
extends VBoxContainer
## A phone's passcode lock: a row of dots, one per digit entered, over a keypad
## (1 to 9, then 0, and a key to take the last one back). Clicked, or typed on
## the number keys (Backspace takes one back). Once all the digits are in it
## sends them; a wrong code shows red for a moment, then clears.

signal entered(code: String)

const DIGITS := 6
const KEY_SIZE := Vector2(96, 76)
const DOT_RADIUS := 9.0
const WHITE := Color(1, 1, 1, 0.9)
const WRONG_COLOUR := Color(0.9, 0.25, 0.2, 0.9)
## A wrong code stays in view this long.
const WRONG_TIME := 0.6
const BACK_TEXT := "←"

var code := ""
var _dots: Control
var _wrong_for := 0.0


func _init() -> void:
	alignment = BoxContainer.ALIGNMENT_CENTER
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 22)
	_dots = Control.new()
	_dots.custom_minimum_size.y = DOT_RADIUS * 3.0
	_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dots.draw.connect(_draw_dots)
	add_child(_dots)
	var keys := GridContainer.new()
	keys.columns = 3
	keys.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	keys.add_theme_constant_override("h_separation", 14)
	keys.add_theme_constant_override("v_separation", 12)
	add_child(keys)
	for text in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "", "0", BACK_TEXT]:
		if text == "":
			var gap := Control.new()
			gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
			keys.add_child(gap)
		else:
			keys.add_child(_key(text))


func _process(delta: float) -> void:
	if _wrong_for > 0.0:
		_wrong_for -= delta
		if _wrong_for <= 0.0:
			clear()


func _unhandled_input(event: InputEvent) -> void:
	if not is_visible_in_tree() or not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.physical_keycode == KEY_BACKSPACE:
		get_viewport().set_input_as_handled()
		take_back()
		return
	var digit := CodeLockView._digit_of(event)
	if digit >= 0:
		get_viewport().set_input_as_handled()
		press(str(digit))


## One more digit; the last one sends the code.
func press(digit: String) -> void:
	if _wrong_for > 0.0 or code.length() >= DIGITS:
		return
	code += digit
	_dots.queue_redraw()
	if code.length() == DIGITS:
		entered.emit(code)


func take_back() -> void:
	if _wrong_for > 0.0 or code.is_empty():
		return
	code = code.left(-1)
	_dots.queue_redraw()


func clear() -> void:
	code = ""
	_wrong_for = 0.0
	_dots.queue_redraw()


## Shows it in red for a moment, then clears it.
func refuse() -> void:
	_wrong_for = WRONG_TIME
	_dots.queue_redraw()


func _draw_dots() -> void:
	var gap := DOT_RADIUS * 4.0
	var left := _dots.size.x / 2.0 - gap * (DIGITS - 1) / 2.0
	var colour := WRONG_COLOUR if _wrong_for > 0.0 else WHITE
	for i in DIGITS:
		var at := Vector2(left + gap * i, _dots.size.y / 2.0)
		if i < code.length():
			_dots.draw_circle(at, DOT_RADIUS, colour)
		else:
			_dots.draw_arc(at, DOT_RADIUS - 1.0, 0.0, TAU, 24, colour, 2.0, true)


func _key(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = KEY_SIZE
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 34)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 0.1 if state == "normal" else 0.22)
		style.set_corner_radius_all(38)
		button.add_theme_stylebox_override(state, style)
	if text == BACK_TEXT:
		button.pressed.connect(take_back)
	else:
		button.pressed.connect(press.bind(text))
	return button
