extends Node
## Plays DialogueSequence resources as subtitles. It only keeps track of the
## lines: the HUD draws what Events.subtitle_changed sends, and the player
## stands still and looks at the speaker on Events.conversation_started.
##
## Three ways:
##   Dialogue.converse(sequence, face)  a conversation: he cannot move, the
##       camera turns to `face`, and E or a click goes to the next line.
##   Dialogue.talk(topics, face)  a conversation in which he picks what to say
##       from a list, until he picks one that ends it.
##   Dialogue.play(sequence)  lines said in passing, e.g. the wife calling from
##       another room: timed, and the player stays in control.

## Reading speed for timed lines without a duration of their own.
const CHARS_PER_SECOND := 16.0
const MIN_LINE_TIME := 1.8
## A line of a conversation stays at least this long, so a double click does
## not skip one unread.
const MIN_ADVANCE_TIME := 0.25

var _sequence: DialogueSequence = null
var _conversation := false
## In a talk: what he can ask, what is offered now and what he picked last.
var _topics: DialogueTopics = null
var _choices: Array[DialogueChoice] = []
var _choice: DialogueChoice = null
var _index := 0
var _line_age := 0.0


func is_playing() -> bool:
	return _sequence != null or is_choosing()


func in_conversation() -> bool:
	return _conversation


## True while the options are up.
func is_choosing() -> bool:
	return not _choices.is_empty()


## Starts timed lines. Whatever is playing is cut off, without its
## dialogue_finished signal.
func play(sequence: DialogueSequence) -> void:
	_start(sequence, false)


## Starts a conversation with someone; `face` is the point to look at.
func converse(sequence: DialogueSequence, face: Node3D) -> void:
	if _start(sequence, true):
		Events.conversation_started.emit(face)


## Starts a talk with someone; `face` is the point to look at.
func talk(topics: DialogueTopics, face: Node3D) -> void:
	if topics == null or topics.available().is_empty():
		push_warning("Talk started with nothing to say")
		return
	stop()
	_topics = topics
	_conversation = true
	Events.conversation_started.emit(face)
	_show_choices()


## Picks one of the options shown.
func choose(index: int) -> void:
	if index < 0 or index >= _choices.size():
		return
	_choice = _choices[index]
	_choices = []
	Events.choices_hidden.emit()
	if _choice.answer != null:
		_sequence = _choice.answer
		_show_line(0)
	else:
		_after_answer()


## The next line of a conversation, or its end after the last one.
func advance() -> void:
	if _conversation and _sequence != null and _line_age >= MIN_ADVANCE_TIME:
		_next()


## Cuts the dialogue off and clears the subtitle.
func stop() -> void:
	if not _conversation and _sequence == null:
		return
	var was_conversation := _conversation
	var was_choosing := is_choosing()
	_sequence = null
	_conversation = false
	_topics = null
	_choices = []
	if was_choosing:
		Events.choices_hidden.emit()
	Events.subtitle_changed.emit(null)
	if was_conversation:
		Events.conversation_ended.emit()


static func line_time(line: DialogueLine) -> float:
	if line.duration > 0.0:
		return line.duration
	return maxf(MIN_LINE_TIME, line.text.length() / CHARS_PER_SECOND)


func _process(delta: float) -> void:
	if _sequence == null:
		return
	_line_age += delta
	if not _conversation and _line_age >= line_time(_sequence.lines[_index]):
		_next()


func _start(sequence: DialogueSequence, conversation: bool) -> bool:
	if sequence == null or sequence.lines.is_empty():
		push_warning("Dialogue started with nothing to play")
		return false
	stop()
	_sequence = sequence
	_conversation = conversation
	_show_line(0)
	return true


func _next() -> void:
	if _index + 1 < _sequence.lines.size():
		_show_line(_index + 1)
		return
	var finished_id := _sequence.id
	if _topics != null:
		_sequence = null
		Events.subtitle_changed.emit(null)
		_after_answer()
	else:
		stop()
	Events.dialogue_finished.emit(finished_id)


func _after_answer() -> void:
	_choice.mark_asked()
	if _choice.ends:
		stop()
	else:
		_show_choices()


func _show_choices() -> void:
	_choices = _topics.available()
	Events.choices_shown.emit(_choices)


func _show_line(index: int) -> void:
	_index = index
	_line_age = 0.0
	Events.subtitle_changed.emit(_sequence.lines[index])
