extends SceneTree
## Act 3's first part (act3.gd). He wakes on the sofa in the present, the unit
## lit, his wife alive in the kitchen, turning to keep him in sight. The mirror
## takes him to the day after that night: beside her on the sofa, the TV on.
## Talking to her he learns who she is and lets slip he wants to leave: she asks
## him to check the pot and locks herself in the master bedroom; once he has, she
## stands at the front door, and peeks in at him from the doorways. Her phone is
## on the nightstand. The passcode he
## knows opens it: in her messages is the code of the front door's new keypad. He
## finds the mirror on the nursery crib to come back, and in the present the code
## opens the front door: she is behind him, a blow, black, the end.
## Run from the repo root: godot --headless -s tests/act3_test.gd

var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

func until(done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call(): return true
		await physics_frame
	return done.call()

func press(action: String) -> void:
	for down in [true, false]:
		var event := InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)

func _yaw_error(node: Node3D, target: Vector3) -> float:
	var to := target - node.global_position
	return absf(angle_difference(node.global_rotation.y, atan2(-to.x, -to.z)))


func _run() -> void:
	var data = load("res://scenes/act3/act3_data.tres")
	data.light_time = 0.3
	data.peek_delay = 0.5
	var gs = root.get_node("GameState")
	var events = root.get_node("Events")
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 9
	root.add_child(main)
	var player = main.get_node("Player")
	await frames(10)
	var act = main.get_node("Act3")
	var present = main._overlays[gs.Timeline.PRESENT]
	var past = main._overlays[gs.Timeline.PAST]
	Engine.time_scale = 2.0

	# The present: on the sofa, the lights on, she in the kitchen.
	check(gs.timeline == gs.Timeline.PRESENT and gs.get_flag("act3"), "Act 3, in the present")
	check(player.hiding == present.get_node("Seat") and player.hiding.leave_text == "Stand up", "he sits on the sofa")
	var lights = main.get_tree().get_nodes_in_group("house_lights")
	check(main._power and lights.filter(func(l): return l.visible).size() == 2, "the power is on: the kitchen light and the floor lamp")
	var wife = present.get_node("Wife")
	check(wife.visible and wife.global_position.distance_to(Vector3(6.55, 0, 1.15)) < 0.1, "she is behind the kitchen counter")
	check(not player._has_mirror() and present.get_node("Mirror").visible, "he wakes without the mirror: it is in the nursery crib")
	check(present.get_node("Keypad").get_prompt() == "Enter the code", "a keypad by the front door")
	check(main.get_node("CondoShell").has_node("TV") and not present.has_node("TV"), "the TV is the unit's own, in every act")
	await frames(40)
	press("interact")
	await frames(10)
	check(player.hiding == null, "E: he stands up")
	player.place(Vector3(3.5, 0, 7.0), 0.0)
	await frames(120)
	check(_yaw_error(wife, player.global_position) < 0.2, "she turns to keep him in sight")

	# Talking to her in the present: plain conversations, no options.
	var dialogue = root.get_node("Dialogue")
	var said := []
	events.subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	var talk_through := func() -> void:
		for i in 60:
			if not dialogue.in_conversation(): break
			dialogue.advance()
			await frames(15)
	wife.interact(player)
	await frames(2)
	check(said.size() > 0 and said[0] == "You're... alive." and not dialogue.is_choosing(), "he is glad she is alive")
	await talk_through.call()
	check(said.has("Of course I'm okay. You're home.") and not dialogue.in_conversation(), "a plain conversation, to its end")
	said.clear()
	wife.interact(player)
	await frames(2)
	check(said.size() > 0 and said[0] == "What is it, love?", "talking again")
	await talk_through.call()
	var objectives = root.get_node("Objectives")
	check(objectives.current == "", "no objective yet")

	# The front door: locked. Then he asks her for the code.
	var front = main.get_node("CondoShell").get_children().filter(func(d): return d.get("door_id") == "front_door")[0]
	front.interact(player)
	await frames(2)
	check(gs.knows("act3_door_tried"), "he tries the front door: locked")
	said.clear()
	wife.interact(player)
	await frames(2)
	check(said.size() > 0 and said[0] == "There's a code on the front door. What is it?", "he asks her for the code")
	await talk_through.call()
	check(said.has("Not after what you said to me that day."), "not after what he said that day")
	check(await until(func(): return said.has("I have to find the mirror."), 600), "what did he say? he has to find the mirror")
	check(await until(func(): return objectives.current == "Find the mirror", 600), "his objective: find the mirror")
	check(wife.get_prompt() == "", "after that she cannot be talked to")
	said.clear()
	wife.interact(player)
	await frames(2)
	check(said.is_empty() and not dialogue.in_conversation(), "nothing more to say to her")

	# The mirror, in the nursery crib.
	press("use_mirror")
	await frames(60)
	check(gs.timeline == gs.Timeline.PRESENT and not main._travelling, "without it, Q does nothing")
	present.get_node("Mirror").interact(player)
	await frames(5)
	check(player._has_mirror() and not present.get_node("Mirror").visible, "he takes it from the crib")
	check(objectives.current == "" and objectives.completed.has("Find the mirror"), "found")

	# The day after: beside her on the sofa, the TV on.
	press("use_mirror")
	check(await until(func(): return gs.timeline == gs.Timeline.PAST, 600), "the mirror: the past")
	await frames(120)
	var her = past.get_node("Wife")
	check(player.hiding == past.get_node("Seat"), "beside her on the sofa")
	check(her.global_position.distance_to(past.get_node("WifeSeat").global_position) < 0.05, "she sits there, watching TV")
	check(past.get_node("TV/Glow").visible, "the TV is on")
	check(not player._has_mirror() and past.get_node("Mirror").visible, "the mirror is not with him there: it is in the nursery")
	press("use_mirror")
	await frames(120)
	check(gs.timeline == gs.Timeline.PAST, "without it he stays")
	press("interact")
	await frames(10)

	# He will not leave before he has talked to her; he never finds it locked.
	var shown := []
	events.message_shown.connect(func(text): shown.append(text))
	said.clear()
	check(front.get_prompt() == "Open front door", "the front door, not shown locked")
	front.interact(player)
	await frames(2)
	check(said.has("Not yet. I need to talk to her first.") and not shown.has("It's locked."), "the front door: not before he has talked to her")

	# Talking: one conversation, in which he lets slip he wants to leave.
	said.clear()
	her.interact(player)
	await frames(2)
	check(said.size() > 0 and said[0] == "You've been quiet all day.", "he talks to her")
	check(not gs.get_flag(act.LEAVING_FLAG), "not told yet")
	await talk_through.call()
	check(said.has("He came because I wanted out.") and said.has("I think I need some time. Somewhere else, for a while."), "he learns who she is, and lets slip he wants to leave")
	await frames(5)
	check(gs.get_flag(act.LEAVING_FLAG) and act.step() == act.Step.TO_ROOM and her.is_walking(), "told: she gets up and goes")
	check(said.has("Could you check the pot for me, love? I won't be long."), "asking him to check the pot")
	check(her.get_node("Figure/ArmR/HandPhone").visible, "her phone in her hand")
	var phone = past.get_node("Phone")
	check(not phone.visible and phone.get_prompt() == "", "not on the nightstand")
	said.clear()
	front.interact(player)
	await frames(2)
	check(said.has("She asked me to watch the pot.") and not shown.has("It's locked."), "the front door: he has to watch the pot")
	var master = main.get_node("CondoShell").get_children().filter(func(d): return d.get("door_id") == "master_door")[0]
	check(await until(func(): return gs.get_flag(act.MASTER_LOCKED), 1200), "into the master bedroom, and she locks herself in")
	var bedroom_light = get_nodes_in_group("light_switches").filter(func(s): return s.what == "bedroom light")[0]
	check(bedroom_light.is_on(), "she has turned the bedroom light on")
	await frames(30)
	check(not master.is_open() and master.get_prompt() == "Bedroom door (locked)", "the bedroom door shut and locked")
	check(gs.get_flag("master_slider_locked") and not gs.get_flag("master_slider_open"), "its balcony window too")
	await frames(60)
	check(act.step() == act.Step.IN_ROOM, "she stays in there until he has checked the pot")

	# The pot: then she is at the front door, blocking it.
	player.place(Vector3(6.0, 0, 1.5), 0.0)
	await frames(5)
	check(past.get_node("Pot").get_prompt() == "Pot", "the pot on the counter")
	past.get_node("Pot").interact(player)
	await frames(5)
	check(shown.has("It's simmering."), "he checks it")
	check(act.step() == act.Step.AT_DOOR and her.global_position.distance_to(past.get_node("AtDoor").global_position) < 0.05, "she stands at the front door, blocking it")
	check(not master.is_locked() and not gs.get_flag("master_slider_locked"), "the bedroom open again")
	check(phone.visible and not her.get_node("Figure/ArmR/HandPhone").visible, "her phone on the nightstand")
	said.clear()
	her.interact(player)
	await frames(2)
	check(her.get_prompt() == "" and said.is_empty() and not dialogue.in_conversation(), "at the door she cannot be talked to")

	# In a room, she peeks in at him round the doorway; seen, she is gone.
	gs.set_flag("nursery_door_open", true)
	player.place(Vector3(1.2, 0, 1.6), 0.0)  # facing north, away from the doorway
	check(await until(func(): return act._peek_spot != null, 600), "in the nursery: she peeks in")
	var head: Vector3 = act._head_of(act._peek_spot)
	check(head.x > 2.2 and head.x < 3.0 and her.get_node("Figure").rotation.z > 0.3, "her head in the doorway, leaning round it")
	var to: Vector3 = head - player.global_position
	player.rotation.y = atan2(-to.x, -to.z)
	check(await until(func(): return act._peek_spot == null, 300), "he looks: she pulls back")
	check(await until(func(): return her.global_position.distance_to(past.get_node("AtDoor").global_position) < 0.05, 120), "back at the front door")
	await frames(120)
	check(act._peek_spot == null, "once a visit")
	player.place(Vector3(3.5, 0, 6.5), 0.0)
	await frames(5)

	# Her phone: he knows its passcode; the code is in her messages.
	check(phone.get_prompt() == "Look at her phone", "he can look at her phone")
	var opened := []
	events.phone_opened.connect(func(p): opened.append(p))
	phone.interact(player)
	await frames(2)
	check(opened.has(phone) and not phone.is_unlocked(), "it is locked again")
	check(phone.unlock(load("res://props/puzzle_data.tres").phone_code), "the passcode he knows opens it")
	check(phone.content().messages.contains("keypad") and phone.content().messages.contains(data.door_code), "in her messages: a keypad for the front door, and its code")
	await frames(40)
	press("interact")
	await frames(10)
	check(not root.find_child("PhoneView", true, false).visible, "E puts it back")

	# The mirror in the nursery.
	var mirror = past.get_node("Mirror")
	check(mirror.get_prompt() == "Take the mirror", "on the nursery crib: the mirror")
	mirror.interact(player)
	await frames(5)
	check(player._has_mirror() and not mirror.visible, "he takes it")
	press("use_mirror")
	check(await until(func(): return gs.timeline == gs.Timeline.PRESENT, 600), "back to the present")
	await frames(120)

	# The front door: locked until the code is in.
	var door = null
	for d in main.get_node("CondoShell").get_children():
		if d.get("door_id") == "front_door": door = d
	check(door.get_prompt() == "Front door (locked)", "the front door is locked")
	check(not past.get_node("Phone").is_visible_in_tree(), "her phone is not here: it was that day")

	# The keypad.
	var keypad = present.get_node("Keypad")
	var view = root.find_child("CodeLockView", true, false)
	keypad.interact(player)
	await frames(2)
	check(view.visible, "the keypad: four numbers")
	for i in 4:
		view.set_digit(i, 1)
	await frames(60)
	check(view.visible and not gs.get_flag("front_door_code_entered"), "a wrong code does nothing")
	for i in 4:
		view.set_digit(i, int(data.door_code[i]))
	check(await until(func(): return gs.get_flag("front_door_code_entered"), 300), "the code from her messages")
	await frames(5)
	check(shown.has("The lock clicks.") and not view.visible and keypad.get_prompt() == "", "the lock clicks")

	# The front door, and the end.
	check(door.get_prompt() == "Open front door", "with the code the front door opens")
	player.place(Vector3(1.1, 0, 8.0), 0.0)
	player.rotation.y = PI  # facing the door, south
	await frames(5)
	door.interact(player)
	await frames(5)
	check(door.is_open() and not player.controls_enabled, "he opens it: no more control")
	check(wife.global_position.distance_to(player.global_position) < 1.0 and _yaw_error(wife, player.global_position) < 0.1, "she is right behind him")
	check(await until(func(): return said.has("[Something hits the back of his head.]"), 300), "a blow to the back of his head")
	check(act._black.visible and gs.get_flag(act.END_FLAG), "black")
	check(await until(func(): return act._end_label.visible, 600) and act._end_label.text == "The End", "the end")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
