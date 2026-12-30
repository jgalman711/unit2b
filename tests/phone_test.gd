extends SceneTree
## Act 2, calling the police: the diary in the nursery, the box opened with the
## password from the present, the sign on the cult's book, her phone's passcode,
## and the phone itself in both timelines. The killer does not notice the player
## here. Run from the repo root: godot --headless -s tests/phone_test.gd

var fails := 0
var player: CharacterBody3D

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

func type(digits: String) -> void:
	for digit in digits:
		var event := InputEventKey.new()
		event.physical_keycode = KEY_0 + int(digit)
		event.pressed = true
		Input.parse_input_event(event)
		await frames(3)

## Stands him somewhere, looking at a point.
func aim(from: Vector3, at: Vector3) -> void:
	var to := at - (from + Vector3.UP * 1.6)
	player.place(from, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
	await frames(30)

## Draws over the dots on the phone's pad with the mouse, as the engine sends it.
func press_key(key: Key) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.pressed = true
	Input.parse_input_event(event)
	var up := InputEventKey.new()
	up.physical_keycode = key
	Input.parse_input_event(up)

## Clicks the keys of her phone's passcode pad.
func click_code(pad, code: String) -> void:
	for digit in code:
		for key in pad.find_children("*", "Button", true, false):
			if key.text == digit:
				key.pressed.emit()
	await frames(3)

func button(under: Node, text: String) -> Button:
	for each in under.find_children("*", "Button", true, false):
		if each.text == text: return each
	return null

func texts(under: Node) -> String:
	var all := ""
	for each in under.find_children("*", "Label", true, false): all += each.text + "|"
	return all

func _run() -> void:
	var gs = root.get_node("GameState")
	var dialogue = root.get_node("Dialogue")
	var said := []
	root.get_node("Events").subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	var called := [0]
	root.get_node("Events").police_called.connect(func(): called[0] += 1)
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 5
	main.chase_on = false
	root.add_child(main)
	player = main.get_node("Player")
	await frames(10)
	var hud = main.find_child("LetterView", true, false).get_parent()
	var letter = hud.get_node("LetterView")
	var lock = hud.get_node("DialLockView")
	var view = hud.get_node("PhoneView")
	var box = main.get_node("CondoShell/Box")
	var phone = main.get_node("PastOverlay/Phone")
	gs.set_flag("nursery_unlocked", true)

	# Her phone, charging on the nightstand: his once she has gone out without it.
	press("use_phone")
	await frames(10)
	check(player.can_act(), "without her phone the key does nothing")
	var shown := []
	root.get_node("Events").message_shown.connect(func(text): shown.append(text))
	gs.set_flag("wife_left", false)
	await aim(Vector3(11.0, 0, 4.4), phone.global_position)
	check(player._prompt == "Look at her phone", "her phone is on the nightstand; while she is there he can only look (got '%s')" % player._prompt)
	gs.set_flag("wife_left", true)
	await frames(5)
	check(player._prompt == "Pick up her phone", "once she is gone he can pick it up (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(5)
	check(gs.get_flag("phone_taken") and not phone.is_visible_in_tree() and shown.back() == "[R]  Use her phone", "he has it, and is told how to use it")

	# He can draw on it before he knows the sign.
	press("use_phone")
	await frames(40)
	check(view.visible and not letter.visible and texts(view).contains("2 missed calls") and not texts(view).contains("messages"), "locked; that night only two missed calls")
	check(view.walkable and view._shade.visible == false and player.can_walk() and not player.can_act(), "in his right hand: he can walk with it, nothing else")
	var was: Vector3 = player.global_position
	Input.action_press("move_forward")
	await frames(20)
	Input.action_release("move_forward")
	check(view.visible and player.global_position.distance_to(was) > 0.1, "and walks with it up")
	press("interact")
	await frames(20)
	check(view.visible, "E does not put it away")
	var passcode: String = load("res://props/puzzle_data.tres").phone_code
	check(passcode.length() == 6, "its passcode has six digits")
	await type("12345")
	check(view.screen.pad.code == "12345" and not gs.get_flag("phone_unlocked"), "he can type a code at any time")
	await type("6")
	check(view.screen.pad._wrong_for > 0.0 and not gs.get_flag("phone_unlocked"), "a wrong code is refused")
	await frames(60)
	check(view.screen.pad.code == "", "and cleared")
	await click_code(view.screen.pad, passcode)
	check(gs.get_flag("phone_unlocked"), "the right one opens it, found or not")
	gs.set_flag("phone_unlocked", false)
	press("use_phone")
	await frames(40)
	check(player.can_act() and not view.visible, "the same key puts it away")

	# What she tried to do. (Her diary is in the box, user 2026-12-28.)
	var nursery = main.get_node("PastOverlay/Nursery")
	check(not nursery.has_node("Diary"), "no diary on the nursery floor")
	for thing in ["Dress", "Bowl"]:
		await aim(Vector3(2.2, 0, 2.35), nursery.get_node(thing).global_position)
		check(player._focused == nursery.get_node(thing), "he can look at the ritual: %s" % thing)

	# The box.
	await aim(Vector3(1.0, 0, 2.95), box.global_position + Vector3(0, 0.3, 0))
	check(player._prompt == "Box (locked)" and not box.get_node("Book").visible, "the box is locked")
	player._focused.interact(player)
	await frames(30)
	check(lock.visible and not player.can_act(), "its lock is a dial of signs")
	var signs: Array = box.puzzles.box_combination
	check(signs.size() == 4 and signs.all(func(s): return s in OccultSigns.IDS), "its combination is four of the dial's six signs")
	for i in 4:
		lock.enter_sign(OccultSigns.IDS.find(signs[i]) if i < 3 else (OccultSigns.IDS.find(signs[i]) + 1) % 6)
		await frames(40)
	check(lock.visible and not gs.get_flag("box_opened") and lock._wrong_for > 0.0, "the wrong signs are refused")
	await frames(60)
	check(lock.entered.is_empty(), "and cleared")
	press("interact")
	await frames(30)
	check(not lock.visible and player.can_act() and not gs.get_flag("box_opened"), "E leaves it")
	player._focused.interact(player)
	await frames(30)
	# Turned with the keys this time: right to each sign, Space to enter it.
	for wanted in signs:
		while OccultSigns.IDS[lock._at] != wanted:
			press_key(KEY_RIGHT)
			await frames(20)
		press_key(KEY_SPACE)
		await frames(20)
	await frames(60)
	check(gs.get_flag("box_opened") and not lock.visible and player.can_act(), "the signs from the present open it")
	check(box.get_node("Book").visible and box.get_node("Diary").visible and box.get_node("Open").visible, "the cult's book lies inside, her diary on it")

	# Her diary: four pages, the last the day the baby should have been born.
	await aim(Vector3(1.0, 0, 2.95), box.to_global(Vector3(0.07, 0.42, 0.015)))
	check(player._prompt == "Read her diary", "he can read her diary (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(40)
	var diary = box.get_node("Diary").letter
	check(letter.visible and diary.pages.size() == 4 and letter._text.text == diary.pages[0] and letter._page_number.text == "1 / 4", "it opens on its first page")
	check(letter._text.text.contains("Two lines") and diary.pages[1].contains("heartbeat") and diary.pages[2].contains("bring her back"), "the baby, the loss, the cult's promise")
	press("move_right")
	await frames(5)
	check(letter._text.text == diary.pages[1], "D turns the page")
	press("move_left")
	await frames(5)
	check(letter._text.text == diary.pages[0], "A turns back")
	for i in 3:
		letter.turn(1)
	var digits := ""
	for c in letter._text.text.split("\n")[0]:
		if c >= "0" and c <= "9": digits += c
	check(letter._text.text == diary.pages[3] and digits == passcode, "the last page: the day she should have been born, the passcode")
	letter.turn(1)
	check(letter._text.text == diary.pages[3], "and no further")
	press("interact")
	await frames(40)
	check(not letter.visible and gs.knows("birthday_known"), "E puts it down")

	# The cult's book, under it.
	await aim(Vector3(1.0, 0, 2.95), box.to_global(Vector3(-0.11, 0.38, 0)))
	check(player._prompt == "Read the book", "he can read the book (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(40)
	check(letter.visible and letter._picture.visible and not letter._paper.visible, "its cover, with the sign")
	letter.turn(1)
	check(letter._paper.visible and not letter._picture.visible and letter._text.text.begins_with("THE RETURNING") and not gs.knows("binding_known"), "then its pages: the returning")
	letter.turn(1)
	check(letter._text.text.begins_with("THE BINDING") and gs.knows("binding_known"), "the binding: reading that page teaches it")
	press("interact")
	await frames(40)
	check(gs.knows("cult_sign_known"), "now he knows the sign")

	# The phone.
	press("use_phone")
	await frames(30)
	check(view.visible and not letter.visible, "it is locked again")
	await click_code(view.screen.pad, "1234")
	for key in view.screen.pad.find_children("*", "Button", true, false):
		if key.text == view.screen.pad.BACK_TEXT:
			key.pressed.emit()
	check(view.screen.pad.code == "123", "a digit can be taken back")
	view.screen.pad.clear()
	await type(passcode)
	await frames(5)
	check(gs.get_flag("phone_unlocked"), "the passcode unlocks it")
	var screen = view.screen
	check(button(screen, "Phonebook") != null and button(screen, "Messages") != null, "a phonebook and messages")
	button(screen, "Messages").pressed.emit()
	await frames(3)
	check(texts(screen).contains("No messages"), "his messages are not sent yet")
	button(screen, "Back").pressed.emit()
	await frames(3)
	button(screen, "Phonebook").pressed.emit()
	await frames(3)
	gs.set_flag("killer_in", false)
	button(screen, "Emergency").pressed.emit()
	await frames(5)
	check(not view.visible and called[0] == 0 and said.back().begins_with("And tell them what"), "with nobody in the unit there is nothing to report")
	gs.set_flag("killer_in", true)
	await frames(30)
	press("use_phone")
	await frames(30)
	check(button(screen, "Phonebook") != null, "it stays unlocked")
	button(screen, "Phonebook").pressed.emit()
	await frames(3)
	button(screen, "Emergency").pressed.emit()
	await frames(20)
	check(texts(screen).contains("Calling...") and called[0] == 0, "Emergency rings")
	press("use_phone")
	await frames(150)
	check(called[0] == 0 and player.can_act(), "putting it away hangs up")
	press("use_phone")
	await frames(30)
	button(screen, "Phonebook").pressed.emit()
	await frames(3)
	button(screen, "Emergency").pressed.emit()
	await frames(150)
	check(player.on_call and player.can_walk() and view.visible and texts(view).contains("Connected") and not gs.get_flag("police_called"), "the call goes through: Connected, up in his hand, he can walk")
	# Answering each question (police_call_test.gd tests the call itself).
	var call = main.get_node("Hunt/PoliceCall")
	for i in 600:
		if gs.get_flag("police_called"): break
		if call._step == call.Step.WAITING: press("use_phone")
		await frames(5)
	check(called[0] == 1 and gs.get_flag("police_called") and said.has("Police. What is your emergency?"), "he answers, and the police are coming")
	for i in 200:
		if not player.on_call: break
		await frames(5)
	check(not player.on_call, "the call ends")
	press("use_phone")
	await frames(30)
	button(screen, "Phonebook").pressed.emit()
	await frames(3)
	button(screen, "Emergency").pressed.emit()
	await frames(150)
	check(called[0] == 1 and texts(screen).contains("on their way"), "once is enough")
	press("use_phone")
	await frames(40)

	# The present: the same phone, three days later.
	press("use_mirror")
	await frames(260)
	check(gs.timeline == gs.Timeline.PRESENT, "in the present")
	check(not nursery.is_visible_in_tree() and not main.get_node("PresentOverlay/Ransacked/Dress").is_visible_in_tree(), "the diary is gone, and the killer took the rest of the ritual")
	check(box.get_node("Open").visible and not box.get_node("Book").visible and box.get_prompt() == "Look in the box", "the box is still empty there")
	phone = main.get_node("PresentOverlay/Phone")
	press("use_phone")
	await frames(10)
	check(phone.is_visible_in_tree() and player.can_act(), "her phone is on the nightstand here: he does not have this one yet")
	await aim(Vector3(11.0, 0, 4.4), phone.global_position)
	check(player._prompt == "Pick up her phone", "he can pick it up here too (got '%s')" % player._prompt)
	player._focused.interact(player)
	await frames(5)
	check(not phone.is_visible_in_tree(), "now he has it here as well")
	press("use_phone")
	await frames(30)
	check(view.visible and button(screen, "Messages") != null, "her phone is unlocked here too")
	button(screen, "Messages").pressed.emit()
	await frames(3)
	check(texts(screen).contains("Landed!") and texts(screen).contains("Are you okay?"), "with his messages")
	button(screen, "Back").pressed.emit()
	await frames(3)
	button(screen, "Phonebook").pressed.emit()
	await frames(3)
	button(screen, "Emergency").pressed.emit()
	await frames(150)
	check(view.visible and called[0] == 1 and texts(screen).contains("No service"), "but no call goes through")
	root.get_node("Events").player_died.emit()
	await frames(5)
	check(not view.visible, "being caught drops it")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
