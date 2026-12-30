extends Node3D
## Game entry point. Plays the game in parts: 0 is the intro, on the night he
## leaves. Act 1 runs until his wife leaves the unit: 1 he comes home in the
## present, 2 the first trip to the past, 3 finding out why, from his return on.
## Act 2 starts with the power cut once she is gone: 4 the killer breaks in, 5
## he hunts. Once she has left, the present is a different one: Aftermath runs
## beside the parts from then on. Act 3 (9) starts a few seconds after the end of
## Act 2, with its own present and past (act3.gd). Where to start is set in
## res://game_config.cfg.
##
## Also does the travelling: the mirror swaps the timelines whenever he uses it,
## and he arrives where he last was on the other side. Both overlays stay
## loaded; the one he is not in is hidden and paused.
##
## And dying: caught, the screen goes black and the game goes back to the last
## checkpoint (CHECKPOINTS, RESUME). Knowledge is kept. Without one saved this
## session (started later, for testing), it starts again where it started.

const CONFIG_PATH := "res://game_config.cfg"
## Act 1's last part; the ones before it end when he uses the mirror.
const LAST_PART := 3
## Act 2's first part, started by the power cut.
const BREAK_IN_PART := 4
## Started once the killer is in.
const HUNT_PART := 5
## For testing: the hunt, from when he kneels at the nursery door.
const LOCKPICK_START := 6
const LOCKPICK_MARKER := &"NurseryDoor"
## For testing: the hunt with her phone his and unlocked, the police not called.
const CALL_START := 7
## For testing: the hunt once the police are called, on their way.
const WAIT_START := 8
## Act 3: back in the present after that night, she alive (act3.gd).
const ACT3_PART := 9
## For testing (user, 2026-12-28): the new Act 2's opening. Act 1 is over (he
## has seen the ceiling the killer came through), she stands still in the living
## room that night, and he is there, in the past. Act 2 has no part of its own
## yet: the nursery search (3) runs on.
const ACT2_OPENING := 10
## For testing (user, 2026-12-30): the same, a little later: that night the
## nursery is open, he has read the binding in the cult's book and has the
## salt, and stands in the nursery by her circle, ready to alter it (the
## binding's cutscene follows, BindingScene).
const ACT2_BINDING := 11
## Where he stands then, and the point he looks at (on the circle).
const BINDING_AT := Vector3(1.0, 0.0, 2.7)
const BINDING_LOOK := Vector3(1.45, 0.0, 1.9)
## The checkpoint saved as each part starts (user, 2026-12-23).
const CHECKPOINTS := {1: "homecoming", 2: "first_trip", BREAK_IN_PART: "power_cut"}
## Saved once the police are on their way, as soon as he is not being chased.
const POLICE_CHECKPOINT := "police_called"
const ACT3_CHECKPOINT := "act3"
## The part each checkpoint goes back to.
const RESUME := {"homecoming": 1, "first_trip": 2, "power_cut": BREAK_IN_PART,
		POLICE_CHECKPOINT: HUNT_PART, ACT3_CHECKPOINT: ACT3_PART}
const POWER_CUT_FLAG := "power_cut"

const IntroScene := preload("res://scenes/intro/intro.tscn")
const HomecomingScene := preload("res://scenes/act1/homecoming.tscn")
const FirstTripScene := preload("res://scenes/act1/first_trip.tscn")
const NurserySearchScene := preload("res://scenes/act1/nursery_search.tscn")
const BreakInScene := preload("res://scenes/act2/break_in.tscn")
const HuntScene := preload("res://scenes/act2/hunt.tscn")
const AftermathScene := preload("res://scenes/act2/aftermath.tscn")
const BindingSceneScene := preload("res://scenes/act2/binding_scene.tscn")
const CondoLayout := preload("res://scenes/condo/condo_layout.gd")
const Act3Scene := preload("res://scenes/act3/act3.tscn")
const Act3PresentOverlay := preload("res://scenes/act3/act3_present.tscn")
const Act3PastOverlay := preload("res://scenes/act3/act3_past.tscn")
const PastOverlay := preload("res://scenes/condo/past_overlay.tscn")
const PresentOverlay := preload("res://scenes/condo/present_overlay.tscn")
const PowerOnEnvironment := preload("res://scenes/condo/env_power_on.tres")
const PowerOffEnvironment := preload("res://scenes/condo/env_power_off.tres")

