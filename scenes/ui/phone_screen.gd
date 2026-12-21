class_name PhoneScreen
extends PanelContainer
## His wife's phone: its signal at the top right, the time, and a page under it. Locked, how many messages
## and missed calls there are and the pattern it wants. Unlocked: home, the phonebook with its one number, and the
## messages.

signal emergency_pressed

const SIZE := Vector2(430, 860)
const TIME_TEXT := "9:47"
const PATTERN_TEXT := "Draw pattern to unlock"
const FAINT := Color(1, 1, 1, 0.6)
const WHITE := Color(1, 1, 1, 0.95)
const EMERGENCY_COLOUR := Color(0.62, 0.1, 0.1)

var pad: PatternPad
var _bars: HBoxContainer
var _notices: VBoxContainer
var _page: VBoxContainer


func _init() -> void:
	custom_minimum_size = SIZE
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var case := StyleBoxFlat.new()
	case.bg_color = Color(0.07, 0.08, 0.12)
	case.border_color = Color(0.02, 0.02, 0.03)
	case.set_border_width_all(12)
	case.set_corner_radius_all(44)
	case.set_content_margin_all(36.0)
	add_theme_stylebox_override("panel", case)

	var column := _make_column(26)
	add_child(column)
	_bars = HBoxContainer.new()
	_bars.alignment = BoxContainer.ALIGNMENT_END
	_bars.add_theme_constant_override("separation", 4)
	_bars.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 4:
		var bar := ColorRect.new()
		bar.custom_minimum_size = Vector2(8, 7 * (i + 1))
		bar.size_flags_vertical = Control.SIZE_SHRINK_END
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_bars.add_child(bar)
	column.add_child(_bars)
	column.add_child(_label(TIME_TEXT, 76, WHITE))
	set_bars(0)
	_page = _make_column(26)
	_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(_page)


## 0 to 4 bars of signal.
func set_bars(bars: int) -> void:
	for i in _bars.get_child_count():
		(_bars.get_child(i) as ColorRect).color = WHITE if i < bars else Color(1, 1, 1, 0.2)


## Locked: one box per block of text (see PhoneText).
func show_notices(text: String) -> void:
	_clear()
	_notices = _make_column(8)
	_page.add_child(_notices)
	_add_boxes(_notices, text)
	pad = PatternPad.new()
	_page.add_child(pad)
	_page.add_child(_label(PATTERN_TEXT, 22, FAINT))


func show_home(phone: PhoneText) -> void:
	_clear()
	_page.add_child(_button("Phonebook", show_phonebook.bind(phone)))
	_page.add_child(_button("Messages", show_messages.bind(phone)))


func show_phonebook(phone: PhoneText) -> void:
	_start_page("Phonebook")
	_page.add_child(_button("Emergency", emergency_pressed.emit, EMERGENCY_COLOUR))
	if phone.missed_calls != "":
		_page.add_child(_label("Missed calls", 22, FAINT, HORIZONTAL_ALIGNMENT_LEFT))
		var calls := _make_column(8)
		_page.add_child(calls)
		_add_boxes(calls, phone.missed_calls)
	_end_page(phone)


func show_messages(phone: PhoneText) -> void:
	_start_page("Messages")
	if phone.messages == "":
		_page.add_child(_label("No messages", 26, FAINT))
	else:
		var list := _make_column(8)
		_page.add_child(list)
		_add_boxes(list, phone.messages)
	_end_page(phone)


## The emergency call: ringing, connected, or why it does not go through. With
## no `phone` there is no way back (during the call).
func show_call(status: String, phone: PhoneText = null) -> void:
	_clear()
	_page.add_child(_label("Emergency", 40, WHITE))
	_page.add_child(_label(status, 26, FAINT))
	if phone != null:
		_end_page(phone)


func _start_page(title: String) -> void:
	_clear()
	_page.add_child(_label(title, 34, WHITE, HORIZONTAL_ALIGNMENT_LEFT))


## At the bottom of the page.
func _end_page(phone: PhoneText) -> void:
	var back := _button("Back", show_home.bind(phone), Color(1, 1, 1, 0.06))
	back.size_flags_vertical = Control.SIZE_SHRINK_END | Control.SIZE_EXPAND
	_page.add_child(back)


func _clear() -> void:
	pad = null
	_notices = null
	for old in _page.get_children():
		_page.remove_child(old)
		old.queue_free()


func _add_boxes(to: VBoxContainer, text: String) -> void:
	for block in text.split("\n\n", false):
		var box := PanelContainer.new()
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 0.12)
		style.set_corner_radius_all(14)
		style.content_margin_left = 16.0
		style.content_margin_right = 16.0
		style.content_margin_top = 8.0
		style.content_margin_bottom = 10.0
		box.add_theme_stylebox_override("panel", style)
		var lines := _make_column(0)
		box.add_child(lines)
		var parts := block.split("\n", true, 1)
		if parts.size() > 1:
			lines.add_child(_label(parts[0], 18, Color(1, 1, 1, 0.55), HORIZONTAL_ALIGNMENT_LEFT))
		var body := _label(parts[-1], 26, WHITE, HORIZONTAL_ALIGNMENT_LEFT)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lines.add_child(body)
		to.add_child(box)


func _make_column(gap: int) -> VBoxContainer:
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", gap)
	return column


func _button(text: String, pressed: Callable, colour := Color(1, 1, 1, 0.12)) -> Button:
	var button := Button.new()
	button.text = text
	button.focus_mode = Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size", 30)
	for state: String in ["normal", "hover", "pressed", "hover_pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = colour if state == "normal" else colour.lightened(0.15) + Color(0, 0, 0, 0.08)
		style.set_corner_radius_all(14)
		style.set_content_margin_all(18.0)
		button.add_theme_stylebox_override(state, style)
	button.pressed.connect(pressed)
	return button


func _label(text: String, font_size: int, colour: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	return label
