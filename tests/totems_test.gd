extends SceneTree
## The end of Act 2. The killer's four totems stand in the present from the
## start, and cannot be touched there. That night they stand once the police are
## called; after the police's drive her phone rings once (a noise the killer
## hears) and connects by itself: they cannot find the unit. Only then can the
## totems be broken, by holding E (letting go stops it); each one broken is gone
## in the present too.
## With the last one gone the killer screams and collapses on the sofa; later the
## police call once more (they found the unit), then knock and come in with the
## wife, and the sofa is empty. Timings are shortened and game time runs faster.
## Run from the repo root: godot --headless -s tests/totems_test.gd

var fails := 0
var player: CharacterBody3D
var main: Node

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

## Presses and keeps holding; let go with Input.action_release.
func hold(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)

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
	await frames(5)

func totem(id: String):
	return main.get_node("CondoShell/" + id)

func _run() -> void:
	var data = load("res://scenes/act2/ending_data.tres")
	data.drive_time = 1.0
	data.arrival_after = 2.0
	data.knock_after = 1.0
	data.knock_again = 3.0
	data.pain_time = 1.0
	data.collapse_time = 1.0
	var gs = root.get_node("GameState")
	var events = root.get_node("Events")
	var said := []
	events.subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	var noises := []
	events.noise_made.connect(func(at, radius): noises.append(radius))
	main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 8
	main.chase_on = false
	root.add_child(main)
	player = main.get_node("Player")
	await frames(10)
	var hunt = main.get_node("Hunt")
	var arrival = hunt.get_node("PoliceArrival")
	var killer = hunt.killer()
	var ids := ["totem_master", "totem_kitchen", "totem_living", "totem_foyer"]
	Engine.time_scale = 3.0
	check(hunt.state() == hunt.State.ROAM, "he roams")
	check(ids.all(func(id): return totem(id).visible), "the four totems stand that night")

	# They stand once his call is done, but can only be broken once the police
	# have called back.
	gs.set_flag(arrival.LOST_FLAG, false)
	arrival._step = arrival.Step.NONE
	gs.set_flag("police_called", false)
	await frames(2)
	check(ids.all(func(id): return not totem(id).visible), "not before the police are called")
	gs.set_flag("police_called", true)
	events.police_called.emit()
	await frames(2)
	check(totem("totem_master").visible, "once he has called, they stand")
	await aim(Vector3(9.6, 0, 1.3), Vector3(10.1, 0.6, 0.35))
	check(player.focused() == totem("totem_master") and totem("totem_master").get_prompt() == "", "but cannot be broken yet")
	var rang := noises.size()
	check(await until(func(): return said.size() > 0 and said.back() == "[Her phone rings.]", 300), "after their drive, her phone rings")
	check(noises.size() == rang + 1 and noises.back() == data.ring_noise, "once, loud enough for the killer")
	check(await until(func(): return player.on_call, 300) and said.back().begins_with("Sir? This is dispatch"), "it connects by itself, the phone at his ear")
	check(await until(func(): return gs.get_flag(arrival.LOST_FLAG), 600) and said.back().contains("There is no 2B"), "they cannot find the unit")
	check(await until(func(): return not player.on_call, 60), "the call ends")
	check(noises.size() == rang + 1, "it rang only once")
	check(totem("totem_master").get_prompt() == "Break the totem (hold)", "now it can be broken")

	# In the present they stand, untouchable.
	press("use_mirror")
	await frames(260)
	check(gs.timeline == gs.Timeline.PRESENT and ids.all(func(id): return totem(id).visible), "in the present all four stand")
	await aim(Vector3(9.6, 0, 1.3), Vector3(10.1, 0.6, 0.35))
	check(totem("totem_master").get_prompt() == "", "and cannot be touched")
	press("use_mirror")
	await frames(260)
	await aim(Vector3(9.6, 0, 1.3), Vector3(10.1, 0.6, 0.35))

	# Letting go stops it.
	var before := noises.size()
	hold("interact")
	await frames(20)
	check(totem("totem_master").get_prompt().begins_with("Breaking..."), "holding E, he is breaking it")
	check(noises.size() > before and noises.back() == data.break_noise, "loudly")
	Input.action_release("interact")
	await frames(5)
	check(totem("totem_master").visible and totem("totem_master").get_prompt() == "Break the totem (hold)", "letting go stops it")
	hold("interact")
	check(await until(func(): return gs.get_flag("totem_master_broken"), 300), "held long enough, it breaks")
	Input.action_release("interact")
	await frames(5)
	check(not totem("totem_master").visible and said.back() == "[Wood splits apart.]", "gone")
	press("use_mirror")
	await frames(260)
	check(not totem("totem_master").visible and totem("totem_kitchen").visible, "gone in the present too; the others stand")
	press("use_mirror")
	await frames(260)

	# The last one: he collapses on the sofa.
	gs.set_flag("totem_kitchen_broken", true)
	gs.set_flag("totem_living_broken", true)
	check(hunt.state() != hunt.State.DOWN, "with one left he hunts on")
	gs.set_flag("totem_foyer_broken", true)
	await frames(2)
	check(hunt.state() == hunt.State.DOWN and not player.can_act(), "the last one: a cutscene")
	check(await until(func(): return said.back().begins_with("[The killer screams"), 300), "he screams")
	var slumped = main.get_node("PastOverlay/KillerSlumped")
	check(await until(func(): return slumped.visible and not killer.visible, 600), "and collapses on the sofa")
	check(slumped.global_position.distance_to(Vector3(5.6, 0.42, 7.27)) < 0.01, "as she sits there in the present")
	check(await until(func(): return player.can_act(), 600), "then he can move again")
	check(await until(func(): return player.on_call and said.back() == "Sir? It's dispatch. They found your unit.", 600), "later they call once more: they found the unit")
	check(await until(func(): return not player.on_call, 600) and said.back().contains("hold on tight"), "hold on tight, and the call ends")
	check(not main.get_node("PastOverlay/Arrival").visible, "not here yet")
	check(await until(func(): return said.back() == "Police! Open the door!", 600), "then they knock")
	var knocks := said.count("Police! Open the door!")
	check(await until(func(): return said.count("Police! Open the door!") > knocks, 900), "and knock again")
	check(not main.get_node("PastOverlay/Arrival").visible, "they do not come in by themselves")
	await aim(Vector3(1.1, 0, 7.6), Vector3(1.1, 1.2, 9.0))
	check(player.focused() != null and player.focused().get_prompt() == "Open the front door", "he can open the front door for them (got '%s')" % (player.focused().get_prompt() if player.focused() else "nothing"))
	press("interact")
	check(await until(func(): return main.get_node("PastOverlay/Arrival").visible and not slumped.visible, 600), "they come in with her, and he is gone")
	check(gs.get_flag("front_door_open"), "through the front door")
	check(await until(func(): return gs.get_flag(arrival.ACT_DONE_FLAG), 900), "the end of Act 2")
	check(arrival._end_text.visible and arrival._end_text.text == "End of Act 2", "it says so")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