## The part to start with; -1 = the one in game_config.cfg. Tests set it.
@export var start_part := -1
## Off = the killer never notices the player. Read from game_config.cfg, unless
## start_part is set: tests do not depend on that file.
@export var chase_on := true
## Off = the unit without its story, for walking round and for tests.
@export var play_story := true
@export_group("Travelling")
## In seconds: the mirror comes up, he looks into it, it goes black, and he
## opens his eyes on the other side.
@export var mirror_raise_time := 0.6
@export var mirror_look_time := 0.7
@export var travel_fade_time := 0.8
@export var eyes_open_time := 1.3
@export_group("Act 3")
## In seconds: the light filling the screen as he goes back at the end of Act 2.
@export var act3_light_time := 0.9
## How many of the unit's lights on light it as fully as all of them (its
## ambient light and the moon); fewer, it is darker, none as dark as the power out.
@export var lights_for_full := 3
@export_group("Moonlight")
## Moonlight with the power out; fainter beside the lamps.
@export var moon_energy_dark := 1.8
@export var moon_energy_lit := 0.4
@export_group("Dying")
## The screen going black once he is caught.
@export var death_fade_time := 0.35

var _intro: Intro = null
## The part being played, and its node.
var _part := 0
var _part_node: Node = null
## What he finds once she has left (Aftermath), beside the parts.
var _aftermath: Aftermath = null
## The binding's end (BindingScene), beside the parts; waits for the circle.
var _binding: BindingScene = null
## The part the game started with.
var _first_part := 0
var _travelling := false
var _dying := false
## A checkpoint waiting for the killer to stop chasing him; "" = none.
var _pending_checkpoint := ""
## Where the next hunt starts from, set when going back to a checkpoint in it.
var _hunt_from: StringName = &""
## Whether his flashlight was on when he left each timeline.
var _flashlights := {}
## What is only in one of the timelines.
var _overlays := {}
## Whether the unit has power (its lights then follow their switches).
var _power := false
## The lit environment, its ambient light set by how many lights are on.
var _lit_environment: Environment = PowerOnEnvironment.duplicate()

@onready var _player: Player = $Player
@onready var _world: WorldEnvironment = $WorldEnvironment
@onready var _moon: DirectionalLight3D = $Moon
@onready var _present_start: Marker3D = $PresentStart
@onready var _past_start: Marker3D = $PastStart
@onready var _mirror_start: Marker3D = $MirrorStart
@onready var _hunt_start: Marker3D = $HuntStart
## Debug builds: what the killer sees and hears (F8).
var _senses: KillerSenses
@onready var _eyes: Eyelids = $Travel/Eyes
@onready var _death_text: Label = $Travel/DeathText
## The wife and killer placeholders, off until F11 (debug) or their milestones.
@onready var _previews: Node3D = $Previews


func _ready() -> void:
	_show_previews(false)
	Events.mirror_used.connect(_travel)
	Events.power_cut.connect(_cut_power)
	Events.killer_entered.connect(_on_killer_entered)
	Events.player_died.connect(_die)
	Events.police_called.connect(func() -> void: _pending_checkpoint = POLICE_CHECKPOINT)
	Events.flag_changed.connect(func(flag_name: String, value: Variant) -> void:
		if flag_name == Wife.LEFT_FLAG and value == true:
			_start_aftermath())
	_add_overlays()
	for switch: LightSwitch in get_tree().get_nodes_in_group(LightSwitch.GROUP):
		switch.toggled.connect(func() -> void: _set_power(_power))
	if OS.is_debug_build():
		_senses = KillerSenses.new()
		_senses.visible = false
		add_child(_senses)
	if start_part < 0:
		chase_on = _configured_chase()
	_first_part = start_part if start_part >= 0 else _configured_part()
	_start_binding()
	_begin(_first_part)


