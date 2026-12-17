extends SceneTree
## Act 1, his homecoming: he comes home in the dark and finds his wife's body.
## Run from the repo root: godot --headless -s tests/homecoming_test.gd

var fails := 0
var player: CharacterBody3D

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

## Walks toward a plan point until there, held, or out of time.
func walk_to(x: float, z: float) -> void:
	Input.action_press("move_forward")
	for i in 400:
		var to := Vector3(x, 0, z) - player.global_position
		to.y = 0
		if to.length() < 0.15 or not player.can_act(): break
		player.rotation.y = atan2(-to.x, -to.z)
		await physics_frame
	Input.action_release("move_forward")

## Stands him somewhere, looking at a point.
func aim(from: Vector3, at: Vector3) -> void:
	var to := at - (from + Vector3.UP * 1.6)
	player.place(from, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(20)

func press_mirror() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_Q
	key.pressed = true
	player._unhandled_input(key)

func _run() -> void:
	var gs = root.get_node("GameState")
	var objectives = root.get_node("Objectives")
	var dialogue = root.get_node("Dialogue")
	var said := []
	root.get_node("Events").subtitle_changed.connect(func(l): if l != null: said.append(l.text))
	var hints := []
	root.get_node("Events").message_shown.connect(func(t): hints.append(t))
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 1
	root.add_child(main)
	player = main.get_node("Player")
	var body = main.get_node("PresentOverlay/AtSofa/WifeBody")
	await frames(10)

	# Coming home.
	check(gs.timeline == gs.Timeline.PRESENT, "it is the present")
	check(get_nodes_in_group("house_lights").all(func(l): return not l.visible), "the power is out")
	check(objectives.current == "Find your wife", "he looks for his wife")
	check(body.is_visible_in_tree() and body.collision_layer & 1 == 0, "her body is there and does not block the way")
	var down := PhysicsRayQueryParameters3D.create(body.global_position + Vector3.UP, body.global_position - Vector3.UP, 1)
	var hit: Dictionary = body.get_world_3d().direct_space_state.intersect_ray(down)
	check(hit and hit.collider.name == "Sofa" and absf(hit.position.y - body.global_position.y) < 0.02, "she sits on the sofa's seat")
	var circle: Vector3 = main.get_node("PresentOverlay/AtSofa/OccultCircle").global_position
	check(Vector2(circle.x, circle.z).distance_to(Vector2(body.global_position.x, body.global_position.z)) < 0.3, "the circle is on the floor under her")
	await frames(200)
	check(said == ["I'm home!"], "he calls out (got %s)" % [said])
	check(player.can_act(), "he can walk while he calls")
	for i in 3: dialogue._process(60.0)
	check(hints == ["[F]  Flashlight"], "then the flashlight hint shows (got %s)" % [hints])

	# Not through the wall between the foyer and the living room.
	player.global_position = Vector3(2.5, 0, 5.7)
	player.rotation.y = deg_to_rad(-121)
	await frames(10)
	check(player.can_act(), "he does not notice her through a wall")

	# With the mirror already: not before he has found her.
	gs.set_flag("mirror_taken", true)
	check(hints.back() != "[Q]  Use the mirror", "taking the mirror first gives no hint yet")
	press_mirror()
	await frames(5)
	check(not main._travelling and hints.back() == "I have to find her first.", "and he does not use it yet")

	# Walking in.
	player.global_position = Vector3(2.2, 0, 7.4)
	player.rotation.y = 0.0
	await frames(5)
	check(player.can_act(), "nor with his back to the room")
	await walk_to(3.8, 6.3)
	player.rotation.y = atan2(-1.7, -1.0)
	await frames(10)
	check(player.can_act() and player.global_position.distance_to(body.global_position) < 2.2, "seeing her from across the room is not enough")
	await walk_to(5.2, 6.2)
	player.rotation.y = atan2(-0.28, -1.05)
	await frames(5)
	check(not player.can_act() and dialogue.in_conversation(), "closer, he finds her")
	var noticed := player.global_position.distance_to(body.global_position)
	check(noticed > 1.0 and noticed < 1.9, "right in front of her (%.1f m)" % noticed)
	await frames(90)
	var to: Vector3 = body.get_node("Face").global_position - player.get_camera().global_position
	check((-player.get_camera().global_basis.z).angle_to(to) < deg_to_rad(1.5), "the camera is on her")
	check(not gs.get_flag("body_found"), "not found until he has taken it in")
	var clicks := 0
	while dialogue.in_conversation() and clicks < 20:
		await frames(20)
		dialogue.advance()
		clicks += 1
	check(gs.get_flag("body_found") == true, "then body_found is set")
	check(clicks == 3, "three lines: nothing about the circle or what she is holding (got %d)" % clicks)
	check(hints.back() == "[Q]  Use the mirror", "now he is told how to use the mirror")
	gs.set_flag("mirror_taken", false)
	check(objectives.current == "Investigate the murder of your wife", "and he has a murder to investigate")
	check(player.can_act(), "he can move again")
	await frames(60)
	check(not dialogue.is_playing(), "it happens once")

	# The nightstand: its top drawer has a false bottom.
	var stand = main.get_node("CondoShell/Nightstand")
	var drawer = stand.get_node("TopDrawer")
	var panel = drawer.get_node("FalseBottom")
	var key_spot := Vector3(10.95, 0, 4.4)
	await aim(key_spot, stand.global_position + Vector3(-0.22, 0.49, 0))
	check(player._focused == drawer and player._prompt == "Open drawer", "he can check the drawers")
	player._focused.interact(player)
	await frames(30)
	check(drawer.is_open() and drawer.position.x < -0.4, "a drawer opens")
	await aim(key_spot, panel.global_position)
	check(player._prompt == "", "it looks empty: nothing gives the false bottom away (got '%s')" % player._prompt)
	panel.interact(player)
	check(not panel.is_removed(), "and it stays in")

	# The phone in her hand, then the mirror.
	var mirror = main.get_node("CondoShell/Ancient mirror")
	var wardrobe_panel = main.get_node("CondoShell/wardrobe_panel")
	var inside := Vector3(11.5, 0, 1.17)
	await aim(inside, mirror.global_position)
	check(player._focused == wardrobe_panel and player._prompt == "Open loose panel", "there is a loose panel in the wardrobe")
	player._focused.interact(player)
	await frames(60)
	await aim(inside, mirror.global_position)
	check(player._prompt == "Take the mirror" and not gs.knows("phone_locked_known"), "he can take the mirror behind it without having seen the phone")
	wardrobe_panel.interact(player)
	await frames(60)
	var letter = body.get_node("Phone")
	for spot in [Vector3(5.6, 0, 6.3), Vector3(4.9, 0, 6.3), Vector3(6.3, 0, 6.4)]:
		await aim(spot, letter.global_position)
		check(player._prompt == "Look at her phone", "he can reach her phone from %s" % spot)
	player._focused.interact(player)
	var view = main.get_node("HUD").find_child("LetterView", true, false)
	check(view.visible and not player.can_act(), "the phone fills the screen and holds him")
	check(view._phone.visible and not view._paper.visible and view._phone._notices.get_child_count() == 2, "locked, with only how many messages and missed calls")
	await frames(60)
	var key := InputEventAction.new()
	key.action = "interact"
	key.pressed = true
	Input.parse_input_event(key)
	await frames(5)
	check(not view.visible and player.can_act(), "E puts it down, and does not pick it up again")
	check(gs.knows("phone_locked_known") and objectives.current == "Investigate the murder of your wife", "that stays his objective")

	# A change of the present stays in the present.
	gs.set_flag("bathroom_door_open", true)
	gs.learn("key_spot_known")  # his wife tells him, later
	await aim(key_spot, panel.global_position)
	check(player._prompt == "Lift the false bottom", "once she has told him, he notices the false bottom")
	player._focused.interact(player)
	await frames(60)
	check(not panel.visible, "it comes out")
	await aim(key_spot, drawer.get_node("NurseryKey").global_position)
	check(player._prompt == "Take the key", "the key is under it (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(5)
	check(not drawer.get_node("NurseryKey").visible, "he takes it")
	check(not main.get_node("CondoShell/nursery_door").is_locked(), "with the nursery key")

	wardrobe_panel.interact(player)
	await frames(60)
	await aim(inside, mirror.global_position)
	check(player._prompt == "Take the mirror", "now he can take the mirror")
	press_mirror()
	await frames(5)
	check(gs.timeline == gs.Timeline.PRESENT and not main._travelling, "the key does nothing before he has it")
	mirror.interact(player)
	var held = player.get_camera().get_node("CarriedMirror")
	check(not mirror.visible and not held.visible, "it is off the wall, and put away")
	check(hints.back() == "[Q]  Use the mirror", "and is told how to use it")
	player.set_flashlight(true)
	player.place(Vector3(4.0, 0, 4.2), 1.0)
	press_mirror()
	await frames(60)
	check(held.visible and held.position.distance_to(player.MIRROR_RAISED) < 0.01 and gs.timeline == gs.Timeline.PRESENT, "he looks into it first")
	check(not player.can_act(), "standing still")
	await frames(90)
	check(gs.timeline == gs.Timeline.PAST and not held.visible, "he opens his eyes with empty hands")
	check(not gs.get_flag("mirror_taken") and mirror.visible and not wardrobe_panel.is_open(), "in the past it is still hidden")
	await frames(100)
	check(not player._flashlight.visible, "his flashlight does not come along")
	check(gs.timeline == gs.Timeline.PAST and main.get_node_or_null("FirstTrip") != null, "it takes him to the past")
	check(main.get_node_or_null("Homecoming") == null, "the homecoming is over")
	var shell = main.get_node("CondoShell")
	check(shell.get_node("nursery_door").is_locked(), "in the past the nursery is still locked")
	check(not shell.get_node("bathroom_door").is_open() and absf(shell.get_node("bathroom_door")._slab.rotation.y) < 0.01, "and the door he opened is shut")
	check(not drawer.is_open() and not panel.is_removed() and panel.visible and drawer.get_node("NurseryKey").visible, "and the key is back under the false bottom")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
