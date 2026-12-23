extends SceneTree
## Act 3's first part (act3.gd). He wakes on the sofa in the present, the unit
## lit, his wife alive in the kitchen, turning to keep him in sight. The mirror
## takes him to the day after that night: beside her on the sofa, the TV on.
## Once he has asked her everything he can tell her he wants a divorce: she goes
## to the master bed and hides the front door key under the pillow, and comes
## back to check it now and then. He finds the mirror she hid in the nursery to
## come back, and takes the key from under the pillow in the present. With it he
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
	data.check_every = 3.0
	data.at_bed_time = 1.0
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
	check(lights.size() > 0 and lights.all(func(l): return l.visible), "the power is on")
	var wife = present.get_node("Wife")
	check(wife.visible and wife.global_position.distance_to(Vector3(6.55, 0, 1.15)) < 0.1, "she is behind the kitchen counter")
	check(player._has_mirror(), "he has the mirror")
	check(present.get_node("Pillow").get_prompt() == "", "the pillow is only a pillow")
	await frames(40)
	press("interact")
	await frames(10)
	check(player.hiding == null, "E: he stands up")
	player.place(Vector3(3.5, 0, 7.0), 0.0)
	await frames(120)
	check(_yaw_error(wife, player.global_position) < 0.2, "she turns to keep him in sight")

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

	# Talking: the divorce only once everything is asked.
	var topics = data.topics
	var divorce = topics.choices.filter(func(c): return c.needs == act.TALKED_OUT)[0]
	check(not topics.available().has(divorce), "the divorce is not offered yet")
	for c in topics.choices:
		if c.answer != null and not c.ends and c.needs == "":
			c.mark_asked()
	await frames(2)
	check(topics.available().has(divorce), "asked everything: now it is")
	events.dialogue_finished.emit(data.divorce_lines.id)
	await frames(5)
	check(gs.get_flag(act.DIVORCE_FLAG) and her.is_walking(), "told: she gets up and goes")
	check(not gs.get_flag("front_key_hidden"), "the key is not hidden yet")
	check(await until(func(): return act.step() == act.Step.AT_BED, 1200), "to the master bed")
	await frames(30)
	check(gs.get_flag("front_key_hidden") and past.get_node("Pillow").position.y > 0.65, "she lifts the pillow: the key is under it")
	check(past.get_node("Pillow").get_class() == "MeshInstance3D", "there he cannot take it")
	check(await until(func(): return act.step() == act.Step.SITTING, 1200), "she goes back to the sofa")
	check(her.global_position.distance_to(past.get_node("WifeSeat").global_position) < 0.05, "and sits")
	check(await until(func(): return act.step() == act.Step.TO_BED, 600), "a little later she goes to check it")
	check(await until(func(): return act.step() == act.Step.AT_BED, 1200), "at the bed again")

	# The mirror in the nursery.
	var mirror = past.get_node("Mirror")
	check(mirror.get_prompt() == "Take the mirror", "in the nursery: the mirror she hid")
	mirror.interact(player)
	await frames(5)
	check(player._has_mirror() and not mirror.visible, "he takes it")
	press("use_mirror")
	check(await until(func(): return gs.timeline == gs.Timeline.PRESENT, 600), "back to the present")
	await frames(120)

	# The front door: locked without the key.
	var door = null
	for d in main.get_node("CondoShell").get_children():
		if d.get("door_id") == "front_door": door = d
	check(door.get_prompt() == "Front door (locked)", "the front door is locked")

	# The key under the pillow.
	var pillow = present.get_node("Pillow")
	check(pillow.get_prompt() == "Look under the pillow", "the pillow: he knows now")
	var shown := []
	events.message_shown.connect(func(text): shown.append(text))
	pillow.interact(player)
	await frames(5)
	check(gs.get_flag("front_key_taken") and shown.has("The front door key."), "he takes the front door key")
	check(pillow.get_prompt() == "", "it is gone from there")

	# The front door, and the end.
	check(door.get_prompt() == "Open front door", "with the key the front door opens")
	player.place(Vector3(1.1, 0, 8.0), 0.0)
	player.rotation.y = PI  # facing the door, south
	await frames(5)
	var said := []
	events.subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	door.interact(player)
	await frames(5)
	check(door.is_open() and not player.controls_enabled, "he opens it: no more control")
	check(wife.global_position.distance_to(player.global_position) < 1.0 and _yaw_error(wife, player.global_position) < 0.1, "she is right behind him")
	check(await until(func(): return said.has("[Something hits the back of his head.]"), 300), "a blow to the back of his head")
	check(act._black.visible and gs.get_flag(act.END_FLAG), "black")
	check(await until(func(): return act._end_label.visible, 600) and act._end_label.text == "The End", "the end")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
