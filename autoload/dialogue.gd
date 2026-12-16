extends Node
## Plays DialogueSequence resources as timed subtitles. It only keeps time:
## the HUD draws what Events.subtitle_changed sends.
##
## Dialogue.play(preload("res://dialogue/lines/wife_warned.tres"))

## Reading speed for lines without a duration of their own.
const CHARS_PER_SECOND := 16.0
const MIN_LINE_TIME := 1.8

var _sequence: DialogueSequence = null
var _index := 0
var _time_left := 0.0


func is_playing() -> bool:
	return _sequence != null


## Starts a sequence. One already playing is cut off, without its
## dialogue_finished signal.
func play(sequence: DialogueSequence) -> void:
	if sequence == null or sequence.lines.is_empty():
		push_warning("Dialogue.play() called with nothing to play")
		return
	_sequence = sequence
	_show_line(0)


## Cuts the dialogue off and clears the subtitle.
func stop() -> void:
	if _sequence == null:
		return
	_sequence = null
	Events.subtitle_changed.emit(null)


static func line_time(line: DialogueLine) -> float:
	if line.duration > 0.0:
		return line.duration
	return maxf(MIN_LINE_TIME, line.text.length() / CHARS_PER_SECOND)


func _process(delta: float) -> void:
	if _sequence == null:
		return
	_time_left -= delta
	if _time_left > 0.0:
		return
	if _index + 1 < _sequence.lines.size():
		_show_line(_index + 1)
		return
	var finished_id := _sequence.id
	stop()
	Events.dialogue_finished.emit(finished_id)


func _show_line(index: int) -> void:
	_index = index
	var line := _sequence.lines[index]
	_time_left = line_time(line)
	Events.subtitle_changed.emit(line)
