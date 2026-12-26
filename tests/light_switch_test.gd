extends SceneTree
## Light switches (user, 2026-12-27): every light in the unit has one, by its
## room's way in; the floor lamp is its own. Aimed at and used, it turns its
## lights off and on again. Each timeline keeps its own; with the power out
## nothing lights; all switched off is as dark as the power out.
## Run from the repo root: godot --headless -s tests/light_switch_test.gd

var fails := 0
var player

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

## Stands him somewhere, looking at a point.
func aim(from: Vector3, at: Vector3) -> void:
	var to := at - (from + Vector3.UP * 1.6)
	player.place(from, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(5)

func env_lit(main) -> float:
	return main.get_node("WorldEnvironment").environment.ambient_light_energy

func _run() -> void:
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 1
	main.play_story = false
	root.add_child(main)
	var gs = root.get_node("GameState")
	player = main.get_node("Player")
	await frames(20)
	gs.set_timeline(gs.Timeline.PAST)
	main._set_power(true)

	var lights := get_nodes_in_group("house_lights")
	var switches := get_nodes_in_group("light_switches")
	check(lights.size() == 10 and lights.all(func(l): return l.has_meta("light_switch")), "every light in the unit has a switch (%d lights)" % lights.size())
	check(switches.size() == 10, "nine on the walls and the floor lamp")
	var lit_ones = switches.filter(func(s): return s.lights.any(func(l): return l.visible)).map(func(s): return s.what)
	lit_ones.sort()
	check(lit_ones == ["bedroom light", "kitchen light", "living room light"], "that night, only the kitchen, living room and bedroom are lit to begin with (%s)" % [lit_ones])
	main._set_lights("act3_past", "act3_present")
	for t in [gs.Timeline.PAST, gs.Timeline.PRESENT]:
		gs.set_timeline(t)
		main._set_power(true)
		var on = switches.filter(func(s): return s.is_on()).map(func(s): return s.what)
		on.sort()
		check(on == ["kitchen light", "lamp"], "in Act 3, the kitchen and the floor lamp (%s)" % [on])
	check(env_lit(main) > 0.07, "two lights on: not as dark as the power out")
	gs.set_timeline(gs.Timeline.PAST)
	for switch in switches:
		for t in [gs.Timeline.PAST, gs.Timeline.PRESENT]:
			switch.set_on(t, true)
	main._set_power(true)

	for switch in switches:
		var at: Vector3 = switch.global_position
		if switch.what == "lamp":
			await aim(Vector3(6.3, 0, 7.75), at + Vector3(0, 1.2, 0))
		else:
			check(absf(at.y - 1.2) < 0.01, "the %s's switch is at hand height" % switch.what)
			var front: Vector3 = switch.global_basis.z
			await aim(Vector3(at.x, 0, at.z) + front * 0.8, at)
			await aim(player.global_position, at)  # pushed aside by a wall or the bed
		check(player._focused == switch and player._prompt == "Turn off the %s" % switch.what, "aimed at, the %s's switch says \"%s\"" % [switch.what, player._prompt])
		if player._focused != switch:
			continue
		switch.interact(player)
		await frames(2)
		check(switch.lights.all(func(l): return not l.visible) and player._prompt == "Turn on the %s" % switch.what, "used, the %s goes off" % switch.what)
		switch.interact(player)
		await frames(2)
		check(switch.lights.all(func(l): return l.visible), "and on again")

	var kitchen = switches.filter(func(s): return s.what == "kitchen light")[0]
	kitchen.interact(player)
	gs.set_timeline(gs.Timeline.PRESENT)
	main._set_power(true)
	check(kitchen.lights[0].visible and kitchen.is_on(), "each timeline keeps its own: in the present the kitchen light is still on")
	gs.set_timeline(gs.Timeline.PAST)
	main._set_power(true)
	check(not kitchen.lights[0].visible, "back in the past it is off")
	kitchen.interact(player)

	main._set_power(false)
	var hall = switches.filter(func(s): return s.what == "hallway light")[0]
	hall.interact(player)
	hall.interact(player)
	check(lights.all(func(l): return not l.visible), "with the power out, a switch lights nothing")

	main._set_power(true)
	var env: WorldEnvironment = main.get_node("WorldEnvironment")
	check(is_equal_approx(env.environment.ambient_light_energy, 0.3), "all on: the room's light as before")
	for switch in switches:
		switch.interact(player)
	check(lights.all(func(l): return not l.visible) and env.environment.ambient_light_energy < 0.07, "all switched off: as dark as the power out")
	for switch in switches:
		switch.interact(player)

	print("\n%d failure(s)" % fails)
	quit(1 if fails > 0 else 0)
