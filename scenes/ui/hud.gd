extends CanvasLayer
## HUD: objective list (upper left), centre dot and interact prompt, and a
## short message line for interactions.

const MESSAGE_TIME := 3.0
const FADE_TIME := 2.5

var _objectives: VBoxContainer
var _current: Label
var _prompt: Label
var _message: Label
var _message_tween: Tween


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_objectives = VBoxContainer.new()
	_objectives.position = Vector2(36, 30)
	root.add_child(_objectives)
	_current = _make_label(28, Color.WHITE)
	_objectives.add_child(_current)

	var dot := ColorRect.new()
	dot.color = Color(1, 1, 1, 0.75)
	dot.custom_minimum_size = Vector2(4, 4)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dot)
	dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)

	_prompt = _make_label(22, Color(1, 1, 1, 0.9))
	_band(_prompt, 0.5, 18.0)
	root.add_child(_prompt)

	_message = _make_label(24, Color(0.95, 0.92, 0.85))
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_band(_message, 0.8, 0.0)
	_message.offset_left = 240.0
	_message.offset_right = -240.0
	root.add_child(_message)

	Events.objective_changed.connect(_on_objective_changed)
	Events.interact_prompt_changed.connect(_on_prompt_changed)
	Events.message_shown.connect(_on_message)
	_on_objective_changed()


func _make_label(font_size: int, colour: Color) -> Label:
	var label := Label.new()
	var settings := LabelSettings.new()
	settings.font_size = font_size
	settings.font_color = colour
	settings.outline_size = 6
	settings.outline_color = Color(0, 0, 0, 0.8)
	label.label_settings = settings
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label


## Stretches a label across the screen at a height (fraction of the screen).
func _band(label: Label, anchor_y: float, offset_y: float) -> void:
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.anchor_left = 0.0
	label.anchor_right = 1.0
	label.anchor_top = anchor_y
	label.anchor_bottom = anchor_y
	label.offset_top = offset_y
	label.offset_bottom = offset_y + 40.0


func _on_objective_changed() -> void:
	# Fade out objectives that have just been completed.
	if _current.text != "" and _current.text != Objectives.current:
		var done := _make_label(22, Color(0.75, 0.75, 0.75))
		done.text = _current.text
		_objectives.add_child(done)
		var tween := done.create_tween()
		tween.tween_interval(1.0)
		tween.tween_property(done, "modulate:a", 0.0, FADE_TIME)
		tween.tween_callback(done.queue_free)
	_current.text = Objectives.current


func _on_prompt_changed(text: String) -> void:
	_prompt.text = "[E]  " + text if text != "" else ""


func _on_message(text: String) -> void:
	_message.text = text
	_message.modulate.a = 1.0
	if _message_tween:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(MESSAGE_TIME)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.6)
