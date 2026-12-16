class_name AncientMirror
extends LabelledProp
## The mirror on the bedroom dresser, where he left it. In the present he pays
## it no attention until the letter has told him about it (flag "letter_read");
## once he has taken it he can use it with a key (see player.gd).
##
## In the past he does not have it on the first trip. Taking it there uses it at
## once, and from then on he has it in both timelines.

const LETTER_FLAG := "letter_read"
const TAKEN_FLAG := "mirror_taken"


func get_prompt() -> String:
	if _is_silent():
		return ""
	if GameState.timeline == GameState.Timeline.PRESENT and not GameState.get_flag(LETTER_FLAG, false):
		return ""
	return "Take the mirror"


func interact(_player: Node) -> void:
	if get_prompt() == "":
		return
	GameState.set_flag(TAKEN_FLAG, true)
	if GameState.timeline == GameState.Timeline.PAST:
		Events.mirror_used.emit()
