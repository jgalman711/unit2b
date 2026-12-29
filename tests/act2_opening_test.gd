extends SceneTree
## The new Act 2's opening (user, 2026-12-28), started from main.gd's
## ACT2_OPENING: Act 1 is over, she stands at the nursery crib that night, its
## door open; the box opens on its signs and her diary lies in it. She left the
## nursery key on the shelf: hidden that night in the tin box behind the
## wardrobe, it unlocks the nursery in the present.
## Run from the repo root: godot --headless -s tests/act2_opening_test.gd

var fails := 0

func _initialize() -> void:
	call_deferred("_run")

func check(cond: bool, what: String) -> void:
	print(("PASS  " if cond else "FAIL  ") + what)
	if not cond: fails += 1

## Whether he has the nursery key on him where he is (as held(gs); the
## class is not used here, as it needs the autoloads).
func held(gs) -> bool:
	if gs.timeline == gs.Timeline.PRESENT:
		return gs.get_flag("nursery_key_taken_present", false)
	return gs.get_flag("nursery_key_taken", false) and not gs.get_flag("nursery_key_hidden", false)

func frames(n: int) -> void:
	for i in n: await physics_frame

func _run() -> void:
	var gs = root.get_node("GameState")
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = main.ACT2_OPENING
	root.add_child(main)
	await frames(20)
	var shell = main.get_node("CondoShell")
	var past = main.get_node("PastOverlay")

	check(gs.timeline == gs.Timeline.PAST and gs.knows("act2_started"), "he is in the past, Act 2 begun")
	check(gs.get_flag("ceiling_hatch_shut") and gs.get_flag("front_locked") and gs.get_flag("living_slider_locked") and gs.get_flag("master_slider_locked"), "Act 1 left everything locked and the panel shut")
	check(past.get_node("Wife").global_position.distance_to(past.get_node("AtCrib").global_position) < 0.05, "she stands at the crib")
	var door = shell.get_node("nursery_door")
	check(door.is_open() and not door.is_locked(), "the nursery door stands open")
	check(main.get_node("Player").can_act(), "he can move")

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

	# The key: on the shelf that night; hidden in the tin box, it is there in the present.
	var key = past.get_node("Nursery/NurseryKey")
	var tin = shell.get_node("Tin box")
	check(key.visible and key.get_prompt() == "Take the key", "she left the nursery key on the cabinet")
	check(tin.get_prompt() == "Tin box" and not tin.get_node("Key").visible, "the tin box behind the wardrobe is empty")
	var messages := []
	root.get_node("Events").message_shown.connect(func(text): messages.append(text))
	tin.interact(null)
	check(messages.back() == "I can put items in here.", "with nothing to put in, it says so")
	key.interact(null)
	await frames(2)
	check(not key.visible and held(gs), "he takes it")
	check(tin.get_prompt() == "Put the key in the box", "he can put it in the tin box")
	gs.set_timeline(gs.Timeline.PRESENT)
	await frames(2)
	check(not tin.get_node("Key").visible and door.is_locked() and door.get_prompt() == "Nursery door (locked)", "not hidden, it is not there in the present; the nursery is locked")
	gs.set_timeline(gs.Timeline.PAST)
	await frames(2)
	tin.interact(null)
	await frames(2)
	check(tin.get_node("Key").visible and not held(gs) and tin.get_prompt() == "Take the key", "he puts it in the box")
	gs.set_timeline(gs.Timeline.PRESENT)
	await frames(2)
	check(tin.get_node("Key").visible and tin.get_prompt() == "Take the key", "three days later it is still there")
	tin.interact(null)
	await frames(2)
	check(not tin.get_node("Key").visible and held(gs) and tin.get_prompt() == "Tin box", "he takes it")
	check(door.get_prompt() == "Unlock the nursery door", "he can unlock the nursery with it")
	door.interact(null)
	await frames(2)
	check(not door.is_locked() and not door.is_open() and door.get_prompt() == "Open nursery door", "unlocked")
	door.interact(null)
	await frames(30)
	check(door.is_open(), "and it opens")
	gs.set_timeline(gs.Timeline.PAST)
	await frames(2)
	check(tin.get_node("Key").visible and door.is_open(), "that night the key is still in the box, the door open")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
