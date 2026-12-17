extends SceneTree
## Act 1, the nursery search, starting straight in it: she is still dead, he asks her about the key,
## then the nursery and the box. Run from the repo root: godot --headless -s tests/nursery_search_test.gd

var fails := 0
var player: CharacterBody3D

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

func click_through(dialogue: Node) -> void:
	for i in 50:
		if not dialogue.in_conversation(): return
		await frames(20)
		dialogue.advance()

## Stands him somewhere, looking at a point.
func aim(from: Vector3, at: Vector3) -> void:
	var to := at - (from + Vector3.UP * 1.6)
	player.place(from, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(20)

func press(action: String) -> void:
	for down in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)

func travel() -> void:
	press("use_mirror")
	await frames(240)

func _run() -> void:
	var gs = root.get_node("GameState")
	var objectives = root.get_node("Objectives")
	var dialogue = root.get_node("Dialogue")
	var messages := []
	root.get_node("Events").message_shown.connect(func(t): messages.append(t))
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 3
	root.add_child(main)
	player = main.get_node("Player")
	var shell = main.get_node("CondoShell")
	var drawer = shell.get_node("Nightstand/TopDrawer")
	var panel = drawer.get_node("FalseBottom")
	var key = drawer.get_node("NurseryKey")
	var nursery = shell.get_node("nursery_door")
	var box = shell.get_node("Box")
	var wife = main.get_node("PastOverlay/Wife")
	var view = main.get_node("HUD").find_child("ChoiceView", true, false)
	await frames(20)
	check(gs.timeline == gs.Timeline.PRESENT and not gs.knows("key_spot_known"), "he is back, and does not know where the key is")
	check(objectives.current == "Prevent the murder of your wife", "he still has to save her")

	player.place(Vector3(3.5, 0, 6.0), atan2(-1.98, -1.3))
	await frames(10)
	check(player.can_act(), "from across the room nothing happens")
	check(main.get_node("PresentOverlay/AtTable/WifeBody").is_visible_in_tree(), "she is by the dining table")
	player.place(Vector3(5.1, 0, 6.1), atan2(-0.38, -1.2))
	await frames(10)
	check(player.can_act(), "nor looking at the empty sofa")
	player.place(Vector3(7.3, 0, 5.6), atan2(-0.4, -2.34))
	await frames(10)
	check(dialogue.in_conversation() and dialogue._sequence.id == "act1_body_moved" and dialogue._sequence.lines.size() == 1, "he finds her, and says one line")
	await click_through(dialogue)
	check(gs.knows("still_dead_known"), "she is still dead")
	check(objectives.current == "Prevent the murder of your wife", "so that stays his objective")
	nursery.interact(player)
	check(not nursery.is_open(), "the nursery is locked")
	check(panel.get_prompt() == "", "and nothing gives the false bottom away")

	# Asking her.
	await travel()
	check(gs.timeline == gs.Timeline.PAST and player.global_position.distance_to(Vector3(11.2, 0, 2.1)) < 0.1, "he is where he took the mirror")
	await aim(Vector3(6.55, 0, 1.95), wife.global_position + Vector3(0, 1.3, 0))
	check(player._prompt == "Talk", "he can talk to her")
	press("interact")
	await frames(30)
	check(view.visible and not player.can_act() and not main.get_node("HUD")._dot.visible, "what he can say shows")
	check(view._buttons.size() == 4, "four options (got %d)" % view._buttons.size())
	press("move_back")
	await frames(2)
	check(view._focused() == 1, "S goes down the list")
	press("move_forward")
	await frames(2)
	check(view._focused() == 0 and "nursery" in view._buttons[0].text, "W goes up, to the key")
	press("interact")
	await frames(5)
	check(not view.visible and dialogue._sequence != null and dialogue._sequence.id == "wife_nursery_key", "E picks it and she answers")
	check(not gs.knows("key_spot_known"), "he does not know yet")
	for i in 4:
		await frames(20)
		dialogue.advance()
	check(gs.knows("key_spot_known") and objectives.current == "Prevent the murder of your wife", "now he knows where the key is")
	await frames(20)
	check(view.visible and dialogue.in_conversation(), "he can go on asking")
	check(view._buttons[0].get_theme_color("font_color") == view.ASKED_COLOUR, "what he has asked is dimmed")
	view._buttons[1].pressed.emit()
	check(dialogue._sequence != null and dialogue._sequence.id == "wife_mirror", "clicking an option picks it")
	for i in 4:
		await frames(20)
		dialogue.advance()
	await frames(20)
	var three := InputEventKey.new()
	three.physical_keycode = KEY_4
	three.pressed = true
	Input.parse_input_event(three)
	await frames(5)
	check(not view.visible and not dialogue.is_playing() and player.can_act(), "4 picks the last one, which ends it")

	drawer.interact(player)
	panel.interact(player)
	check(drawer.is_open() and not panel.is_removed() and dialogue._sequence.id == "wife_guard_bedroom", "in the past she stops him at the false bottom")
	await travel()
	check(gs.timeline == gs.Timeline.PRESENT, "back to the present")
	check(drawer.is_open(), "the drawer he left open that night is open")
	panel.interact(player)
	check(panel.is_removed(), "the false bottom comes out")
	key.interact(player)
	check(objectives.current == "Prevent the murder of your wife", "he has the key")
	nursery.interact(player)
	check(nursery.is_open(), "it opens the nursery")
	await frames(40)

	player.place(Vector3(2.6, 0, 4.2), 0.0)
	await frames(5)
	check(objectives.current == "Prevent the murder of your wife", "not inside yet")
	Input.action_press("move_forward")
	await frames(60)
	Input.action_release("move_forward")
	check(objectives.current == "Prevent the murder of your wife" and dialogue._sequence.id == "act1_nursery", "walking in, he speaks")
	for i in 2: dialogue._process(60.0)

	check(box.get_node("Open").visible and not box.get_node("Closed").visible, "the box stands open")
	check(box.get_node("Open/Password").text == box.puzzles.box_password and box.puzzles.box_password.length() == 4, "its password is inside the lid")
	await aim(Vector3(1.3, 0, 3.0), box.global_position + Vector3(0, 0.3, 0))
	check(player._prompt == "Look in the box", "he can look into it")
	player._focused.interact(player)
	check(not gs.knows("box_password_known"), "he has not read it yet")
	await click_through(dialogue)
	check(gs.knows("box_password_known") and objectives.current == "Prevent the murder of your wife", "now he knows the password")

	# The same box in the past.
	await travel()
	check(messages.back() == "(Opening the box comes with Act 2.)", "what comes next is not built yet")
	check(box.get_node("Closed").visible and not box.get_node("Open").visible, "in the past it is shut")
	box.interact(player)
	check(messages.back() == "It's locked. It needs four numbers." and not dialogue.is_playing(), "and locked")
	check(nursery.is_locked() and not nursery.is_open(), "and so is the nursery")

	# The neighbor's note: only once the window was broken.
	var note = main.get_node("PresentOverlay/NeighborNote")
	check(not note.visible, "no note while the window was not locked")
	for window in ["living_slider", "master_slider"]:
		gs.set_flag("%s_locked" % window, true)
	await travel()
	check(note.is_visible_in_tree(), "with the window broken there is a note")
	await aim(Vector3(1.6, 0, 7.0), note.global_position)
	check(player._prompt == "Read the note", "by the front door (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(40)
	press("interact")
	await frames(5)
	check(gs.knows("neighbor_note_known") and objectives.current == "Prevent the murder of your wife", "it tells him where she would be safe")

	# The plant: dried up, unless he waters it that night.
	var plant = shell.get_node("Plant")
	check(plant.is_dry() and plant.get_node("Dry").visible and not plant.get_node("Fresh").visible, "her plant has dried up")
	await aim(Vector3(3.5, 0, 7.6), plant.global_position + Vector3(0, 0.6, 0))
	check(player._prompt == "Look at the plant", "he can look at it")
	player._focused.interact(player)
	check(messages.back() == "It's all dried up.", "it is dead")
	await travel()
	check(plant.get_node("Fresh").visible and plant.get_prompt() == "Look at the plant", "that night it is alive")
	await aim(Vector3(6.55, 0, 1.95), wife.global_position + Vector3(0, 1.3, 0))
	player._focused.interact(player)
	await frames(5)
	var asked := {"mirror": "wife_mirror", "phone": "wife_phone", "plant": "wife_plant"}
	for word in asked:
		for i in dialogue._choices.size():
			if word in dialogue._choices[i].text:
				dialogue.choose(i)
				break
		check(dialogue._sequence != null and dialogue._sequence.id == asked[word], "he can ask about the %s" % word)
		while dialogue._sequence != null:
			await frames(20)
			dialogue.advance()
	dialogue.choose(dialogue._choices.size() - 1)
	check(plant.get_prompt() == "Water the plant", "she has not watered it: he can")
	plant.interact(player)
	await travel()
	check(not plant.is_dry() and plant.get_node("Fresh").visible, "then it lives in the present")

	# Sending her there.
	await travel()
	await aim(Vector3(6.55, 0, 1.95), wife.global_position + Vector3(0, 1.3, 0))
	player._focused.interact(player)
	await frames(5)
	check(dialogue._choices.size() == 6 and "2A" in dialogue._choices[4].text, "now he can ask her to go to 2A")
	dialogue.choose(4)
	for i in 3:
		await frames(20)
		dialogue.advance()
	await frames(5)
	check(not dialogue.is_playing() and player.can_act() and wife.get_prompt() == "", "she goes")
	var front = shell.get_node("front_door")
	var opened := false
	for i in 1500:
		await physics_frame
		opened = opened or front.is_open()
		if gs.get_flag("wife_left"): break
	check(gs.get_flag("wife_left") and opened and not front.is_open() and gs.get_flag("front_locked"), "out of the front door, which is locked again behind her")
	await frames(5)
	check(not wife.visible and wife.get_node("CollisionShape3D").disabled, "she is gone")
	var lights := get_nodes_in_group("house_lights")
	check(lights.all(func(l): return l.visible), "the lights are still on")
	await travel()
	await frames(300)
	check(not gs.get_flag("power_cut"), "that night waits while he is away")
	await travel()
	await frames(260)
	check(gs.get_flag("power_cut") and lights.all(func(l): return not l.visible), "then the power goes out")
	check(messages.back() == "(End of Act 1. The hunt comes next.)" and objectives.current == "Prevent the murder of your wife", "and Act 1 is over")

	# The front door does not let him out.
	gs.set_flag("front_door_open", true)
	player.place(Vector3(1.1, 0, 8.0), PI)
	Input.action_press("move_forward")
	await frames(90)
	Input.action_release("move_forward")
	check(player.global_position.z < 8.9, "he cannot walk out after her")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