func _add_overlays() -> void:
	_set_lights("night", "night")
	for timeline: int in [GameState.Timeline.PAST, GameState.Timeline.PRESENT]:
		var scene := PastOverlay if timeline == GameState.Timeline.PAST else PresentOverlay
		_overlays[timeline] = scene.instantiate()
		add_child(_overlays[timeline])
		_set_active(_overlays[timeline], false)


func _begin(part: int) -> void:
	match part:
		0:
			_start_intro()
		1:
			_start_home()
		2:
			_set_homecoming_done()
			_enter(GameState.Timeline.PAST, _past_start)
			_start_part(2)
		3:
			_set_homecoming_done()
			_set_first_trip_done()
			_enter(GameState.Timeline.PRESENT, _mirror_start)
			_start_part(3)
		BREAK_IN_PART:
			_set_homecoming_done()
			_set_first_trip_done()
			_set_act1_done()
			_enter(GameState.Timeline.PAST, _mirror_start)
			_start_part(BREAK_IN_PART)
		ACT3_PART:
			_start_act3()
		ACT2_OPENING, ACT2_BINDING:
			_set_homecoming_done()
			_set_first_trip_done()
			_set_act1_ended()
			if part == ACT2_BINDING:
				_set_binding_ready()
			_enter(GameState.Timeline.PAST, _mirror_start)
			if part == ACT2_BINDING:
				var to := BINDING_LOOK - (BINDING_AT + Vector3.UP * _player.stand_eye)
				_player.place(BINDING_AT, atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()))
			_start_part(LAST_PART)
		_:
			_set_homecoming_done()
			_set_first_trip_done()
			_set_act1_done()
			_set_break_in_done()
			if part == LOCKPICK_START:
				_set_at_nursery()
			elif part == CALL_START:
				_set_phone_ready()
			elif part == WAIT_START:
				_set_phone_ready()
				GameState.set_flag(WifePhone.CALLED_FLAG, true)
			_enter(GameState.Timeline.PAST, _hunt_start)
			_start_part(HUNT_PART)


static func _configured_part() -> int:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return 0  # an exported game without the file plays from the beginning
	var act := int(config.get_value("start", "act", 0))
	if act <= 0:
		return 0
	if act >= 3:
		return ACT3_PART
	if act == 2:
		var part := int(config.get_value("start", "part", BREAK_IN_PART))
		return part if part in [HUNT_PART, LOCKPICK_START, CALL_START, WAIT_START, ACT2_OPENING, ACT2_BINDING] \
				else BREAK_IN_PART
	return clampi(int(config.get_value("start", "part", 1)), 1, LAST_PART)


static func _configured_chase() -> bool:
	var config := ConfigFile.new()
	if config.load(CONFIG_PATH) != OK:
		return true
	return bool(config.get_value("testing", "chase", true))


func _start_intro() -> void:
	_set_power(true)
	_intro = IntroScene.instantiate()
	add_child(_intro)
	_intro.finished.connect(_start_home)
	_intro.play(_player)


func _start_home() -> void:
	_intro = null
	_enter(GameState.Timeline.PRESENT, _present_start)
	_start_part(1)


func _start_part(part: int) -> void:
	_part = part
	if _part_node != null:
		_part_node.queue_free()
		_part_node = null
	if not play_story:
		return
	if CHECKPOINTS.has(part):
		_save(CHECKPOINTS[part])
	var body_face: Node3D = _overlays[GameState.Timeline.PRESENT].body_face()
	match part:
		1:
			_part_node = HomecomingScene.instantiate()
			add_child(_part_node)
			(_part_node as Homecoming).begin(_player, body_face)
		2:
			_part_node = FirstTripScene.instantiate()
			add_child(_part_node)
			(_part_node as FirstTrip).begin(_player, _overlays[GameState.Timeline.PAST].get_node("Wife"))
		3:
			_part_node = NurserySearchScene.instantiate()
			add_child(_part_node)
			(_part_node as NurserySearch).begin(_player, body_face)
		BREAK_IN_PART:
			_part_node = BreakInScene.instantiate()
			add_child(_part_node)
			var past: Node3D = _overlays[GameState.Timeline.PAST]
			(_part_node as BreakIn).begin(_player, past.get_node("Killer"), $CondoShell, past.get_node("KillerWay"))
		HUNT_PART:
			_part_node = HuntScene.instantiate()
			add_child(_part_node)
			var past: Node3D = _overlays[GameState.Timeline.PAST]
			var from: StringName = _hunt_from if _hunt_from != &"" \
					else LOCKPICK_MARKER if _first_part == LOCKPICK_START \
					else Hunt.ROAM_FROM_START if _first_part in [CALL_START, WAIT_START] else &""
			(_part_node as Hunt).begin(_player, past.get_node("Killer"), $CondoShell, past.get_node("KillerWay"), chase_on, from)


