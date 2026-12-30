extends CanvasLayer
## HUD: objective list (upper left), centre dot and interact prompt, a short
## message line for interactions, dialogue subtitles at the bottom, what he can say, letters,
## and what he works with up close.

const MESSAGE_TIME := 3.0
## How long "Saving..." stays at a checkpoint, before it fades.
const SAVING_TIME := 1.5
const SAVING_TEXT := "Saving..."
const FADE_TIME := 2.5
## An objective goes away after this long, and shows again while paused.
const OBJECTIVE_TIME := 7.0
## Over the pause menu, so its shade does not dim the objective.
const PAUSED_LAYER := 11
const SUBTITLE_WIDTH := 1100.0

var _objectives: VBoxContainer
var _current: Label
## Objectives.sub, under the current one; its child, so it fades with it.
var _sub: Label
var _current_tween: Tween
var _objective_layer: CanvasLayer
## How visible the objective was when the game was paused.
var _alpha_before_pause := 0.0
var _prompt: Label
var _message: Label
## What R does on the phone to the police.
var _call_prompt: Label
var _message_tween: Tween
var _subtitle_panel: PanelContainer
var _subtitle: RichTextLabel
var _subtitle_hint: Label
var _dot: ColorRect
## "Saving..." while a checkpoint is saved.
var _saving: Label
var _breath: ColorRect
var _breath_fill: ColorRect
var _saving_tween: Tween


func _ready() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	_objectives = VBoxContainer.new()
	_objectives.position = Vector2(36, 30)
	_objective_layer = CanvasLayer.new()
	_objective_layer.layer = layer
	add_child(_objective_layer)
	_objective_layer.add_child(_objectives)
	_current = _make_label(28, Color.WHITE)
	_objectives.add_child(_current)
	_sub = _make_label(22, Color(1, 1, 1, 0.85))
	_sub.position = Vector2(24, 38)
	_current.add_child(_sub)

	var dot := ColorRect.new()
	dot.color = Color(1, 1, 1, 0.75)
	dot.custom_minimum_size = Vector2(4, 4)
	dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(dot)
	dot.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_dot = dot

	_prompt = _make_label(22, Color(1, 1, 1, 0.9))
	_band(_prompt, 0.5, 18.0)
	root.add_child(_prompt)

	_message = _make_label(24, Color(0.95, 0.92, 0.85))
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_band(_message, 0.72, 0.0)
	_message.offset_left = 240.0
	_message.offset_right = -240.0
	root.add_child(_message)

	# A checkpoint: "Saving..." in the lower right for a moment.
	_saving = _make_label(18, Color(0.95, 0.92, 0.85, 0.8))
	_saving.text = SAVING_TEXT
	_saving.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_saving.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_saving.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_saving.position -= Vector2(24, 24)
	_saving.modulate.a = 0.0
	root.add_child(_saving)
	Events.checkpoint_reached.connect(func(_id: String) -> void: _show_saving())

	_call_prompt = _make_label(22, Color(1, 1, 1, 0.9))
	_band(_call_prompt, 0.62, 0.0)
	root.add_child(_call_prompt)

	_build_breath(root)
	_build_subtitle(root)
	root.add_child(LetterView.new())
	root.add_child(CodeLockView.new())
	root.add_child(DialLockView.new())
	root.add_child(PhoneView.new())
	root.add_child(ChoiceView.new())

	Events.objective_changed.connect(_on_objective_changed)
	Events.pause_changed.connect(_on_pause_changed)
	Events.interact_prompt_changed.connect(_on_prompt_changed)
	Events.message_shown.connect(_on_message)
	Events.call_prompt_changed.connect(func(text: String) -> void: _call_prompt.text = text)
	Events.key_hint_changed.connect(func(text: String) -> void: _call_prompt.text = text)
	Events.player_died.connect(func() -> void: _call_prompt.text = "")
	Events.subtitle_changed.connect(_on_subtitle_changed)
	Events.choices_shown.connect(func(_choices: Array[DialogueChoice]) -> void: _dot.visible = false)
	Events.flag_changed.connect(func(flag_name: String, value: Variant) -> void:
		if flag_name == Act3.END_FLAG and value == true:
			_dot.visible = false)
	_on_objective_changed()


