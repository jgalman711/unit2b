class_name PauseMenu
extends CanvasLayer
## Esc stops the game: Resume, Options and Quit. Esc again goes back a step. The
## HUD shows the objective again meanwhile (Events.pause_changed).

const TEXT_COLOUR := Color(0.92, 0.9, 0.85)
const MENU_WIDTH := 560.0

var _main_page: VBoxContainer
var _options_page: VBoxContainer
var _mouse_mode := Input.MOUSE_MODE_VISIBLE


func _ready() -> void:
	layer = 10  # over everything, the travel black too
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.78)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var centre := CenterContainer.new()
	centre.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(centre)
	var pages := VBoxContainer.new()
	pages.custom_minimum_size.x = MENU_WIDTH
	centre.add_child(pages)
	_main_page = _build_main_page()
	pages.add_child(_main_page)
	_options_page = _build_options_page()
	pages.add_child(_options_page)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause"):
		return
	get_viewport().set_input_as_handled()
	if not visible:
		open()
	elif _options_page.visible:
		_show_options(false)
	else:
		close()


func open() -> void:
	_mouse_mode = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().paused = true
	visible = true
	Events.pause_changed.emit(true)
	_show_options(false)


func close() -> void:
	visible = false
	get_tree().paused = false
	Events.pause_changed.emit(false)
	Input.mouse_mode = _mouse_mode


func _build_main_page() -> VBoxContainer:
	var page := _make_page("Paused")
	page.add_child(_make_button("Resume", close))
	page.add_child(_make_button("Options", _show_options.bind(true)))
	page.add_child(_make_button("Quit", func() -> void: get_tree().quit()))
	return page


func _build_options_page() -> VBoxContainer:
	var page := _make_page("Options")
	page.add_child(_make_slider("Mouse sensitivity", 0.2, 3.0, Settings.mouse_sensitivity,
			func(value: float) -> void: Settings.mouse_sensitivity = value))
	page.add_child(_make_slider("Volume", 0.0, 1.0, Settings.volume, Settings.set_volume))
	var fullscreen := CheckButton.new()
	fullscreen.text = "Fullscreen"
	fullscreen.button_pressed = Settings.fullscreen
	fullscreen.add_theme_font_size_override("font_size", 28)
	fullscreen.toggled.connect(Settings.set_fullscreen)
	page.add_child(fullscreen)
	page.add_child(_make_gap())
	page.add_child(_make_button("Back", _show_options.bind(false)))
	return page


func _show_options(on: bool) -> void:
	if _options_page.visible and not on:
		Settings.save_file()
	_options_page.visible = on
	_main_page.visible = not on
	# The first button of the page, for the keyboard.
	for child in (_options_page if on else _main_page).get_children():
		if child is Button:
			child.grab_focus()
			break


func _make_page(title: String) -> VBoxContainer:
	var page := VBoxContainer.new()
	page.visible = false
	page.add_theme_constant_override("separation", 10)
	page.add_child(_make_label(title, 44, TEXT_COLOUR))
	page.add_child(_make_gap())
	return page


func _make_gap() -> Control:
	var gap := Control.new()
	gap.custom_minimum_size.y = 18.0
	return gap


func _make_label(text: String, font_size: int, colour: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", colour)
	return label


func _make_button(text: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.add_theme_font_size_override("font_size", 30)
	button.pressed.connect(action)
	return button


func _make_slider(text: String, from: float, to: float, value: float, changed: Callable) -> Control:
	var row := HBoxContainer.new()
	var label := _make_label(text, 28, TEXT_COLOUR)
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	var slider := HSlider.new()
	slider.name = "Slider"
	slider.custom_minimum_size.x = 260.0
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.min_value = from
	slider.max_value = to
	slider.step = 0.05
	slider.value = value
	slider.value_changed.connect(changed)
	row.add_child(slider)
	return row
