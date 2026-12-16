extends SceneTree
## M1 checks: player stands, every room is reachable through its openings,
## closed doors block, locked nursery stays shut, interact ray finds props.
## Run from the repo root: godot --headless -s tests/m1_test.gd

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
	root.add_child(main)
	var gs = root.get_node("GameState")
	var player: CharacterBody3D = main.get_node("Player")
	await frames(20)
	check(player.is_on_floor() and absf(player.global_position.y) < 0.05, "player spawns standing on the foyer floor")

	# Spawn in every room and check he lands on a floor.
	var spots := {"Nursery": Vector2(1.7, 2.2), "Bathroom": Vector2(4.4, 2.6), "Kitchen": Vector2(6.9, 3.6),
		"Master bedroom": Vector2(11.0, 4.0), "Wardrobe": Vector2(11.2, 0.8), "Hallway": Vector2(3.0, 4.2),
		"Foyer": Vector2(1.4, 7.5), "Living": Vector2(5.5, 6.5), "Balcony": Vector2(12.7, 4.0)}
	for room in spots:
		var p: Vector2 = spots[room]
		player.global_position = Vector3(p.x, 0.5, p.y)
		player.velocity = Vector3.ZERO
		await frames(30)
		check(player.is_on_floor() and absf(player.global_position.y) < 0.05, "stands on floor in " + room)

	# Doorways: [name, centre x, centre y, horizontal?]
	var doors := [["nursery_door", 2.6, 3.6, true], ["bathroom_door", 4.2, 3.6, true],
		["master_door", 9.2, 4.8, true], ["wardrobe_door", 11.2, 1.6, true]]
	var arches := [["hall_foyer", 1.2, 4.8, true], ["kitchen_dining", 7.2, 4.8, true],
		["hall_kitchen", 5.4, 4.2, false], ["foyer_living", 2.8, 7.2, false]]
	var sliders := [["master_slider", 12.0, 3.0, false], ["living_slider", 12.0, 6.2, false]]

	for d in doors:
		check(_blocked(player, d), d[0] + " blocks when closed")
	gs.set_flag("nursery_door_open", true)  # bypassing the lock check on purpose
	gs.set_flag("nursery_door_open", false)
	var nursery = main.get_node("CondoShell/nursery_door")
	nursery.interact(player)
	await frames(40)
	check(not gs.get_flag("nursery_door_open"), "locked nursery door refuses to open")
	gs.set_flag("nursery_unlocked", true)
	for d in doors + sliders:
		main.get_node("CondoShell/" + d[0]).interact(player)
	await frames(60)
	for d in doors + arches + sliders:
		check(not _blocked(player, d), d[0] + " is passable when open")
	for s in sliders:
		main.get_node("CondoShell/" + s[0]).interact(player)
	await frames(60)
	for s in sliders:
		check(_blocked(player, s), s[0] + " blocks when closed")

	# Interact ray: stand in front of the mirror, look at it.
	player.global_position = Vector3(9.6, 0.0, 0.9)
	player.rotation = Vector3(0, deg_to_rad(90), 0)  # face -x (west)
	player.get_node("Head").rotation.x = deg_to_rad(-20)
	var prompt := [""]
	root.get_node("Events").interact_prompt_changed.connect(func(t): prompt[0] = t)
	await frames(10)
	check(prompt[0] == "Ancient mirror", "looking at the mirror shows its prompt (got '%s')" % prompt[0])

	# Crouch under nothing, stand back up.
	Input.action_press("crouch")
	await frames(40)
	check(player.crouching and player.get_node("CollisionShape3D").shape.height < 1.2, "crouch shrinks the capsule")
	Input.action_release("crouch")
	await frames(40)
	check(not player.crouching, "stands back up")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)

## True if the player capsule cannot move straight through the opening.
func _blocked(player: CharacterBody3D, d: Array) -> bool:
	var c := Vector3(d[1], 0.05, d[2])
	var start := c + (Vector3(0, 0, 0.45) if d[3] else Vector3(-0.45, 0, 0))
	var motion := Vector3(0, 0, -0.9) if d[3] else Vector3(0.9, 0, 0)
	var t := player.global_transform
	t.origin = start
	return player.test_move(t, motion)
