class_name LetterView
extends Control
## Shows a letter over the whole screen until E or a click puts it down.

const PAPER_WIDTH := 820.0
const PAPER_COLOUR := Color(0.91, 0.87, 0.77)
const INK_COLOUR := Color(0.16, 0.13, 0.12)
const INK_SIZE := 30
const BLOOD_COLOUR := Color(0.42, 0.02, 0.02)
const BLOOD_SIZE := 84
const BLOOD_TILT := -4.0  # degrees
## It stays open at least this long, so a double click does not close it unread.
const MIN_OPEN_TIME := 0.5

var _letter: LetterText = null
var _age := 0.0
var _text: Label


func _init() -> void:
	name = "LetterView"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.75)
	_fill(self, shade)
	var centre := CenterContainer.new()
	_fill(self, centre)

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 18)
	centre.add_child(column)

	var paper := PanelContainer.new()
	paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER_COLOUR
	style.set_content_margin_all(64.0)
	paper.add_theme_stylebox_override("panel", style)
	column.add_child(paper)

	_text = Label.new()
	_text.custom_minimum_size.x = PAPER_WIDTH
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_constant_override("line_spacing", 8)
	paper.add_child(_text)

	var hint := Label.new()
	hint.text = "[E / Click]  Put it down"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 22)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	column.add_child(hint)


func _ready() -> void:
	Events.letter_opened.connect(_open)


func _process(delta: float) -> void:
	_age += delta


func _unhandled_input(event: InputEvent) -> void:
	if _letter == null or not event.is_action_pressed("interact"):
		return
	# With the mouse free, a click only captures it again (the player does that).
	if event is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	get_viewport().set_input_as_handled()
	close()


func close() -> void:
	if _letter == null or _age < MIN_OPEN_TIME:
		return
	var id := _letter.id
	_letter = null
	visible = false
	Events.letter_closed.emit(id)


func _open(letter: LetterText) -> void:
	_letter = letter
	_age = 0.0
	_text.text = letter.text
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if letter.in_blood else HORIZONTAL_ALIGNMENT_LEFT
	_text.add_theme_font_size_override("font_size", BLOOD_SIZE if letter.in_blood else INK_SIZE)
	_text.add_theme_color_override("font_color", BLOOD_COLOUR if letter.in_blood else INK_COLOUR)
	_tilt.call_deferred(BLOOD_TILT if letter.in_blood else 0.0)
	visible = true


## Turns the writing on the paper. Deferred: its size is only known once laid out.
func _tilt(degrees: float) -> void:
	await get_tree().process_frame
	_text.pivot_offset = _text.size / 2.0
	_text.rotation_degrees = degrees


func _fill(parent: Control, child: Control) -> void:
	child.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(child)
