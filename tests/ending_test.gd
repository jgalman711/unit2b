extends SceneTree
## The end of Act 2. Once the police are called they are on their way, a wait
## the player is never shown, while the killer hunts as before. Then her phone
## rings: the police are almost there, and from the ring on the killer knows
## where the player is (the final chase): he comes straight for him, walking, or
## running if the player runs, along his roam points round the walls, and to a
## hiding spot too. Reaching him, a cutscene: the wife stabs the killer in the
## neck, he drops in front of the sofa, and the police come in. Timings are
## shortened and game time runs faster.
## Run from the repo root: godot --headless -s tests/ending_test.gd

var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

## Waits up to `limit` frames for `done` to be true.
func until(done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call(): return true
		await physics_frame
	return done.call()

func spot(spot_name: String):
	for node in get_nodes_in_group("hide_spots"):
		if node.name == spot_name: return node
	return null


func _run() -> void:
	var data = load("res://scenes/act2/ending_data.tres")
	data.drive_time = 4.0
	data.stare_time = 1.0
	var hunt_data = load("res://scenes/act2/hunt_data.tres")
	var gs = root.get_node("GameState")
	var events = root.get_node("Events")
	var said := []
	var hint := [""]
	events.key_hint_changed.connect(func(text): hint[0] = text)
	events.subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 8  # the police called, on their way
	main.chase_on = false  # the final chase comes all the same
	root.add_child(main)
	var player = main.get_node("Player")
	await frames(10)
	var hunt = main.get_node("Hunt")
	var arrival = hunt.get_node("PoliceArrival")
	var killer = main.get_node("PastOverlay/Killer")
	var wife = main.get_node("PastOverlay/WifeReturns")
	var police = main.get_node("PastOverlay/Arrival")
	var view = main.get_node("HUD").find_child("PhoneView", true, false)
	Engine.time_scale = 3.0

	check(arrival.step() == arrival.Step.DRIVING and gs.get_flag("police_called"), "the police are on their way")
	await frames(60)
	check(arrival.step() == arrival.Step.DRIVING and hunt.state() == hunt.State.ROAM, "meanwhile he roams, as before")
	check(not said.any(func(t): return t.begins_with("[Her phone")), "nothing tells the player how long")
	check(not wife.visible and not police.visible, "nobody else is here yet")

	# The ring: he knows where the player is.
	player.place(Vector3(1.05, 0, 5.9), 0.0)
	check(await until(func(): return hunt.state() == hunt.State.FINAL, 600), "the phone rings: the final chase")
	check(said.has("[Her phone rings.]") and killer.is_blade_raised(), "he heard it; blade raised")
	killer.global_position = Vector3(9.6, 0, 4.4)  # the master bedroom, behind walls
	check(await until(func(): return view.visible and said.back().contains("almost there"), 300), "it connects: they are almost there")
	check(player.on_call and player.can_walk(), "the phone up in his hand, he can still walk")
	await frames(10)
	check(killer.is_running() and is_equal_approx(killer._run_speed, hunt_data.final_walk_speed), "he comes, walking, while the player walks")
	Input.action_press("sprint")
	Input.action_press("move_forward")
	await frames(10)
	check(player.sprinting and is_equal_approx(killer._run_speed, hunt_data.final_run_speed), "the player runs: he runs, faster")
	Input.action_release("sprint")
	Input.action_release("move_forward")

	# Hiding does not help.
	var closet = spot("Coat closet")
	player.hide_in(closet)
	await frames(5)
	check(player.hiding == closet, "the player hides")
	var start: Vector3 = killer.global_position
	check(await until(func(): return arrival.step() == arrival.Step.ENDING, 3000), "he comes round the walls to the hiding spot")
	check(Vector2(killer.global_position.x - closet.leave_at.x, killer.global_position.z - closet.leave_at.z).length() < 1.6
			or killer.global_position.distance_to(start) > 4.0, "from the master bedroom to the coat closet")

	# The cutscene.
	check(player.hiding == null and not player.controls_enabled, "pulled out of it; a cutscene")
	check(await until(func(): return wife.visible, 300), "she is there behind him")
	check(Vector2(killer.global_position.x - data.killer_at.x, killer.global_position.z - data.killer_at.z).length() < 0.05
			and killer.is_blade_raised(), "in front of the sofa, his blade up")
	check(await until(func(): return said.has("[A knife, into his neck.]"), 600), "she stabs him in the neck")
	check(await until(func(): return absf(killer.get_node("Figure").rotation.z - PI / 2.0) < 0.01, 300), "he drops to the floor")
	check(killer.get_node("CollisionShape3D").disabled, "no longer in the way")
	check(await until(func(): return police.visible, 600), "the police come in by themselves")
	check(await until(func(): return said.has("I had no choice."), 900), "she speaks to them")

	# She tells him to go back; he does not understand. Only the mirror is left.
	check(await until(func(): return said.has("You can go back now."), 900), "she tells him to go back")
	var dialogue = root.get_node("Dialogue")
	for i in 20:
		if gs.get_flag("act2_done"): break
		dialogue.advance()
		await frames(10)
	check(said.has("...Go back? What do you mean?"), "he does not understand")
	check(gs.get_flag("act2_done") and player.mirror_only and not player.controls_enabled, "nothing is left to him but the mirror")
	check(hint[0] == "[Q]  Go back", "it tells him to use Q to go back")
	check(wife.visible and absf(killer.get_node("Figure").rotation.z - PI / 2.0) < 0.01, "she stands by his body")
	var stood: Vector3 = player.global_position
	Input.action_press("move_forward")
	await frames(30)
	Input.action_release("move_forward")
	check(player.global_position.distance_to(stood) < 0.01, "he cannot walk")
	await frames(120)
	check(main._part == main.HUNT_PART, "it waits for him")

	# Q: white light, and Act 3: the present, she alive.
	for down in [true, false]:
		var event := InputEventAction.new()
		event.action = "use_mirror"
		event.pressed = down
		Input.parse_input_event(event)
	await frames(30)
	check(main._travelling, "he looks into the mirror")
	check(hint[0] == "", "the hint goes")
	check(await until(func(): return main._part == main.ACT3_PART, 900), "white light: Act 3")
	await frames(5)
	check(main.has_node("Act3") and main._overlays[gs.Timeline.PRESENT].name == "Act3Present" and gs.timeline == gs.Timeline.PRESENT, "back in the present, Act 3's")
	check(not main.has_node("Hunt") and not main.has_node("PastOverlay"), "nothing of that night is left")
	check(player.controls_enabled and player.hiding != null and player.hiding.name == "Coat closet", "he wakes hidden in the coat closet")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
