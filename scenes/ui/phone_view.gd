class_name PhoneView
extends HeldView
## Her phone in his hand (WifePhone): he draws its pattern, and then has the phonebook, where Emergency calls the police, and the messages.

## Ringing, before it is answered or fails.
const RING_TIME := 2.0
const RINGING_TEXT := "Calling..."

var screen := PhoneScreen.new()
var _phone: WifePhone = null
## Runs down while it rings; below 0 = no call.
var _ringing := -1.0


func _init() -> void:
	super()
	name = "PhoneView"
	column.add_child(screen)
	screen.emergency_pressed.connect(_call)


func _ready() -> void:
	super()
	Events.phone_opened.connect(_open_phone)


func _process(delta: float) -> void:
	super(delta)
	if _ringing < 0.0 or not visible:
		return
	_ringing -= delta
	if _ringing >= 0.0:
		return
	if _phone.content().no_service != "":
		screen.show_call(_phone.content().no_service, _phone.content())
	else:
		close()
		_phone.call_police()


## The key that takes it out puts it away again.
func _leaves(event: InputEvent) -> bool:
	return super(event) or event.is_action_pressed("use_phone")


func _open_phone(phone: WifePhone) -> void:
	_phone = phone
	_ringing = -1.0
	if phone.is_unlocked():
		screen.show_home(phone.content())
		open("[E]  Put it away")
	else:
		screen.show_notices(phone.letter.text)
		screen.pad.drawn.connect(_try)
		open("[Hold left click]  Draw      [E]  Put it away")


func _try(pattern: PackedInt32Array) -> void:
	if _phone.unlock(pattern):
		_hint.text = "[E]  Put it away"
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