## A dark strip near the bottom that fits its text and grows upward.
func _build_subtitle(root: Control) -> void:
	_subtitle_panel = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.6)
	style.set_corner_radius_all(4)
	style.content_margin_left = 20.0
	style.content_margin_right = 20.0
	style.content_margin_top = 8.0
	style.content_margin_bottom = 10.0
	_subtitle_panel.add_theme_stylebox_override("panel", style)
	_subtitle_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_panel.anchor_left = 0.5
	_subtitle_panel.anchor_right = 0.5
	_subtitle_panel.anchor_top = 0.93
	_subtitle_panel.anchor_bottom = 0.93
	_subtitle_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_subtitle_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_subtitle_panel.visible = false
	root.add_child(_subtitle_panel)

	_subtitle = RichTextLabel.new()
	_subtitle.fit_content = true
	_subtitle.scroll_active = false
	_subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_subtitle.custom_minimum_size.x = SUBTITLE_WIDTH
	_subtitle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle.add_theme_font_size_override("normal_font_size", 30)
	var column := VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_subtitle_panel.add_child(column)
	column.add_child(_subtitle)
	# Only in conversations, which wait for a click.
	_subtitle_hint = _make_label(18, Color(1, 1, 1, 0.6))
	_subtitle_hint.text = "[E / Click]  Next"
	_subtitle_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	column.add_child(_subtitle_hint)


## Holding his breath: a thin bar under the hint, emptying; shown until it is
## full again.
func _build_breath(root: Control) -> void:
	_breath = ColorRect.new()
	_breath.color = Color(1, 1, 1, 0.15)
	_breath.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_breath.anchor_left = 0.5
	_breath.anchor_right = 0.5
	_breath.anchor_top = 0.66
	_breath.anchor_bottom = 0.66
	_breath.offset_left = -90.0
	_breath.offset_right = 90.0
	_breath.offset_top = 0.0
	_breath.offset_bottom = 4.0
	_breath.visible = false
	root.add_child(_breath)
	_breath_fill = ColorRect.new()
	_breath_fill.color = Color(0.95, 0.92, 0.85, 0.85)
	_breath_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_breath_fill.size = Vector2(180, 4)
	_breath.add_child(_breath_fill)
	Events.breath_changed.connect(func(amount: float, holding: bool) -> void:
		_breath.visible = holding or amount < 1.0
		_breath_fill.size.x = 180.0 * amount)
	Events.player_died.connect(func() -> void: _breath.visible = false)


func _show_saving() -> void:
	if _saving_tween != null:
		_saving_tween.kill()
	_saving.modulate.a = 1.0
	_saving_tween = create_tween()
	_saving_tween.tween_interval(SAVING_TIME)
	_saving_tween.tween_property(_saving, "modulate:a", 0.0, 0.5)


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
	_sub.text = "- " + Objectives.sub if Objectives.sub != "" and Objectives.current != "" else ""
	_current.modulate.a = 1.0
	if _current_tween:
		_current_tween.kill()
	_current_tween = create_tween()
	_current_tween.tween_interval(OBJECTIVE_TIME)
	_current_tween.tween_property(_current, "modulate:a", 0.0, FADE_TIME)


## Its fade stands still meanwhile and goes on afterwards.
func _on_pause_changed(paused: bool) -> void:
	if paused:
		_alpha_before_pause = _current.modulate.a
	_current.modulate.a = 1.0 if paused else _alpha_before_pause
	_objective_layer.layer = PAUSED_LAYER if paused else layer


func _on_prompt_changed(text: String) -> void:
	_prompt.text = "[E / Click]  " + text if text != "" else ""


func _on_message(text: String) -> void:
	_message.text = text
	_message.modulate.a = 1.0
	if _message_tween:
		_message_tween.kill()
	_message_tween = create_tween()
	_message_tween.tween_interval(MESSAGE_TIME)
	_message_tween.tween_property(_message, "modulate:a", 0.0, 0.6)


func _on_subtitle_changed(line: DialogueLine) -> void:
	_subtitle_panel.visible = line != null
	_subtitle_hint.visible = Dialogue.in_conversation()
	_dot.visible = not Dialogue.in_conversation() and not GameState.get_flag(Act3.END_FLAG, false)
	if line == null:
		return
	_subtitle.clear()
	if line.speaker != null and line.speaker.display_name != "":
		_subtitle.push_color(line.speaker.colour)
		_subtitle.add_text(line.speaker.display_name + ":  ")
		_subtitle.pop()
	_subtitle.add_text(line.text)
	# Shrink back after a longer line.
	_subtitle_panel.reset_size()
