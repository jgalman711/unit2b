extends SceneTree
## Act 1, the first trip, starting straight in it: he warns his wife in the past and uses the
## mirror to go back.
## Also checks game_config.cfg and how changes carry between the timelines.
## Run from the repo root: godot --headless -s tests/first_trip_test.gd

var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

## Stands him somewhere, looking at a point.
func aim(from: Vector3, at: Vector3) -> void:
	var player = root.get_node("Main/Player")
	var to := at - (from + Vector3.UP * 1.6)
	player.place(from, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(5)

func click_through(dialogue: Node) -> void:
	for i in 50:
		if not dialogue.in_conversation(): return
		await frames(20)
		dialogue.advance()

## Walks in straight lines from plan point to plan point.
func walk(points: Array) -> bool:
	var player = root.get_node("Main/Player")
	Input.action_press("move_forward")
	for p in points:
		var there := false
		for i in 600:
			var to: Vector3 = Vector3(p[0], 0, p[1]) - player.global_position
			to.y = 0
			if to.length() < 0.15:
				there = true
				break
			player.rotation.y = atan2(-to.x, -to.z)
			await physics_frame
		if not there:
			print("      stuck at ", player.global_position, " going to ", p)
			Input.action_release("move_forward")
			return false
	Input.action_release("move_forward")
	await frames(10)
	return true

func _run() -> void:
	var gs = root.get_node("GameState")
	var objectives = root.get_node("Objectives")
	var dialogue = root.get_node("Dialogue")
	var messages: Array[String] = []
	root.get_node("Events").message_shown.connect(func(text: String) -> void: messages.append(text))

	var config := ConfigFile.new()
	check(config.load("res://game_config.cfg") == OK and config.get_value("start", "act") is int, "game_config.cfg says where to start")

	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 2
	root.add_child(main)
	var act: int = config.get_value("start", "act")
	var expected: int = 0 if act == 0 else main.ACT3_PART if act >= 3 else config.get_value("start", "part")
	check(main._configured_part() == expected, "and the game reads it")
	var player: CharacterBody3D = main.get_node("Player")
	var shell = main.get_node("CondoShell")
	await frames(20)

	check(gs.timeline == gs.Timeline.PAST, "he starts in the past")
	check(main._power and get_nodes_in_group("house_lights").filter(func(l): return l.visible).size() == 3, "the power is on: the kitchen, living room and bedroom lit")
	check(not main.get_node("PresentOverlay").visible, "her body is gone")
	var wife = main.get_node("PastOverlay/Wife")
	check(player.global_position.distance_to(wife.global_position) < 1.0, "he is in the kitchen with his wife")
	check(not player.can_act(), "and cannot walk off")
	await frames(60)
	check(dialogue.in_conversation() and dialogue._sequence.id == "wife_warned", "he warns her at once")
	var said := []
	root.get_node("Events").subtitle_changed.connect(func(l): if l != null: said.append(l.text))
	await click_through(dialogue)
	check(not said.any(func(t): return "key" in t or "nursery" in t), "nothing is said about the key")
	check(not said.any(func(t): return "circle" in t), "nor about the circle")
	check(player.can_act() and objectives.current == "Prevent the murder of your wife", "then he has to prevent it")
	await frames(40)

	check(not dialogue.is_playing(), "nothing is said about the mirror: the player has to think of it")

	# Asking again straight away: the nursery is not on his mind yet.
	wife.interact(player)
	check(dialogue.is_choosing() and not player.can_act(), "talking to her again gives him options")
	check(dialogue._choices.size() == 2 and "phone" in dialogue._choices[0].text, "about her phone too, but not yet the key")
	dialogue.choose(1)
	check(not dialogue.is_playing() and player.can_act(), "never mind")

	# The mirror is hidden in the wardrobe here too.
	var q := InputEventKey.new()
	q.physical_keycode = KEY_Q
	q.pressed = true
	player._unhandled_input(q)
	check(not main._travelling, "he does not have the mirror here yet")
	check(await walk([[5.9, 2.0], [5.9, 3.6], [7.2, 4.2], [7.2, 5.65], [9.2, 5.4]]), "he can walk to the bedroom")
	shell.get_node("master_door").interact(player)
	await frames(40)
	check(await walk([[9.2, 4.3], [10.95, 4.3], [11.2, 2.1]]), "and to the wardrobe")
	shell.get_node("wardrobe_door").interact(player)
	await frames(40)
	check(await walk([[11.3, 1.4], [11.5, 1.17]]), "and into it")
	shell.get_node("wardrobe_panel").interact(player)
	await frames(60)
	check(await walk([[11.56, 0.6]]), "and through the panel")
	player.rotation.y = 0.0
	player.get_node("Head").rotation.x = deg_to_rad(-15)
	await frames(10)
	check(player._prompt == "Take the mirror", "he can take the mirror (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(120)
	check(gs.get_flag("mirror_taken") and not main._travelling and gs.timeline == gs.Timeline.PAST, "taking it does not send him back")
	check(player.can_act(), "he can stay as long as he likes")
	check(await walk([[11.5, 1.17], [11.3, 1.4], [11.2, 2.1]]), "and walk out again")
	player._unhandled_input(q)
	check(main._travelling, "until he uses it")
	await frames(240)
	var sofa = main.get_node("PresentOverlay/AtSofa/WifeBody")
	var slider = shell.get_node("living_slider")
	check(gs.timeline == gs.Timeline.PRESENT and main._part == 2, "he is back, but has changed nothing")
	check(sofa.is_visible_in_tree() and not slider.is_open(), "she is on the sofa, as before")
	check(objectives.current == "Prevent the murder of your wife", "he still has to prevent it")
	var front = shell.get_node("front_door")
	check(front.get_prompt() != "Lock the front door", "he cannot lock the door in the present")
	player._unhandled_input(q)
	await frames(240)

	# Locking the front door.
	player.place(Vector3(1.1, 0, 8.0), PI)
	await frames(10)
	check(player._prompt == "Lock the front door", "in the past he can lock the front door (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(5)
	check(gs.get_flag("front_locked") and not front.is_open() and player._prompt == "Front door (locked)", "it is locked")
	check(not slider.is_open(), "the balcony window is shut that night")
	player.place(Vector3(11.2, 0, 2.1), 0.0)
	player._unhandled_input(q)
	await frames(240)
	check(gs.timeline == gs.Timeline.PRESENT and main._part == 3, "back in the present")
	check(slider.is_open() and absf(slider._panel.position.z - slider._z_for(true)) < 0.01 and not slider.is_broken(), "the balcony window stands open, not broken")
	check(sofa.is_visible_in_tree() and main.get_node("PresentOverlay").body_face() == sofa.get_node("Face"), "she is still on the sofa: she does not move to the dining table any more")
	check(get_nodes_in_group("house_lights").all(func(l): return not l.visible), "the power is out again")
	check(objectives.current == "Prevent the murder of your wife" and not "Prevent the murder of your wife" in objectives.completed, "his objective stays as long as she is dead")
	check(sofa.is_visible_in_tree() and not wife.is_visible_in_tree(), "she is still dead")

	# And back again, now with the key: where he was, his wife still there.
	player.global_position = Vector3(4.0, 0, 4.2)
	var here := player.global_position
	player._unhandled_input(q)
	await frames(240)
	check(gs.timeline == gs.Timeline.PAST and player.global_position.distance_to(Vector3(11.2, 0, 2.1)) < 0.3, "the past goes on where he left it")
	check(wife.is_visible_in_tree() and main._part == 3, "without the warning again")
	root.get_node("Events").mirror_used.emit()
	await frames(240)
	check(player.global_position.distance_to(here) < 0.05, "and so does the present")
	slider.interact(player)
	await frames(50)
	check(not slider.is_open() and absf(slider._panel.position.z - slider._closed_z) < 0.01, "he can shut the window")

	# Locking the window too.
	gs.set_timeline(gs.Timeline.PAST)
	var latch = slider.get_node("Panel/Latch")
	var to: Vector3 = latch.global_position - Vector3(11.0, 1.6, 6.0)
	player.place(Vector3(11.0, 0, 6.0), atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(10)
	check(player._focused == latch and player._prompt == "Lock the balcony window", "in the past he can lock the window (got '%s')" % player._prompt)
	player._focused.interact(player)
	slider.interact(player)
	check(slider.is_locked() and not slider.is_open(), "then it does not open")
	check(latch.get_prompt() == "Unlock the balcony window", "until he unlocks it")
	var bedroom = shell.get_node("master_slider")
	var hatch = shell.get_node("Ceiling hatch")
	gs.set_timeline(gs.Timeline.PRESENT)
	check(bedroom.is_open() and not slider.is_open() and not slider.is_broken(), "then the killer came by the bedroom window")
	check(sofa.is_visible_in_tree() and hatch.get_node("Panel").visible and not hatch.get_node("Traces").visible, "she is still dead; the ceiling panel is in its place")
	gs.set_timeline(gs.Timeline.PAST)
	latch = bedroom.get_node("Panel/Latch")
	to = latch.global_position - Vector3(11.1, 1.6, 3.2)
	player.place(Vector3(11.1, 0, 3.2), atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(10)
	check(player._focused == latch and player._prompt == "Lock the balcony window", "he can lock that one too (got '%s')" % player._prompt)
	player._focused.interact(player)
	gs.set_timeline(gs.Timeline.PRESENT)
	await frames(2)
	check(not slider.is_broken() and not slider.is_open() and not bedroom.is_open() and slider.get_node("Panel/Pane").visible, "with both locked nothing is forced: both windows shut, the glass whole")
	check(hatch.get_node("Hole").visible and not hatch.get_node("Panel").visible and hatch.get_node("Traces").visible and hatch.get_prompt() == "", "he came down through the bathroom ceiling: the panel pushed up, dust, a shoe print")
	var head = sofa.get_node("Figure/Head")
	var head_before: Transform3D = head.transform
	check(sofa.is_visible_in_tree(), "she is still dead")

	# The ceiling panel that night: loose screws; with the screwdriver he tightens them.
	gs.set_timeline(gs.Timeline.PAST)
	await frames(2)
	check(hatch.get_node("Panel").visible and not hatch.get_node("Hole").visible and hatch.get_prompt() == "Ceiling panel", "that night the panel is in its place")
	await aim(Vector3(4.3, 0, 2.6), hatch.global_position)
	check(player._focused == hatch, "he can reach it from the bathroom floor (got '%s')" % player._prompt)
	hatch.interact(player)
	check(messages.back() == "The screws are loose." and not gs.get_flag("ceiling_hatch_shut"), "its screws are loose")
	var cabinet = shell.get_node("Kitchen cabinet")
	await aim(Vector3(7.0, 0, 1.7), cabinet.global_position)
	check(player._focused == cabinet and player._prompt == "Open the cabinet", "a kitchen cabinet (got '%s')" % player._prompt)
	player._focused.interact(player)
	check(gs.get_flag("screwdriver_taken") and messages.back() == "A screwdriver." and cabinet.get_prompt() == "Kitchen cabinet", "he takes the screwdriver in it")
	await aim(Vector3(4.3, 0, 2.6), hatch.global_position)
	check(player._prompt == "Tighten the screws", "now he can tighten the screws (got '%s')" % player._prompt)
	player._focused.interact(player)
	check(gs.get_flag("ceiling_hatch_shut") and hatch.get_prompt() == "Ceiling panel", "the panel is screwed shut")
	gs.set_timeline(gs.Timeline.PRESENT)
	await frames(2)
	check(hatch.get_node("Panel").visible and not hatch.get_node("Hole").visible and not hatch.get_node("Traces").visible, "in the present it is shut too")
	check(sofa.is_visible_in_tree() and not head.transform.is_equal_approx(head_before), "she is still dead, her head tilted differently")
	check(gs.knows("act2_started"), "that is the end of Act 1")
	var nursery = shell.get_node("nursery_door")
	check(nursery.is_locked() and not nursery.is_open(), "the nursery is still locked in the present")

	# Act 2 begins: that night she stands at the crib, the nursery door open.
	gs.set_timeline(gs.Timeline.PAST)
	await frames(2)
	var crib: Vector3 = main.get_node("PastOverlay/AtCrib").global_position
	check(wife.global_position.distance_to(crib) < 0.05, "she is in the nursery, at the crib")
	check(wife.get_prompt() == "", "she says nothing")
	check(nursery.is_open() and not nursery.is_locked(), "the nursery door stands open that night")
	nursery.interact(player)
	check(not nursery.is_open() and not nursery.is_locked(), "he can close it")
	nursery.interact(player)
	check(nursery.is_open(), "and open it again")
	gs.set_timeline(gs.Timeline.PRESENT)
	await frames(2)
	check(nursery.is_locked() and not nursery.is_open(), "the present nursery stays locked")
	gs.set_timeline(gs.Timeline.PAST)

	# Past changes show in the present, not the other way round.
	var plant := "plant_watered"
	gs.set_flag(plant, true)
	gs.set_timeline(gs.Timeline.PRESENT)
	check(gs.get_flag(plant) == true, "a past change shows in the present")
	gs.set_flag(plant, false)
	gs.set_flag("kitchen_door_open", true)
	var own_save := FileAccess.get_file_as_bytes(gs.SAVE_PATH)  # put back below
	gs.save_checkpoint("test")
	gs.set_timeline(gs.Timeline.PAST)
	check(gs.get_flag(plant) == true and not gs.get_flag("kitchen_door_open"), "a present change does not show in the past")
	var heard := {}
	root.get_node("Events").flag_changed.connect(func(n, v): heard[n] = v)
	gs.load_checkpoint()
	check(gs.timeline == gs.Timeline.PRESENT and heard.get("kitchen_door_open") == true and heard.get(plant) == false, "a checkpoint brings both back, and the doors hear it")
	if own_save.is_empty():
		DirAccess.remove_absolute(gs.SAVE_PATH)
	else:
		FileAccess.open(gs.SAVE_PATH, FileAccess.WRITE).store_buffer(own_save)

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
