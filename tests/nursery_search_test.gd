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
	check(objectives.current == "See if she's alive", "he hopes it has saved her")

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
	check(objectives.current == "Go back and ask her about the nursery key  [Q]", "then he wants to ask her about the key")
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
	check(view._buttons.size() == 3, "three options (got %d)" % view._buttons.size())
	press("move_back")
	await frames(2)
	check(view._focused() == 1 and "nursery" in view._buttons[1].text, "S goes down the list to the key")
	press("interact")
	await frames(5)
	check(not view.visible and dialogue._sequence != null and dialogue._sequence.id == "wife_nursery_key", "E picks it and she answers")
	check(not gs.knows("key_spot_known"), "he does not know yet")
	for i in 4:
		await frames(20)
		dialogue.advance()
	check(gs.knows("key_spot_known") and objectives.current == "Get the nursery key from the nightstand, in the present", "now he knows where the key is")
	await frames(20)
	check(view.visible and dialogue.in_conversation(), "he can go on asking")
	check(view._buttons[1].get_theme_color("font_color") == view.ASKED_COLOUR, "what he has asked is dimmed")
	view._buttons[0].pressed.emit()
	check(dialogue._sequence != null and dialogue._sequence.id == "wife_believe_me", "clicking an option picks it")
	for i in 2:
		await frames(20)
		dialogue.advance()
	await frames(20)
	var three := InputEventKey.new()
	three.physical_keycode = KEY_3
	three.pressed = true
	Input.parse_input_event(three)
	await frames(5)
	check(not view.visible and not dialogue.is_playing() and player.can_act(), "3 picks the last one, which ends it")

	drawer.interact(player)
	panel.interact(player)
	check(drawer.is_open() and not panel.is_removed() and dialogue._sequence.id == "wife_guard_bedroom", "in the past she stops him at the false bottom")
	await travel()
	check(gs.timeline == gs.Timeline.PRESENT, "back to the present")
	check(drawer.is_open(), "the drawer he left open that night is open")
	panel.interact(player)
	check(panel.is_removed(), "the false bottom comes out")
	key.interact(player)
	check(objectives.current == "Open the nursery", "he has the key")
	nursery.interact(player)
	check(nursery.is_open(), "it opens the nursery")
	await frames(40)

	player.place(Vector3(2.6, 0, 4.2), 0.0)
	await frames(5)
	check(objectives.current == "Open the nursery", "not inside yet")
	Input.action_press("move_forward")
	await frames(60)
	Input.action_release("move_forward")
	check(objectives.current == "Search the nursery" and dialogue._sequence.id == "act1_nursery", "walking in, he speaks")
	for i in 2: dialogue._process(60.0)

	check(box.get_node("Open").visible and not box.get_node("Closed").visible, "the box stands open")
	check(box.get_node("Open/Password").text == box.puzzles.box_password and box.puzzles.box_password.length() == 4, "its password is inside the lid")
	await aim(Vector3(1.3, 0, 3.0), box.global_position + Vector3(0, 0.3, 0))
	check(player._prompt == "Look in the box", "he can look into it")
	player._focused.interact(player)
	check(not gs.knows("box_password_known"), "he has not read it yet")
	await click_through(dialogue)
	check(gs.knows("box_password_known") and objectives.current == "Take the password back to that night  [Q]", "now he knows the password")

	# The same box in the past.
	await travel()
	check(messages.back() == "(Getting her out and opening the box come next.)", "what comes next is not built yet")
	check(box.get_node("Closed").visible and not box.get_node("Open").visible, "in the past it is shut")
	box.interact(player)
	check(messages.back() == "It's locked. It needs four numbers." and not dialogue.is_playing(), "and locked")
	check(nursery.is_locked() and not nursery.is_open(), "and so is the nursery")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
