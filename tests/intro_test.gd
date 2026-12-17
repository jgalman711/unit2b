extends SceneTree
## Plays the intro from the bedroom to the present, walking with real input.
## Run from the repo root: godot --headless -s tests/intro_test.gd

var fails := 0
var player: CharacterBody3D

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

## Waits until the condition holds; false after too long.
func until(cond: Callable, seconds: float) -> bool:
	for i in int(seconds * 60):
		if cond.call(): return true
		await physics_frame
	return cond.call()

## Walks in a straight line to a plan point.
func walk_to(x: float, z: float) -> bool:
	var target := Vector3(x, 0, z)
	Input.action_press("move_forward")
	var there := false
	for i in 600:
		var to := target - player.global_position
		to.y = 0
		if to.length() < 0.15:
			there = true
			break
		player.rotation.y = atan2(-to.x, -to.z)
		await physics_frame
	Input.action_release("move_forward")
	await frames(10)
	return there

func walk(points: Array) -> bool:
	for p in points:
		if not await walk_to(p[0], p[1]):
			print("      stuck at ", player.global_position, " going to ", p)
			return false
	return true

## Clicks on until the conversation ends; returns how many clicks it took.
func click_through(dialogue: Node) -> int:
	var clicks := 0
	while dialogue.in_conversation() and clicks < 50:
		await frames(20)
		dialogue.advance()
		clicks += 1
	return clicks

