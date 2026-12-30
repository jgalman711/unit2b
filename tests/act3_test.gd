extends SceneTree
## Act 3, the finale (act3.gd; user, 2026-12-30). Only the present, no mirror:
## the unit is dark; he wakes hidden in the coat closet, she right outside
## calling him, then listening; then she searches the unit for him (Hunt, in the
## present). act3_hunt_test.gd tests her hunt. The front door's keypad
## wants the code on her purchase order, in the TV console's drawer; the door
## open, black, the end.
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

## Stands him somewhere, looking at a point.
func aim(from: Vector3, at: Vector3) -> void:
	var player = root.get_node("Main/Player")
	var to := at - (from + Vector3.UP * 1.6)
	player.place(from, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(5)


func _run() -> void:
	var data = load("res://scenes/act3/act3_data.tres")
	data.light_time = 0.3
	var gs = root.get_node("GameState")
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 9
	main.chase_on = false
	root.add_child(main)
	var player = main.get_node("Player")
	await frames(10)
	var act = main.get_node("Act3")
	var present = main._overlays[gs.Timeline.PRESENT]
	var shell = main.get_node("CondoShell")
	var her = present.get_node("Her")
	var objectives = root.get_node("Objectives")
	var said := []
	root.get_node("Events").subtitle_changed.connect(func(line): if line != null: said.append(line.text))

	# He wakes hidden; she is right outside, calling him.
	check(gs.timeline == gs.Timeline.PRESENT and gs.get_flag("act3"), "Act 3, in the present")
	check(player.hiding == shell.get_node("Coat closet"), "he wakes hidden in the coat closet")
	check(not gs.get_flag("mirror_taken") and shell.find_children("*", "AncientMirror", true, false).is_empty(), "no mirror")
	check(objectives.current == data.objective, "the objective: get out")
	check(her.visible and her.global_position.distance_to(data.start_at) < 0.1, "she stands outside")
	check(await until(func(): return said.has("I know you're in here."), 300), "calling him")
	check(not main._power and main._world.environment == main.PowerOffEnvironment, "the unit is dark: the wire the killer cut")
	check(await until(func(): return act.hunt().is_listening(), 600), "she steps up to it and listens")
	check(await until(func(): return act.hunt().state() == act.hunt().State.ROAM, 2000), "then she goes off and searches")
	check(act.hunt().timeline == gs.Timeline.PRESENT, "her hunt runs in the present")

	# The front door is locked; its code is on her purchase order, in the drawer.
	player.leave_hiding()
	var door = shell.get_node("front_door")
	check(door.get_prompt() == "Front door (locked)", "the front door is locked")
	var drawer = present.get_node("Drawer")
	var order = present.get_node("Drawer/Inside/PurchaseOrder")
	check(not drawer.get_node("Inside").visible and order.collision_layer == 0, "the purchase order is hidden in the drawer")
	await aim(Vector3(5.6, 0, 6.0), drawer.global_position)
	check(player.focused() == drawer and drawer.get_prompt() == "Open the drawer", "he can open the TV console's drawer (got '%s')" % player._prompt)
	var noises := []
	root.get_node("Events").noise_made.connect(func(at, radius): noises.append(radius))
	drawer.interact(player)
	await frames(3)
	check(drawer.get_node("Inside").visible and order.collision_layer == 2 and noises.has(drawer.noise), "it opens, with a noise she can hear")
	check(order.letter.text.contains(" ".join(data.door_code.split(""))), "the code is on it")
	order.interact(player)
	await frames(5)
	var letter = main.find_child("LetterView", true, false)
	letter._age = 1.0
	letter.close()
	await frames(2)
	check(gs.knows("door_code_known"), "he has read it")

	# The keypad and the door: the end.
	var keypad = present.get_node("Keypad")
	var view = root.find_child("CodeLockView", true, false)
	keypad.interact(player)
	await frames(2)
	for i in 4:
		view.set_digit(i, int(data.door_code[i]))
	check(await until(func(): return gs.get_flag("front_door_code_entered"), 300), "the code opens the lock")
	await frames(5)
	check(door.get_prompt() == "Open front door", "the front door opens")
	door.interact(player)
	await frames(5)
	check(door.is_open() and not player.controls_enabled, "he opens it")
	check(await until(func(): return act._black.visible and gs.get_flag(act.END_FLAG), 600), "black")
	check(await until(func(): return act._end_label.visible, 600) and act._end_label.text == data.end_text, "the end")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
