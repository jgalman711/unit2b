extends SceneTree
## The new Act 2's opening (user, 2026-12-28), started from main.gd's
## ACT2_OPENING: Act 1 is over, she stands still in the living room that night,
## the nursery locked (she has the key); in the present the ceiling hangs open
## and the nursery stands ajar. She left the key on the kitchen counter: it
## unlocks the nursery that night. The box opens on its signs and her diary lies in it.
## Run from the repo root: godot --headless -s tests/act2_opening_test.gd

var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

func frames(n: int) -> void:
	for i in n: await physics_frame

## Stands him somewhere, looking at a point.
func aim(from: Vector3, at: Vector3) -> void:
	var player = root.get_node("Main/Player")
	var to := at - (from + Vector3.UP * 1.6)
	player.place(from, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(5)

func _run() -> void:
	var gs = root.get_node("GameState")
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = main.ACT2_OPENING
	root.add_child(main)
	await frames(20)
	var shell = main.get_node("CondoShell")
	var past = main.get_node("PastOverlay")

	check(gs.timeline == gs.Timeline.PAST and gs.knows("act2_started"), "he is in the past, Act 2 begun")
	check(gs.get_flag("front_locked") and gs.get_flag("living_slider_locked") and gs.get_flag("master_slider_locked"), "Act 1 left everything locked")
	check(past.get_node("Wife").global_position.distance_to(past.get_node("InLivingRoom").global_position) < 0.05, "she stands in the living room")
	check(past.get_node("Wife").get_prompt() == "", "she says nothing")
	var door = shell.get_node("nursery_door")
	check(door.is_locked() and not door.is_open(), "the nursery is locked that night")
	check(main.get_node("Player").can_act(), "he can move")
	var objectives = root.get_node("Objectives")
	check(objectives.sub == "Find a way to catch the killer", "the sub-objective is set (got '%s')" % objectives.sub)
	var hatch = shell.get_node("Ceiling hatch")
	gs.set_timeline(gs.Timeline.PRESENT)
	await frames(2)
	check(hatch.get_node("Hole").visible and not door.is_locked() and door._target_angle() != 0.0, "in the present the ceiling hangs open and the nursery stands ajar")
	gs.set_timeline(gs.Timeline.PAST)
	await frames(2)

	# The key: she left it on the kitchen counter; it unlocks the nursery that night.
	var key = past.get_node("NurseryKey")
	check(key.visible and key.get_prompt() == "Take the key" and key.global_position.distance_to(Vector3(6.55, 0.9, 0.5)) < 0.1, "she left the nursery key on the kitchen counter")
	check(door.get_prompt() == "Nursery door (locked)", "without it the nursery is locked")
	var messages := []
	root.get_node("Events").message_shown.connect(func(text): messages.append(text))
	key.interact(null)
	await frames(2)
	check(not key.visible and gs.get_flag("nursery_key_taken") and messages.back() == "A key.", "he takes it")
	check(door.get_prompt() == "Unlock the nursery door", "he can unlock the nursery with it")
	door.interact(null)
	await frames(2)
	check(not door.is_locked() and not door.is_open() and door.get_prompt() == "Open nursery door", "unlocked")
	door.interact(null)
	await frames(30)
	check(door.is_open(), "and it opens")
	gs.set_timeline(gs.Timeline.PRESENT)
	await frames(2)
	check(not door.is_locked() and door.get_prompt() != "Unlock the nursery door", "the present nursery is as before: open")
	gs.set_timeline(gs.Timeline.PAST)
	await frames(2)

	var box = shell.get_node("Box")
	check(box.get_prompt() == "Box (locked)", "the box is locked")
	var lock = main.get_node("HUD").find_child("DialLockView", true, false)
	box.interact(null)
	await frames(5)
	for sign in box.puzzles.box_combination:
		lock.enter_sign(OccultSigns.IDS.find(sign))
		await frames(40)
	await frames(60)
	check(gs.get_flag("box_opened") and box.get_node("Diary").visible, "its signs open it: her diary lies inside")

	# The binding (user, 2026-12-30): the book's page, salt from the kitchen, his blood.
	var circle = past.get_node("Nursery/Circle")
	var salt = past.get_node("Salt")
	check(circle.get_prompt() == "" and circle.collision_layer == 0, "the circle is only her circle before he has read the binding")
	check(salt.visible and salt.get_prompt() == "Take the salt", "salt on the kitchen counter")
	var player = main.get_node("Player")
	await aim(Vector3(7.0, 0, 1.3), salt.global_position + Vector3(0, 0.08, 0))
	check(player._focused == salt, "he can reach it from the kitchen floor (got '%s')" % player._prompt)
	var book = box.get_node("Book")
	book.interact(null)
	await frames(5)
	var letter = main.get_node("HUD").find_child("LetterView", true, false)
	check(letter.visible and letter._picture.visible, "the book opens on its cover")
	letter.turn(1)
	check(not gs.knows("binding_known"), "the first page is not the binding")
	letter.turn(1)
	check(gs.knows("binding_known") and letter._text.text.begins_with("THE BINDING"), "turned to the binding, he knows it")
	letter._age = 1.0
	letter.close()
	await frames(2)
	check(circle.get_prompt() == "Alter the circle" and circle.collision_layer == 2, "now he can alter the circle")
	await aim(Vector3(1.2, 0, 2.6), circle.global_position + Vector3(-0.35, 0, 0.3))
	check(player._focused == circle and player._prompt == "Alter the circle", "looking down at it from the nursery floor (got '%s')" % player._prompt)
	circle.interact(null)
	check(messages.back() == "I need salt." and not gs.get_flag("circle_altered"), "not without salt")
	salt.interact(null)
	await frames(2)
	check(not salt.visible and gs.get_flag("salt_taken"), "he takes the salt")
	circle.interact(null)
	await frames(2)
	check(gs.get_flag("circle_altered") and circle.get_node("Altered").visible and circle.get_prompt() == "", "salt and his blood: the circle is altered")
	gs.set_timeline(gs.Timeline.PRESENT)
	await frames(2)
	check(circle.get_prompt() == "", "nothing to alter in the present")
	gs.set_timeline(gs.Timeline.PAST)

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
