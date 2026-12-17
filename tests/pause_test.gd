extends SceneTree
## The pause menu, its options, and objectives going away on the HUD.
## Run from the repo root: godot --headless -s tests/pause_test.gd

const TEST_SETTINGS := "user://settings_test.cfg"

var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await process_frame

func press(action: String) -> void:
	for down in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
	await frames(3)

func button(page: Node, text: String) -> Button:
	for c in page.get_children():
		if c is Button and c.text == text: return c
	return null

func _run() -> void:
	var settings = root.get_node("Settings")
	var objectives = root.get_node("Objectives")
	settings.path = TEST_SETTINGS
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 1
	main.play_story = false
	root.add_child(main)
	var menu = main.get_node("PauseMenu")
	var hud = main.get_node("HUD")
	var player = main.get_node("Player")
	await frames(10)

	# The HUD shows an objective for a while only.
	objectives.set_objective("First")
	objectives.set_objective("Second")
	check(hud._current.text == "Second" and hud._current.modulate.a == 1.0, "a new objective shows")
	hud._current_tween.custom_step(hud.OBJECTIVE_TIME + hud.FADE_TIME)
	check(hud._current.modulate.a < 0.01, "and goes away after a while")
	objectives.set_objective("Third")
	check(hud._current.modulate.a == 1.0, "the next one shows again")

	hud._current_tween.custom_step(hud.OBJECTIVE_TIME + hud.FADE_TIME)

	# Pausing.
	check(not menu.visible and not paused, "the game runs")
	await press("pause")
	check(menu.visible and paused, "Esc pauses")
	check(hud._current.text == "Third" and hud._current.modulate.a == 1.0 and hud._objective_layer.layer > menu.layer, "the HUD objective shows again")
	var at: Vector3 = player.global_position
	Input.action_press("move_forward")
	await frames(30)
	Input.action_release("move_forward")
	check(player.global_position == at, "nothing moves")

	# Options.
	button(menu._main_page, "Options").pressed.emit()
	check(menu._options_page.visible and not menu._main_page.visible, "Options opens")
	var sliders: Array = menu._options_page.find_children("Slider", "HSlider", true, false)
	sliders[0].value = 2.0
	sliders[1].value = 0.5
	check(is_equal_approx(settings.mouse_sensitivity, 2.0), "the mouse speed changes")
	check(absf(AudioServer.get_bus_volume_db(0) - linear_to_db(0.5)) < 0.1, "the volume changes")
	await press("pause")
	check(menu.visible and menu._main_page.visible, "Esc goes back from the options")
	settings.mouse_sensitivity = 1.0
	settings.load_file()
	check(is_equal_approx(settings.mouse_sensitivity, 2.0), "they are saved")

	button(menu._main_page, "Resume").pressed.emit()
	check(not menu.visible and not paused, "Resume goes on")
	check(hud._current.modulate.a < 0.01, "and the objective is hidden again")
	await press("pause")
	await press("pause")
	check(not menu.visible and not paused, "so does Esc")
	check(button(menu._main_page, "Quit") != null, "there is a Quit")

	DirAccess.remove_absolute(TEST_SETTINGS)
	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