## Once she has left the unit that night, for the rest of the game.
func _start_binding() -> void:
	if _binding != null or not play_story:
		return
	_binding = BindingSceneScene.instantiate()
	add_child(_binding)
	_binding.begin(_player)


func _start_aftermath() -> void:
	if _aftermath != null or not play_story:
		return
	_aftermath = AftermathScene.instantiate()
	add_child(_aftermath)
	_aftermath.begin(_player)


## The end of Act 2: he looks into the mirror, white light fills it, and he is
## in Act 3's present.
func _travel_to_act3() -> void:
	_travelling = true
	Events.key_hint_changed.emit("")
	Dialogue.stop()
	_player.raise_mirror(mirror_raise_time)
	await get_tree().create_timer(mirror_raise_time + mirror_look_time, false).timeout
	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	var light := ColorRect.new()
	light.color = Color(1.0, 0.98, 0.92, 0.0)
	light.set_anchors_preset(Control.PRESET_FULL_RECT)
	light.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(light)
	await create_tween().tween_property(light, "color:a", 1.0, act3_light_time).finished
	_player.hide_mirror()
	_player.mirror_only = false
	_start_act3()
	await get_tree().process_frame
	layer.queue_free()  # Act 3's own light is up now, and fades
	_travelling = false


## Act 3, the finale: everything of the first two acts goes. Only its present
## is played (user, 2026-12-30: no mirror, no trips); act3_past.tscn, the old
## day after, is still built but never visited. The front door is locked by its
## keypad.
func _start_act3() -> void:
	for old: Node in [_part_node, _aftermath, _intro, _binding] + _overlays.values():
		if old != null and is_instance_valid(old) and not old.is_queued_for_deletion():
			if old.get_parent() == self:
				remove_child(old)
			old.queue_free()
	_part_node = null
	_aftermath = null
	_intro = null
	_binding = null
	Dialogue.stop()
	Objectives.clear()
	_player.watch(null)
	_player.mirror_only = false
	for mirror in $CondoShell.find_children("*", "AncientMirror", true, false):
		mirror.queue_free()  # behind the wardrobe; not where it is now
	GameState.clear_flags()
	GameState.player_positions.clear()
	_flashlights.clear()
	GameState.set_timeline(GameState.Timeline.PAST)
	for flag: String in [Act3.ACT_FLAG, "nursery_unlocked", Door.FRONT_LOCKED_FLAG, "master_door_open", "front_door_usable"]:
		GameState.set_flag(flag, true)
	GameState.set_timeline(GameState.Timeline.PRESENT)
	_overlays = {
		GameState.Timeline.PAST: Act3PastOverlay.instantiate(),
		GameState.Timeline.PRESENT: Act3PresentOverlay.instantiate(),
	}
	for timeline: int in _overlays:
		add_child(_overlays[timeline])
		_set_active(_overlays[timeline], false)
	_set_lights("act3_past", "act3_present")
	_enter(GameState.Timeline.PRESENT, _present_start)
	_part = ACT3_PART
	if not play_story:
		return
	_save(ACT3_CHECKPOINT)
	_part_node = Act3Scene.instantiate()
	add_child(_part_node)
	(_part_node as Act3).begin(_player, _overlays[GameState.Timeline.PRESENT], $CondoShell, chase_on)


