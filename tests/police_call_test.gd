extends SceneTree
## Act 2, calling the police. Once the call goes through, her phone is at his
## ear and he can move about. The dispatcher asks; he answers each question
## with R, in a whisper the killer hears and comes to look into, blade raised.
## Not answering, the dispatcher asks again, louder, and the killer hears that
## too. In the present the call waits, the phone still at his ear. It needs
## signal: with 2 bars or fewer his answer is not understood and she asks again;
## with none the call drops, and called again she goes on where she was. The
## signal moves now and then, but not while she talks. When he has answered
## everything the police are coming. Timings are shortened and game time runs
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
	var bars_shown := []
	events.signal_changed.connect(func(bars): bars_shown.append(bars))
	var ranges = data.signal_ranges
	data.signal_ranges = PackedFloat32Array([100, 200, 300, 400])  # signal everywhere, for now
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
	var sig = hunt.get_node("PhoneSignal")
	gs.set_flag("phone_taken", true)
	gs.set_flag("phone_unlocked", true)
	Engine.time_scale = 3.0
	# Let him pick the lock and start roaming.
	check(await until(func(): return hunt._roam_at >= 0, 3000), "he is roaming")
	check(await until(func(): return bars_shown.size() > 0 and bars_shown.back() == 4, 30), "carrying her phone, the bars show")

	# The call goes through; nothing is asked yet.
	player.place(Vector3(9.4, 0, 6.5), 0.0)
	events.call_connected.emit()
	await frames(30)
	check(call.is_on() and player.on_call and view.visible and view.walkable, "her phone is up in his hand")
	check(view.screen.find_children("*", "Label", true, false).any(func(l): return l.text == "Connected"), "it says Connected")
	check(player.can_walk(), "and he can walk")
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
	check(gs.timeline == gs.Timeline.PRESENT and call.is_on() and player.on_call and view.visible, "in the present the call is still on, the phone in his hand")
	var heard := noises.size()
	press("use_phone")
	await frames(200)
	check(call._step == call.Step.WAITING and noises.size() == heard, "R does nothing there, and she does not ask again")
	press("use_mirror")
	await frames(260)
	check(gs.timeline == gs.Timeline.PAST and call.is_on() and call._question == question, "back, the call goes on")

	# The signal: only near where it is.
	data.signal_ranges = ranges
	var spot_at: Vector3 = data.signal_spots[10]
	sig.move_to(10, 1000.0)
	player.place(spot_at, 0.0)
	await frames(5)
	check(sig.bars() == 4 and bars_shown.back() == 4, "4 bars where the signal is")
	player.place(spot_at + Vector3(-3.0, 0, 0), 0.0)
	await frames(5)
	check(sig.bars() == 2 and bars_shown.back() == 2, "2 bars a little way off")
	press("use_phone")
	check(await until(func(): return said.back().begins_with("Sir? You're breaking up"), 300), "with 2 bars she does not understand him")
	check(call._question == question, "and he has to answer it again")
	check(await until(func(): return call._step == call.Step.WAITING, 600), "she waits for it")
	player.place(spot_at + Vector3(-8.0, 0, 0), 0.0)
	await frames(10)
	check(sig.bars() == 0 and not call.is_on() and not player.on_call, "with no bars the call drops")
	check(said.back() == "[Beep. Beep. Beep.]" and view.visible and texts(view).contains("Disconnected"), "the line beeps; the phone says Disconnected")
	player.place(spot_at, 0.0)
	await frames(5)
	events.call_connected.emit()
	check(await until(func(): return said.back() == "Sir? We got disconnected. Are you still there?", 300), "called again, she says they got disconnected")
	check(await until(func(): return said.back() == data.questions[question].lines[0].text, 300), "then asks the question she was at")
	player.place(spot_at + Vector3(-8.0, 0, 0), 0.0)
	await frames(10)
	check(not call.is_on() and said.back() == "[Beep. Beep. Beep.]", "it drops while she talks too")
	player.place(spot_at, 0.0)
	await frames(5)
	events.call_connected.emit()
	check(await until(func(): return call._step == call.Step.ASKING and said.back() == data.questions[question].lines[0].text, 300), "called again, she says so and asks once more")

	# It does not move while she talks; then it does, and fades where it was.
	sig.move_to(10, 0.05)
	await frames(5)
	check(call._step == call.Step.ASKING and sig.spot() == 10, "not while she talks")
	check(await until(func(): return sig.spot() != 10, 600), "then it moves")
	var seen := [sig.bars()]
	for i in 300:
		if sig.bars() != seen.back(): seen.append(sig.bars())
		await physics_frame
	check(seen.size() >= 2 and seen[1] == 3, "where he stands it fades a bar at a time: %s" % str(seen))

	# Again, answering everything, with signal, far from him.
	call._end()
	var best := 0
	for i in data.signal_spots.size():
		if data.signal_spots[i].distance_to(killer.global_position) > data.signal_spots[best].distance_to(killer.global_position): best = i
	sig.move_to(best, 1000.0)
	player.place(data.signal_spots[best], 0.0)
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
	press("use_phone")
	await frames(20)
	check(main.get_node("HUD").find_child("PhoneView", true, false).visible, "R takes out the phone again")

	print("\n%d failure(s)" % fails)
	quit(1 if fails else 0)