func _run() -> void:
	var gs = root.get_node("GameState")
	var objectives = root.get_node("Objectives")
	var dialogue = root.get_node("Dialogue")
	var said := []
	root.get_node("Events").message_shown.connect(func(t): said.append(t))
	root.get_node("Events").subtitle_changed.connect(func(l): if l != null: said.append(l.text))
	var prompts := []
	root.get_node("Events").interact_prompt_changed.connect(func(t): if t != "": prompts.append(t))

	var main = load("res://scenes/main.tscn").instantiate()
	main.start_act = 0
	root.add_child(main)
	player = main.get_node("Player")
	var intro = main.get_node("Intro")
	var shell = main.get_node("CondoShell")
	var mirror = shell.get_node("Ancient mirror")
	var held = intro.get_node("HeldMirror")
	var panel = shell.get_node("wardrobe_panel")

	# 1. Getting ready.
	await frames(30)
	check(player.global_position.distance_to(Vector3(9.6, 0, 0.9)) < 0.1, "he starts in the master bedroom")
	check(not held.visible, "with empty hands")
	check(await until(func(): return player.controls_enabled, 10.0), "then he can move")
	check(objectives.current == "Talk to your wife", "and go to his wife")
	check(panel.get_prompt() == "" and not panel.is_open(), "nothing points to the wardrobe")
	await frames(20)
	check(not said.any(func(t): return "mirror" in t.to_lower()) and prompts.is_empty(), "nor to the mirror (got %s %s)" % [said, prompts])
	check(mirror.visible and mirror.find_children("*", "Label3D", false, false).all(func(l): return not l.visible), "its graybox label is hidden")

	# The front door will not open yet.
	var front = shell.get_node("front_door")
	front.interact(player)
	check(not front.is_open(), "the front door stays shut before the goodbye")

	# 2. Through the bedroom door to the kitchen.
	shell.get_node("master_door").interact(player)
	await frames(40)
	check(await walk([[9.8, 2.02], [10.95, 2.03], [10.95, 4.3], [9.2, 4.3], [9.2, 5.4], [7.2, 5.65], [7.2, 4.0], [5.9, 3.6], [5.9, 2.0], [6.55, 1.95]]), "he can walk from the bedroom to his wife")
	player.rotation.y = 0.0
	player.get_node("Head").rotation.x = deg_to_rad(-10)
	await frames(5)
	check(player._focused == intro.get_node("Wife"), "he can talk to her")
	intro.get_node("Wife").interact(player)
	check(dialogue.is_playing(), "they talk")
	check(not player.can_act(), "he is held while they talk")
	var clicks := await click_through(dialogue)
	check(clicks == 3, "three lines, one click each (got %d)" % clicks)
	var arrival = load("res://dialogue/lines/wife_warned.tres").lines[0].text
	check(said.back() == arrival, "the last one is what he hears first when he travels back")
	check(player.global_position.distance_to(main.get_node("PastStart").global_position) < 0.3, "in the same place")

	# The blackout, and waking up with the mirror.
	check(not player.can_act(), "he blacks out")
	check(await until(func(): return held.visible, 5.0), "and then")
	check(player.global_position.distance_to(Vector3(11.54, 0, 1.17)) < 0.1, "he is in the wardrobe")
	check(held.get_parent() == player.get_camera() and not mirror.visible, "the mirror in his hands")
	check(panel.is_open() and shell.get_node("wardrobe_door").is_open(), "the compartment open")
	check(await until(func(): return dialogue.in_conversation(), 6.0) and not player.can_act(), "he is confused")
	await frames(400)
	check(dialogue._sequence.id == "intro_wake" and dialogue._index == 0, "his lines wait for a click")
	check(await click_through(dialogue) == 3, "three lines, one click each")
	await frames(60)
	check(held.visible and player._prompt == "Put the mirror back", "the player has to put it back (got '%s')" % player._prompt)
	var stood := player.global_position
	Input.action_press("move_back")
	await frames(40)
	Input.action_release("move_back")
	check(player.global_position.distance_to(stood) < 0.02, "he cannot walk off with it")
	player.rotation.y = PI / 2
	await frames(5)
	check(player._prompt == "", "nor use anything else")
	player.rotation.y = 0.0
	await frames(5)
	player._focused.interact(player)
	check(await until(func(): return mirror.visible, 5.0) and not held.visible, "he puts it back")
	check(held.global_position.distance_to(mirror.global_position) < 0.01, "where it hangs")
	check(dialogue._sequence.id == "intro_compartment" and await click_through(dialogue) == 1, "and wonders at the compartment")
	check(player.can_act() and player.only_use == null, "then he can move")
	check(objectives.current == "Say goodbye to your wife", "to say goodbye")
	await frames(60)
	check(not panel.is_open() and panel.get_prompt() == "", "the compartment is shut again")

	# The goodbye.
	check(await walk([[11.3, 1.4], [11.2, 2.1], [10.95, 4.3], [9.2, 4.3], [9.2, 5.4], [7.2, 5.65], [7.2, 4.0], [5.9, 3.6], [5.9, 2.0], [6.55, 1.95]]), "he can walk back to her")
	player.rotation.y = 0.0
	await frames(5)
	intro.get_node("Wife").interact(player)
	clicks = await click_through(dialogue)
	check(clicks == 7, "seven lines (got %d)" % clicks)
	check(objectives.current == "Leave for the airport", "after it he has to leave")
	check(player.can_act(), "he can move again")
	intro.get_node("Wife").interact(player)
	check(dialogue._sequence.id == "wife_guard_bedroom", "talking again: she hurries him")
	await click_through(dialogue)

	# 3. Out of the front door.
	check(await walk([[5.9, 2.0], [5.9, 3.6], [4.8, 4.2], [1.2, 4.2], [1.1, 8.2]]), "he can walk to the front door")
	front.interact(player)
	check(front.is_open(), "the front door opens")
	await frames(40)
	Input.action_press("move_forward")
	player.rotation.y = PI
	check(await until(func(): return intro._leaving, 5.0), "walking out ends the intro")
	Input.action_release("move_forward")
	check(player.is_on_floor() and player.global_position.z > 9.2, "he is outside the unit")
	check(not player.controls_enabled, "he stops")

	# 4. Three days later.
	check(await until(func(): return player.controls_enabled, 15.0), "the present starts")
	check(gs.timeline == gs.Timeline.PRESENT, "it is the present")
	check(player.global_position.distance_to(Vector3(1.4, 0, 8.2)) < 0.1, "he is at the front door, inside")
	check(gs.flags.is_empty() and gs.present_flags.is_empty(), "nothing carries over from the intro (got %s %s)" % [gs.flags, gs.present_flags])
	check(absf(shell.get_node("master_door")._slab.rotation.y) < 0.01 and absf(front._slab.rotation.y) < 0.01, "the doors are shut again")
	check(objectives.current == "Find your wife", "the first objective shows")
	check(mirror.find_children("*", "Label3D", false, false).all(func(l): return l.visible), "the graybox labels are back")
	check(not main.get_node("Previews").visible, "the wife and killer are not standing about")
	check(await until(func(): return main.get_node_or_null("Intro") == null, 6.0), "the intro is gone")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
