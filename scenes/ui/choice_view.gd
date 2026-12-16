class_name ChoiceView
extends Control
## What he can say in a talk: a list near the bottom of the screen. Pick with
## the mouse, the number keys, or W/S (or the arrows) and E.

const WIDTH := 900.0
const FONT_SIZE := 28
const COLOUR := Color(0.92, 0.9, 0.85)
const ASKED_COLOUR := Color(0.6, 0.6, 0.6)
## Nothing can be picked at once, so a double press does not pick one unread.
const MIN_OPEN_TIME := 0.25

var _buttons: Array[Button] = []
var _age := 0.0
var _mouse_was_captured := false
var _list: VBoxContainer


func _init() -> void:
	name = "ChoiceView"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Clicks beside the options go nowhere.
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.6)
	style.set_corner_radius_all(4)
	style.set_content_margin_all(10.0)
	panel.add_theme_stylebox_override("panel", style)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 0.93
	panel.anchor_bottom = 0.93
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(panel)
	_list = VBoxContainer.new()
	_list.custom_minimum_size.x = WIDTH
	_list.add_theme_constant_override("separation", 2)
	panel.add_child(_list)


func _ready() -> void:
	Events.choices_shown.connect(_open)
	Events.choices_hidden.connect(_close)


func _process(delta: float) -> void:
	_age += delta


func _unhandled_input(event: InputEvent) -> void:
	if not visible or not event.is_pressed() or event.is_echo():
		return
	if event.is_action("move_forward"):
		_move(-1)
	elif event.is_action("move_back"):
		_move(1)
	elif event.is_action("interact"):
		_pick(_focused())
	elif event is InputEventKey and event.physical_keycode >= KEY_1 \
			and event.physical_keycode < KEY_1 + _buttons.size():
		_pick(event.physical_keycode - KEY_1)
	else:
		return
	get_viewport().set_input_as_handled()


func _open(choices: Array[DialogueChoice]) -> void:
	for button in _buttons:
		button.queue_free()
	_buttons = []
	for i in choices.size():
		var button := _make_button("%d.  %s" % [i + 1, choices[i].text], choices[i].is_asked())
		button.pressed.connect(_pick.bind(i))
		button.mouse_entered.connect(button.grab_focus)
		_list.add_child(button)
		_buttons.append(button)
	_age = 0.0
	visible = true
	_buttons[0].grab_focus()
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_mouse_was_captured = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _close() -> void:
	visible = false
	if _mouse_was_captured:
		_mouse_was_captured = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _pick(index: int) -> void:
	if visible and _age >= MIN_OPEN_TIME:
		Dialogue.choose(index)


func _move(step: int) -> void:
	_buttons[posmod(_focused() + step, _buttons.size())].grab_focus()


func _focused() -> int:
	for i in _buttons.size():
		if _buttons[i].has_focus():
			return i
	return 0


func _make_button(text: String, asked: bool) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", FONT_SIZE)
	var colour := ASKED_COLOUR if asked else COLOUR
	for state in ["font_color", "font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, colour)
	var plain := StyleBoxEmpty.new()
	plain.set_content_margin_all(8.0)
	var lit := StyleBoxFlat.new()
	lit.bg_color = Color(1, 1, 1, 0.14)
	lit.set_content_margin_all(8.0)
	for state in ["normal", "hover", "pressed", "hover_pressed"]:
		button.add_theme_stylebox_override(state, plain)
	button.add_theme_stylebox_override("focus", lit)
	return button
