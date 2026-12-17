class_name PhoneScreen
extends PanelContainer
## His wife's phone, locked: the time, how many messages and missed calls, and
## the pattern it wants. Drawing the pattern comes with Act 2.

const SIZE := Vector2(430, 860)
const TIME_TEXT := "9:47"
const PATTERN_TEXT := "Draw pattern to unlock"
const DOT_GAP := 92.0
const DOT_RADIUS := 7.0

var _notices: VBoxContainer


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

	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_theme_constant_override("separation", 26)
	add_child(column)
	column.add_child(_label(TIME_TEXT, 76, Color(1, 1, 1, 0.95)))

	_notices = VBoxContainer.new()
	_notices.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_notices.add_theme_constant_override("separation", 8)
	column.add_child(_notices)

	var dots := Control.new()
	dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dots.custom_minimum_size.y = DOT_GAP * 2.0 + DOT_RADIUS * 4.0
	dots.size_flags_vertical = Control.SIZE_EXPAND_FILL
	dots.draw.connect(_draw_dots.bind(dots))
	column.add_child(dots)
	column.add_child(_label(PATTERN_TEXT, 22, Color(1, 1, 1, 0.6)))


## One box per block of text (see LetterText.on_phone).
func show_notices(text: String) -> void:
	for old in _notices.get_children():
		_notices.remove_child(old)
		old.queue_free()
	for block in text.split("\n\n", false):
		var box := PanelContainer.new()
		var style := StyleBoxFlat.new()
		style.bg_color = Color(1, 1, 1, 0.12)
		style.set_corner_radius_all(14)
		style.content_margin_left = 16.0
		style.content_margin_right = 16.0
		style.content_margin_top = 8.0
		style.content_margin_bottom = 10.0
		box.add_theme_stylebox_override("panel", style)
		var lines := VBoxContainer.new()
		lines.add_theme_constant_override("separation", 0)
		box.add_child(lines)
		var parts := block.split("\n", true, 1)
		if parts.size() > 1:
			lines.add_child(_label(parts[0], 18, Color(1, 1, 1, 0.55), HORIZONTAL_ALIGNMENT_LEFT))
		var body := _label(parts[-1], 26, Color(1, 1, 1, 0.95), HORIZONTAL_ALIGNMENT_LEFT)
		body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lines.add_child(body)
		_notices.add_child(box)


func _label(text: String, font_size: int, colour: Color, align := HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = align
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	return label


func _draw_dots(on: Control) -> void:
	for x in 3:
		for y in 3:
			on.draw_circle(on.size / 2.0 + Vector2(x - 1, y - 1) * DOT_GAP, DOT_RADIUS, Color(1, 1, 1, 0.85))
