extends SceneTree
## Act 2, calling the police. Once the call goes through, her phone is up in
## his hand and he can move about. The dispatcher asks; he answers each question
## with R, in a whisper the killer hears and comes to look into, blade raised.
## Not answering, the dispatcher asks again, louder, and the killer hears that
## too. In the present the call waits, the phone still in his hand. When he has
## answered everything the police are coming. Timings are shortened and game time runs
## faster.
## Run from the repo root: godot --headless -s tests/police_call_test.gd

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

## Waits up to `limit` frames for `done` to be true.
func until(done: Callable, limit: int) -> bool:
	for i in limit:
		if done.call(): return true
		await physics_frame
	return done.call()

func texts(under: Node) -> String:
	var all := ""
	for each in under.find_children("*", "Label", true, false): all += each.text + "|"
	return all


func _run() -> void:
	var data = load("res://scenes/act2/police_call_data.tres")
	data.hello_after = 3.0
	var hunt_data = load("res://scenes/act2/hunt_data.tres")
	hunt_data.investigate_time = 1.0
	var gs = root.get_node("GameState")
	var events = root.get_node("Events")
	var said := []
	events.subtitle_changed.connect(func(line): if line != null: said.append(line.text))
	var noises := []
	events.noise_made.connect(func(at, radius): noises.append(radius))
	var prompts := []
	events.call_prompt_changed.connect(func(text): prompts.append(text))
	var called := [0]
	events.police_called.connect(func(): called[0] += 1)
	var messages := []
	events.message_shown.connect(func(text): messages.append(text))
	var main = load("res://scenes/main.tscn").instantiate()
	main.start_part = 6  # he is at the nursery lock
	main.chase_on = false
	root.add_child(main)
	player = main.get_node("Player")
	await frames(10)
	var hunt = main.get_node("Hunt")
	var call = hunt.get_node("PoliceCall")
	var killer = main.get_node("PastOverlay/Killer")
	var view = main.get_node("HUD").find_child("PhoneView", true, false)
	gs.set_flag("phone_taken", true)
	gs.set_flag("phone_unlocked", true)
	Engine.time_scale = 3.0
	# Let him pick the lock and start roaming.
	check(await until(func(): return hunt._roam_at >= 0, 3000), "he is roaming")

	# The call goes through; nothing is asked yet.
	player.place(Vector3(9.4, 0, 6.5), 0.0)
	events.call_connected.emit()
	await frames(30)
	check(call.is_on() and player.on_call and view.visible and view.walkable, "her phone is up in his hand")
	check(view.screen.find_children("*", "Label", true, false).any(func(l): return l.text == "Connected"), "it says Connected")
	check(player.can_walk(), "and he can walk")
	# R puts it down and takes it up again; the call stays on. (Held before the
	# first question, so R is not an answer here.)
	var first_in: float = call._timer
	call._timer = 1000.0
	press("use_phone")
	await frames(10)
	check(not view.visible and call.is_on() and player.on_call and player.can_act(), "R puts it down, the call stays on, he can look round")
	var ear = player.get_camera().get_node("CarriedPhone")
	await frames(30)
	check(ear.visible and ear.position.distance_to(player.PHONE_AT_EAR) < 0.01, "it is at his ear")
	press("use_phone")
	await frames(10)
	check(view.visible and not player.can_act() and texts(view).contains("Connected"), "R takes it up again, still Connected")
	check(not ear.visible, "no longer at his ear")
	press("use_phone")
	await frames(10)
	call._timer = first_in
	check(await until(func(): return said.size() > 0 and said.back() == "Police. What is your emergency?", 120), "the dispatcher asks")
	check(await until(func(): return prompts.size() > 0 and prompts.back() == "[R]  Answer", 300), "he is told R answers")

	# He waits: she asks again, louder; the killer hears it.
	var before := noises.size()
	check(await until(func(): return noises.size() > before, 600) and said.back().begins_with("Hello?"), "not answering, she asks again, louder")
	check(noises.back() == data.hello_noise, "loud enough for the killer to hear further")

	# He answers near the killer: a whisper he comes to look into.
	await until(func(): return call._step == call.Step.WAITING or call._step == call.Step.HELLO, 600)
	await until(func(): return hunt.state() == hunt.State.ROAM, 2000)
	player.place(killer.global_position + Vector3(0.5, 0, 0.5).normalized() * 3.0, 0.0)
	press("use_phone")
	await frames(10)
	check(said.back().begins_with("(whispering) Someone broke in") and noises.back() == data.answer_noise, "R: he whispers his answer")
	check(not view.visible, "with the phone down; it stays down")
	check(prompts.back() == "", "the hint goes")
	check(hunt.state() == hunt.State.INVESTIGATE and killer.is_blade_raised(), "the killer heard it and comes to look, blade raised")
	check(await until(func(): return hunt.state() == hunt.State.ROAM, 3000) and not killer.is_blade_raised(), "having looked round, he roams on")

	# Far from him, he does not hear it.
	await until(func(): return call._step == call.Step.WAITING, 600)
	var far := Vector3.ZERO
	for corner in [Vector3(0.6, 0, 8.4), Vector3(11.6, 0, 0.5), Vector3(0.6, 0, 0.6), Vector3(11.0, 0, 8.4)]:
		if corner.distance_to(killer.global_position) > far.distance_to(killer.global_position): far = corner
	player.place(far, 0.0)
	var heard_from: float = killer.global_position.distance_to(far)
	press("use_phone")
	await frames(10)
	check(heard_from > data.answer_noise and hunt.state() == hunt.State.ROAM, "from %.1f m away he does not hear the answer" % heard_from)

	# The present: the call waits there, the phone still in his hand.
	await until(func(): return call._step == call.Step.WAITING, 600)
	var question: int = call._question
	press("use_mirror")
	await frames(260)
	check(gs.timeline == gs.Timeline.PRESENT and call.is_on() and player.on_call, "in the present the call is still on")
	var heard := noises.size()
	press("use_phone")
	await frames(30)
	check(view.visible and texts(view).contains("Connected"), "R takes the phone up there")
	press("use_phone")
	await frames(200)
	check(not view.visible and call._step == call.Step.WAITING and noises.size() == heard, "and down; no answer there, and she does not ask again")
	press("use_mirror")
	await frames(260)
	check(gs.timeline == gs.Timeline.PAST and call.is_on() and call._question == question, "back, the call goes on")

	# Answering everything, far from him.
	call._end()
	player.place(far, 0.0)
	await frames(5)
	events.call_connected.emit()
	check(call._question == 2, "she goes on from the last question")
	for i in 600:
		if called[0] > 0: break
		if call._step == call.Step.WAITING: press("use_phone")
		await frames(5)
	check(await until(func(): return called[0] == 1, 600) and gs.get_flag("police_called"), "the police are on their way")
	check(said.any(func(t): return t.begins_with("Officers are on their way")), "she says so")
	check(await until(func(): return not player.on_call, 600), "the call ends")
	await frames(40)
	check(not view.visible and not ear.visible and player.can_act(), "and the phone is put down")
	press("use_phone")
	await frames(20)
	check(main.get_node("HUD").find_child("PhoneView", true, false).visible, "R takes out the phone again")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
