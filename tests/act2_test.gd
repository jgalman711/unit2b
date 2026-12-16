extends SceneTree
## Act 2, starting straight in it: he warns his wife in the past, goes back
## through the mirror and finds her still dead (Act 3).
## Also checks game_config.cfg and how changes carry between the timelines.
## Run from the repo root: godot --headless -s tests/act2_test.gd

var fails := 0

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

	var config := ConfigFile.new()
	check(config.load("res://game_config.cfg") == OK and config.get_value("start", "act") is int, "game_config.cfg says where to start")

	var main = load("res://scenes/main.tscn").instantiate()
	main.start_act = 2
	root.add_child(main)
	check(main._configured_act() == config.get_value("start", "act"), "and the game reads it")
	var player: CharacterBody3D = main.get_node("Player")
	var shell = main.get_node("CondoShell")
	var mirror = shell.get_node("Ancient mirror")
	await frames(20)

	check(gs.timeline == gs.Timeline.PAST, "he starts in the past")
	check(get_nodes_in_group("house_lights").all(func(l): return l.visible), "the power is on")
	check(main.get_node_or_null("PresentOverlay") == null, "her body is gone")
	var wife = main.get_node("PastOverlay/Wife")
	check(player.global_position.distance_to(wife.global_position) < 1.0, "he is in the kitchen with his wife")
	check(not player.can_act(), "and cannot walk off")
	await frames(60)
	check(dialogue.in_conversation() and dialogue._sequence.id == "wife_warned", "he warns her at once")
	check(not gs.knows("key_spot_known"), "he does not know where the key is yet")
	await click_through(dialogue)
	check(gs.knows("key_spot_known"), "she told him where the nursery key is")
	check(player.can_act() and objectives.current == "Find the mirror and go back to the present", "then he has to go back")
	await frames(40)

	# The key is out of reach while she is home.
	var drawer = shell.get_node("Nightstand/FalseDrawer")
	drawer.interact(player)
	check(not drawer.is_open() and dialogue._sequence.id == "wife_guard_bedroom", "she stops him at the false drawer")
	dialogue.stop()

	# Walking to the mirror.
	check(await walk([[5.9, 2.0], [5.9, 3.6], [7.2, 4.2], [7.2, 5.65], [9.2, 5.4]]), "he can walk to the bedroom")
	shell.get_node("master_door").interact(player)
	await frames(40)
	check(await walk([[9.2, 4.3], [10.95, 4.3], [10.95, 2.03], [9.8, 2.02], [9.6, 0.9]]), "and to the mirror")
	player.rotation.y = PI / 2
	player.get_node("Head").rotation.x = deg_to_rad(-20)
	await frames(10)
	check(player._prompt == "Look into the mirror", "he can look into it")
	mirror.interact(player)
	await frames(120)

	# Back in the present: nothing has changed.
	check(gs.timeline == gs.Timeline.PRESENT and main.get_node_or_null("Act2") == null, "he is back in the present")
	check(get_nodes_in_group("house_lights").all(func(l): return not l.visible), "the power is out again")
	check(player.global_position.distance_to(Vector3(9.6, 0, 0.9)) < 0.1 and player.can_act(), "at the mirror")
	check(objectives.current == "See if she's alive", "he hopes it has saved her")
	check(main.get_node("PresentOverlay/WifeBody").is_visible_in_tree(), "she is still dead")
	player.place(Vector3(3.5, 0, 6.0), atan2(-1.41, -1.15))
	await frames(10)
	check(dialogue.in_conversation() and dialogue._sequence.id == "act3_body", "he sees it")
	await click_through(dialogue)
	check(objectives.current == "Get the nursery key from the nightstand", "then he goes for the key")
	drawer.interact(player)
	check(drawer.is_open(), "now the false drawer opens")
	drawer.get_node("KeyBox").interact(player)
	check(not shell.get_node("nursery_door").is_locked() and objectives.current == "Open the nursery", "with the nursery key")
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