## What his homecoming leaves behind, for starting after it.
func _set_homecoming_done() -> void:
	GameState.set_timeline(GameState.Timeline.PRESENT)
	GameState.set_flag(Homecoming.FOUND_FLAG, true)
	GameState.learn("phone_locked_known")
	GameState.set_flag(AncientMirror.TAKEN_FLAG, true)


func _set_first_trip_done() -> void:
	GameState.set_timeline(GameState.Timeline.PAST)
	GameState.set_flag(AncientMirror.TAKEN_FLAG, true)
	GameState.learn(AncientMirror.FOUND)
	GameState.set_flag(Door.FRONT_LOCKED_FLAG, true)
	GameState.store_player_position(GameState.Timeline.PAST, _mirror_start.global_position, _mirror_start.global_rotation.y)


## How Act 1 ends now (user, 2026-12-28): the front door and both balcony
## windows locked, and in the present he has seen her still dead and the ceiling
## the killer came through: Act 2 has begun.
func _set_act1_ended() -> void:
	GameState.set_timeline(GameState.Timeline.PAST)
	for window: String in [EntryWindow.LIVING, EntryWindow.BEDROOM]:
		GameState.set_flag("%s_locked" % window, true)
	GameState.learn(NurserySearch.STILL_DEAD)
	GameState.learn(CeilingHatch.ACT2_KNOWN)


## For ACT2_BINDING: that night the nursery open with its key, the box opened,
## the binding read, the salt taken.
func _set_binding_ready() -> void:
	for flag: String in ["nursery_key_taken", "nursery_unlocked", "nursery_door_open", "box_opened", RitualCircle.SALT_FLAG]:
		GameState.set_flag(flag, true)
	for known: String in [CultBox.SIGN_KNOWN, "birthday_known", RitualCircle.BINDING_KNOWN]:
		GameState.learn(known)


## What Act 1 leaves behind: everything locked, she has gone down to the delivery lounge, and the
## power is out.
func _set_act1_done() -> void:
	GameState.set_timeline(GameState.Timeline.PAST)
	GameState.learn(NurserySearch.STILL_DEAD)
	GameState.learn("neighbor_note_known")
	for window: String in [EntryWindow.LIVING, EntryWindow.BEDROOM]:
		GameState.set_flag("%s_locked" % window, true)
	GameState.set_flag(Wife.LEFT_FLAG, true)
	GameState.set_flag(POWER_CUT_FLAG, true)


## What the break-in leaves behind: the living-room glass broken, the window open,
## and the killer standing inside it.
func _set_break_in_done() -> void:
	GameState.set_flag("%s_broken" % EntryWindow.LIVING, true)
	GameState.set_flag("%s_open" % EntryWindow.LIVING, true)
	GameState.set_flag(BreakIn.KILLER_IN_FLAG, true)
	var past: Node3D = _overlays[GameState.Timeline.PAST]
	past.get_node("Killer").appear(past.get_node("KillerWay/%s_inside/Stop" % EntryWindow.LIVING).global_position)
	GameState.store_player_position(GameState.Timeline.PAST, _hunt_start.global_position, _hunt_start.global_rotation.y)


## He has been through the bedroom and the kitchen, and is at the nursery door.
func _set_at_nursery() -> void:
	GameState.set_flag("master_door_open", true)
	var past: Node3D = _overlays[GameState.Timeline.PAST]
	past.get_node("Killer").appear(past.get_node("KillerWay/Hunt/%s" % LOCKPICK_MARKER).global_position)


## The nursery picked, the box open, her phone his and unlocked: he roams, and
## the police can be called.
func _set_phone_ready() -> void:
	GameState.set_flag("nursery_unlocked", true)
	GameState.set_flag("box_opened", true)
	GameState.set_flag("phone_taken", true)
	GameState.set_flag("phone_unlocked", true)


