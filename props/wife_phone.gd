class_name WifePhone
extends Letter
## His wife's phone; `letter` is a PhoneText. Locked with a pattern, which is the
## cult's sign, on the cover of their book (CultBox). He can draw at any time;
## the right one opens it whether or not he has seen the sign. Unlocked that
## night, it is unlocked in the present too. From the present no call goes
## through; that night, with the killer in the unit, he can call the police.
##
## Where she left it (`can_take`) he can pick it up once she has gone out without
## it, once in each timeline: having it that night does not give it to him in the
## present, where it still lies there. From then on he uses it with a key (see
## player.gd): the overlay of the timeline he is in calls use() on its own phone.

## Two flags, since one set that night would show in the present.
const TAKEN_FLAGS := {
	GameState.Timeline.PAST: "phone_taken",
	GameState.Timeline.PRESENT: "phone_taken_present",
}
const UNLOCKED_FLAG := "phone_unlocked"
const CALLED_FLAG := "police_called"

@export var puzzles: PuzzleData
## Off = he can only look at it: the one in her hand.
@export var can_take := false
@export var take_prompt := "Pick up her phone"
## Shown once he has it.
@export var taken_hint := "[R]  Use her phone"
## The call, said while he keeps moving.
@export var call_lines: DialogueSequence
## What he says to calling before the killer is in.
@export var nothing_lines: DialogueSequence


func get_prompt() -> String:
	return take_prompt if _takeable() else super()


func interact(_player: Node) -> void:
	if _takeable():
		GameState.set_flag(TAKEN_FLAGS[GameState.timeline], true)
		Events.message_shown.emit(taken_hint)
	elif get_prompt() != "":
		use()


func use() -> void:
	if learns != "":
		GameState.learn(learns)
	Events.phone_opened.emit(self)


## While she is in the unit he leaves it where it is.
func _takeable() -> bool:
	return can_take and GameState.get_flag(Wife.LEFT_FLAG, false)


## Whether he has picked it up in that timeline.
static func is_taken(timeline: GameState.Timeline) -> bool:
	return GameState.get_flag(TAKEN_FLAGS[timeline], false)


func content() -> PhoneText:
	return letter as PhoneText


func is_unlocked() -> bool:
	return GameState.get_flag(UNLOCKED_FLAG, false)


## The sign says nothing about where to begin: drawn from either end it is right.
func unlock(pattern: PackedInt32Array) -> bool:
	var backwards := pattern.duplicate()
	backwards.reverse()
	if pattern != puzzles.phone_pattern and backwards != puzzles.phone_pattern:
		return false
	GameState.set_flag(UNLOCKED_FLAG, true)
	return true


func is_police_called() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and GameState.get_flag(CALLED_FLAG, false)


func nothing_to_report() -> bool:
	return GameState.timeline == GameState.Timeline.PAST and not GameState.get_flag(BreakIn.KILLER_IN_FLAG, false)


func say_nothing_to_report() -> void:
	Dialogue.play(nothing_lines)


func call_police() -> void:
	GameState.set_flag(CALLED_FLAG, true)
	Dialogue.play(call_lines)
	Events.police_called.emit()
