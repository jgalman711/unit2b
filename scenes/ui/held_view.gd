class_name HeldView
extends Control
## Something he works with up close, filling the screen, with the mouse free: the
## box's lock, her phone. E leaves it. The game goes on meanwhile, and being
## caught ends it. Add what is shown to `column`.

const SHADE := Color(0, 0, 0, 0.75)
## It stays open at least this long, so a double press does not close it at once.
const MIN_OPEN_TIME := 0.3

var column: VBoxContainer
var _age := 0.0
var _mouse_was_captured := false
var _hint: Label


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Clicks beside it go nowhere.
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	var shade := ColorRect.new()
	shade.color = SHADE
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var centre := CenterContainer.new()
	centre.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var outer := VBoxContainer.new()
	outer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_theme_constant_override("separation", 18)
	centre.add_child(outer)
	column = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	outer.add_child(column)
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	outer.add_child(_hint)


func _ready() -> void:
	Events.player_died.connect(close)


func _process(delta: float) -> void:
	_age += delta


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
	_hint.text = hint
	visible = true
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_mouse_was_captured = true
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	Events.held_view_opened.emit()


func close() -> void:
	if not visible:
		return
	visible = false
	if _mouse_was_captured:
		_mouse_was_captured = false
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	Events.held_view_closed.emit()
