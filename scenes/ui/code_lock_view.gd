class_name CodeLockView
extends HeldView
## A four-number lock (the front door's keypad): four wheels with a
## number each. Turn them with the mouse, or type the numbers. It opens by itself
## once they are right: the lock's fits(code), then its open().

const WHEELS := 4
const WHEEL_SIZE := Vector2(110, 130)
const PLATE_COLOUR := Color(0.16, 0.15, 0.14)
const WHEEL_COLOUR := Color(0.06, 0.06, 0.06)
const NUMBER_COLOUR := Color(0.9, 0.87, 0.78)
## The right numbers stay in view this long before the lid opens.
const OPEN_DELAY := 0.5

var _lock: Node = null
var _digits: Array[int] = []
var _numbers: Array[Label] = []
## The wheel the next typed number goes to.
var _typing := 0
## Runs down once it is open; below 0 = not open.
var _opening := -1.0


func _init() -> void:
	super()
	name = "CodeLockView"
	var plate := PanelContainer.new()
	plate.add_theme_stylebox_override("panel", _style(PLATE_COLOUR, 34.0))
	column.add_child(plate)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	plate.add_child(row)
	for i in WHEELS:
		var wheel := VBoxContainer.new()
		row.add_child(wheel)
		wheel.add_child(_make_arrow(i, 1))
		var window := PanelContainer.new()
		window.add_theme_stylebox_override("panel", _style(WHEEL_COLOUR, 0.0))
		window.custom_minimum_size = WHEEL_SIZE
		wheel.add_child(window)
		var number := Label.new()
		number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		number.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number.add_theme_font_size_override("font_size", 84)
		number.add_theme_color_override("font_color", NUMBER_COLOUR)
		window.add_child(number)
		_numbers.append(number)
		wheel.add_child(_make_arrow(i, -1))


func _ready() -> void:
	super()
	Events.code_lock_opened.connect(_open_lock)


func _process(delta: float) -> void:
	super(delta)
	if _opening < 0.0 or not visible:
		return
	_opening -= delta
	if _opening < 0.0:
		close()
		_lock.open()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event is InputEventKey and event.pressed and not event.echo:
		var digit := _digit_of(event)
		if digit >= 0:
			get_viewport().set_input_as_handled()
			var wheel := _typing
			_typing = (_typing + 1) % WHEELS
			set_digit(wheel, digit)
			return
	super(event)


func set_digit(wheel: int, digit: int) -> void:
	if _opening >= 0.0:
		return
	_digits[wheel] = posmod(digit, 10)
	_numbers[wheel].text = str(_digits[wheel])
	if _lock.has_method("beep"):
		_lock.beep()
	var code := ""
	for each in _digits:
		code += str(each)
	if _lock.fits(code):
		_opening = OPEN_DELAY


func _open_lock(lock: Node) -> void:
	_lock = lock
	_digits = [0, 0, 0, 0]
	_typing = 0
	_opening = -1.0
	for number in _numbers:
		number.text = "0"
	open("[Click / 0-9]  Turn      [E]  Leave it")


## The number on a key, also on the number pad; below 0 = not a number.
static func _digit_of(event: InputEventKey) -> int:
	var key := event.physical_keycode
	if key >= KEY_0 and key <= KEY_9:
		return key - KEY_0
	if key >= KEY_KP_0 and key <= KEY_KP_9:
		return key - KEY_KP_0
	return -1


func _make_arrow(wheel: int, step: int) -> Button:
	var button := Button.new()
	button.flat = true
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(WHEEL_SIZE.x, 56)
	button.pressed.connect(func() -> void: set_digit(wheel, _digits[wheel] + step))
	button.draw.connect(func() -> void:
		var middle := button.size / 2.0
		var up := -12.0 * step
		var colour := NUMBER_COLOUR if button.is_hovered() else NUMBER_COLOUR.darkened(0.4)
		button.draw_colored_polygon(PackedVector2Array([middle + Vector2(0, up),
				middle + Vector2(20, -up), middle + Vector2(-20, -up)]), colour))
	return button


static func _style(colour: Color, margin: float) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = colour
	style.set_corner_radius_all(8)
	style.set_content_margin_all(margin)
	return style
