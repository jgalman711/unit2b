extends Node
## Plays DialogueSequence resources as subtitles. It only keeps track of the
## lines: the HUD draws what Events.subtitle_changed sends, and the player
## stands still and looks at the speaker on Events.conversation_started.
##
## Two ways to play one:
##   Dialogue.converse(sequence, face)  a conversation: he cannot move, the
##       camera turns to `face`, and E or a click goes to the next line.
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
var _index := 0
var _line_age := 0.0


func is_playing() -> bool:
	return _sequence != null


func in_conversation() -> bool:
	return _sequence != null and _conversation


## Starts timed lines. Whatever is playing is cut off, without its
## dialogue_finished signal.
func play(sequence: DialogueSequence) -> void:
	_start(sequence, false)


## Starts a conversation with someone; `face` is the point to look at.
func converse(sequence: DialogueSequence, face: Node3D) -> void:
	if _start(sequence, true):
		Events.conversation_started.emit(face)


## The next line of a conversation, or its end after the last one.
func advance() -> void:
	if in_conversation() and _line_age >= MIN_ADVANCE_TIME:
		_next()


## Cuts the dialogue off and clears the subtitle.
func stop() -> void:
	if _sequence == null:
		return
	var was_conversation := _conversation
	_sequence = null
	_conversation = false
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
	stop()
	Events.dialogue_finished.emit(finished_id)


func _show_line(index: int) -> void:
	_index = index
	_line_age = 0.0
	Events.subtitle_changed.emit(_sequence.lines[index])
