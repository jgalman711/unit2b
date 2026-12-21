class_name PoliceCall
extends Node
## The call to the police, that night with the killer in (part of the hunt).
## Once it connects (WifePhone.call_police()), her phone is up in his hand,
## showing the call (PhoneView), and he can walk. The dispatcher asks her questions one by one; he answers each
## with R, in a whisper the killer can hear (`Events.noise_made`). Left
## unanswered, the dispatcher asks again, louder, and the killer can hear that
## too. When he has answered everything the police are on their way
## (`police_called`, `Events.police_called`).
##
## Each step lasts as long as its lines, timed here rather than waiting for
## Dialogue: other captions (the knock, the lock) may cut a line off.
##
## It needs signal (PhoneSignal): it only goes through with good bars (PhoneView,
## `connect_bars`), with too few his answer is not understood and he is asked
## again, and with none it drops, even while she talks (user 2026-12-22): the
## line beeps (`dropped_lines`, `Events.call_dropped`) and he has to call again;
## the dispatcher says they got disconnected (`reconnected_lines`) and asks the
## question she was at again. While she talks the signal stays
## where it is, so it only drops there if he walks away from it. The police are
## called only once her closing lines are through.
##
## In the present the call waits (the phone is in his hand; user 2026-12-21):
## only that night's seconds count, and he answers that night.
## Being caught ends it with everything else.

enum Step { NONE, ASKING_SOON, RECONNECTING, ASKING, WAITING, HELLO, ANSWERING, GARBLED, CLOSING }

@export var data: PoliceCallData

var _player: Player
var _step := Step.NONE
var _question := 0
## Past seconds until the next thing; below 0 = nothing timed.
var _timer := -1.0
## His answer was not understood.
var _garbled := false
## The last call dropped: the next one starts by saying so.
var _was_dropped := false

@onready var _signal: PhoneSignal = $"../PhoneSignal"


func begin(player: Player) -> void:
	_player = player
	Events.call_connected.connect(_start)
	Events.call_answered.connect(_answer)


func is_on() -> bool:
	return _step != Step.NONE


## The question he is at: 0 for the first.
func question() -> int:
	return _question


func _process(delta: float) -> void:
	_signal.hold = _step in [Step.RECONNECTING, Step.ASKING, Step.HELLO, Step.GARBLED, Step.CLOSING]
	if GameState.timeline != GameState.Timeline.PAST or get_tree().paused:
		return
	if is_on() and _signal.bars() == 0:
		_drop()
		return
	if _timer < 0.0:
		return
	_timer -= delta
	if _timer >= 0.0:
		return
	_timer = -1.0
	match _step:
		Step.ASKING_SOON:
			if _was_dropped:
				_was_dropped = false
				_say(Step.RECONNECTING, data.reconnected_lines)
			elif _question < data.questions.size():
				_say(Step.ASKING, data.questions[_question])
			else:
				_close()
		Step.RECONNECTING:
			_step = Step.ASKING_SOON
			_timer = data.next_question_after
		Step.ASKING, Step.HELLO, Step.GARBLED:
			_wait_for_answer()
		Step.WAITING:
			_say(Step.HELLO, data.hello_lines)
			Events.noise_made.emit(_player.global_position, data.hello_noise)
		Step.ANSWERING:
			if _garbled:
				_garbled = false
				_say(Step.GARBLED, data.garbled_lines)
				return
			_question += 1
			_step = Step.ASKING_SOON
			_timer = data.next_question_after
		Step.CLOSING:
			GameState.set_flag(WifePhone.CALLED_FLAG, true)
			_end()
			Events.police_called.emit()


## Plays `lines` as `step`, which lasts as long as they do.
func _say(step: Step, lines: DialogueSequence) -> void:
	_step = step
	Dialogue.play(lines)
	_timer = 0.0
	for line in lines.lines:
		_timer += Dialogue.line_time(line)


func _start() -> void:
	if is_on() or GameState.get_flag(WifePhone.CALLED_FLAG, false):
		return
	_step = Step.ASKING_SOON
	_timer = data.first_question_after
	Events.call_started.emit()


func _wait_for_answer() -> void:
	_step = Step.WAITING
	_timer = data.hello_after
	Events.call_prompt_changed.emit(data.answer_hint)


## R: he whispers his answer, once she has asked; that night only. With too
## little signal she does not understand it.
func _answer() -> void:
	if GameState.timeline != GameState.Timeline.PAST or (_step != Step.WAITING and _step != Step.HELLO):
		return
	_garbled = not _signal.is_understood()
	Events.call_prompt_changed.emit("")
	_say(Step.ANSWERING, data.answers[_question])
	Events.noise_made.emit(_player.global_position, data.answer_noise)


func _close() -> void:
	_say(Step.CLOSING, data.closing_lines)


func _end() -> void:
	_step = Step.NONE
	_timer = -1.0
	Events.call_prompt_changed.emit("")
	Events.call_ended.emit()


func _drop() -> void:
	if not is_on():
		return
	Dialogue.stop()
	_garbled = false
	_was_dropped = true
	Events.call_dropped.emit()
	_end()
	Dialogue.play(data.dropped_lines)
