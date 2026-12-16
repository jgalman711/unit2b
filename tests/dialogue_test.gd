extends SceneTree
## Checks click-to-interact, dialogue subtitles and the NPC placeholders.
## Run from the repo root: godot --headless -s tests/dialogue_test.gd

const LINES_DIR := "res://dialogue/lines/"

var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

func _run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_act = 1
	main.play_story = false
	root.add_child(main)
	main._show_previews(true)
	var dialogue = root.get_node("Dialogue")
	var events = root.get_node("Events")
	var player: CharacterBody3D = main.get_node("Player")
	var wife: CharacterBody3D = main.get_node("Previews/Wife")
	var killer: CharacterBody3D = main.get_node("Previews/Killer")
	var hud = main.get_node("HUD")
	await frames(20)

	# Both inputs are bound to interact.
	var key := InputEventKey.new()
	key.physical_keycode = KEY_E
	key.pressed = true
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	check(key.is_action_pressed("interact"), "E is interact")
	check(click.is_action_pressed("interact"), "left click is interact")

	# Every dialogue resource loads with speakers and text.
	for file in DirAccess.get_files_at(LINES_DIR):
		var seq = load(LINES_DIR + file)
		var ok: bool = seq != null and seq.id == file.get_basename() and not seq.lines.is_empty()
		if ok:
			for line in seq.lines:
				ok = ok and line != null and line.text != "" and line.speaker != null
		check(ok, "dialogue " + file + " is complete")

	# Look at the wife and click.
	player.global_position = wife.global_position + Vector3(0, 0, 0.82)
	player.rotation = Vector3.ZERO  # face -z
	player.get_node("Head").rotation.x = deg_to_rad(-10)
	await frames(10)
	check(player._focused == wife, "looking at the wife focuses her")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player._unhandled_input(click)
		check(dialogue.is_playing(), "clicking on her starts her dialogue")
	else:
		player._unhandled_input(click)
		check(not dialogue.is_playing(), "a click with the mouse free only captures it")
		player._unhandled_input(key)
		check(dialogue.is_playing(), "pressing E on her starts her dialogue")
	await frames(2)
	check(hud._subtitle_panel.visible and hud._subtitle.get_parsed_text().begins_with("Husband:"),
			"the subtitle shows who speaks (got '%s')" % hud._subtitle.get_parsed_text())
	check(player._prompt == "", "no prompt while they talk")
	check(hud._subtitle_hint.visible and not hud._dot.visible, "the hint to click shows, the centre dot does not")

	# In a conversation he is held, looking at her, and lines wait for a click.
	var shown := []
	var finished := []
	events.subtitle_changed.connect(func(l): if l != null: shown.append(l.text))
	events.dialogue_finished.connect(func(id): finished.append(id))
	var at := player.global_position
	player.rotation.y += 0.8
	Input.action_press("move_forward")
	await frames(90)
	Input.action_release("move_forward")
	check(player.global_position.distance_to(at) < 0.01, "he cannot move while they talk")
	var to_face: Vector3 = wife.get_node("Face").global_position - player.get_camera().global_position
	check((-player.get_camera().global_basis.z).angle_to(to_face) < deg_to_rad(1.0), "the camera is on her face")
	check(player.get_camera().fov < 60.0, "the camera is closer")
	var to_him := player.global_position - wife.global_position
	check(absf(angle_difference(wife.global_rotation.y, atan2(-to_him.x, -to_him.z))) < 0.02, "she faces him")
	dialogue._process(60.0)
	check(shown.is_empty(), "the line waits, however long")
	player._unhandled_input(key)
	check(shown.size() == 1, "E goes to the next line")
	player._unhandled_input(key)
	check(dialogue.is_playing(), "a double press does not skip it")
	for i in wife.dialogues[0].lines.size() - 1:
		await frames(30)
		dialogue.advance()
	check(finished == ["wife_warned"], "after the last line it ends, once")
	check(not hud._subtitle_panel.visible and hud._dot.visible, "the subtitle clears")
	await frames(5)
	player._unhandled_input(key)
	check(not dialogue.is_playing(), "one press too many does not start it again")
	await frames(120)
	check(player.can_act() and player.get_camera().fov > 74.0, "he has control and his normal view back")

	# Lines said in passing: timed, the player stays in control.
	dialogue.play(load(LINES_DIR + "wife_guard_bedroom.tres"))
	check(player.can_act() and not hud._subtitle_hint.visible, "a line in passing does not hold him")
	dialogue._process(60.0)
	check(not dialogue.is_playing() and finished.back() == "wife_guard_bedroom", "it ends by itself")

	# Neither placeholder falls through the floor or blocks the way round.
	for npc in [wife, killer]:
		check(absf(npc.global_position.y) < 0.01, npc.name + " stands on the floor")
	check(player.collision_mask & killer.collision_layer != 0, "the killer is solid to the player")
	check(killer.collision_layer & 1 == 0, "NPCs are not on the world layer (sight rays)")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
