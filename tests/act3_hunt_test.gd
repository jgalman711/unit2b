extends SceneTree
## Act 3, her hunt (hunt.gd with act3_hunt_data.tres; user, 2026-12-30): in the
## dark she sees his flashlight from farther; she stops outside his hiding spot
## and listens, and he has to hold his breath (Space); breathing, she has him
## and remembers the spot; she keeps coming back to the front door and the
## living room; noise makers draw her and she turns them off; the keypad beeps;
## she hunts harder, faster, and goes silent.
## Run from the repo root: godot --headless -s tests/act3_hunt_test.gd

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


func _run() -> void:
	var act_data = load("res://scenes/act3/act3_data.tres")
	act_data.light_time = 0.3
	var data = load("res://scenes/act3/act3_hunt_data.tres")
	var gs = root.get_node("GameState")
	var events = root.get_node("Events")
	var died := [0]
	events.player_died.connect(func(): died[0] += 1)
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 9
	main.chase_on = true
	root.add_child(main)
	var player = main.get_node("Player")
	await frames(10)
	var act = main.get_node("Act3")
	var present = main._overlays[gs.Timeline.PRESENT]
	var shell = main.get_node("CondoShell")
	var hunt = act.hunt()
	var closet = shell.get_node("Coat closet")

	# The opening: she listens at the closet; he holds his breath and she goes.
	check(await until(func(): return hunt.is_listening(), 900), "she listens outside the closet")
	check(hunt.state() == hunt.State.LINGER and hunt.killer().global_position.distance_to(closet.leave_at) < 0.2, "right at its door")
	Input.action_press("hold_breath")
	await frames(30)
	check(player.holding_breath and player.breath < 1.0, "he holds his breath (Space), and it runs out")
	check(await until(func(): return hunt.state() == hunt.State.ROAM, 900), "she goes off")
	Input.action_release("hold_breath")
	check(died[0] == 0 and player.hiding == closet, "not found")
	await frames(5)
	check(not player.holding_breath, "he breathes again")

	# Out of breath, he gasps: a noise.
	var noises := []
	events.noise_made.connect(func(at, radius): noises.append(radius))
	player.breath_time = 0.2
	Input.action_press("hold_breath")
	await frames(30)
	Input.action_release("hold_breath")
	check(noises.has(player.gasp_noise) and not player.holding_breath, "out of breath, he gasps")
	player.breath_time = 6.0

	# Breathing while she listens: she has him, and remembers the spot.
	hunt._linger(closet, false)
	check(await until(func(): return died[0] > 0, 900), "breathing while she listens, she finds him")
	check(gs.knows(data.remember_prefix + "Coat closet"), "she remembers where")
	var old = act
	check(await until(func(): return main.get_node_or_null("Act3") != null and main.get_node("Act3") != old, 900), "back to the Act 3 checkpoint")
	act = main.get_node("Act3")
	present = main._overlays[gs.Timeline.PRESENT]
	await frames(2)
	hunt = act.hunt()
	check(gs.knows(data.remember_prefix + "Coat closet"), "and she still remembers")
	# The opening again: he holds his breath.
	check(await until(func(): return hunt.is_listening(), 900), "she listens again")
	Input.action_press("hold_breath")
	check(await until(func(): return hunt.state() == hunt.State.ROAM, 900) and died[0] == 1, "he holds it; she goes")
	Input.action_release("hold_breath")
	check(hunt._remembers(closet) and hunt._remembered_near(closet.leave_at).has(closet), "she opens it when she passes")

	# She keeps coming back to the front door and the living room.
	player.leave_hiding()
	player.hide_in(shell.get_node("Nursery wardrobe"))
	var guarded := 0
	for i in 8:
		var place: int = hunt._pick_place()
		hunt._looked_at.append(place)
		if String(hunt._roam_points[place].name) in data.guard_points:
			guarded += 1
	check(guarded >= 2, "she keeps coming back to the door and the living room (%d of 8)" % guarded)
	var by_door = present.get_node("Way/Roam/ByDoor")
	check(by_door.get_meta("action") == "look", "she stands by the front door")

	# The alarm clock draws her; she turns it off.
	var alarm = present.get_node("AlarmClock")
	alarm.delay = 0.1
	alarm.interact(player)
	check(alarm.get_prompt() == alarm.stop_prompt, "set, it can be turned off")
	check(await until(func(): return alarm.is_sounding(), 120), "the alarm rings")
	check(await until(func(): return hunt.state() == hunt.State.INVESTIGATE, 120), "she goes to look")
	check(await until(func(): return not alarm.is_sounding(), 3000), "and turns it off")
	check(hunt.killer().global_position.distance_to(alarm.stand_at()) < 3.0, "there")
	var tap = present.get_node("KitchenTap")
	tap.interact(player)
	await frames(3)
	check(tap.is_sounding(), "the tap runs")
	tap.interact(player)
	check(not tap.is_sounding(), "he can turn it off")

	# The keypad's keys beep: a noise.
	noises.clear()
	present.get_node("Keypad").beep()
	check(noises.has(act_data.keypad_noise), "the keypad beeps, a noise she hears")

	# She hunts harder: the drawer, the keypad, the first chase; then silent.
	var level: int = hunt.level()
	var walk: float = hunt._walk_speed()
	gs.set_flag("console_drawer_open", true)
	present.get_node("Keypad").used.emit()
	check(hunt.level() == level + 2 and hunt._walk_speed() > walk, "she hunts harder, faster")
	gs.set_flag("console_drawer_open", true)
	check(hunt.level() == level + 2, "once for each")
	check(hunt.level() >= act_data.silent_from, "and calls no more")

	# In the dark she sees his flashlight from farther.
	player.set_flashlight(false)
	check(hunt._sight_distance() == data.sight_distance, "without the flashlight, %s m" % data.sight_distance)
	player.set_flashlight(true)
	check(hunt._sight_distance() == data.light_sight_distance, "with it, %s m" % data.light_sight_distance)

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
