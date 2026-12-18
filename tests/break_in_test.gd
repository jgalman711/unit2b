extends SceneTree
## Act 2, the break-in, starting straight in it: the power is out and she is gone.
## Someone tries the front door, then the killer comes along the balcony, breaks
## the living-room glass by the latch and comes in. Delays are shortened here.
## Run from the repo root: godot --headless -s tests/break_in_test.gd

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

func _run() -> void:
	var data = load("res://scenes/act2/break_in_data.tres")
	data.door_delay = 3.0
	data.window_delay = 3.0
	var gs = root.get_node("GameState")
	var dialogue = root.get_node("Dialogue")
	var messages := []
	root.get_node("Events").message_shown.connect(func(t): messages.append(t))
	var said := []
	root.get_node("Events").subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 4
	root.add_child(main)
	player = main.get_node("Player")
	var shell = main.get_node("CondoShell")
	var front = shell.get_node("front_door")
	var window = shell.get_node("living_slider")
	var bedroom_window = shell.get_node("master_slider")
	var killer = main.get_node("PastOverlay/Killer")
	var wife = main.get_node("PastOverlay/Wife")
	await frames(10)

	check(gs.timeline == gs.Timeline.PAST and gs.get_flag("power_cut") and gs.get_flag("wife_left"), "the past, the power out, she is gone")
	check(not wife.visible and not killer.visible and killer.get_node("CollisionShape3D").disabled, "no wife, and no killer yet")
	check(get_nodes_in_group("house_lights").all(func(l): return not l.visible), "the lights are off")
	check(window.is_locked() and bedroom_window.is_locked() and gs.get_flag("front_locked"), "everything is locked")

	# The present does not count.
	await travel()
	await frames(400)
	check(not said.any(func(t): return "front door" in t), "nothing happens that night while he is away")
	await travel()

	check(await until(func(): return said.any(func(t): return "front door" in t), 300), "someone tries the front door")
	check(not front.is_open() and gs.get_flag("front_locked"), "it holds")
	check(not killer.visible, "nobody to be seen")

	# Watching the spot by the AC units from the bedroom, through the glass: he does not show up.
	player.place(Vector3(10.9, 0, 2.2), PI / 2.0 * -1.0)
	await frames(500)
	check(not killer.visible, "not while the player watches where he would appear")
	player.place(Vector3(10.9, 0, 2.2), PI / 2.0)
	check(await until(func(): return killer.visible, 60), "looking away, he is there")
	check(killer.global_position.x > 12.0 and killer.global_position.z < 3.0, "by the AC units")
	check(await until(func(): return said.any(func(t): return "rattles" in t), 600), "he tries the living-room window")
	check(killer.global_position.distance_to(main.get_node("PastOverlay/KillerWay/living_slider_outside").global_position) < 0.1, "standing outside it")
	check(not window.is_open() and not window.is_broken(), "it holds too")

	check(await until(func(): return window.is_broken(), 300), "he breaks the glass")
	check(window.get_node("Panel/Broken").visible and not window.get_node("Panel/Pane").visible and window.get_node("Shards").visible, "a hole by the latch, glass on the floor")
	check("[Glass breaks.]" in said, "with a caption")
	check(not window.is_locked() and window.get_node("Panel/Latch").get_prompt() == "Open balcony window", "the latch no longer holds it")
	check(gs.get_flag("living_slider_locked") and gs.get_flag("master_slider_locked"), "the lock flags stay, for the present")

	check(await until(func(): return window.is_open(), 300), "he opens it")
	check(await until(func(): return gs.get_flag("killer_in"), 600), "and comes in")
	check(killer.global_position.x < 11.5, "he is in the living room")
	await frames(2)
	check(main._part == main.HUNT_PART and main.get_node_or_null("Hunt") != null and main.get_node_or_null("BreakIn") == null, "and the hunt begins")

	# The present is as it was: the same window broken, the note there.
	await travel()
	check(gs.timeline == gs.Timeline.PRESENT and window.is_broken() and window.is_open(), "in the present that window is broken and open")
	check(main.get_node("PresentOverlay/NeighborNote").is_visible_in_tree(), "and the neighbor's note is still there")
	check(not killer.is_visible_in_tree(), "the killer is not in the present")
	check(main.get_node("PresentOverlay/AtDoor").is_visible_in_tree(), "she lies by the front door there")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
