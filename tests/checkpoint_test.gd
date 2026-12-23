extends SceneTree
## Checkpoints (main.gd): at the power cut, once the police are on their way
## (not while he is being chased), and as Act 3 starts. Dying goes back to the
## last one, as it was, with what he knows. "Saving..." shows for a moment.
## Run from the repo root: godot --headless -s tests/checkpoint_test.gd

var fails := 0
var main: Node
var gs: Node
var events: Node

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

func start(part: int) -> void:
	if main != null:
		root.remove_child(main)
		main.free()
	gs.clear_flags()
	gs.player_positions.clear()
	gs.checkpoint_id = ""
	main = load("res://scenes/main.tscn").instantiate()
	main.start_part = part
	main.chase_on = false
	root.add_child(main)
	await frames(10)

## Dies, and waits until the game is back.
func die() -> void:
	events.player_died.emit()
	await until(func(): return main._dying, 60)
	await until(func(): return not main._dying, 900)
	await frames(5)

func saving_shown() -> bool:
	var label = main.get_node("HUD")._saving
	return label.modulate.a > 0.5 and label.text == "Saving..."


func _run() -> void:
	gs = root.get_node("GameState")
	events = root.get_node("Events")

	# The power cut.
	await start(4)
	var player = main.get_node("Player")
	check(gs.checkpoint_id == "power_cut", "saved at the power cut")
	check(saving_shown(), "\"Saving...\" shows")
	var saved_at: Vector3 = player.global_position
	await frames(150)
	check(not saving_shown(), "and goes")
	gs.learn("test_known")
	gs.set_flag("test_flag", true)
	player.place(Vector3(2.0, 0, 6.5), 0.0)
	await die()
	player = main.get_node("Player")
	check(main._part == main.BREAK_IN_PART and main._part_node is Node and main._part_node.name.begins_with("BreakIn"), "dying: back to the power cut")
	check(gs.get_flag("power_cut") and not gs.get_flag("test_flag") and not gs.get_flag("killer_in"), "as it was then")
	check(gs.knows("test_known"), "knowing what he knew")
	check(player.global_position.distance_to(saved_at) < 0.1, "where he stood")

	# The police on their way: not while he is chased.
	await start(7)
	player = main.get_node("Player")
	var hunt = main.get_node("Hunt")
	await until(func(): return hunt._roam_at >= 0, 3000)
	player.place(Vector3(2.0, 0, 6.5), 0.0)
	var killer_at: Vector3 = main.get_node("PastOverlay/Killer").global_position
	hunt._trail.append(killer_at)
	hunt._last_seen = killer_at
	hunt._state = hunt.State.CHASE
	gs.set_flag("police_called", true)
	events.police_called.emit()
	await frames(3)
	check(gs.checkpoint_id != "police_called", "the police are coming, but he is chased: no save yet")
	hunt._state = hunt.State.ROAM
	await frames(3)
	check(gs.checkpoint_id == "police_called", "once he is not: saved")
	player.place(Vector3(9.0, 0, 6.5), 0.0)
	await die()
	player = main.get_node("Player")
	hunt = main.get_node("Hunt")
	var killer = main.get_node("PastOverlay/Killer")
	check(main._part == main.HUNT_PART and gs.get_flag("police_called"), "dying: back to the police on their way")
	check(hunt.get_node("PoliceArrival").step() == hunt.get_node("PoliceArrival").Step.DRIVING, "the wait starts again")
	check(killer.visible and await until(func(): return hunt.state() == hunt.State.ROAM, 600), "the killer roams")
	check(player.global_position.distance_to(Vector3(2.0, 0, 6.5)) < 0.1, "he is where he was")

	# Act 3.
	await start(9)
	check(gs.checkpoint_id == "act3", "saved as Act 3 starts")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
