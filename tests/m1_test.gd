extends SceneTree
## M1 checks: player stands, every room is reachable through its openings,
## closed doors block, locked nursery stays shut, interact ray finds props.
## Run from the repo root: godot --headless -s tests/m1_test.gd

const STEP := 0.05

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
	main.start_part = 1
	main.play_story = false
	root.add_child(main)
	var gs = root.get_node("GameState")
	var player: CharacterBody3D = main.get_node("Player")
	await frames(20)
	check(player.is_on_floor() and absf(player.global_position.y) < 0.05, "player spawns standing on the foyer floor")

	# Spawn in every room and check he lands on a floor.
	var spots := {"Nursery": Vector2(1.7, 2.2), "Bathroom": Vector2(4.4, 2.6), "Kitchen": Vector2(6.9, 3.6),
		"Master bedroom": Vector2(11.0, 4.0), "Wardrobe": Vector2(11.4, 1.17), "Hallway": Vector2(3.0, 4.2),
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
	main.get_node("CondoShell/wardrobe_panel").interact(player)
	await frames(60)
	for d in doors + arches + sliders:
		check(not _blocked(player, d), d[0] + " is passable when open")
	var reached := _walkable(player, Vector2(1.4, 7.5))
	var places := spots.duplicate()
	places.merge({"the dresser": Vector2(9.4, 0.9), "the mirror behind the wardrobe": Vector2(11.55, 0.5), "the nightstand": Vector2(11.0, 4.35), "the counter": Vector2(6.9, 1.5),
		"the box": Vector2(1.1, 3.0), "the water dispenser": Vector2(7.7, 4.1), "the plant": Vector2(3.5, 7.9), "the metal shelf": Vector2(12.5, 5.1)})
	for place in places:
		check(reached.has(Vector2i((places[place] / STEP).round())), "can be walked to from the foyer: " + place)

	for s in sliders:
		main.get_node("CondoShell/" + s[0]).interact(player)
	await frames(60)
	for s in sliders:
		check(_blocked(player, s), s[0] + " blocks when closed")

	check(_fits(player, Vector3(6.9, 0.05, 1.5)), "there is room between the counter and the island")
	check(not player.test_move(Transform3D(Basis(), Vector3(5.85, 0.05, 3.5)), Vector3(0, 0, -1.4)), "the island can be passed on the west")
	check(not player.test_move(Transform3D(Basis(), Vector3(7.91, 0.05, 3.5)), Vector3(0, 0, -1.6)), "the island can be passed on the east")

	# The ways people walk through the living room and dining area are clear of the
	# furniture: the killer's (break-in, hunt, roaming) and hers in Act 3.
	# Outside (2026-12-27): our tower's face built, the night sky, the dividers beside the balcony solid.
	var outside: Node3D = main.get_node("Outside")
	check(outside.get_node("Near").mesh.get_surface_count() > 0 and outside.get_node("Far").mesh.get_surface_count() > 0, "the tower outside is built")
	check(main.get_node("WorldEnvironment").environment.background_mode == Environment.BG_SKY, "a night sky outside")
	for end in [[1.0, -0.5], [8.0, 9.5]]:
		var over := PhysicsRayQueryParameters3D.create(Vector3(12.8, 1.8, end[0]), Vector3(12.8, 1.8, end[1]), 1)
		var hit: Dictionary = main.get_world_3d().direct_space_state.intersect_ray(over)
		check(hit and String(hit.collider.name).begins_with("Divider"), "above the railing, a divider wall closes the balcony's end (z %.1f)" % end[1])
	# The street below (streetlights that light it near us) and the city round us.
	var streetlights := outside.get_children().filter(func(n: Node) -> bool: return n is SpotLight3D and String(n.name).begins_with("Streetlight"))
	check(streetlights.size() >= 6, "streetlights light the street below (%d)" % streetlights.size())
	var far_mesh: ArrayMesh = outside.get_node("Far").mesh
	var shaded := range(far_mesh.get_surface_count()).filter(func(i: int) -> bool: return far_mesh.surface_get_material(i) is ShaderMaterial)
	check(shaded.size() == 2, "the city's towers and their red lights are built")
	var car: Node3D = outside.get_node("Traffic").get_child(0)
	var cars_at: Array = outside.get_node("Traffic").get_children().map(func(c: Node3D) -> float: return c.position.z)
	await frames(30)
	var moved := false
	for i in cars_at.size():
		moved = moved or not is_equal_approx(outside.get_node("Traffic").get_child(i).position.z, cars_at[i])
	check(car != null and moved, "cars drive past on the street")
	for way in _ways_in_living_room(main):
		check(_way_clear(main, player, way[1], way[3]), "the way from %s to %s is clear of the furniture" % [way[0], way[2]])
	check(not _way_clear(main, player, Vector3(5.6, 0, 6.5), Vector3(5.6, 0, 7.75)), "(a way through the coffee table is not)")
	check(not _way_clear(main, player, Vector3(8.4, 0, 6.3), Vector3(9.6, 0, 6.3)), "(nor one through a dining chair)")

	# Interact ray: stand in front of the mirror, look at it.
	player.global_position = Vector3(11.55, 0.0, 1.17)
	player.rotation = Vector3.ZERO  # face -z (north), through the open panel
	player.get_node("Head").rotation.x = deg_to_rad(-20)
	var prompt := [""]
	root.get_node("Events").interact_prompt_changed.connect(func(t): prompt[0] = t)
	await frames(10)
	check(prompt[0] == "Take the mirror", "looking at the mirror shows its prompt (got '%s')" % prompt[0])

	# Crouch under nothing, stand back up.
	Input.action_press("crouch")
	await frames(40)
	check(player.crouching and player.get_node("CollisionShape3D").shape.height < 1.2, "crouch shrinks the capsule")
	Input.action_release("crouch")
	await frames(40)
	check(not player.crouching, "stands back up")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)

