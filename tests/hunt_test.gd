extends SceneTree
## Act 2, the hunt, starting straight in it: the killer is in the living room.
## He searches the master bedroom, the kitchen, picks the nursery lock, looks
## round inside and goes to the front door, while the player hides in the
## bathroom. 2A knocks and slips the note under the door. In the present the
## nursery stands open and ransacked; the front door has a peephole. Seen, the
## killer gives chase; lost, he goes back to his search; caught, the game starts
## again with what the player knows. Timings are shortened and game time runs
## faster. Run from the repo root: godot --headless -s tests/hunt_test.gd

var fails := 0
var player: CharacterBody3D

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

func press(action: String) -> void:
	for down in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)

func travel() -> void:
	press("use_mirror")
	await frames(240)

## Waits up to `limit` frames for `done` to be true.
func until(done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call(): return true
		await physics_frame
	return done.call()

## Stands him somewhere, looking at a point.
func aim(from: Vector3, at: Vector3) -> void:
	var to := at - (from + Vector3.UP * 1.6)
	player.place(from, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(20)

func click_through(dialogue: Node) -> void:
	for i in 50:
		if not dialogue.in_conversation(): return
		await frames(20)
		dialogue.advance()

func _run() -> void:
	var data = load("res://scenes/act2/hunt_data.tres")
	data.look_time = 0.5
	data.pick_time = 2.0
	data.knock_delay = 3.0
	data.knock_freeze = 1.0
	data.caught_time = 0.5
	var gs = root.get_node("GameState")
	var dialogue = root.get_node("Dialogue")
	var events = root.get_node("Events")
	var messages := []
	events.message_shown.connect(func(t): messages.append(t))
	var said := []
	events.subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	var died := [0]
	events.player_died.connect(func(): died[0] += 1)
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 5
	root.add_child(main)
	player = main.get_node("Player")
	var shell = main.get_node("CondoShell")
	var nursery = shell.get_node("nursery_door")
	var killer = main.get_node("PastOverlay/Killer")
	var hunt = main.get_node("Hunt")
	await frames(10)

	check(gs.timeline == gs.Timeline.PAST and gs.get_flag("killer_in") and gs.get_flag("living_slider_broken"), "the past, the killer in through the broken window")
	check(killer.visible and killer.global_position.distance_to(Vector3(10.8, 0, 6.4)) < 0.2, "standing in the living room")
	check(player.global_position.distance_to(Vector3(4.4, 0, 2.6)) < 0.1 and not shell.get_node("bathroom_door").is_open(), "the player is in the bathroom, its door shut")
	check(nursery.is_locked(), "the nursery is locked")
	check(main.get_node("PastOverlay/CultShelf").is_visible_in_tree() and not main.get_node("PresentOverlay").visible, "in the past the nursery is as she kept it")
	check(main.get_node("PastOverlay/Phone").is_visible_in_tree(), "her phone is on the kitchen counter: she went down without it")
	Engine.time_scale = 4.0

	# 2A knocks; he stands still and listens; a note comes under the door.
	check(await until(func(): return said.any(func(t): return "knocks" in t), 400), "someone knocks at the front door")
	var at: Vector3 = killer.global_position
	await frames(5)
	check(killer.global_position.distance_to(at) < 0.01, "he stands still, listening")
	check(await until(func(): return gs.get_flag("note_slipped"), 200), "a note comes under the door")
	check(main.get_node("PastOverlay/NeighborNote").is_visible_in_tree() and "[Paper slides under the front door.]" in said, "it lies inside the front door")

	# His search: the bedroom, the kitchen, the nursery.
	check(await until(func(): return gs.get_flag("master_door_open"), 600), "he opens the bedroom door")
	check(await until(func(): return killer.global_position.x > 10.9 and killer.global_position.z < 2.3, 600), "and searches the bedroom")
	check(await until(func(): return killer.global_position.x < 8.0 and killer.global_position.z < 2.1, 900), "then the kitchen")
	check(await until(func(): return killer.is_kneeling(), 900), "he kneels at the nursery door")
	check(killer.global_position.distance_to(Vector3(2.6, 0, 4.25)) < 0.1 and nursery.is_locked(), "it is still locked")
	check("[Metal scratches inside a lock.]" in said, "he picks it")
	check(await until(func(): return gs.get_flag("nursery_unlocked") and nursery.is_open(), 300), "it opens")
	check(not killer.is_kneeling(), "he stands up")
	check(hunt.state() == hunt.State.SEARCH and died[0] == 0, "he never saw the player in the bathroom")

	# The present waits; there the nursery is open and ransacked.
	Engine.time_scale = 1.0
	await travel()
	at = killer.global_position
	check(gs.timeline == gs.Timeline.PRESENT, "in the present")
	var overlay = main.get_node("PresentOverlay")
	check(overlay.get_node("Ransacked").is_visible_in_tree() and not main.get_node("PastOverlay/CultShelf").is_visible_in_tree(), "the nursery is ransacked")
	check(nursery.is_open(), "its door is open: he opened it that night")
	var box = shell.get_node("Box")
	player.place(Vector3(2.6, 0, 3.0), 0.0)
	await frames(10)
	check(said.back() == "Someone's torn this room apart.", "walking in, he says so")
	await aim(Vector3(1.0, 0, 3.0), box.global_position + Vector3(0, 0.3, 0))
	check(player._prompt == "Look in the box" and box.get_node("Open").visible, "the box stands open")
	player._focused.interact(player)
	await click_through(dialogue)
	check(gs.knows("box_password_known"), "he learns the password inside the lid")

	# The peephole.
	var peephole = shell.get_node("front_door").get_child(0).get_node("Peephole")
	await aim(Vector3(1.1, 0, 8.3), peephole.global_position)
	check(player._prompt == "Look through the peephole", "the front door has a peephole (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(5)
	check(peephole.is_looking() and peephole.get_node("Camera").current and not player.can_act(), "he looks out into the corridor")
	check(peephole.get_node("Camera").global_position.z > 9.0, "from the other side of the door")
	press("interact")
	await frames(5)
	check(not peephole.is_looking() and player.get_camera().current and player.can_act(), "E takes him back")
	check(killer.global_position.distance_to(at) < 0.01, "the killer has not moved while he was away")

	# Back that night, in the bathroom: he closes the nursery behind him and goes to the front door.
	await travel()
	player.place(Vector3(4.4, 0, 2.6), PI)
	Engine.time_scale = 4.0
	check(await until(func(): return hunt.state() == hunt.State.DONE, 1500), "he ends up at the front door")
	check(killer.global_position.distance_to(Vector3(1.4, 0, 8.2)) < 0.2, "inside it")
	check(not nursery.is_open() and not nursery.is_locked(), "he pulled the nursery door to, without locking it")
	check(messages.back() == "(What he does after the front door comes later.)", "what comes next is not built yet")
	Engine.time_scale = 1.0

	# The nursery as she kept it.
	player.place(Vector3(2.6, 0, 4.4), 0.0)
	nursery.interact(player)
	await frames(30)
	player.place(Vector3(2.6, 0, 3.0), 0.0)
	await frames(10)
	check(said.back() == "She kept everything." or said.back() == "I haven't been in here since...", "walking in that night, he speaks")
	check(main.get_node("PastOverlay/CultShelf").is_visible_in_tree() and box.get_node("Closed").visible, "the shelf and the locked box are there")

	# Behind him, in the dark, he is not seen; with the flashlight on he is.
	player.place(Vector3(1.4, 0, 6.6), PI)
	await frames(30)
	check(hunt.state() == hunt.State.DONE, "behind him, he does not notice")
	player.set_flashlight(true)
	check(await until(func(): return hunt.state() == hunt.State.CHASE, 30), "the flashlight gives him away")
	check(await until(func(): return died[0] == 1, 120), "he catches him")
	check(not player.can_act(), "it goes black")
	check(await until(func(): return main.get_node("Travel/DeathText").visible, 60), "with a line")
	check(main.get_node("Travel/DeathText").text == "He found you.", "that says so")
	await frames(200)

	# Started here for testing, there is no checkpoint: it starts again with the hunt.
	killer = main.get_node("PastOverlay/Killer")
	hunt = main.get_node("Hunt")
	check(player.can_act() and gs.timeline == gs.Timeline.PAST, "he is back")
	check(killer.global_position.distance_to(Vector3(10.8, 0, 6.4)) < 3.0 and hunt.state() == hunt.State.SEARCH, "and so is the killer, searching again from the living room")
	check(not gs.get_flag("nursery_unlocked") and not gs.get_flag("note_slipped"), "that night starts again")
	check(gs.knows("box_password_known"), "but he still knows the password")
	check(main.get_node_or_null("Aftermath") != null, "and the present is still the one where she left")

	# Seen, then out of sight: he runs to where he saw him, looks round, and goes back to his search.
	player.place(Vector3(5.0, 0, 6.3), PI / 2.0)
	check(await until(func(): return hunt.state() == hunt.State.CHASE, 1500), "seen across the living room once he is out of the bedroom, he gives chase")
	player.set_flashlight(false)
	player.place(Vector3(4.4, 0, 2.6), PI)
	check(await until(func(): return hunt.state() == hunt.State.LOOK_AROUND, 240), "out of sight, he goes to where he saw him and looks round")
	check(killer.global_position.distance_to(Vector3(5.0, 0, 6.3)) < 0.5, "there")
	check(await until(func(): return hunt.state() == hunt.State.SEARCH, 900), "then goes back the way he came and searches on")
	Engine.time_scale = 4.0
	check(await until(func(): return killer.global_position.x < 8.0 and killer.global_position.z < 2.1, 900), "on to the kitchen")
	Engine.time_scale = 1.0
	check(died[0] == 1, "without finding him")

	# A checkpoint, like the one saved as the first trip starts, is where dying takes him.
	var file := FileAccess.open(gs.SAVE_PATH, FileAccess.WRITE)
	file.store_string(JSON.stringify({"checkpoint_id": "first_trip", "timeline": "PAST", "flags": {},
			"present_flags": {"body_found": true, "mirror_taken": true}, "knowledge": {}, "player_positions": {}}))
	file.close()
	gs.checkpoint_id = "first_trip"
	events.player_died.emit()
	await frames(150)
	check(main._part == 2 and main.get_node_or_null("FirstTrip") != null, "with a checkpoint, he goes back to the first trip")
	check(not gs.get_flag("nursery_unlocked") and not gs.get_flag("killer_in"), "as that night was then")
	check(gs.knows("box_password_known"), "knowing what he knows")

	Engine.time_scale = 1.0
	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
