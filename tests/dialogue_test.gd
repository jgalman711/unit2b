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
	main.play_intro = false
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
	check(player._prompt == "", "no prompt while she talks")

	# It runs through its lines by itself, then clears.
	var shown := []
	var finished := []
	events.subtitle_changed.connect(func(l): if l != null: shown.append(l.text))
	events.dialogue_finished.connect(func(id): finished.append(id))
	for i in 10:
		if dialogue.is_playing(): dialogue._process(60.0)
	check(shown.size() == 1, "her answer follows (got %d)" % shown.size())
	check(finished == ["wife_warned"], "dialogue_finished is sent once")
	check(not hud._subtitle_panel.visible, "the subtitle clears at the end")

	# Neither placeholder falls through the floor or blocks the way round.
	for npc in [wife, killer]:
		check(absf(npc.global_position.y) < 0.01, npc.name + " stands on the floor")
	check(player.collision_mask & killer.collision_layer != 0, "the killer is solid to the player")
	check(killer.collision_layer & 1 == 0, "NPCs are not on the world layer (sight rays)")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