## Every point on a fine grid the standing player can walk to from a start.
func _walkable(player: CharacterBody3D, from: Vector2) -> Dictionary:
	var shape := CapsuleShape3D.new()
	shape.radius = 0.3
	shape.height = 1.7
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = 1
	var space := player.get_world_3d().direct_space_state
	var reached := {}
	var seen := {}
	var open: Array[Vector2i] = [Vector2i((from / STEP).round())]
	while not open.is_empty():
		var c: Vector2i = open.pop_back()
		if seen.has(c):
			continue
		seen[c] = true
		query.transform.origin = Vector3(c.x * STEP, 0.9, c.y * STEP)
		if not space.intersect_shape(query, 1).is_empty():
			continue
		reached[c] = true
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			open.append(c + d)
	return reached

func _fits(player: CharacterBody3D, at: Vector3) -> bool:
	return not player.test_move(Transform3D(Basis(), at), Vector3(0.01, 0, 0))

## True if the player capsule cannot move straight through the opening.
func _blocked(player: CharacterBody3D, d: Array) -> bool:
	var c := Vector3(d[1], 0.05, d[2])
	var start := c + (Vector3(0, 0, 0.45) if d[3] else Vector3(-0.45, 0, 0))
	var motion := Vector3(0, 0, -0.9) if d[3] else Vector3(0.9, 0, 0)
	var t := player.global_transform
	t.origin = start
	return player.test_move(t, motion)


## [name, from, name, to] for every way walked inside the living and dining room.
func _ways_in_living_room(main: Node) -> Array:
	var ways: Array = []
	var killer_way: Node = main.get_node("PastOverlay/KillerWay")
	var roam: Node = killer_way.get_node("Roam")
	for point: Node3D in roam.get_children():
		for link: String in point.get_meta("links", []):
			ways.append([point.name, point.global_position, link, roam.get_node(link).global_position])
	var chains: Array = [killer_way.get_node("living_slider_inside").get_children() + [killer_way.get_node("Hunt").get_child(0)],
			killer_way.get_node("Hunt").get_children(), killer_way.get_node("ToFrontDoor").get_children()]
	var act3: Node = load("res://scenes/act3/act3_past.tscn").instantiate()
	chains.append([act3.get_node("WifeSeat")] + act3.get_node("BedroomWay").get_children())
	for chain: Array in chains:
		for i in chain.size() - 1:
			var a: Node3D = chain[i]
			var b: Node3D = chain[i + 1]
			var pa: Vector3 = a.global_position if a.is_inside_tree() else a.position
			var pb: Vector3 = b.global_position if b.is_inside_tree() else b.position
			ways.append([a.name, pa, b.name, pb])
	act3.free()
	var inside := func(at: Vector3) -> bool: return at.x > 2.9 and at.x < 11.9 and at.z > 4.9 and at.z < 8.9
	return ways.filter(func(w: Array) -> bool: return inside.call(w[1]) and inside.call(w[3]))


## A body 0.25 m round (the killer is 0.3: he may brush past) moved along it hits
## nothing on the world layer between ankle and chest height.
func _way_clear(main: Node, player: CharacterBody3D, from: Vector3, to: Vector3) -> bool:
	var shape := CylinderShape3D.new()
	shape.radius = 0.25
	shape.height = 0.8
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.collision_mask = 1
	query.exclude = [player.get_rid()]
	query.transform = Transform3D(Basis(), Vector3(from.x, 0.55, from.z))
	query.motion = Vector3(to.x - from.x, 0.0, to.z - from.z)
	var hit: PackedFloat32Array = main.get_world_3d().direct_space_state.cast_motion(query)
	return hit[0] >= 1.0
