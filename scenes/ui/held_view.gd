class_name HeldView
extends Control
## Something he works with up close, filling the screen, with the mouse free: the
## box's lock, her phone. E leaves it. The game goes on meanwhile, and being
## caught ends it. Add what is shown to `column`.
## `walkable` (her phone in his right hand, user 2026-12-22): it comes up at the
## right side instead, with no shade, and he can walk with it; the mouse is a
## cursor over it, so the view does not turn.

const SHADE := Color(0, 0, 0, 0.75)
## It stays open at least this long, so a double press does not close it at once.
const MIN_OPEN_TIME := 0.3
## Walkable: its size, its gap from the right and bottom edges, and how long it
## takes to come up from below.
const SIDE_SCALE := 0.8
const SIDE_MARGIN := Vector2(90, 40)
const RAISE_TIME := 0.25

var walkable := false

var column: VBoxContainer
var _age := 0.0
var _mouse_was_captured := false
var _hint: Label
var _shade: ColorRect
var _centre: CenterContainer
var _outer: VBoxContainer
## 0 = down, 1 = up (walkable only).
var _raised := 0.0


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Clicks beside it go nowhere.
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_shade = ColorRect.new()
	_shade.color = SHADE
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_shade)
	_centre = CenterContainer.new()
	_centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_centre)
	_outer = VBoxContainer.new()
	_outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outer.add_theme_constant_override("separation", 18)
	_centre.add_child(_outer)
	column = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_outer.add_child(column)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	_outer.add_child(_hint)


func _ready() -> void:
	Events.player_died.connect(close)


func _process(delta: float) -> void:
	_age += delta
	if walkable and visible:
		_raised = minf(1.0, _raised + delta / RAISE_TIME)
		var shown := _outer.get_combined_minimum_size() * SIDE_SCALE
		var up := size - shown - SIDE_MARGIN
		var eased := 1.0 - pow(1.0 - _raised, 3.0)
		_outer.position = Vector2(up.x, lerpf(size.y, up.y, eased))


## In the middle with a shade, or at the right side to walk with (see `walkable`).
func set_walkable(on: bool) -> void:
	if walkable == on:
		return
	walkable = on
	_shade.visible = not on
	_outer.get_parent().remove_child(_outer)
	if on:
		add_child(_outer)
		_outer.scale = Vector2.ONE * SIDE_SCALE
		_outer.size = _outer.get_combined_minimum_size()
	else:
		_outer.scale = Vector2.ONE
		_centre.add_child(_outer)


func _unhandled_input(event: InputEvent) -> void:
	if not visible or event is InputEventMouseButton or not _leaves(event):
		return
	get_viewport().set_input_as_handled()
	if _age >= MIN_OPEN_TIME:
		close()


func _leaves(event: InputEvent) -> bool:
	return event.is_action_pressed("interact")


func open(hint: String) -> void:
	_age = 0.0
	_raised = 0.0
	_hint.text = hint
	visible = true
	if walkable:
		_outer.position.y = size.y
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_mouse_was_captured = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Events.held_view_opened.emit(walkable)


func close() -> void:
	if not visible:
		return
	visible = false
	if _mouse_was_captured:
		_mouse_was_captured = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Events.held_view_closed.emit()