## Through the mirror: he looks into it, black, and he opens his eyes on the
## other side with empty hands.
func _travel() -> void:
	if _travelling or (_part_node is Homecoming and not (_part_node as Homecoming).may_travel()):
		return
	if GameState.get_flag(PoliceArrival.ACT_DONE_FLAG, false):
		_travel_to_act3()
		return
	_travelling = true
	_player.controls_enabled = false
	Dialogue.stop()
	_player.raise_mirror(mirror_raise_time)
	await get_tree().create_timer(mirror_raise_time + mirror_look_time, false).timeout
	await _eyes.darken(travel_fade_time)

	GameState.store_player_position(GameState.timeline, _player.global_position, _player.rotation.y)
	_flashlights[GameState.timeline] = _player.is_flashlight_on()
	if GameState.timeline == GameState.Timeline.PRESENT:
		_enter(GameState.Timeline.PAST, _past_start)
	else:
		_enter(GameState.Timeline.PRESENT, _mirror_start)
	_player.hide_mirror()
	_player.controls_enabled = false
	# The first two parts end when he uses the mirror, the trip only once he has changed
	# something that night.
	var part_over: bool = _part < LAST_PART and not (_part_node is FirstTrip and not GameState.get_flag(Door.FRONT_LOCKED_FLAG, false))
	if _part_node is Homecoming:
		Objectives.finish()

	await _eyes.wake(eyes_open_time)
	_player.controls_enabled = true
	_travelling = false
	if _part_node is FirstTrip:
		Events.objective_changed.emit()  # shows it again: she is still dead
	if part_over:
		_start_part(_part + 1)


func _on_killer_entered(_route: StringName) -> void:
	if play_story and _part == BREAK_IN_PART:
		_start_part(HUNT_PART)


## Caught: black, a line, then back to the checkpoint with what he knows.
func _die() -> void:
	if _dying:
		return
	_dying = true
	_player.controls_enabled = false
	Dialogue.stop()
	var hunt := get_tree().get_first_node_in_group(Hunt.GROUP) as Hunt
	var text := hunt.data.caught_text if hunt != null else ""
	var hold: float = hunt.data.caught_time if hunt != null else 1.0
	await _eyes.darken(death_fade_time)
	_death_text.text = text
	_death_text.visible = true
	await get_tree().create_timer(hold, false).timeout
	_death_text.visible = false
	_restart()
	await _eyes.wake(eyes_open_time)
	_player.controls_enabled = true
	_dying = false


## Back to the last checkpoint, or to where the game started if there is none.
## Everything in the unit is built again; GameState keeps what he knows.
func _restart() -> void:
	# Out of the tree at once, so the new ones get the same names.
	for old: Node in [_part_node, _aftermath] + _overlays.values():
		if old != null:
			remove_child(old)
			old.queue_free()
	_part_node = null
	_aftermath = null
	_overlays = {}
	_pending_checkpoint = ""
	_flashlights.clear()
	var part: Variant = RESUME.get(GameState.checkpoint_id)
	if part != null and GameState.load_checkpoint():
		_resume(part)
		return
	_add_overlays()
	GameState.clear_flags()
	GameState.player_positions.clear()
	_begin(_first_part)


## From a checkpoint just loaded: the part it goes back to, as it was then.
func _resume(part: int) -> void:
	if part == ACT3_PART:
		_start_act3()
		return
	_add_overlays()
	if GameState.get_flag(Wife.LEFT_FLAG, false):
		_start_aftermath()
	_hunt_from = &""
	if GameState.checkpoint_id == POLICE_CHECKPOINT:
		# The wait starts again in full, the killer roaming from where he came in.
		var past: Node3D = _overlays[GameState.Timeline.PAST]
		past.get_node("Killer").appear(past.get_node("KillerWay/%s_inside/Stop" % EntryWindow.LIVING).global_position)
		_hunt_from = Hunt.ROAM_FROM_START
	_enter(GameState.timeline, _past_start)
	_start_part(part)


## A checkpoint, with where he stands now (out of a hiding place, where he would
## step out of it).
func _save(id: String) -> void:
	var at: Vector3 = _player.global_position if _player.hiding == null else _player.hiding.leave_at
	GameState.store_player_position(GameState.timeline, at, _player.rotation.y)
	GameState.save_checkpoint(id)


