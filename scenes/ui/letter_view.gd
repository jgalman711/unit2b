class_name LetterView
extends Control
## Shows a letter or a picture over the whole screen until E or a click puts it down.
## One with `pages` is read a page at a time: D or → turns to the next, A or ←
## back (shown beside the page, "← A" and "D →", faint where there is no more;
## user 2026-12-28); a click reads on too (on the last page it puts it down), and
## E puts it down. A `picture` with `pages` is the first page, a cover. Turning
## to a page in `page_learns` teaches what it names.

const PAPER_WIDTH := 820.0
const PAPER_COLOUR := Color(0.91, 0.87, 0.77)
const INK_COLOUR := Color(0.16, 0.13, 0.12)
const INK_SIZE := 30
## It stays open at least this long, so a double click does not close it unread.
const MIN_OPEN_TIME := 0.5
## How faint "← A" / "D →" is with no page that way.
const TURN_FAINT := 0.2

var _letter: LetterText = null
var _age := 0.0
var _text: Label
var _paper: PanelContainer
var _picture: TextureRect
var _page := 0
var _page_number: Label
var _hint: Label
var _back: Label
var _next: Label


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

	_picture = TextureRect.new()
	_picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_paper = PanelContainer.new()
	_paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = PAPER_COLOUR
	style.set_content_margin_all(64.0)
	_paper.add_theme_stylebox_override("panel", style)
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 28)
	column.add_child(row)
	_back = _turn_label("←  A")
	row.add_child(_back)
	row.add_child(_picture)
	row.add_child(_paper)
	_next = _turn_label("D  →")
	row.add_child(_next)

	_text = Label.new()
	_text.custom_minimum_size.x = PAPER_WIDTH
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.add_theme_constant_override("line_spacing", 8)
	_text.add_theme_font_size_override("font_size", INK_SIZE)
	_text.add_theme_color_override("font_color", INK_COLOUR)
	var page_column := VBoxContainer.new()
	page_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	page_column.add_theme_constant_override("separation", 28)
	_paper.add_child(page_column)
	page_column.add_child(_text)
	_page_number = Label.new()
	_page_number.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_page_number.add_theme_font_size_override("font_size", 20)
	_page_number.add_theme_color_override("font_color", Color(INK_COLOUR, 0.5))
	page_column.add_child(_page_number)

	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 22)
	_hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	column.add_child(_hint)


func _ready() -> void:
	Events.letter_opened.connect(_open)
	# Caught while reading: it is dropped at once.
	Events.player_died.connect(func() -> void:
		_age = MIN_OPEN_TIME
		close())


func _process(delta: float) -> void:
	_age += delta


func _unhandled_input(event: InputEvent) -> void:
	if _letter == null:
		return
	if _count() > 1:
		if event.is_action_pressed("move_right") or (event is InputEventKey and event.pressed
				and event.physical_keycode == KEY_RIGHT):
			get_viewport().set_input_as_handled()
			turn(1)
			return
		if event.is_action_pressed("move_left") or (event is InputEventKey and event.pressed
				and event.physical_keycode == KEY_LEFT):
			get_viewport().set_input_as_handled()
			turn(-1)
			return
	if not event.is_action_pressed("interact"):
		return
	# With the mouse free, a click only captures it again (the player does that).
	if event is InputEventMouseButton and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		return
	get_viewport().set_input_as_handled()
	# A click reads on; E puts it down.
	if event is InputEventMouseButton and _page < _count() - 1:
		turn(1)
	else:
		close()


## To the next page (1) or back (-1), if there is one.
func turn(by: int) -> void:
	_page = clampi(_page + by, 0, _count() - 1)
	_show_page()


func _pages() -> PackedStringArray:
	return _letter.pages if not _letter.pages.is_empty() else PackedStringArray([_letter.text])


## A picture before its pages: the cover.
func _has_cover() -> bool:
	return _letter.picture != null and not _letter.pages.is_empty()


func _count() -> int:
	return _pages().size() + (1 if _has_cover() else 0)


func _show_page() -> void:
	var count := _count()
	var on_picture := _letter.picture != null and (_letter.pages.is_empty() or _page == 0)
	_picture.visible = on_picture
	_paper.visible = not on_picture
	if not on_picture:
		_text.text = _pages()[_page - (1 if _has_cover() else 0)]
	if _letter.page_learns.has(_page + 1):
		GameState.learn(_letter.page_learns[_page + 1])
	_page_number.visible = count > 1
	_page_number.text = "%d / %d" % [_page + 1, count]
	# Kept in place on one page too, so the paper stays in the middle.
	_back.modulate.a = 0.0 if count == 1 else (1.0 if _page > 0 else TURN_FAINT)
	_next.modulate.a = 0.0 if count == 1 else (1.0 if _page < count - 1 else TURN_FAINT)
	_hint.text = "[E / Click]  Put it down" if count == 1 else "[E]  Put it down"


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
	_picture.texture = letter.picture
	_page = 0
	_show_page()
	visible = true


## "← A" or "D →" beside the page.
func _turn_label(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = 110.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", 34)
	label.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	return label


func _fill(parent: Control, child: Control) -> void:
	child.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	child.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(child)
