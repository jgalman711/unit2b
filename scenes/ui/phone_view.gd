class_name PhoneView
extends HeldView
## Her phone in his hand (WifePhone): he draws its pattern, and then has the phonebook, where Emergency calls the police, and the messages.
## A call (`Events.call_started`) shows on it, up in his hand, "Connected" until
## it ends, when it goes away; R answers then and does not put it away. Dropped,
## it says "Disconnected" and stays up (user 2026-12-22).

## Ringing, before it is answered or fails.
const RING_TIME := 2.0
const RINGING_TEXT := "Calling..."
const CONNECTED_TEXT := "Connected"
const DISCONNECTED_TEXT := "Disconnected"

var screen := PhoneScreen.new()
var _phone: WifePhone = null
## Runs down while it rings; below 0 = no call.
var _ringing := -1.0
var _on_call := false
var _dropped := false


func _init() -> void:
	super()
	name = "PhoneView"
	column.add_child(screen)
	screen.emergency_pressed.connect(_call)


func _ready() -> void:
	super()
	Events.phone_opened.connect(_open_phone)
	Events.call_started.connect(_on_call_started)
	Events.call_dropped.connect(func() -> void: _dropped = true)
	Events.call_ended.connect(_on_call_ended)
	# A scene takes over.
	Events.conversation_started.connect(func(_face: Node3D) -> void: close())
	Events.player_died.connect(func() -> void:
		_on_call = false
		_dropped = false)


## His, it is up in his right hand and he walks with it (user, 2026-12-22); the
## one in her hand he looks at in the middle, held.
func _process_held() -> void:
	if walkable and visible and not _on_call:
		var player := get_tree().get_first_node_in_group(Player.GROUP) as Player
		if player != null and not player.can_walk():
			close()


func _process(delta: float) -> void:
	super(delta)
	if not visible:
		return
	_process_held()
	if not visible:
		return
	screen.set_bars(_signal_bars())
	if _ringing < 0.0:
		return
	_ringing -= delta
	if _ringing >= 0.0:
		return
	var signal_here := PhoneSignal.find(get_tree())
	if _phone.content().no_service != "":
		screen.show_call(_phone.content().no_service, _phone.content())
	elif signal_here == null or not signal_here.can_connect():
		screen.show_call(_phone.content().weak_signal, _phone.content())
	else:
		_phone.call_police()


## From PhoneSignal during the hunt; before it, full that night, none in the present.
func _signal_bars() -> int:
	var signal_here := PhoneSignal.find(get_tree())
	if signal_here != null:
		return signal_here.bars()
	return 4 if GameState.timeline == GameState.Timeline.PAST else 0


## The key that takes it out puts it away again; in his hand, only that (a
## toggle, user 2026-12-22).
func _leaves(event: InputEvent) -> bool:
	if _on_call:
		return false
	return event.is_action_pressed("use_phone") or (not walkable and super(event))


func _on_call_started() -> void:
	_on_call = true
	_dropped = false
	_ringing = -1.0
	if not visible:
		set_walkable(true)
		open("")
	_hint.text = ""
	screen.show_call(CONNECTED_TEXT)


func _on_call_ended() -> void:
	_on_call = false
	if not _dropped:
		close()
		return
	_dropped = false
	if not visible:
		return
	screen.show_call(DISCONNECTED_TEXT, _phone.content() if _phone != null else null)
	_hint.text = _put_away_text()


func _put_away_text() -> String:
	return "[R]  Put it away" if walkable else "[E]  Put it away"


func _open_phone(phone: WifePhone) -> void:
	_phone = phone
	_ringing = -1.0
	set_walkable(WifePhone.is_taken(GameState.timeline))
	if phone.is_unlocked():
		screen.show_home(phone.content())
		open(_put_away_text())
	else:
		screen.show_notices(phone.letter.text)
		screen.pad.drawn.connect(_try)
		open("[Hold left click]  Draw      " + _put_away_text())


func _try(pattern: PackedInt32Array) -> void:
	if _phone.unlock(pattern):
		_hint.text = _put_away_text()
		screen.show_home(_phone.content())
	else:
		screen.pad.refuse()


func _call() -> void:
	if _phone.is_police_called():
		screen.show_call(_phone.content().called_text, _phone.content())
	elif _phone.nothing_to_report():
		close()
		_phone.say_nothing_to_report()
	else:
		_ringing = RING_TIME
		screen.show_call(RINGING_TEXT, _phone.content())