## The police checkpoint waits until the killer is not after him (and is
## dropped once the final chase has begun).
func _process(_delta: float) -> void:
	if _pending_checkpoint == "" or _dying or _travelling:
		return
	var hunt := _part_node as Hunt
	if hunt == null:
		_pending_checkpoint = ""
		return
	var state := hunt.state()
	if state == Hunt.State.FINAL or state == Hunt.State.DOWN:
		_pending_checkpoint = ""
	elif state not in [Hunt.State.CHASE, Hunt.State.LOOK_AROUND, Hunt.State.CAUGHT]:
		var id := _pending_checkpoint
		_pending_checkpoint = ""
		_save(id)


func _cut_power() -> void:
	GameState.set_flag(POWER_CUT_FLAG, true)
	_update_power()
	if play_story and _part == LAST_PART:
		_start_part(BREAK_IN_PART)


## How the unit's switches start in each timeline (condo_layout.gd LIGHTS_ON).
func _set_lights(past: String, present: String) -> void:
	for switch: LightSwitch in get_tree().get_nodes_in_group(LightSwitch.GROUP):
		switch.set_on(GameState.Timeline.PAST, switch.what in CondoLayout.LIGHTS_ON[past])
		switch.set_on(GameState.Timeline.PRESENT, switch.what in CondoLayout.LIGHTS_ON[present])


## Switches the unit to a timeline. He stands where he last was in it, or at
## `first` if he has not been there yet.
func _enter(timeline: GameState.Timeline, first: Marker3D) -> void:
	GameState.set_timeline(timeline)
	for t: int in _overlays:
		_set_active(_overlays[t], t == timeline)
	_update_power()
	var last := GameState.get_player_position(timeline)
	if last.is_empty():
		last = [first.global_position, first.global_rotation.y]
	_player.place(last[0], last[1])
	_player.set_flashlight(_flashlights.get(timeline, false))
	_player.controls_enabled = true


## Hidden and paused when not active; disabled bodies also leave the physics world.
func _set_active(node: Node3D, active: bool) -> void:
	node.visible = active
	node.process_mode = Node.PROCESS_MODE_INHERIT if active else Node.PROCESS_MODE_DISABLED


## On that night until the killer cuts it. Act 3's present is dark too: the
## wire he cut was never fixed (user, 2026-12-30).
func _update_power() -> void:
	_set_power(GameState.timeline == GameState.Timeline.PAST and not GameState.get_flag(POWER_CUT_FLAG, false))


## The unit's own lights, each also by its switch (LightSwitch); the building's
## corridor stays on. The room's ambient light and the moon follow how many are
## on: all switched off is as dark as the power out.
func _set_power(on: bool) -> void:
	_power = on
	var lights := get_tree().get_nodes_in_group("house_lights")
	var lit := 0
	for light: Light3D in lights:
		light.visible = on and LightSwitch.lit(light)
		lit += 1 if light.visible else 0
	var share := clampf(float(lit) / maxf(lights_for_full, 1.0), 0.0, 1.0)
	_moon.light_energy = lerpf(moon_energy_dark, moon_energy_lit, share)
	_lit_environment.ambient_light_energy = lerpf(PowerOffEnvironment.ambient_light_energy,
			PowerOnEnvironment.ambient_light_energy, share)
	_world.environment = _lit_environment if lit > 0 else PowerOffEnvironment


func _show_previews(on: bool) -> void:
	_set_active(_previews, on)


func _unhandled_input(event: InputEvent) -> void:
	if not OS.is_debug_build():
		return
	# Graybox debug: F8 shows what the killer sees and hears, F9 unlocks the
	# nursery, F10 skips the intro, F11 shows the wife and killer placeholders in
	# the present.
	if event.is_action_pressed("debug_senses"):
		_senses.visible = not _senses.visible
		Events.message_shown.emit("Debug: killer senses %s" % ("on" if _senses.visible else "off"))
	elif event.is_action_pressed("debug_unlock"):
		GameState.set_flag("nursery_unlocked", true)
		Events.message_shown.emit("Debug: nursery unlocked")
	elif event.is_action_pressed("debug_skip_intro") and _intro != null:
		_intro.skip()
	elif event.is_action_pressed("debug_previews") and _intro == null:
		_show_previews(not _previews.visible)
