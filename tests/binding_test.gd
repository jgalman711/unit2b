extends SceneTree
## The binding's end (user, 2026-12-30), started from main.gd's ACT2_BINDING:
## he alters her circle, the killer comes down through the nursery ceiling, the
## circle does nothing, he comes at the player, and the wife kills him; then
## "go back", and the mirror takes him to Act 3. No police, no wound.
## Run from the repo root: godot --headless -s tests/binding_test.gd

var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

## Waits until `done` is true, at most `limit` frames; true if it came.
func until(done: Callable, limit := 3000) -> bool:
	for i in limit:
		if done.call(): return true
		await physics_frame
	return false

func _run() -> void:
	var gs = root.get_node("GameState")
	var dialogue = root.get_node("Dialogue")
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = main.ACT2_BINDING
	root.add_child(main)
	await frames(20)
	var player = main.get_node("Player")
	var past = main.get_node("PastOverlay")
	var shell = main.get_node("CondoShell")
	var circle = past.get_node("Nursery/Circle")
	var hatch = shell.get_node("Ceiling hatch")
	var killer = past.get_node("Killer")
	var wife = past.get_node("WifeReturns")

	check(gs.timeline == gs.Timeline.PAST and gs.knows("binding_known") and gs.get_flag("salt_taken"), "he starts that night, the binding read, the salt taken")
	check(shell.get_node("nursery_door").is_open() and player.global_position.distance_to(Vector3(1.0, 0, 2.7)) < 0.2, "in the open nursery, by the circle")
	check(player._focused == circle and player._prompt == "Alter the circle", "looking at the circle (got '%s')" % player._prompt)
	check(not hatch.get_node("Hole").visible and not killer.visible, "the ceiling shut, the killer not there")

	Engine.time_scale = 4.0
	player._focused.interact(player)
	check(gs.get_flag("circle_altered"), "he alters it")
	check(await until(func(): return not player.controls_enabled), "a cutscene starts")
	check(await until(func(): return gs.get_flag("ceiling_dropped")), "something in the ceiling, and the panel drops")
	await frames(5)
	check(hatch.get_node("Hole").visible and not hatch.get_node("Panel").visible, "the hole open that night")
	check(await until(func(): return killer.visible), "he drops in")
	check(await until(func(): return killer.global_position.distance_to(Vector3(1.7, 0, 1.4)) < 0.15), "he walks into the circle")
	check(await until(func(): return killer.is_blade_raised()), "it does nothing: he comes at the player, his blade up")
	check(await until(func(): return wife.visible), "she is there behind him")
	check(not past.get_node("Wife").visible, "the one in the living room is gone")
	check(await until(func(): return killer.get_node("CollisionShape3D").disabled), "she kills him")
	check(await until(func(): return dialogue.in_conversation(), 4000), "she tells him to go back")
	check(not past.get_node("Arrival").visible, "no police")
	for i in 20:
		if not dialogue.in_conversation(): break
		await frames(20)
		dialogue.advance()
	check(await until(func(): return gs.get_flag("act2_done")), "then only the mirror is left")
	check(player.mirror_only, "mirror only")
	Engine.time_scale = 1.0
	root.get_node("Events").mirror_used.emit()
	check(await until(func(): return main._part == main.ACT3_PART, 2000), "the mirror takes him to Act 3")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
