extends SceneTree
## Act 2, hiding from the killer. In a hiding spot the player cannot move, can
## look round a little, and E takes him out; the mirror cannot be used there, but
## her phone can. Hidden, the killer does not see him, unless the flashlight is
## on; seen getting in, he is pulled out. The killer opens the hiding spots near
## a noise he heard, finding him if he is in one; he leaves the nursery's alone.
## Walking into him where he hides, he finds him too. Timings are shortened and
## game time runs faster.
## Run from the repo root: godot --headless -s tests/hiding_test.gd

var fails := 0
var player: CharacterBody3D
var main: Node
var died := [0]
var said := []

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

## Waits up to `limit` frames for `done` to be true.
func until(done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call(): return true
		await physics_frame
	return done.call()

func spot(spot_name: String):
	for node in get_nodes_in_group("hide_spots"):
		if node.name == spot_name: return node
	return null

## After being caught: the game starts again, the hunt anew, roaming.
func restarted() -> Node:
	await until(func(): return main._dying, 600)
	await until(func(): return not main._dying, 600)
	await frames(5)
	var hunt = main.get_node("Hunt")
	await until(func(): return hunt._roam_at >= 0, 3000)
	return hunt

func _run() -> void:
	var data = load("res://scenes/act2/hunt_data.tres")
	data.look_time = 0.5
	data.knock_after = 1.0
	data.peep_time = 1.0
	data.listen_time = 0.5
	data.pick_time = 2.0
	data.note_delay = 1.0
	data.caught_time = 0.3
	data.investigate_time = 0.5
	data.open_time = 0.5
	data.roam_open_chance = 0.0
	var gs = root.get_node("GameState")
	var events = root.get_node("Events")
	events.player_died.connect(func(): died[0] += 1)
	events.subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 6
	root.add_child(main)
	player = main.get_node("Player")
	await frames(10)
	var hunt = main.get_node("Hunt")
	var killer = main.get_node("PastOverlay/Killer")
	Engine.time_scale = 3.0
	check(await until(func(): return hunt._roam_at >= 0, 3000), "he is roaming")
	gs.set_flag("mirror_taken", true)

	# In and out.
	var closet = spot("Coat closet")
	check(closet != null and closet.get_prompt() == "Hide in the coat closet", "the coat closet is a hiding spot")
	var hidden = spot("Hidden space behind wardrobe")
	check(hidden != null and hidden.get_prompt() == "", "the hidden space only once its panel is open")
	player.hide_in(closet)
	await frames(5)
	check(player.hiding == closet and Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(0.4, 5.9)) < 0.05, "he hides in it")
	check(absf(player.get_camera().global_position.y - 1.5) < 0.2, "eyes at its height")
	var at: Vector3 = player.global_position
	Input.action_press("move_forward")
	await frames(20)
	Input.action_release("move_forward")
	check(player.global_position.distance_to(at) < 0.01, "he cannot walk")
	press("use_mirror")
	await frames(30)
	check(gs.timeline == gs.Timeline.PAST, "nor use the mirror")
	press("interact")
	await frames(10)
	check(player.hiding == null and Vector2(player.global_position.x, player.global_position.z).distance_to(Vector2(1.05, 5.9)) < 0.1, "E takes him out")

	# Hidden he is not seen; with the flashlight on he is.
	var bed = spot("Master bed")
	killer.global_position = Vector3(9.6, 0, 6.5)
	player.hide_in(bed)
	await frames(2)
	check(not hunt._player_seen(), "under the bed, he does not see him")
	player.set_flashlight(true)
	check(hunt._player_seen(), "with the flashlight on, he does")
	player.set_flashlight(false)

	# Noise near a spot he is not in: he opens it, finds nothing, roams on.
	var closet_spot = spot("Coat closet")
	var wardrobe = spot("Nursery wardrobe")
	hunt._seen_for = 0.0  # he did not see him get in
	player.hide_in(wardrobe)
	var before: int = said.size()
	events.noise_made.emit(closet_spot.hide_at, 100.0)
	check(hunt.state() == hunt.State.INVESTIGATE, "he hears a noise by the coat closet")
	check(await until(func(): return said.slice(before).has("[Something is yanked open.]"), 3000), "he pulls a hiding spot open there")
	check(await until(func(): return hunt.state() == hunt.State.ROAM, 3000) and died[0] == 0, "nobody there: he roams on")
	check(hunt._spots_near(wardrobe.hide_at, wardrobe.leave_at, 5).filter(func(s): return s == wardrobe).is_empty(), "he leaves the nursery's alone")

	# Noise by where he hides: found.
	player.hide_in(closet_spot)
	events.noise_made.emit(closet_spot.hide_at, 100.0)
	check(await until(func(): return died[0] == 1, 3000), "near a noise, he opens the spot he is in: caught")
	hunt = await restarted()
	killer = main.get_node("PastOverlay/Killer")

	# Seen getting in: pulled out.
	hunt._seen_for = 0.1
	player.hide_in(spot("Kitchen island") if killer.global_position.x > 6.0 else closet)
	check(hunt._found == player.hiding and hunt._player_seen(), "seen getting in, he knows where he is")
	check(await until(func(): return died[0] == 2, 3000), "and pulls him out")
	hunt = await restarted()
	killer = main.get_node("PastOverlay/Killer")

	# Walking into him where he hides.
	player.hide_in(closet)
	await frames(2)
	killer.global_position = closet.hide_at + Vector3(0.3, 0, 0)
	check(await until(func(): return died[0] == 3, 30), "walking into him, he finds him")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
